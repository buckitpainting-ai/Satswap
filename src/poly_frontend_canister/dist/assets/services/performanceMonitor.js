/**
 * Performance Monitoring & Optimization Service
 * Tracks API performance, memory usage, and system health
 */

class PerformanceMonitor {
  constructor() {
    this.logger = window.ProductionLogger || console;
    this.apiManager = window.APIManager || null;
    
    // Performance metrics storage
    this.metrics = {
      apiCalls: new Map(),
      userInteractions: new Map(),
      memoryUsage: [],
      errorRates: new Map(),
      pageLoadTimes: [],
      renderTimes: new Map()
    };
    
    // Configuration
    this.config = {
      maxMetricsAge: 3600000, // 1 hour
      metricsFlushInterval: 300000, // 5 minutes
      performanceThresholds: {
        apiCallTimeout: 10000, // 10 seconds
        memoryWarningMB: 100,
        memoryErrorMB: 200,
        errorRateThreshold: 0.05 // 5%
      }
    };
    
    // Performance observers
    this.observers = new Map();
    
    // Initialize monitoring
    this.initialize();
  }

  initialize() {
    try {
      this.setupPerformanceObservers();
      this.startMemoryMonitoring();
      this.startMetricsCollection();
      this.scheduleHealthChecks();
      
      this.logger.info('Performance monitoring initialized', {
        observersCount: this.observers.size,
        metricsFlushInterval: this.config.metricsFlushInterval
      });
      
    } catch (error) {
      this.logger.error('Failed to initialize performance monitoring', error);
    }
  }

  // Set up Performance API observers
  setupPerformanceObservers() {
    // Navigation timing
    if ('PerformanceObserver' in window) {
      try {
        const navObserver = new PerformanceObserver((list) => {
          for (const entry of list.getEntries()) {
            this.recordNavigationTiming(entry);
          }
        });
        navObserver.observe({ entryTypes: ['navigation'] });
        this.observers.set('navigation', navObserver);
      } catch (error) {
        this.logger.warn('Navigation observer not supported', error);
      }

      // Resource timing
      try {
        const resourceObserver = new PerformanceObserver((list) => {
          for (const entry of list.getEntries()) {
            this.recordResourceTiming(entry);
          }
        });
        resourceObserver.observe({ entryTypes: ['resource'] });
        this.observers.set('resource', resourceObserver);
      } catch (error) {
        this.logger.warn('Resource observer not supported', error);
      }

      // User timing (custom marks/measures)
      try {
        const userObserver = new PerformanceObserver((list) => {
          for (const entry of list.getEntries()) {
            this.recordUserTiming(entry);
          }
        });
        userObserver.observe({ entryTypes: ['mark', 'measure'] });
        this.observers.set('user', userObserver);
      } catch (error) {
        this.logger.warn('User timing observer not supported', error);
      }
    }
  }

  // Start automatic memory monitoring
  startMemoryMonitoring() {
    if ('memory' in performance) {
      setInterval(() => {
        this.recordMemoryUsage();
      }, 30000); // Every 30 seconds
    }
  }

  // Start metrics collection and flushing
  startMetricsCollection() {
    // Flush metrics to backend periodically
    setInterval(() => {
      this.flushMetrics();
    }, this.config.metricsFlushInterval);

    // Clean old metrics
    setInterval(() => {
      this.cleanOldMetrics();
    }, this.config.maxMetricsAge);
  }

  // Schedule health checks
  scheduleHealthChecks() {
    setInterval(() => {
      this.performHealthCheck();
    }, 60000); // Every minute
  }

  // Record API call performance
  startAPICall(apiType, endpoint, metadata = {}) {
    const callId = this.generateCallId();
    const startTime = performance.now();
    
    const callData = {
      id: callId,
      apiType,
      endpoint,
      startTime,
      metadata,
      timestamp: new Date().toISOString()
    };
    
    this.metrics.apiCalls.set(callId, callData);
    
    // Mark start for Performance API
    performance.mark(`api-start-${callId}`);
    
    return callId;
  }

  // Record API call completion
  endAPICall(callId, success = true, responseSize = null, errorInfo = null) {
    const callData = this.metrics.apiCalls.get(callId);
    if (!callData) return;
    
    const endTime = performance.now();
    const duration = endTime - callData.startTime;
    
    // Mark end for Performance API
    performance.mark(`api-end-${callId}`);
    performance.measure(`api-${callId}`, `api-start-${callId}`, `api-end-${callId}`);
    
    callData.endTime = endTime;
    callData.duration = duration;
    callData.success = success;
    callData.responseSize = responseSize;
    callData.errorInfo = errorInfo;
    
    // Log performance issues
    if (duration > this.config.performanceThresholds.apiCallTimeout) {
      this.logger.warn('Slow API call detected', {
        apiType: callData.apiType,
        endpoint: callData.endpoint,
        duration,
        threshold: this.config.performanceThresholds.apiCallTimeout
      });
    }
    
    // Update error rates
    this.updateErrorRate(callData.apiType, success);
    
    this.logger.debug('API call completed', {
      callId,
      apiType: callData.apiType,
      endpoint: callData.endpoint,
      duration,
      success,
      responseSize
    });
  }

  // Record user interaction timing
  recordUserInteraction(action, elementType, metadata = {}) {
    const interactionId = this.generateCallId();
    const timestamp = performance.now();
    
    performance.mark(`interaction-${interactionId}`);
    
    const interaction = {
      id: interactionId,
      action,
      elementType,
      timestamp,
      metadata,
      datetime: new Date().toISOString()
    };
    
    this.metrics.userInteractions.set(interactionId, interaction);
    
    this.logger.debug('User interaction recorded', {
      action,
      elementType,
      timestamp
    });
    
    return interactionId;
  }

  // Record navigation timing
  recordNavigationTiming(entry) {
    const timing = {
      url: entry.name,
      loadTime: entry.loadEventEnd - entry.loadEventStart,
      domContentLoaded: entry.domContentLoadedEventEnd - entry.domContentLoadedEventStart,
      ttfb: entry.responseStart - entry.requestStart, // Time to First Byte
      timestamp: new Date().toISOString()
    };
    
    this.metrics.pageLoadTimes.push(timing);
    
    this.logger.info('Page navigation recorded', timing);
  }

  // Record resource timing
  recordResourceTiming(entry) {
    // Focus on critical resources
    const criticalTypes = ['script', 'stylesheet', 'image', 'fetch', 'xmlhttprequest'];
    const resourceType = this.getResourceType(entry.name);
    
    if (criticalTypes.includes(resourceType)) {
      const timing = {
        name: entry.name,
        type: resourceType,
        duration: entry.duration,
        size: entry.transferSize || 0,
        cached: entry.transferSize === 0 && entry.decodedBodySize > 0,
        timestamp: new Date().toISOString()
      };
      
      if (!this.metrics.renderTimes.has(resourceType)) {
        this.metrics.renderTimes.set(resourceType, []);
      }
      
      this.metrics.renderTimes.get(resourceType).push(timing);
      
      this.logger.debug('Resource timing recorded', timing);
    }
  }

  // Record user timing (custom marks/measures)
  recordUserTiming(entry) {
    this.logger.debug('Custom timing recorded', {
      name: entry.name,
      type: entry.entryType,
      duration: entry.duration || 0,
      startTime: entry.startTime
    });
  }

  // Record memory usage
  recordMemoryUsage() {
    if (!('memory' in performance)) return;
    
    const memory = performance.memory;
    const memoryData = {
      used: Math.round(memory.usedJSHeapSize / 1024 / 1024), // MB
      total: Math.round(memory.totalJSHeapSize / 1024 / 1024), // MB
      limit: Math.round(memory.jsHeapSizeLimit / 1024 / 1024), // MB
      timestamp: new Date().toISOString()
    };
    
    this.metrics.memoryUsage.push(memoryData);
    
    // Check thresholds
    if (memoryData.used > this.config.performanceThresholds.memoryErrorMB) {
      this.logger.error('Critical memory usage detected', memoryData);
    } else if (memoryData.used > this.config.performanceThresholds.memoryWarningMB) {
      this.logger.warn('High memory usage detected', memoryData);
    }
    
    // Keep only recent memory data (last 100 measurements)
    if (this.metrics.memoryUsage.length > 100) {
      this.metrics.memoryUsage = this.metrics.memoryUsage.slice(-100);
    }
  }

  // Update error rate tracking
  updateErrorRate(apiType, success) {
    if (!this.metrics.errorRates.has(apiType)) {
      this.metrics.errorRates.set(apiType, {
        total: 0,
        errors: 0,
        errorRate: 0
      });
    }
    
    const stats = this.metrics.errorRates.get(apiType);
    stats.total++;
    if (!success) stats.errors++;
    stats.errorRate = stats.errors / stats.total;
    
    // Alert on high error rates
    if (stats.errorRate > this.config.performanceThresholds.errorRateThreshold && stats.total > 10) {
      this.logger.error('High error rate detected', {
        apiType,
        errorRate: (stats.errorRate * 100).toFixed(2) + '%',
        total: stats.total,
        errors: stats.errors
      });
    }
  }

  // Perform health check
  performHealthCheck() {
    const health = {
      timestamp: new Date().toISOString(),
      metrics: this.getHealthMetrics(),
      status: 'healthy'
    };
    
    // Check various health indicators
    const issues = [];
    
    // Check memory usage
    if (this.metrics.memoryUsage.length > 0) {
      const latestMemory = this.metrics.memoryUsage[this.metrics.memoryUsage.length - 1];
      if (latestMemory.used > this.config.performanceThresholds.memoryErrorMB) {
        issues.push('high_memory_usage');
        health.status = 'critical';
      } else if (latestMemory.used > this.config.performanceThresholds.memoryWarningMB) {
        issues.push('elevated_memory_usage');
        if (health.status === 'healthy') health.status = 'warning';
      }
    }
    
    // Check error rates
    for (const [apiType, stats] of this.metrics.errorRates.entries()) {
      if (stats.errorRate > this.config.performanceThresholds.errorRateThreshold) {
        issues.push(`high_error_rate_${apiType}`);
        health.status = 'critical';
      }
    }
    
    health.issues = issues;
    
    if (issues.length > 0) {
      this.logger.warn('Health check detected issues', health);
    } else {
      this.logger.debug('Health check passed', health);
    }
    
    return health;
  }

  // Get comprehensive health metrics
  getHealthMetrics() {
    const now = Date.now();
    const oneHourAgo = now - 3600000;
    
    return {
      apiCalls: {
        total: this.metrics.apiCalls.size,
        recentCount: Array.from(this.metrics.apiCalls.values())
          .filter(call => new Date(call.timestamp).getTime() > oneHourAgo).length
      },
      userInteractions: {
        total: this.metrics.userInteractions.size,
        recentCount: Array.from(this.metrics.userInteractions.values())
          .filter(interaction => new Date(interaction.datetime).getTime() > oneHourAgo).length
      },
      memory: this.metrics.memoryUsage.length > 0 ? 
        this.metrics.memoryUsage[this.metrics.memoryUsage.length - 1] : null,
      errorRates: Object.fromEntries(this.metrics.errorRates.entries()),
      cacheMetrics: this.apiManager ? this.apiManager.getHealthMetrics() : null
    };
  }

  // Flush metrics to backend
  async flushMetrics() {
    try {
      const metricsData = {
        timestamp: new Date().toISOString(),
        apiCalls: Array.from(this.metrics.apiCalls.values()),
        userInteractions: Array.from(this.metrics.userInteractions.values()),
        memoryUsage: this.metrics.memoryUsage,
        errorRates: Object.fromEntries(this.metrics.errorRates.entries()),
        renderTimes: Object.fromEntries(this.metrics.renderTimes.entries())
      };
      
      // Only send if we have significant data
      if (metricsData.apiCalls.length > 0 || metricsData.userInteractions.length > 0) {
        if (this.apiManager) {
          await this.apiManager.makeRequest(
            'internal',
            '/api/metrics',
            {
              method: 'POST',
              headers: { 'Content-Type': 'application/json' },
              body: JSON.stringify(metricsData)
            },
            null // No caching for metrics
          );
        }
        
        this.logger.info('Performance metrics flushed', {
          apiCalls: metricsData.apiCalls.length,
          userInteractions: metricsData.userInteractions.length
        });
      }
      
    } catch (error) {
      this.logger.error('Failed to flush metrics', error);
    }
  }

  // Clean old metrics
  cleanOldMetrics() {
    const cutoff = Date.now() - this.config.maxMetricsAge;
    let cleaned = 0;
    
    // Clean API calls
    for (const [id, call] of this.metrics.apiCalls.entries()) {
      if (new Date(call.timestamp).getTime() < cutoff) {
        this.metrics.apiCalls.delete(id);
        cleaned++;
      }
    }
    
    // Clean user interactions
    for (const [id, interaction] of this.metrics.userInteractions.entries()) {
      if (new Date(interaction.datetime).getTime() < cutoff) {
        this.metrics.userInteractions.delete(id);
        cleaned++;
      }
    }
    
    if (cleaned > 0) {
      this.logger.debug('Cleaned old metrics', { entriesRemoved: cleaned });
    }
  }

  // Utility methods
  generateCallId() {
    return `perf_${Date.now()}_${Math.random().toString(36).substr(2, 9)}`;
  }

  getResourceType(url) {
    if (url.includes('.js')) return 'script';
    if (url.includes('.css')) return 'stylesheet';
    if (url.match(/\.(png|jpg|jpeg|gif|svg|webp)$/)) return 'image';
    if (url.includes('/api/')) return 'fetch';
    return 'other';
  }

  // Public API for manual performance marking
  mark(name) {
    performance.mark(name);
    this.logger.debug('Performance mark set', { name });
  }

  measure(name, startMark, endMark = null) {
    if (endMark) {
      performance.measure(name, startMark, endMark);
    } else {
      performance.measure(name, startMark);
    }
    this.logger.debug('Performance measure created', { name, startMark, endMark });
  }

  // Cleanup on page unload
  cleanup() {
    for (const observer of this.observers.values()) {
      observer.disconnect();
    }
    this.flushMetrics(); // Final flush
  }
}

// Create global performance monitor instance
window.PerformanceMonitor = new PerformanceMonitor();

// Cleanup on page unload
if (typeof window !== 'undefined') {
  window.addEventListener('beforeunload', () => {
    window.PerformanceMonitor.cleanup();
  });
}

// Export for module usage
if (typeof module !== 'undefined' && module.exports) {
  module.exports = PerformanceMonitor;
}

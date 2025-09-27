/**
 * Production-Ready Logging & Error Reporting System
 * Replaces console.log with structured logging for monitoring
 */

class ProductionLogger {
  constructor() {
    this.environment = this.detectEnvironment();
    this.sessionId = this.generateSessionId();
    this.errorQueue = [];
    this.logQueue = [];
    this.maxQueueSize = 100;
    
    // Initialize error reporting endpoints
    this.errorReportingEndpoint = this.environment === 'production' 
      ? 'https://api.polyglot.fi/errors'
      : null;
    
    // Setup global error handlers
    this.setupGlobalErrorHandlers();
    
    // Flush logs periodically
    setInterval(() => this.flushLogs(), 30000); // Every 30 seconds
  }

  detectEnvironment() {
    if (typeof window !== 'undefined') {
      const hostname = window.location.hostname;
      if (hostname === 'localhost' || hostname === '127.0.0.1') {
        return 'development';
      } else if (hostname.includes('.ic0.app') || hostname.includes('.raw.ic0.app')) {
        return 'production';
      } else if (hostname.includes('staging') || hostname.includes('test')) {
        return 'staging';
      }
    }
    return 'unknown';
  }

  generateSessionId() {
    return `${Date.now()}-${Math.random().toString(36).substr(2, 9)}`;
  }

  // Structured logging levels
  debug(message, data = {}) {
    this.log('DEBUG', message, data);
  }

  info(message, data = {}) {
    this.log('INFO', message, data);
  }

  warn(message, data = {}) {
    this.log('WARN', message, data);
  }

  error(message, error = null, data = {}) {
    this.log('ERROR', message, { ...data, error: this.serializeError(error) });
    
    // Queue for error reporting
    if (this.environment === 'production') {
      this.queueError({
        message,
        error: this.serializeError(error),
        data,
        timestamp: new Date().toISOString(),
        sessionId: this.sessionId,
        userAgent: typeof navigator !== 'undefined' ? navigator.userAgent : 'unknown',
        url: typeof window !== 'undefined' ? window.location.href : 'unknown'
      });
    }
  }

  // Core logging function
  log(level, message, data = {}) {
    const logEntry = {
      timestamp: new Date().toISOString(),
      level,
      message,
      data,
      sessionId: this.sessionId,
      environment: this.environment
    };

    // In development, still use console for immediate feedback
    if (this.environment === 'development') {
      const emoji = {
        'DEBUG': '🔍',
        'INFO': 'ℹ️',
        'WARN': '⚠️',
        'ERROR': '❌'
      };
      console.log(`${emoji[level]} [${level}] ${message}`, data);
    }

    // Queue for structured logging
    this.queueLog(logEntry);
  }

  queueLog(logEntry) {
    this.logQueue.push(logEntry);
    if (this.logQueue.length > this.maxQueueSize) {
      this.logQueue.shift(); // Remove oldest log
    }
  }

  queueError(errorEntry) {
    this.errorQueue.push(errorEntry);
    if (this.errorQueue.length > this.maxQueueSize) {
      this.errorQueue.shift(); // Remove oldest error
    }
  }

  serializeError(error) {
    if (!error) return null;
    
    return {
      name: error.name,
      message: error.message,
      stack: error.stack,
      timestamp: new Date().toISOString()
    };
  }

  // Setup global error handlers
  setupGlobalErrorHandlers() {
    if (typeof window !== 'undefined') {
      // Handle uncaught JavaScript errors
      window.addEventListener('error', (event) => {
        this.error('Uncaught JavaScript Error', event.error, {
          filename: event.filename,
          lineno: event.lineno,
          colno: event.colno
        });
      });

      // Handle unhandled promise rejections
      window.addEventListener('unhandledrejection', (event) => {
        this.error('Unhandled Promise Rejection', event.reason, {
          type: 'unhandledrejection'
        });
      });
    }
  }

  // Flush logs to backend (production only)
  async flushLogs() {
    if (this.environment !== 'production' || this.logQueue.length === 0) {
      return;
    }

    try {
      // Send logs to backend logging service
      const logsToSend = [...this.logQueue];
      this.logQueue = [];

      // In a real implementation, this would send to your logging backend
      // For now, we'll store in localStorage for analysis
      this.storeLogsLocally(logsToSend);
      
    } catch (error) {
      console.error('Failed to flush logs:', error);
      // Re-queue logs on failure
      this.logQueue.unshift(...logsToSend);
    }
  }

  // Flush errors to error reporting service
  async flushErrors() {
    if (this.environment !== 'production' || this.errorQueue.length === 0) {
      return;
    }

    try {
      const errorsToSend = [...this.errorQueue];
      this.errorQueue = [];

      if (this.errorReportingEndpoint) {
        await fetch(this.errorReportingEndpoint, {
          method: 'POST',
          headers: {
            'Content-Type': 'application/json',
          },
          body: JSON.stringify({
            errors: errorsToSend,
            environment: this.environment,
            sessionId: this.sessionId
          })
        });
      }
    } catch (error) {
      console.error('Failed to report errors:', error);
      // Re-queue errors on failure
      this.errorQueue.unshift(...errorsToSend);
    }
  }

  // Store logs locally for development analysis
  storeLogsLocally(logs) {
    try {
      const existingLogs = JSON.parse(localStorage.getItem('polyglot_logs') || '[]');
      const updatedLogs = [...existingLogs, ...logs].slice(-1000); // Keep last 1000 logs
      localStorage.setItem('polyglot_logs', JSON.stringify(updatedLogs));
    } catch (error) {
      console.error('Failed to store logs locally:', error);
    }
  }

  // Performance monitoring
  measurePerformance(operationName, operation) {
    const startTime = performance.now();
    
    return Promise.resolve(operation()).then(
      (result) => {
        const endTime = performance.now();
        const duration = endTime - startTime;
        
        this.info(`Performance: ${operationName}`, {
          operation: operationName,
          duration_ms: duration,
          success: true
        });
        
        return result;
      },
      (error) => {
        const endTime = performance.now();
        const duration = endTime - startTime;
        
        this.error(`Performance: ${operationName} failed`, error, {
          operation: operationName,
          duration_ms: duration,
          success: false
        });
        
        throw error;
      }
    );
  }

  // Get system health metrics
  getHealthMetrics() {
    return {
      sessionId: this.sessionId,
      environment: this.environment,
      logsQueued: this.logQueue.length,
      errorsQueued: this.errorQueue.length,
      memoryUsage: typeof performance !== 'undefined' && performance.memory ? {
        used: performance.memory.usedJSHeapSize,
        total: performance.memory.totalJSHeapSize,
        limit: performance.memory.jsHeapSizeLimit
      } : null,
      timestamp: new Date().toISOString()
    };
  }
}

// Create global logger instance
window.ProductionLogger = new ProductionLogger();

// Export for module usage
if (typeof module !== 'undefined' && module.exports) {
  module.exports = ProductionLogger;
}

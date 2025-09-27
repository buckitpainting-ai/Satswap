/**
 * Production API Rate Limiting & Caching System
 * Prevents API abuse and improves performance
 */

class APIManager {
  constructor() {
    this.cache = new Map();
    this.rateLimits = new Map();
    this.requestCounts = new Map();
    this.logger = window.ProductionLogger || console;
    
    // Rate limiting configuration
    this.rateLimitConfig = {
      coingecko: { maxRequests: 50, windowMs: 60000 }, // 50 requests per minute
      defillama: { maxRequests: 100, windowMs: 60000 }, // 100 requests per minute
      chainregistry: { maxRequests: 200, windowMs: 60000 }, // 200 requests per minute
      internal: { maxRequests: 1000, windowMs: 60000 } // 1000 internal requests per minute
    };
    
    // Cache TTL configuration (in milliseconds)
    this.cacheTTL = {
      tokenPrices: 30000,      // 30 seconds
      tokenMetadata: 300000,   // 5 minutes
      liquidityData: 60000,    // 1 minute
      exchangeRates: 30000,    // 30 seconds
      healthChecks: 10000      // 10 seconds
    };
    
    // Cleanup expired cache entries every 5 minutes
    setInterval(() => this.cleanupCache(), 300000);
    
    // Reset rate limits every minute
    setInterval(() => this.resetRateLimits(), 60000);
  }

  // Check if request is within rate limits
  checkRateLimit(apiType, endpoint) {
    const key = `${apiType}:${endpoint}`;
    const config = this.rateLimitConfig[apiType] || this.rateLimitConfig.internal;
    
    const now = Date.now();
    const windowStart = now - config.windowMs;
    
    // Get or initialize request log for this endpoint
    if (!this.requestCounts.has(key)) {
      this.requestCounts.set(key, []);
    }
    
    const requests = this.requestCounts.get(key);
    
    // Remove requests outside the current window
    const validRequests = requests.filter(timestamp => timestamp > windowStart);
    this.requestCounts.set(key, validRequests);
    
    // Check if we're at the limit
    if (validRequests.length >= config.maxRequests) {
      this.logger.warn('Rate limit exceeded', {
        apiType,
        endpoint,
        requestCount: validRequests.length,
        maxRequests: config.maxRequests
      });
      return false;
    }
    
    // Record this request
    validRequests.push(now);
    return true;
  }

  // Get cached data if valid
  getFromCache(key, ttl = null) {
    const cached = this.cache.get(key);
    if (!cached) return null;
    
    const age = Date.now() - cached.timestamp;
    const maxAge = ttl || this.cacheTTL.tokenMetadata;
    
    if (age > maxAge) {
      this.cache.delete(key);
      return null;
    }
    
    this.logger.debug('Cache hit', { key, age_ms: age });
    return cached.data;
  }

  // Store data in cache
  setCache(key, data, ttl = null) {
    this.cache.set(key, {
      data,
      timestamp: Date.now(),
      ttl: ttl || this.cacheTTL.tokenMetadata
    });
    
    this.logger.debug('Cache set', { key, size: this.cache.size });
  }

  // Make rate-limited API request with caching
  async makeRequest(apiType, url, options = {}, cacheKey = null, cacheTTL = null) {
    try {
      // Check cache first
      if (cacheKey) {
        const cached = this.getFromCache(cacheKey, cacheTTL);
        if (cached !== null) {
          return cached;
        }
      }

      // Check rate limits
      if (!this.checkRateLimit(apiType, url)) {
        throw new Error(`Rate limit exceeded for ${apiType}: ${url}`);
      }

      this.logger.debug('Making API request', { apiType, url });
      
      // Add timeout to prevent hanging requests
      const controller = new AbortController();
      const timeoutId = setTimeout(() => controller.abort(), 10000); // 10 second timeout
      
      const response = await fetch(url, {
        ...options,
        signal: controller.signal
      });
      
      clearTimeout(timeoutId);

      if (!response.ok) {
        throw new Error(`API request failed: ${response.status} ${response.statusText}`);
      }

      const data = await response.json();
      
      // Cache successful responses
      if (cacheKey) {
        this.setCache(cacheKey, data, cacheTTL);
      }
      
      this.logger.info('API request successful', {
        apiType,
        url,
        status: response.status,
        cached: !!cacheKey
      });
      
      return data;
      
    } catch (error) {
      this.logger.error('API request failed', error, {
        apiType,
        url,
        options
      });
      
      // Return cached data as fallback if available (even if expired)
      if (cacheKey) {
        const staleCache = this.cache.get(cacheKey);
        if (staleCache) {
          this.logger.warn('Using stale cache as fallback', { cacheKey });
          return staleCache.data;
        }
      }
      
      throw error;
    }
  }

  // Batch API requests with intelligent queuing
  async batchRequests(requests, batchSize = 5, delayMs = 100) {
    const results = [];
    const errors = [];
    
    for (let i = 0; i < requests.length; i += batchSize) {
      const batch = requests.slice(i, i + batchSize);
      
      const batchPromises = batch.map(async (req, index) => {
        try {
          const result = await this.makeRequest(
            req.apiType,
            req.url,
            req.options,
            req.cacheKey,
            req.cacheTTL
          );
          return { index: i + index, result, error: null };
        } catch (error) {
          return { index: i + index, result: null, error };
        }
      });
      
      const batchResults = await Promise.all(batchPromises);
      
      batchResults.forEach(({ index, result, error }) => {
        if (error) {
          errors.push({ index, error });
        } else {
          results[index] = result;
        }
      });
      
      // Add delay between batches to respect rate limits
      if (i + batchSize < requests.length && delayMs > 0) {
        await new Promise(resolve => setTimeout(resolve, delayMs));
      }
    }
    
    this.logger.info('Batch requests completed', {
      totalRequests: requests.length,
      successful: results.filter(r => r !== undefined).length,
      failed: errors.length
    });
    
    return { results, errors };
  }

  // Cleanup expired cache entries
  cleanupCache() {
    const now = Date.now();
    let cleaned = 0;
    
    for (const [key, entry] of this.cache.entries()) {
      const age = now - entry.timestamp;
      if (age > entry.ttl) {
        this.cache.delete(key);
        cleaned++;
      }
    }
    
    if (cleaned > 0) {
      this.logger.debug('Cache cleanup completed', {
        entriesRemoved: cleaned,
        remainingEntries: this.cache.size
      });
    }
  }

  // Reset rate limit counters
  resetRateLimits() {
    const now = Date.now();
    let reset = 0;
    
    for (const [key, requests] of this.requestCounts.entries()) {
      const [apiType] = key.split(':');
      const config = this.rateLimitConfig[apiType] || this.rateLimitConfig.internal;
      const windowStart = now - config.windowMs;
      
      const validRequests = requests.filter(timestamp => timestamp > windowStart);
      
      if (validRequests.length !== requests.length) {
        this.requestCounts.set(key, validRequests);
        reset++;
      }
    }
    
    if (reset > 0) {
      this.logger.debug('Rate limits reset', { endpointsReset: reset });
    }
  }

  // Get API health metrics
  getHealthMetrics() {
    const metrics = {
      cacheSize: this.cache.size,
      rateLimitEndpoints: this.requestCounts.size,
      timestamp: new Date().toISOString()
    };
    
    // Calculate cache hit ratio
    let totalHits = 0;
    let totalRequests = 0;
    
    for (const requests of this.requestCounts.values()) {
      totalRequests += requests.length;
    }
    
    // Estimate cache effectiveness
    const cacheEntries = Array.from(this.cache.values());
    const recentCacheHits = cacheEntries.filter(entry => 
      Date.now() - entry.timestamp < 60000 // Cache hits in last minute
    ).length;
    
    metrics.estimatedCacheHitRatio = totalRequests > 0 ? 
      (recentCacheHits / totalRequests * 100).toFixed(2) + '%' : '0%';
    metrics.totalAPIRequests = totalRequests;
    
    return metrics;
  }

  // Preload critical data
  async preloadCriticalData() {
    const criticalEndpoints = [
      {
        apiType: 'internal',
        url: '/api/health',
        cacheKey: 'health_check',
        cacheTTL: this.cacheTTL.healthChecks
      },
      {
        apiType: 'coingecko',
        url: 'https://api.coingecko.com/api/v3/simple/price?ids=internet-computer,bitcoin,ethereum&vs_currencies=usd',
        cacheKey: 'essential_prices',
        cacheTTL: this.cacheTTL.tokenPrices
      }
    ];
    
    try {
      await this.batchRequests(criticalEndpoints, 2, 500);
      this.logger.info('Critical data preloaded successfully');
    } catch (error) {
      this.logger.error('Failed to preload critical data', error);
    }
  }
}

// Create global API manager instance
window.APIManager = new APIManager();

// Preload critical data on initialization
if (typeof window !== 'undefined') {
  window.addEventListener('load', () => {
    window.APIManager.preloadCriticalData();
  });
}

// Export for module usage
if (typeof module !== 'undefined' && module.exports) {
  module.exports = APIManager;
}

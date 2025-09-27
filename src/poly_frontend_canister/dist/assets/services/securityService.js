/**
 * Security Hardening & Input Validation Service
 * Comprehensive security layer for production environment
 */

class SecurityService {
  constructor() {
    this.logger = window.ProductionLogger || console;
    this.performanceMonitor = window.PerformanceMonitor || null;
    
    // Security configuration
    this.config = {
      maxRequestsPerMinute: 60,
      maxRequestsPerHour: 1000,
      maxInputLength: 10000,
      allowedDomains: [
        'polyglot.fi',
        'api.coingecko.com',
        'defillama.com',
        'raw.githubusercontent.com',
        'registry.internetcomputer.org'
      ],
      blockedPatterns: [
        /<script\b[^<]*(?:(?!<\/script>)<[^<]*)*<\/script>/gi,
        /javascript:/gi,
        /vbscript:/gi,
        /onload|onerror|onclick/gi,
        /eval\s*\(/gi,
        /expression\s*\(/gi
      ],
      csrfTokenLength: 32,
      sessionTimeout: 3600000 // 1 hour
    };
    
    // Rate limiting storage
    this.rateLimits = new Map();
    this.blockedIPs = new Set();
    this.securityEvents = new Map();
    
    // CSRF protection
    this.csrfTokens = new Map();
    
    // Initialize security measures
    this.initialize();
  }

  initialize() {
    try {
      this.setupCSRFProtection();
      this.setupContentSecurityPolicy();
      this.setupRateLimiting();
      this.setupSecurityHeaders();
      this.startSecurityMonitoring();
      
      this.logger.info('Security service initialized', {
        maxRequestsPerMinute: this.config.maxRequestsPerMinute,
        allowedDomains: this.config.allowedDomains.length,
        csrfEnabled: true
      });
      
    } catch (error) {
      this.logger.error('Failed to initialize security service', error);
    }
  }

  // CSRF Protection
  setupCSRFProtection() {
    // Generate initial CSRF token
    this.generateCSRFToken();
    
    // Refresh token periodically
    setInterval(() => {
      this.refreshCSRFToken();
    }, 1800000); // 30 minutes
  }

  generateCSRFToken() {
    const token = this.generateSecureToken(this.config.csrfTokenLength);
    const expiry = Date.now() + this.config.sessionTimeout;
    
    this.csrfTokens.set('current', { token, expiry });
    
    // Store in secure location
    try {
      sessionStorage.setItem('csrf_token', token);
      
      // Add to meta tag for form submissions
      let metaTag = document.querySelector('meta[name="csrf-token"]');
      if (!metaTag) {
        metaTag = document.createElement('meta');
        metaTag.name = 'csrf-token';
        document.head.appendChild(metaTag);
      }
      metaTag.content = token;
      
    } catch (error) {
      this.logger.warn('Could not store CSRF token in sessionStorage', error);
    }
    
    this.logger.debug('CSRF token generated');
    return token;
  }

  refreshCSRFToken() {
    const oldToken = this.csrfTokens.get('current');
    if (oldToken) {
      this.csrfTokens.set('previous', oldToken);
    }
    
    this.generateCSRFToken();
    
    // Clean expired tokens
    setTimeout(() => {
      this.csrfTokens.delete('previous');
    }, 300000); // 5 minutes grace period
    
    this.logger.debug('CSRF token refreshed');
  }

  validateCSRFToken(token) {
    if (!token) {
      this.logger.warn('CSRF token missing');
      return false;
    }
    
    const current = this.csrfTokens.get('current');
    const previous = this.csrfTokens.get('previous');
    
    // Check current token
    if (current && current.token === token && Date.now() < current.expiry) {
      return true;
    }
    
    // Check previous token (grace period)
    if (previous && previous.token === token && Date.now() < previous.expiry) {
      return true;
    }
    
    this.logger.warn('Invalid CSRF token', { token: token.substring(0, 8) + '...' });
    this.recordSecurityEvent('csrf_violation', { token });
    return false;
  }

  // Content Security Policy
  setupContentSecurityPolicy() {
    const csp = [
      "default-src 'self'",
      "script-src 'self' 'unsafe-inline' 'unsafe-eval'", // Relaxed for IC development
      "style-src 'self' 'unsafe-inline'",
      "img-src 'self' data: https:",
      "connect-src 'self' https://api.coingecko.com https://defillama.com https://raw.githubusercontent.com",
      "font-src 'self' data:",
      "object-src 'none'",
      "base-uri 'self'",
      "form-action 'self'"
    ].join('; ');
    
    try {
      const metaTag = document.createElement('meta');
      metaTag.httpEquiv = 'Content-Security-Policy';
      metaTag.content = csp;
      document.head.appendChild(metaTag);
      
      this.logger.debug('Content Security Policy applied');
    } catch (error) {
      this.logger.warn('Could not apply CSP via meta tag', error);
    }
  }

  // Rate Limiting
  setupRateLimiting() {
    // Clean expired rate limit entries every minute
    setInterval(() => {
      this.cleanExpiredRateLimits();
    }, 60000);
  }

  checkRateLimit(identifier, endpoint = 'general') {
    const key = `${identifier}:${endpoint}`;
    const now = Date.now();
    const oneMinute = 60000;
    const oneHour = 3600000;
    
    if (!this.rateLimits.has(key)) {
      this.rateLimits.set(key, {
        requests: [],
        blocked: false
      });
    }
    
    const limitData = this.rateLimits.get(key);
    
    // Remove old requests
    limitData.requests = limitData.requests.filter(time => 
      now - time < oneHour
    );
    
    // Check if blocked
    if (limitData.blocked && now - limitData.blockedUntil < 300000) { // 5 min block
      this.logger.warn('Rate limited request blocked', { identifier, endpoint });
      return false;
    } else {
      limitData.blocked = false;
    }
    
    // Count recent requests
    const recentRequests = limitData.requests.filter(time => 
      now - time < oneMinute
    ).length;
    
    const hourlyRequests = limitData.requests.length;
    
    // Check limits
    if (recentRequests >= this.config.maxRequestsPerMinute) {
      this.blockIdentifier(key, 'rate_limit_minute');
      return false;
    }
    
    if (hourlyRequests >= this.config.maxRequestsPerHour) {
      this.blockIdentifier(key, 'rate_limit_hour');
      return false;
    }
    
    // Record this request
    limitData.requests.push(now);
    return true;
  }

  blockIdentifier(key, reason) {
    const limitData = this.rateLimits.get(key);
    if (limitData) {
      limitData.blocked = true;
      limitData.blockedUntil = Date.now() + 300000; // 5 minutes
    }
    
    this.recordSecurityEvent('rate_limit_exceeded', { key, reason });
    this.logger.warn('Identifier blocked for rate limiting', { key, reason });
  }

  cleanExpiredRateLimits() {
    const now = Date.now();
    const oneHour = 3600000;
    let cleaned = 0;
    
    for (const [key, data] of this.rateLimits.entries()) {
      // Remove if no recent activity
      if (data.requests.length === 0 || 
          Math.max(...data.requests) < now - oneHour) {
        this.rateLimits.delete(key);
        cleaned++;
      }
    }
    
    if (cleaned > 0) {
      this.logger.debug('Cleaned expired rate limits', { entriesRemoved: cleaned });
    }
  }

  // Input Validation & Sanitization
  validateInput(input, type = 'general', options = {}) {
    const result = {
      isValid: true,
      sanitized: input,
      errors: [],
      warnings: []
    };
    
    try {
      // Basic checks
      if (typeof input !== 'string') {
        input = String(input);
      }
      
      // Length check
      const maxLength = options.maxLength || this.config.maxInputLength;
      if (input.length > maxLength) {
        result.errors.push(`Input too long: ${input.length} > ${maxLength}`);
        result.isValid = false;
      }
      
      // Type-specific validation
      switch (type) {
        case 'principal':
          result = this.validatePrincipal(input, result);
          break;
        case 'amount':
          result = this.validateAmount(input, result);
          break;
        case 'canister_id':
          result = this.validateCanisterId(input, result);
          break;
        case 'url':
          result = this.validateURL(input, result);
          break;
        case 'address':
          result = this.validateWalletAddress(input, result);
          break;
        case 'html':
          result = this.sanitizeHTML(input, result);
          break;
        default:
          result = this.validateGeneral(input, result);
      }
      
      // Security pattern checks
      result = this.checkSecurityPatterns(result.sanitized, result);
      
      if (!result.isValid) {
        this.recordSecurityEvent('input_validation_failed', {
          type,
          inputLength: input.length,
          errors: result.errors
        });
      }
      
    } catch (error) {
      this.logger.error('Input validation error', error);
      result.isValid = false;
      result.errors.push('Validation failed');
    }
    
    return result;
  }

  validatePrincipal(input, result) {
    // IC Principal format: base32 with dashes
    const principalRegex = /^[a-z0-9]{5}-[a-z0-9]{5}-[a-z0-9]{5}-[a-z0-9]{5}-[a-z0-9]{3}$/;
    
    if (!principalRegex.test(input)) {
      result.errors.push('Invalid principal format');
      result.isValid = false;
    }
    
    return result;
  }

  validateAmount(input, result) {
    // Remove common formatting
    const cleaned = input.replace(/[,$\s]/g, '');
    const num = parseFloat(cleaned);
    
    if (isNaN(num) || num < 0) {
      result.errors.push('Invalid amount');
      result.isValid = false;
    } else if (num > 1e15) { // Sanity check
      result.errors.push('Amount too large');
      result.isValid = false;
    } else {
      result.sanitized = num.toString();
    }
    
    return result;
  }

  validateCanisterId(input, result) {
    // IC Canister ID format
    const canisterRegex = /^[a-z0-9]{5}-[a-z0-9]{5}-[a-z0-9]{5}-[a-z0-9]{5}-[a-z0-9]{3}$/;
    
    if (!canisterRegex.test(input)) {
      result.errors.push('Invalid canister ID format');
      result.isValid = false;
    }
    
    return result;
  }

  validateURL(input, result) {
    try {
      const url = new URL(input);
      const domain = url.hostname;
      
      // Check against allowed domains
      const isAllowed = this.config.allowedDomains.some(allowed => 
        domain === allowed || domain.endsWith('.' + allowed)
      );
      
      if (!isAllowed) {
        result.warnings.push('Domain not in whitelist');
      }
      
      // Protocol check
      if (!['http:', 'https:'].includes(url.protocol)) {
        result.errors.push('Invalid protocol');
        result.isValid = false;
      }
      
    } catch (error) {
      result.errors.push('Invalid URL format');
      result.isValid = false;
    }
    
    return result;
  }

  validateWalletAddress(input, result) {
    // Basic wallet address patterns
    const patterns = {
      bitcoin: /^[13][a-km-zA-HJ-NP-Z1-9]{25,34}$|^bc1[a-z0-9]{39,59}$/,
      ethereum: /^0x[a-fA-F0-9]{40}$/,
      ic: /^[a-z0-9]{5}-[a-z0-9]{5}-[a-z0-9]{5}-[a-z0-9]{5}-[a-z0-9]{3}$/
    };
    
    const isValid = Object.values(patterns).some(pattern => 
      pattern.test(input)
    );
    
    if (!isValid) {
      result.errors.push('Invalid wallet address format');
      result.isValid = false;
    }
    
    return result;
  }

  sanitizeHTML(input, result) {
    // Basic HTML sanitization
    let sanitized = input
      .replace(/<script\b[^<]*(?:(?!<\/script>)<[^<]*)*<\/script>/gi, '')
      .replace(/javascript:/gi, '')
      .replace(/vbscript:/gi, '')
      .replace(/on\w+\s*=/gi, '');
    
    // Additional cleanup
    sanitized = sanitized
      .replace(/&lt;/g, '<')
      .replace(/&gt;/g, '>')
      .replace(/&amp;/g, '&')
      .replace(/&quot;/g, '"')
      .replace(/&#x27;/g, "'");
    
    result.sanitized = sanitized;
    
    if (sanitized !== input) {
      result.warnings.push('HTML content was sanitized');
    }
    
    return result;
  }

  validateGeneral(input, result) {
    // Remove null bytes and control characters
    result.sanitized = input.replace(/[\x00-\x08\x0B\x0C\x0E-\x1F\x7F]/g, '');
    
    if (result.sanitized !== input) {
      result.warnings.push('Control characters removed');
    }
    
    return result;
  }

  checkSecurityPatterns(input, result) {
    for (const pattern of this.config.blockedPatterns) {
      if (pattern.test(input)) {
        result.errors.push('Contains blocked pattern');
        result.isValid = false;
        this.recordSecurityEvent('blocked_pattern_detected', { pattern: pattern.source });
        break;
      }
    }
    
    return result;
  }

  // Security Headers
  setupSecurityHeaders() {
    try {
      // X-Content-Type-Options
      this.addSecurityHeader('X-Content-Type-Options', 'nosniff');
      
      // X-Frame-Options
      this.addSecurityHeader('X-Frame-Options', 'DENY');
      
      // X-XSS-Protection
      this.addSecurityHeader('X-XSS-Protection', '1; mode=block');
      
      // Referrer Policy
      this.addSecurityHeader('Referrer-Policy', 'strict-origin-when-cross-origin');
      
      this.logger.debug('Security headers configured');
    } catch (error) {
      this.logger.warn('Could not set all security headers', error);
    }
  }

  addSecurityHeader(name, value) {
    const metaTag = document.createElement('meta');
    metaTag.httpEquiv = name;
    metaTag.content = value;
    document.head.appendChild(metaTag);
  }

  // Security Monitoring
  startSecurityMonitoring() {
    // Monitor for security events
    setInterval(() => {
      this.analyzeSecurityEvents();
    }, 300000); // Every 5 minutes
    
    // Clean old events
    setInterval(() => {
      this.cleanOldSecurityEvents();
    }, 3600000); // Every hour
  }

  recordSecurityEvent(type, data = {}) {
    const event = {
      type,
      timestamp: new Date().toISOString(),
      data,
      userAgent: navigator.userAgent,
      url: window.location.href
    };
    
    if (!this.securityEvents.has(type)) {
      this.securityEvents.set(type, []);
    }
    
    this.securityEvents.get(type).push(event);
    
    this.logger.warn('Security event recorded', { type, data });
    
    // Start performance monitoring for this event
    if (this.performanceMonitor) {
      this.performanceMonitor.recordUserInteraction('security_event', type, data);
    }
  }

  analyzeSecurityEvents() {
    const analysis = {
      timestamp: new Date().toISOString(),
      eventCounts: {},
      totalEvents: 0,
      riskLevel: 'low'
    };
    
    for (const [type, events] of this.securityEvents.entries()) {
      const recentEvents = events.filter(event => 
        Date.now() - new Date(event.timestamp).getTime() < 3600000 // Last hour
      );
      
      analysis.eventCounts[type] = recentEvents.length;
      analysis.totalEvents += recentEvents.length;
    }
    
    // Determine risk level
    if (analysis.totalEvents > 50) {
      analysis.riskLevel = 'high';
    } else if (analysis.totalEvents > 10) {
      analysis.riskLevel = 'medium';
    }
    
    if (analysis.riskLevel !== 'low') {
      this.logger.warn('Elevated security risk detected', analysis);
    } else {
      this.logger.debug('Security analysis completed', analysis);
    }
    
    return analysis;
  }

  cleanOldSecurityEvents() {
    const cutoff = Date.now() - 86400000; // 24 hours
    let cleaned = 0;
    
    for (const [type, events] of this.securityEvents.entries()) {
      const filtered = events.filter(event => 
        new Date(event.timestamp).getTime() > cutoff
      );
      
      cleaned += events.length - filtered.length;
      this.securityEvents.set(type, filtered);
    }
    
    if (cleaned > 0) {
      this.logger.debug('Cleaned old security events', { entriesRemoved: cleaned });
    }
  }

  // Utility methods
  generateSecureToken(length = 32) {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';
    let result = '';
    
    for (let i = 0; i < length; i++) {
      result += chars.charAt(Math.floor(Math.random() * chars.length));
    }
    
    return result;
  }

  // Public API
  getCurrentCSRFToken() {
    const current = this.csrfTokens.get('current');
    return current ? current.token : null;
  }

  isRateLimited(identifier, endpoint = 'general') {
    return !this.checkRateLimit(identifier, endpoint);
  }

  sanitizeForDisplay(input, type = 'general') {
    const validation = this.validateInput(input, type);
    return validation.sanitized;
  }

  getSecurityStatus() {
    return {
      csrfEnabled: this.csrfTokens.has('current'),
      rateLimitsActive: this.rateLimits.size,
      blockedIPs: this.blockedIPs.size,
      recentEvents: Array.from(this.securityEvents.entries()).map(([type, events]) => ({
        type,
        count: events.length
      }))
    };
  }
}

// Create global security service instance
window.SecurityService = new SecurityService();

// Export for module usage
if (typeof module !== 'undefined' && module.exports) {
  module.exports = SecurityService;
}

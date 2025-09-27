/**
 * ZenSwap/ZenWallet Custom Fiat On/Off Ramp Service
 * Frontend service that provides branded fiat experience using Transak backend
 */

class ZenFiatRampService {
  constructor() {
    this.apiBase = '/api/fiat-ramp';
    this.supportedFiatCurrencies = ['USD', 'EUR', 'GBP', 'CAD', 'AUD', 'JPY'];
    this.supportedCryptos = ['ETH', 'BTC', 'USDC', 'USDT', 'MATIC', 'BNB', 'AVAX', 'SOL'];
    this.minBuyAmount = 50;
    this.maxBuyAmount = 50000;
    this.transakEnvironment = 'STAGING'; // 'PRODUCTION' for live
    
    // Polyglot.fi Fee Structure (separate from Bulls & Bears royalties)
    this.polyglotFeePercentage = 0.0075; // 0.75% service fee on top of Transak
    this.minimumFee = 2.99; // Minimum fee in USD
    this.maxFeeUSD = 49.99; // Cap fees at $49.99 for large transactions
  }

  /**
   * Initialize fiat ramp service
   */
  async initialize() {
    try {
      // Get user's location for currency/payment method optimization
      this.userLocation = await this.getUserLocation();
      
      // Initialize supported payment methods based on location
      this.supportedPaymentMethods = await this.getSupportedPaymentMethods(this.userLocation);
      
      console.log('✅ ZenFiat service initialized');
      return true;
    } catch (error) {
      console.error('❌ Failed to initialize ZenFiat service:', error);
      return false;
    }
  }

  /**
   * Calculate Polyglot.fi service fees on top of Transak fees
   */
  calculatePolyglotFees(fiatAmount) {
    const fiatAmountNum = parseFloat(fiatAmount);
    let polyglotFee = fiatAmountNum * this.polyglotFeePercentage;
    
    // Apply minimum fee
    if (polyglotFee < this.minimumFee) {
      polyglotFee = this.minimumFee;
    }
    
    // Apply maximum fee cap
    if (polyglotFee > this.maxFeeUSD) {
      polyglotFee = this.maxFeeUSD;
    }
    
    return {
      feeAmount: polyglotFee,
      feePercentage: (polyglotFee / fiatAmountNum) * 100,
      totalWithFee: fiatAmountNum + polyglotFee
    };
  }

  /**
   * Get real-time buy quote
   */
  async getBuyQuote(fiatAmount, fiatCurrency, cryptoSymbol, network = 'ethereum') {
    try {
      const response = await fetch(`${this.apiBase}/quote/buy`, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          'Authorization': `Bearer ${await this.getAuthToken()}`
        },
        body: JSON.stringify({
          fiatAmount,
          fiatCurrency,
          cryptoSymbol,
          network,
          userLocation: this.userLocation,
          paymentMethod: 'credit_debit_card' // Default, can be changed
        })
      });

      const quote = await response.json();
      
      // Calculate our service fees on top of Transak
      const polyglotFees = this.calculatePolyglotFees(fiatAmount);
      
      return {
        fiatAmount,
        fiatCurrency,
        cryptoAmount: quote.cryptoAmount,
        cryptoSymbol: quote.cryptoSymbol,
        exchangeRate: quote.exchangeRate,
        fees: {
          transakFee: quote.transakFee,
          networkFee: quote.networkFee,
          polyglotFee: polyglotFees.feeAmount,
          polyglotFeePercentage: polyglotFees.feePercentage,
          totalFees: (quote.totalFees || 0) + polyglotFees.feeAmount
        },
        paymentMethods: quote.availablePaymentMethods,
        estimatedTime: quote.processingTime,
        quoteId: quote.quoteId,
        validUntil: quote.validUntil,
        totalCost: polyglotFees.totalWithFee
      };
    } catch (error) {
      console.error('Failed to get buy quote:', error);
      throw new Error('Unable to get current rates. Please try again.');
    }
  }

  /**
   * Get real-time sell quote
   */
  async getSellQuote(cryptoAmount, cryptoSymbol, fiatCurrency, network = 'ethereum') {
    try {
      const response = await fetch(`${this.apiBase}/quote/sell`, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          'Authorization': `Bearer ${await this.getAuthToken()}`
        },
        body: JSON.stringify({
          cryptoAmount,
          cryptoSymbol,
          fiatCurrency,
          network,
          userLocation: this.userLocation
        })
      });

      const quote = await response.json();
      
      return {
        cryptoAmount,
        cryptoSymbol,
        fiatAmount: quote.fiatAmount,
        fiatCurrency,
        exchangeRate: quote.exchangeRate,
        fees: {
          transakFee: quote.transakFee,
          networkFee: quote.networkFee,
          zenFee: quote.zenFee || 0,
          totalFees: quote.totalFees
        },
        netFiatAmount: quote.netFiatAmount,
        estimatedTime: quote.processingTime,
        quoteId: quote.quoteId,
        validUntil: quote.validUntil
      };
    } catch (error) {
      console.error('Failed to get sell quote:', error);
      throw new Error('Unable to get current rates. Please try again.');
    }
  }

  /**
   * Initiate buy transaction
   */
  async initiateBuyTransaction(quoteId, walletAddress, paymentMethod = 'credit_debit_card') {
    try {
      const response = await fetch(`${this.apiBase}/transaction/buy`, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          'Authorization': `Bearer ${await this.getAuthToken()}`
        },
        body: JSON.stringify({
          quoteId,
          walletAddress,
          paymentMethod,
          returnUrl: `${window.location.origin}/fiat/success`,
          webhookUrl: `${window.location.origin}/api/webhooks/fiat`
        })
      });

      const transaction = await response.json();
      
      return {
        transactionId: transaction.id,
        status: transaction.status,
        redirectUrl: transaction.redirectUrl, // For payment processing
        estimatedTime: transaction.estimatedTime,
        trackingInfo: {
          id: transaction.id,
          provider: 'transak',
          type: 'buy'
        }
      };
    } catch (error) {
      console.error('Failed to initiate buy transaction:', error);
      throw new Error('Unable to process purchase. Please try again.');
    }
  }

  /**
   * Initiate sell transaction
   */
  async initiateSellTransaction(quoteId, fromAddress, bankAccountDetails) {
    try {
      const response = await fetch(`${this.apiBase}/transaction/sell`, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          'Authorization': `Bearer ${await this.getAuthToken()}`
        },
        body: JSON.stringify({
          quoteId,
          fromAddress,
          bankAccountDetails, // Encrypted bank details
          returnUrl: `${window.location.origin}/fiat/success`,
          webhookUrl: `${window.location.origin}/api/webhooks/fiat`
        })
      });

      const transaction = await response.json();
      
      return {
        transactionId: transaction.id,
        status: transaction.status,
        depositAddress: transaction.depositAddress, // Where to send crypto
        estimatedTime: transaction.estimatedTime,
        instructions: transaction.instructions,
        trackingInfo: {
          id: transaction.id,
          provider: 'transak',
          type: 'sell'
        }
      };
    } catch (error) {
      console.error('Failed to initiate sell transaction:', error);
      throw new Error('Unable to process sale. Please try again.');
    }
  }

  /**
   * Get transaction status
   */
  async getTransactionStatus(transactionId) {
    try {
      const response = await fetch(`${this.apiBase}/transaction/${transactionId}/status`, {
        headers: {
          'Authorization': `Bearer ${await this.getAuthToken()}`
        }
      });

      const status = await response.json();
      
      return {
        id: transactionId,
        status: status.status, // 'pending', 'processing', 'completed', 'failed', 'cancelled'
        progress: status.progress, // 0-100%
        currentStep: status.currentStep,
        estimatedTimeRemaining: status.estimatedTimeRemaining,
        transactionHash: status.transactionHash,
        failureReason: status.failureReason,
        updatedAt: status.updatedAt
      };
    } catch (error) {
      console.error('Failed to get transaction status:', error);
      return null;
    }
  }

  /**
   * Get user's fiat transaction history
   */
  async getTransactionHistory(limit = 50, offset = 0) {
    try {
      const response = await fetch(`${this.apiBase}/transactions?limit=${limit}&offset=${offset}`, {
        headers: {
          'Authorization': `Bearer ${await this.getAuthToken()}`
        }
      });

      const history = await response.json();
      
      return history.transactions.map(tx => ({
        id: tx.id,
        type: tx.type, // 'buy' or 'sell'
        status: tx.status,
        fiatAmount: tx.fiatAmount,
        fiatCurrency: tx.fiatCurrency,
        cryptoAmount: tx.cryptoAmount,
        cryptoSymbol: tx.cryptoSymbol,
        fees: tx.fees,
        createdAt: tx.createdAt,
        completedAt: tx.completedAt,
        transactionHash: tx.transactionHash
      }));
    } catch (error) {
      console.error('Failed to get transaction history:', error);
      return [];
    }
  }

  /**
   * Get supported currencies and limits for user's location
   */
  async getSupportedOptions() {
    try {
      const response = await fetch(`${this.apiBase}/supported-options`, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json'
        },
        body: JSON.stringify({
          userLocation: this.userLocation
        })
      });

      return await response.json();
    } catch (error) {
      console.error('Failed to get supported options:', error);
      return {
        fiatCurrencies: this.supportedFiatCurrencies,
        cryptoCurrencies: this.supportedCryptos,
        paymentMethods: ['credit_debit_card'],
        limits: {
          min: this.minBuyAmount,
          max: this.maxBuyAmount
        }
      };
    }
  }

  /**
   * Validate KYC status
   */
  async checkKYCStatus() {
    try {
      const response = await fetch(`${this.apiBase}/kyc/status`, {
        headers: {
          'Authorization': `Bearer ${await this.getAuthToken()}`
        }
      });

      const kycStatus = await response.json();
      
      return {
        isVerified: kycStatus.isVerified,
        verificationLevel: kycStatus.level, // 'basic', 'intermediate', 'full'
        limits: kycStatus.limits,
        requiredDocuments: kycStatus.requiredDocuments,
        rejectionReason: kycStatus.rejectionReason
      };
    } catch (error) {
      console.error('Failed to check KYC status:', error);
      return {
        isVerified: false,
        verificationLevel: 'none',
        limits: { daily: 0, monthly: 0 }
      };
    }
  }

  /**
   * Start KYC verification process
   */
  async startKYCVerification() {
    try {
      const response = await fetch(`${this.apiBase}/kyc/start`, {
        method: 'POST',
        headers: {
          'Authorization': `Bearer ${await this.getAuthToken()}`
        }
      });

      const kyc = await response.json();
      
      return {
        verificationUrl: kyc.verificationUrl,
        sessionId: kyc.sessionId
      };
    } catch (error) {
      console.error('Failed to start KYC verification:', error);
      throw new Error('Unable to start verification process.');
    }
  }

  // Helper methods
  async getUserLocation() {
    try {
      // Try to get location from IP
      const response = await fetch('https://ipapi.co/json/');
      const location = await response.json();
      return {
        country: location.country_code,
        region: location.region_code,
        currency: location.currency
      };
    } catch (error) {
      // Default to US
      return {
        country: 'US',
        region: 'CA',
        currency: 'USD'
      };
    }
  }

  async getSupportedPaymentMethods(location) {
    // Payment methods vary by region
    const paymentMethodsByRegion = {
      US: ['credit_debit_card', 'bank_transfer', 'apple_pay', 'google_pay'],
      EU: ['credit_debit_card', 'sepa_bank_transfer', 'sofort', 'ideal'],
      UK: ['credit_debit_card', 'faster_payments', 'apple_pay'],
      default: ['credit_debit_card']
    };

    return paymentMethodsByRegion[location.country] || paymentMethodsByRegion.default;
  }

  async getAuthToken() {
    // Get user authentication token
    // This would integrate with your existing wallet auth system
    const token = localStorage.getItem('auth_token') || 
                 sessionStorage.getItem('wallet_session');
    
    if (!token) {
      throw new Error('User not authenticated');
    }
    
    return token;
  }

  /**
   * Format currency amounts for display
   */
  formatCurrency(amount, currency, locale = 'en-US') {
    return new Intl.NumberFormat(locale, {
      style: 'currency',
      currency: currency,
      minimumFractionDigits: 2,
      maximumFractionDigits: 2
    }).format(amount);
  }

  /**
   * Format crypto amounts for display
   */
  formatCrypto(amount, symbol, decimals = 6) {
    const formatted = parseFloat(amount).toFixed(decimals);
    return `${formatted} ${symbol}`;
  }
}

// Initialize service
window.ZenFiatRamp = new ZenFiatRampService();

// Export for module usage
if (typeof module !== 'undefined' && module.exports) {
  module.exports = ZenFiatRampService;
}

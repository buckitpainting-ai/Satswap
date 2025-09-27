// AI Service - Interface to PolyglotAI ecosystem
(function(global) {
  'use strict';

  const service = {
    // ============================================================================
    // 🤖 AI SYSTEM INITIALIZATION
    // ============================================================================
    
    async initializeAI() {
      try {
        if (!global.actors || !global.actors.aiCanister) {
          throw new Error('AI canister not available. Please connect wallet first.');
        }

        console.log('🤖 Initializing PolyglotAI system...');
        
        const initResult = await global.actors.aiCanister.initializeAISystem();
        
        if (initResult.ok) {
          console.log('✅ AI System Initialized:', initResult.ok);
          global.dispatchEvent(new CustomEvent('polyai:initialized', { 
            detail: { status: initResult.ok } 
          }));
          return { success: true, message: initResult.ok };
        } else {
          throw new Error(initResult.err);
        }
      } catch (error) {
        console.error('❌ AI initialization failed:', error);
        return { success: false, error: error.message };
      }
    },

    async checkAIStatus() {
      try {
        if (!global.actors?.aiCanister) {
          return { active: false, error: 'AI canister not connected' };
        }

        const isActive = await global.actors.aiCanister.isAISystemActive();
        const status = await global.actors.aiCanister.getAISystemStatus();
        
        return {
          active: isActive,
          modulesOnline: Number(status.modulesOnline),
          totalModules: Number(status.totalModules),
          systemHealth: status.systemHealth,
          uptime: Number(status.uptime)
        };
      } catch (error) {
        console.error('❌ AI status check failed:', error);
        return { active: false, error: error.message };
      }
    },

    // ============================================================================
    // 🧠 AI REQUEST PROCESSING
    // ============================================================================

    async processAIRequest(requestType, data, context = null) {
      try {
        if (!global.actors?.aiCanister) {
          throw new Error('AI canister not available');
        }

        const userPrincipal = global.state?.principal || global.ic.Principal.anonymous();
        
        const request = {
          requestType: { [requestType]: data },
          data: typeof data === 'object' ? JSON.stringify(data) : data,
          requester: userPrincipal,
          context: context ? [context] : []
        };

        const result = await global.actors.aiCanister.processAIRequest(request);
        
        if (result.ok) {
          return {
            success: result.ok.success,
            data: result.ok.data,
            confidence: result.ok.confidence,
            processingTime: Number(result.ok.processingTime),
            recommendations: result.ok.recommendations || []
          };
        } else {
          throw new Error(result.err);
        }
      } catch (error) {
        console.error('❌ AI request failed:', error);
        return { success: false, error: error.message };
      }
    },

    // ============================================================================
    // 🎨 SPECIALIZED AI FUNCTIONS
    // ============================================================================

    async generateWebsite(prompt, domain, style = 'modern') {
      return await this.processAIRequest('WebsiteGeneration', {
        prompt: prompt,
        domain: domain,
        style: style
      });
    },

    async analyzeTrading(query, tokens = [], amount = 0) {
      return await this.processAIRequest('TradingAnalysis', {
        query_: query,
        tokens: tokens,
        amount: amount
      });
    },

    async recommendNFTs(preferences = []) {
      const userPrincipal = global.state?.principal || global.ic.Principal.anonymous();
      return await this.processAIRequest('NFTRecommendation', {
        userWallet: userPrincipal,
        preferences: preferences
      });
    },

    async optimizeGame(gameType, playerData) {
      return await this.processAIRequest('GameOptimization', {
        gameType: gameType,
        playerData: playerData
      });
    },

    async evaluateProject(projectData, contractCode = '') {
      return await this.processAIRequest('ProjectEvaluation', {
        projectData: projectData,
        contractCode: contractCode
      });
    },

    async askGeneral(query) {
      return await this.processAIRequest('GeneralQuery', {
        query_: query
      });
    },

    // ============================================================================
    // 🎯 AI-POWERED FEATURES
    // ============================================================================

    async getSmartTradingAdvice(tokenSymbol, amount, timeframe = '24h') {
      const advice = await this.analyzeTrading(
        `Provide trading advice for ${tokenSymbol}`,
        [tokenSymbol],
        amount
      );

      return {
        ...advice,
        tokenSymbol,
        amount,
        timeframe,
        timestamp: Date.now()
      };
    },

    async generateContractFromDescription(description, contractType = 'token') {
      const result = await this.askGeneral(
        `Generate a ${contractType} smart contract based on: ${description}`
      );

      return {
        ...result,
        contractType,
        description,
        deploymentReady: result.success
      };
    },

    async optimizePortfolio(portfolio) {
      const optimization = await this.askGeneral(
        `Optimize this DeFi portfolio: ${JSON.stringify(portfolio)}`
      );

      return {
        ...optimization,
        originalPortfolio: portfolio,
        optimizationDate: Date.now()
      };
    }
  };

  // ============================================================================
  // 🚀 AUTO-INITIALIZATION
  // ============================================================================

  // Auto-initialize AI when actors are ready
  global.addEventListener('poly:services-ready', async () => {
    console.log('🤖 Auto-initializing PolyglotAI system...');
    
    setTimeout(async () => {
      const initResult = await service.initializeAI();
      if (initResult.success) {
        console.log('🎉 PolyglotAI is ready for production!');
      } else {
        console.warn('⚠️ AI initialization had issues:', initResult.error);
      }
    }, 2000); // Wait 2 seconds for actors to stabilize
  });

  // ============================================================================
  // 🌍 GLOBAL EXPORT
  // ============================================================================

  global.PolyglotAI = service;
  global.AIService = service; // Alternative name

  console.log('✅ PolyglotAI service loaded');

})(window);

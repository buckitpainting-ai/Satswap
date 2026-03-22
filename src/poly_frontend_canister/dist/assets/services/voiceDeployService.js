// 🎙️ VOICE DEPLOY SERVICE - PRODUCTION-READY AI VOICE DEPLOYMENT
// Connects frontend to AI Voice Canister for real blockchain deployment

(function(global) {
  'use strict';

  const VoiceDeployService = {
    
    // ========================================================================
    // 🤖 AI CANISTER INTEGRATION
    // ========================================================================
    
    async processVoiceDeploymentCommand(transcript, language = 'en-US') {
      try {
        
        // Ensure AI canister is connected
        if (!global.actors || !global.actors.ai_canister) {
          throw new Error('AI Voice system not connected. Please connect wallet first.');
        }
        
        // Check for wallet connection (both IC and cross-chain wallets)
        const isICWallet = global.state?.principal && !global.state.principal.includes('mock-');
        const isCrossChainWallet = global.state?.principal && global.state.principal.includes('mock-');
        
        if (!global.state?.principal) {
          throw new Error('Please connect your wallet first to use voice deployment.');
        }
        
        // Get user ID (works for both IC and cross-chain wallets)
        const userId = isICWallet ? 
          global.state.principal : 
          `crosschain-${global.state.principal}`;
        
        
        // Convert transcript to audio data format expected by canister
        const audioData = btoa(transcript); // Base64 encode
        
        // Call AI canister voice processing
        const deploymentPlan = await global.actors.ai_canister.processVoiceDeploymentCommand(
          userId,
          audioData,
          language,
          ['ic'] // Default target chain
        );
        
        if (deploymentPlan.ok) {
          return {
            success: true,
            plan: deploymentPlan.ok,
            transcript: transcript
          };
        } else {
          throw new Error(deploymentPlan.err);
        }
        
      } catch (error) {
        console.error('❌ Voice processing failed:', error);
        return {
          success: false,
          error: error.message,
          transcript: transcript
        };
      }
    },
    
    // ========================================================================
    // 🌐 WEBSITE BUILDER INTEGRATION
    // ========================================================================
    
    async createWebsiteFromVoice(transcript, templateId = 'modern', language = 'en-US') {
      try {
        
        // Ensure both AI and website builder canisters are connected
        if (!global.actors?.ai_canister) {
          throw new Error('AI canister not connected. Please connect wallet first.');
        }
        
        if (!global.actors?.website_builder_canister) {
          // Try to initialize website builder connection
          await this.initializeWebsiteBuilderConnection();
        }
        
        // Process domain from voice using AI canister
        const domainProcessingRequest = {
          input: transcript,
          useAI: true,
          language: language
        };
        
        // Call website builder's hybrid function
        const result = await global.actors.website_builder_canister.createWebsiteWithSmartDomain(
          templateId,
          domainProcessingRequest
        );
        
        if (result.ok) {
          return {
            success: true,
            websiteId: result.ok.websiteId,
            domainResult: result.ok.domainResult,
            message: `Website created successfully with domain: ${result.ok.domainResult.domain}.${result.ok.domainResult.tld}`
          };
        } else {
          throw new Error(result.err);
        }
        
      } catch (error) {
        console.error('❌ Website creation from voice failed:', error);
        return {
          success: false,
          error: error.message,
          transcript: transcript
        };
      }
    },
    
    async initializeWebsiteBuilderConnection() {
      try {
        if (typeof Actor === 'undefined') {
          throw new Error('IC Agent not available');
        }
        
        const agent = new HttpAgent({ 
          host: window.POLY_CONFIG?.isDevelopment() ? 'http://localhost:4943' : 'https://ic0.app'
        });
        
        if (window.POLY_CONFIG?.isDevelopment()) {
          await agent.fetchRootKey();
        }
        
        // Create website builder actor (assuming idlFactory is available globally)
        if (typeof websiteBuilderIdlFactory !== 'undefined') {
          global.actors.website_builder_canister = Actor.createActor(websiteBuilderIdlFactory, {
            agent,
            canisterId: window.POLY_CONFIG?.CANISTER_IDS?.WEBSITE_BUILDER || 'quypj-maaaa-aaaan-qz6ia-cai'
          });
          
        }
        
      } catch (error) {
        console.error('❌ Failed to initialize website builder connection:', error);
        throw error;
      }
    },
    
    // Combined voice processing with immediate website creation
    async processAndDeployWebsite(transcript, templateId = 'modern', language = 'en-US') {
      try {
        
        // First process the voice command through AI canister
        const voiceResult = await this.processVoiceDeploymentCommand(transcript, language);
        
        if (!voiceResult.success) {
          throw new Error(`Voice processing failed: ${voiceResult.error}`);
        }
        
        // Then create website using hybrid functionality
        const websiteResult = await this.createWebsiteFromVoice(transcript, templateId, language);
        
        if (!websiteResult.success) {
          throw new Error(`Website creation failed: ${websiteResult.error}`);
        }
        
        return {
          success: true,
          voicePlan: voiceResult.plan,
          websiteId: websiteResult.websiteId,
          domainResult: websiteResult.domainResult,
          message: `Website deployed successfully: ${websiteResult.message}`,
          transcript: transcript
        };
        
      } catch (error) {
        console.error('❌ Combined voice deployment failed:', error);
        return {
          success: false,
          error: error.message,
          transcript: transcript
        };
      }
    },
    
    // ========================================================================
    // 🚀 DEPLOYMENT EXECUTION
    // ========================================================================
    
    async executeVoiceDeployment(planId, paymentMethod, userPrincipal) {
      try {
        
        if (!global.actors?.ai_canister) {
          throw new Error('AI canister not connected');
        }
        
        // Execute deployment through AI canister
        const deployResult = await global.actors.ai_canister.executeVoiceDeployment(
          planId,
          paymentMethod,
          userPrincipal
        );
        
        if (deployResult.ok) {
          const result = deployResult.ok;
          
          // Generate explorer URL based on blockchain
          const explorerUrl = this.generateExplorerUrl(result.blockchain, result.contractAddress);
          
          return {
            success: true,
            contractAddress: result.contractAddress,
            transactionHash: result.transactionHash,
            blockchain: result.blockchain,
            gasUsed: result.gasUsed,
            explorerUrl: explorerUrl
          };
        } else {
          throw new Error(deployResult.err);
        }
        
      } catch (error) {
        console.error('❌ Voice deployment failed:', error);
        return {
          success: false,
          error: error.message
        };
      }
    },
    
    // ========================================================================
    // 💰 PAYMENT PROCESSING
    // ========================================================================
    
    async processVoicePayment(service, paymentMethod, usdAmount) {
      try {
        
        // Ensure wallet is connected
        if (!global.actors || !global.state?.principal) {
          throw new Error('Please connect your wallet first');
        }
        
        // Get payment configuration
        const paymentConfig = this.getPaymentConfig(paymentMethod);
        const tokenAmount = this.calculateTokenAmount(usdAmount, paymentConfig.price, paymentConfig.decimals);
        
        // Execute payment transfer
        const paymentResult = await this.executePaymentTransfer(paymentMethod, tokenAmount);
        
        if (paymentResult.success) {
          // Activate voice service
          await this.activateVoiceService(service, paymentResult.transactionId);
          
          return {
            success: true,
            transactionId: paymentResult.transactionId,
            service: service,
            amount: tokenAmount.toString()
          };
        } else {
          throw new Error(paymentResult.error);
        }
        
      } catch (error) {
        console.error('💸 Payment processing failed:', error);
        return {
          success: false,
          error: error.message
        };
      }
    },
    
    async executePaymentTransfer(paymentMethod, amount) {
      try {
        const canister = this.getPaymentCanister(paymentMethod);
        const treasuryPrincipal = 'houma-xiaaa-aaaan-qz5xq-cai'; // Voice Deploy Treasury
        
        // Execute ICRC-1 transfer
        const transferResult = await canister.icrc1_transfer({
          to: {
            owner: global.ic.Principal.fromText(treasuryPrincipal),
            subaccount: []
          },
          amount: amount,
          fee: [],
          memo: [],
          from_subaccount: [],
          created_at_time: []
        });
        
        if (transferResult.Ok) {
          return {
            success: true,
            transactionId: transferResult.Ok.toString(),
            blockIndex: transferResult.Ok
          };
        } else {
          throw new Error('Transfer failed: ' + JSON.stringify(transferResult.Err));
        }
        
      } catch (error) {
        console.error('💸 Payment transfer failed:', error);
        return {
          success: false,
          error: error.message
        };
      }
    },
    
    // ========================================================================
    // 🛠️ UTILITY FUNCTIONS
    // ========================================================================
    
    getPaymentConfig(paymentMethod) {
      const configs = {
        'POLY': { symbol: 'POLY', decimals: 8, price: 0.05 },
        'ckBTC': { symbol: 'ckBTC', decimals: 8, price: 65000 },
        'ckETH': { symbol: 'ckETH', decimals: 18, price: 3200 },
        'ckUSDC': { symbol: 'ckUSDC', decimals: 6, price: 1.00 }
      };
      
      if (!configs[paymentMethod]) {
        throw new Error('Unsupported payment method: ' + paymentMethod);
      }
      
      return configs[paymentMethod];
    },
    
    getPaymentCanister(paymentMethod) {
      const canisterMap = {
        'POLY': global.actors.poly_token_canister,
        'ckBTC': global.actors.ckbtc_ledger,
        'ckETH': global.actors.cketh_ledger,
        'ckUSDC': global.actors.ckusdc_ledger
      };
      
      const canister = canisterMap[paymentMethod];
      if (!canister) {
        throw new Error('Payment canister not available for ' + paymentMethod);
      }
      
      return canister;
    },
    
    calculateTokenAmount(usdAmount, tokenPrice, decimals) {
      const tokenAmount = usdAmount / tokenPrice;
      return BigInt(Math.floor(tokenAmount * Math.pow(10, decimals)));
    },
    
    generateExplorerUrl(blockchain, contractAddress) {
      const explorerMap = {
        'ic': `https://dashboard.internetcomputer.org/canister/${contractAddress}`,
        'ethereum': `https://etherscan.io/address/${contractAddress}`,
        'polygon': `https://polygonscan.com/address/${contractAddress}`,
        'avalanche': `https://snowtrace.io/address/${contractAddress}`
      };
      
      return explorerMap[blockchain] || `https://explorer.com/address/${contractAddress}`;
    },
    
    async activateVoiceService(service, transactionId) {
      
      // Store activation in localStorage
      const activation = {
        service: service,
        activatedAt: Date.now(),
        transactionId: transactionId,
        expiresAt: Date.now() + (24 * 60 * 60 * 1000) // 24 hours
      };
      
      localStorage.setItem('voiceDeployActive', JSON.stringify(activation));
      
      // Dispatch activation event
      global.dispatchEvent(new CustomEvent('voice:service-activated', {
        detail: { service, transactionId }
      }));
      
      return activation;
    },
    
    isVoiceServiceActive() {
      const activation = localStorage.getItem('voiceDeployActive');
      if (!activation) return false;
      
      const data = JSON.parse(activation);
      return Date.now() < data.expiresAt;
    },
    
    getActiveVoiceService() {
      const activation = localStorage.getItem('voiceDeployActive');
      if (!activation) return null;
      
      const data = JSON.parse(activation);
      if (Date.now() >= data.expiresAt) {
        localStorage.removeItem('voiceDeployActive');
        return null;
      }
      
      return data;
    },
    
    // ========================================================================
    // 🔍 NATURAL LANGUAGE PROCESSING (Fallback)
    // ========================================================================
    
    parseVoiceIntent(transcript) {
      const text = transcript.toLowerCase();
      
      const intent = {
        action: 'deploy',
        contractType: '',
        parameters: {},
        confidence: 0,
        originalText: transcript
      };
      
      // Contract type detection
      if (text.includes('token') && !text.includes('nft')) {
        intent.contractType = 'token';
        intent.confidence += 0.3;
        
        // Extract token parameters
        const nameMatch = text.match(/(?:token|coin) (?:called|named) ([a-zA-Z0-9]+)/);
        if (nameMatch) {
          intent.parameters.name = nameMatch[1];
          intent.confidence += 0.2;
        }
        
        const supplyMatch = text.match(/(\d+(?:\.\d+)?)\s*(?:million|thousand|billion)?\s*(?:supply|tokens)/);
        if (supplyMatch) {
          let supply = parseFloat(supplyMatch[1]);
          if (text.includes('million')) supply *= 1000000;
          if (text.includes('billion')) supply *= 1000000000;
          if (text.includes('thousand')) supply *= 1000;
          
          intent.parameters.supply = supply;
          intent.confidence += 0.2;
        }
        
      } else if (text.includes('nft') || text.includes('collection')) {
        intent.contractType = 'nft';
        intent.confidence += 0.3;
        
        // Extract NFT parameters
        const collectionMatch = text.match(/(?:collection|nfts?) (?:called|named) ([a-zA-Z0-9]+)/);
        if (collectionMatch) {
          intent.parameters.name = collectionMatch[1];
          intent.confidence += 0.2;
        }
        
        const sizeMatch = text.match(/(\d+(?:,\d{3})*)\s*(?:items|pieces|nfts)/);
        if (sizeMatch) {
          intent.parameters.size = parseInt(sizeMatch[1].replace(',', ''));
          intent.confidence += 0.2;
        }
        
      } else if (text.includes('defi') || text.includes('liquidity')) {
        intent.contractType = 'defi';
        intent.confidence += 0.3;
      }
      
      // Blockchain detection
      if (text.includes('ethereum')) {
        intent.parameters.blockchain = 'ethereum';
        intent.confidence += 0.1;
      } else if (text.includes('polygon')) {
        intent.parameters.blockchain = 'polygon';
        intent.confidence += 0.1;
      } else if (text.includes('ic') || text.includes('internet computer')) {
        intent.parameters.blockchain = 'ic';
        intent.confidence += 0.1;
      }
      
      return intent;
    }
  };

  // ============================================================================
  // 🌍 GLOBAL EXPORT
  // ============================================================================

  global.VoiceDeployService = VoiceDeployService;

})(window);

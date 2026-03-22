// 🟠 BITCOIN L2 SERVICE - COMPREHENSIVE CANISTER INTEGRATION
// Connects all Bitcoin L2 frontend pages to the Polyglot Bitcoin Canister
// Supports: AI optimization, quantum security, archaeology, carbon offset, streaming payments, and more

(function(global) {
  'use strict';

  const BitcoinL2Service = {
    
    // Initialize pricing service connection
    pricingService: null,
    
    // ========================================================================
    // 🔗 CANISTER CONNECTION MANAGEMENT
    // ========================================================================
    
    async ensureConnection() {
      if (!global.actors?.polyglot_bitcoin_canister) {
        throw new Error('Bitcoin L2 canister not connected. Please connect wallet first.');
      }
      return global.actors.polyglot_bitcoin_canister;
    },

    async ensureAIConnection() {
      if (!global.actors?.ai_canister) {
        throw new Error('AI canister not connected. Please connect wallet first.');
      }
      return global.actors.ai_canister;
    },

    async ensureZenSwapConnection() {
      if (!global.actors?.zenswap) {
        throw new Error('ZenSwap canister not connected. Please connect wallet first.');
      }
      return global.actors.zenswap;
    },

    // ========================================================================
    // 💰 PRICING & PAYMENT INTEGRATION
    // ========================================================================
    
    async ensurePricingService() {
      if (!this.pricingService && global.BitcoinL2PricingService) {
        this.pricingService = global.BitcoinL2PricingService;
      }
      return this.pricingService;
    },

    async checkServicePayment(category, service, userAddress) {
      try {
        const pricingService = await this.ensurePricingService();
        if (!pricingService) return { paid: true, note: 'Pricing service unavailable' };

        const pricing = pricingService.getServicePricing(category, service);
        const discountedPrice = await pricingService.calculateDiscountedPrice(pricing.price, userAddress);
        
        return {
          pricing: pricing,
          discountedPrice: discountedPrice,
          paymentRequired: true
        };
      } catch (error) {
        return { paid: true, note: 'Payment verification unavailable' };
      }
    },

    async processServicePayment(category, service, userAddress, onSuccess, onError) {
      try {
        const pricingService = await this.ensurePricingService();
        if (!pricingService) {
          return { success: true, note: 'Free access granted' };
        }

        const pricing = pricingService.getServicePricing(category, service);
        const paymentInterface = pricingService.createPaymentInterface(
          `${category}.${service}`,
          pricing.price,
          pricing.currency,
          onSuccess,
          onError
        );

        return await paymentInterface.processPayment(userAddress);
      } catch (error) {
        console.error('Service payment failed:', error);
        return { success: false, error: error.message };
      }
    },

    // ========================================================================
    // 🤖 AI-OPTIMIZED BITCOIN TRANSACTIONS (with pricing)
    // ========================================================================
    
    async executeAIOptimizedTransfer(toAddress, amount, optimizationLevel = 'advanced', userAddress = null) {
      try {
        // Check payment requirement first
        if (userAddress) {
          const paymentCheck = await this.checkServicePayment('aiOptimization', 'transactionOptimization', userAddress);
          if (paymentCheck.paymentRequired && !paymentCheck.paid) {
            return {
              success: false,
              paymentRequired: true,
              pricing: paymentCheck.pricing,
              discountedPrice: paymentCheck.discountedPrice,
              message: `💳 Payment required: ${paymentCheck.discountedPrice.finalPrice} ${paymentCheck.pricing.currency}`
            };
          }
        }

        const canister = await this.ensureConnection();

        const result = await canister.executeAIOptimizedBitcoinTransfer(
          toAddress,
          BigInt(amount),
          optimizationLevel
        );

        if (result.ok) {
          return {
            success: true,
            txId: result.ok.txId,
            optimizedFee: result.ok.optimizedFee,
            aiConfidence: result.ok.aiConfidence,
            estimatedTime: result.ok.estimatedTime
          };
        } else {
          throw new Error(result.err);
        }
      } catch (error) {
        console.error('❌ AI-optimized transfer failed:', error);
        return { success: false, error: error.message };
      }
    },

    async createAIOptimizedTransaction(inputs, outputs) {
      try {
        const canister = await this.ensureConnection();
        
        const result = await canister.createAIOptimizedTransaction(inputs, outputs);
        
        if (result.ok) {
          return {
            success: true,
            transaction: result.ok,
            aiOptimizations: result.ok.aiOptimizations,
            feeReduction: result.ok.feeReduction
          };
        } else {
          throw new Error(result.err);
        }
      } catch (error) {
        console.error('❌ AI transaction creation failed:', error);
        return { success: false, error: error.message };
      }
    },

    // ========================================================================
    // ⚛️ QUANTUM-RESISTANT SECURITY
    // ========================================================================
    
    async generateQuantumKeys(userAddress = null) {
      try {
        // Check payment requirement
        if (userAddress) {
          const paymentCheck = await this.checkServicePayment('quantumSecurity', 'keyGeneration', userAddress);
          if (paymentCheck.paymentRequired && !paymentCheck.paid) {
            return {
              success: false,
              paymentRequired: true,
              pricing: paymentCheck.pricing,
              discountedPrice: paymentCheck.discountedPrice,
              message: `💳 Payment required: ${paymentCheck.discountedPrice.finalPrice} ${paymentCheck.pricing.currency}`
            };
          }
        }

        const canister = await this.ensureConnection();
        
        
        const result = await canister.generateQuantumResistantKeys(global.state?.principal);
        
        if (result.ok) {
          return {
            success: true,
            publicKey: result.ok.publicKey,
            algorithm: result.ok.algorithm,
            keyStrength: result.ok.keyStrength,
            quantumResistance: result.ok.quantumResistance
          };
        } else {
          throw new Error(result.err);
        }
      } catch (error) {
        console.error('❌ Quantum key generation failed:', error);
        return { success: false, error: error.message };
      }
    },

    async signWithQuantumResistance(transactionHash) {
      try {
        const canister = await this.ensureConnection();
        
        const result = await canister.signWithQuantumResistance(
          transactionHash,
          global.state?.principal
        );
        
        if (result.ok) {
          return {
            success: true,
            signature: result.ok.signature,
            algorithm: result.ok.algorithm,
            verified: result.ok.verified
          };
        } else {
          throw new Error(result.err);
        }
      } catch (error) {
        console.error('❌ Quantum signing failed:', error);
        return { success: false, error: error.message };
      }
    },

    // ========================================================================
    // 🏛️ BITCOIN ARCHAEOLOGY
    // ========================================================================
    
    async analyzeBitcoinAddress(address) {
      try {
        const canister = await this.ensureConnection();
        
        
        const report = await canister.analyzeBitcoinAddress({ address: address });
        
        return {
          success: true,
          address: address,
          creationBlock: report.creation_block,
          lastActivity: report.last_activity_block,
          dormantSince: report.dormant_since,
          estimatedValue: report.estimated_lost_value,
          archaeologyScore: report.archaeology_score,
          historicalSignificance: report.historical_significance,
          recoveryProbability: report.recovery_probability
        };
      } catch (error) {
        console.error('❌ Bitcoin archaeology analysis failed:', error);
        return { success: false, error: error.message };
      }
    },

    async calculateVintagePremium(address) {
      try {
        const canister = await this.ensureConnection();
        
        const premium = await canister.calculateVintagePremium({ address: address });
        
        return {
          success: true,
          vintagePremium: premium,
          address: address
        };
      } catch (error) {
        console.error('❌ Vintage premium calculation failed:', error);
        return { success: false, error: error.message };
      }
    },

    // ========================================================================
    // 🌍 CARBON-NEGATIVE BITCOIN
    // ========================================================================
    
    async offsetBitcoinMining(offsetAmount, projectType = 'forestry', location = 'Global', userAddress = null) {
      try {
        // Check payment requirement
        if (userAddress) {
          const paymentCheck = await this.checkServicePayment('carbonOffset', 'basicOffset', userAddress);
          if (paymentCheck.paymentRequired && !paymentCheck.paid) {
            return {
              success: false,
              paymentRequired: true,
              pricing: paymentCheck.pricing,
              discountedPrice: paymentCheck.discountedPrice,
              message: `💳 Payment required: ${paymentCheck.discountedPrice.finalPrice} ${paymentCheck.pricing.currency}`
            };
          }
        }

        const canister = await this.ensureConnection();

        const result = await canister.offsetBitcoinMining(
          BigInt(Math.floor(offsetAmount)),
          projectType,
          location
        );
        
        if (result.ok) {
          return {
            success: true,
            offsetAmount: offsetAmount,
            carbonCredits: result.ok.carbon_tons_offset,
            certificateId: result.ok.certificate_id,
            cost: result.ok.offset_cost,
            projects: result.ok.verified_projects,
            projectType: projectType,
            location: location
          };
        } else {
          throw new Error(result.err);
        }
      } catch (error) {
        console.error('❌ Carbon offset failed:', error);
        return { success: false, error: error.message };
      }
    },

    async calculateCarbonNeutralBitcoin(bitcoinAmount, miningEfficiency = 30, renewablePercent = 50) {
      try {
        const canister = await this.ensureConnection();

        const result = await canister.calculateCarbonNeutralBitcoin(
          BigInt(Math.floor(bitcoinAmount * 100000000)), // Convert to satoshis
          BigInt(miningEfficiency),
          BigInt(renewablePercent)
        );
        
        if (result.ok) {
          return {
            success: true,
            bitcoinAmount: bitcoinAmount,
            totalEmissions: parseFloat(result.ok.total_emissions) / 100, // Convert back from fixed-point
            gridEmissions: parseFloat(result.ok.grid_emissions) / 100,
            renewableEmissions: parseFloat(result.ok.renewable_emissions) / 100,
            offsetRequired: parseFloat(result.ok.offset_required) / 100,
            creditCost: parseFloat(result.ok.credit_cost_btc) / 100000000, // Convert from satoshis
            carbonCostUSD: parseFloat(result.ok.carbon_cost_usd) / 100
          };
        } else {
          throw new Error(result.err);
        }
      } catch (error) {
        console.error('❌ Carbon calculation failed:', error);
        return { success: false, error: error.message };
      }
    },

    // ========================================================================
    // 💧 STREAMING MICROPAYMENTS
    // ========================================================================
    
    async streamMicropayment(satsRate, minDuration, maxDuration, serviceName, userAddress = null) {
      try {
        // Check payment requirement
        if (userAddress) {
          const paymentCheck = await this.checkServicePayment('streamingPayments', 'streamSetup', userAddress);
          if (paymentCheck.paymentRequired && !paymentCheck.paid) {
            return {
              success: false,
              paymentRequired: true,
              pricing: paymentCheck.pricing,
              discountedPrice: paymentCheck.discountedPrice,
              message: `💳 Payment required: ${paymentCheck.discountedPrice.finalPrice} ${paymentCheck.pricing.currency}`
            };
          }
        }

        const canister = await this.ensureConnection();

        const result = await canister.createStreamingPayment(
          serviceName,
          BigInt(satsRate),
          BigInt(minDuration),
          BigInt(maxDuration)
        );
        
        if (result.ok) {
          return {
            success: true,
            streamId: result.ok.stream_id,
            contractAddress: result.ok.contract_address,
            satsRate: satsRate,
            totalCapacity: result.ok.total_capacity,
            serviceName: serviceName,
            isActive: result.ok.is_active
          };
        } else {
          throw new Error(result.err);
        }
      } catch (error) {
        console.error('❌ Streaming payment creation failed:', error);
        return { success: false, error: error.message };
      }
    },

    async startStreamingPayment(recipient, satoshiPerSecond, duration) {
      try {
        const canister = await this.ensureConnection();

        const result = await canister.streamMicropayment(
          recipient,
          BigInt(satoshiPerSecond),
          BigInt(duration)
        );
        
        if (result.ok) {
          return {
            success: true,
            streamId: result.ok.stream_id,
            totalAmount: result.ok.total_amount,
            startTime: result.ok.start_time,
            endTime: result.ok.end_time
          };
        } else {
          throw new Error(result.err);
        }
      } catch (error) {
        console.error('❌ Streaming payment failed:', error);
        return { success: false, error: error.message };
      }
    },

    // ========================================================================
    // 🔮 AI PRICE PREDICTIONS
    // ========================================================================
    
    async predictBitcoinPrice(timeframeHours) {
      try {
        const canister = await this.ensureConnection();
        
        
        const prediction = await canister.predictBitcoinPrice(BigInt(timeframeHours));
        
        return {
          success: true,
          predictedPrice: prediction.predicted_price,
          confidence: prediction.confidence,
          timeframe: timeframeHours
        };
      } catch (error) {
        console.error('❌ Price prediction failed:', error);
        return { success: false, error: error.message };
      }
    },

    // ========================================================================
    // ⏰ TIME-LOCKED CONTRACTS
    // ========================================================================
    
    async createTimeLockedContract(amount, unlockCondition, beneficiary) {
      try {
        const canister = await this.ensureConnection();
        
        const result = await canister.createTimeLockedContract(
          BigInt(amount),
          unlockCondition,
          beneficiary
        );
        
        if (result.ok) {
          return {
            success: true,
            contractId: result.ok.contract_id,
            unlockBlock: result.ok.unlock_block,
            estimatedUnlockTime: result.ok.estimated_unlock_time
          };
        } else {
          throw new Error(result.err);
        }
      } catch (error) {
        console.error('❌ Time-locked contract creation failed:', error);
        return { success: false, error: error.message };
      }
    },

    // ========================================================================
    // 🌐 CROSS-REALITY ORDINALS
    // ========================================================================
    
    async createCrossRealityOrdinal(content, vrCoordinates, nftMetadata) {
      try {
        const canister = await this.ensureConnection();
        
        
        const result = await canister.createCrossRealityOrdinal(
          content,
          vrCoordinates,
          nftMetadata
        );
        
        if (result.ok) {
          return {
            success: true,
            ordinalId: result.ok.ordinal_id,
            bitcoinInscription: result.ok.bitcoin_inscription,
            nftContract: result.ok.nft_contract,
            vrWorldId: result.ok.vr_world_id
          };
        } else {
          throw new Error(result.err);
        }
      } catch (error) {
        console.error('❌ Cross-reality ordinal creation failed:', error);
        return { success: false, error: error.message };
      }
    },

    // ========================================================================
    // 💎 NEXUS ORDINAL STAKING
    // ========================================================================
    
    async stakeNexusOrdinal(ordinalId) {
      try {
        const canister = await this.ensureConnection();
        
        
        const result = await canister.stakeNexusOrdinal(BigInt(ordinalId));
        
        if (result.ok) {
          return {
            success: true,
            ordinalId: ordinalId,
            apy: result.ok.apy,
            rewards: result.ok.rewards,
            stakingPower: result.ok.stakingPower
          };
        } else {
          throw new Error(result.err);
        }
      } catch (error) {
        console.error('❌ Nexus ordinal staking failed:', error);
        return { success: false, error: error.message };
      }
    },

    async getNexusOrdinal(ordinalId) {
      try {
        const canister = await this.ensureConnection();
        
        const ordinal = await canister.getNexusOrdinal(BigInt(ordinalId));
        
        if (ordinal) {
          return {
            success: true,
            ordinal: ordinal
          };
        } else {
          return { success: false, error: 'Ordinal not found' };
        }
      } catch (error) {
        console.error('❌ Failed to get Nexus ordinal:', error);
        return { success: false, error: error.message };
      }
    },

    // ========================================================================
    // 🧠 NEURAL CONSENSUS & SYSTEM STATUS
    // ========================================================================
    
    async getNeuralConsensusState() {
      try {
        const canister = await this.ensureConnection();
        
        const state = await canister.getNeuralConsensusState();
        
        return {
          success: true,
          consensusHealth: state.consensus_health,
          nodeCount: state.active_nodes,
          aiConfidence: state.ai_confidence,
          quantumReadiness: state.quantum_readiness
        };
      } catch (error) {
        console.error('❌ Failed to get neural consensus state:', error);
        return { success: false, error: error.message };
      }
    },

    async getSystemStats() {
      try {
        const canister = await this.ensureConnection();
        
        const [totalTx, blockHeight, carbonOffset] = await Promise.all([
          canister.getTotalTransactions(),
          canister.getCurrentBlockHeight(),
          canister.getCarbonOffset()
        ]);

        return {
          success: true,
          totalTransactions: totalTx,
          currentBlock: blockHeight.height,
          totalCarbonOffset: carbonOffset
        };
      } catch (error) {
        console.error('❌ Failed to get system stats:', error);
        return { success: false, error: error.message };
      }
    },

    // ========================================================================
    // 🔄 ZENSWAP INTEGRATION
    // ========================================================================
    
    async swapWithZenSwap(amount, fromToken, toToken) {
      try {
        const canister = await this.ensureConnection();
        
        const result = await canister.swapWithZenSwap(
          BigInt(amount),
          fromToken,
          toToken
        );
        
        if (result.ok) {
          return {
            success: true,
            amountOut: result.ok.amountOut,
            fee: result.ok.fee,
            txId: result.ok.txId
          };
        } else {
          throw new Error(result.err);
        }
      } catch (error) {
        console.error('❌ ZenSwap integration failed:', error);
        return { success: false, error: error.message };
      }
    }
  };

  // Make service globally available
  global.BitcoinL2Service = BitcoinL2Service;


})(typeof window !== 'undefined' ? window : global);
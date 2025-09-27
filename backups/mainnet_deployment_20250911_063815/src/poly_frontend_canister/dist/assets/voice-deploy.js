// 🎙️ AI VOICE DEPLOY - REVOLUTIONARY VOICE-TO-BLOCKCHAIN PLATFORM
// World's first voice-controlled smart contract deployment system

(function(global) {
  'use strict';

  // ============================================================================
  // 🎤 VOICE RECOGNITION SYSTEM
  // ============================================================================
  
  class VoiceDeploySystem {
    constructor() {
      this.isRecording = false;
      this.recognition = null;
      this.audioContext = null;
      this.mediaRecorder = null;
      this.audioStream = null;
      this.waveformBars = [];
      this.currentService = null;
      this.currentPrice = 0;
      
      // Voice recognition settings
      this.supportedLanguages = ['en-US', 'es-ES', 'fr-FR', 'de-DE', 'ja-JP', 'zh-CN'];
      this.currentLanguage = 'en-US';
      
      // Payment processing
      this.paymentMethods = {
        'POLY': { symbol: 'POLY', decimals: 8, price: 0.05 },
        'ckBTC': { symbol: 'ckBTC', decimals: 8, price: 65000 },
        'ckETH': { symbol: 'ckETH', decimals: 18, price: 3200 },
        'ckUSDC': { symbol: 'ckUSDC', decimals: 6, price: 1.00 }
      };
      
      this.init();
    }

    async init() {
      console.log('🎙️ Initializing AI Voice Deploy System...');
      
      // Initialize Web Speech API
      this.initSpeechRecognition();
      
      // Initialize audio visualization
      this.initAudioVisualization();
      
      // Setup event listeners
      this.setupEventListeners();
      
      // Initialize payment system
      await this.initPaymentSystem();
      
      console.log('✅ Voice Deploy System Ready!');
    }

    // ========================================================================
    // 🤖 AI VOICE CANISTER INTEGRATION
    // ========================================================================
    
    encodeAudioData(transcript) {
      // Convert transcript to base64 audio data format expected by canister
      // In production, this would be actual audio data
      return btoa(transcript);
    }
    
    getSelectedChain() {
      // Determine target blockchain from user preference or voice command
      return 'ic'; // Default to Internet Computer
    }
    
    async handleDeploymentPlan(plan) {
      console.log('🎯 Handling deployment plan:', plan);
      
      // Display deployment plan to user
      this.showDeploymentPlan(plan);
      
      // Ask for user confirmation
      const confirmed = await this.confirmDeployment(plan);
      
      if (confirmed && this.hasValidPayment()) {
        await this.executeDeployment(plan);
      }
    }
    
    showDeploymentPlan(plan) {
      const transcript = document.getElementById('voiceTranscript');
      transcript.innerHTML = `
        <div class="deployment-plan">
          <h3>🤖 AI Deployment Plan Generated</h3>
          <div class="plan-details">
            <p><strong>Contract Type:</strong> ${plan.targetChain} Smart Contract</p>
            <p><strong>Estimated Cost:</strong> $${plan.estimatedCost}</p>
            <p><strong>Gas Estimate:</strong> ${plan.estimatedGas} units</p>
            <p><strong>Deploy Time:</strong> ~${plan.timeEstimate} minutes</p>
            <p><strong>Security Score:</strong> ${plan.securityAnalysis?.score || 'Analyzing...'}</p>
          </div>
          <div class="generated-code">
            <h4>Generated Smart Contract:</h4>
            <pre class="code-preview">${plan.contractCode.substring(0, 200)}...</pre>
          </div>
          <div class="plan-actions">
            <button class="btn primary" onclick="VoiceDeploySystem.confirmDeploymentPlan('${plan.planId}')">
              ✅ Approve & Deploy
            </button>
            <button class="btn secondary" onclick="VoiceDeploySystem.reprocessVoiceCommand()">
              🎤 Try Different Command
            </button>
          </div>
        </div>
      `;
    }
    
    async executeDeployment(plan) {
      try {
        this.updateStatus('🚀 Deploying smart contract to blockchain...');
        
        // Execute actual deployment through AI canister
        const deployResult = await global.actors.ai_canister.executeVoiceDeployment(
          plan.planId,
          this.getSelectedPaymentMethod(),
          global.state?.principal?.toString()
        );
        
        if (deployResult.ok) {
          this.showDeploymentSuccess(deployResult.ok);
        } else {
          throw new Error(deployResult.err);
        }
        
      } catch (error) {
        console.error('❌ Deployment failed:', error);
        this.showError('Deployment failed: ' + error.message);
      }
    }
    
    showDeploymentSuccess(result) {
      const transcript = document.getElementById('voiceTranscript');
      transcript.innerHTML = `
        <div class="deployment-success">
          <h3>🎉 Voice Deployment Successful!</h3>
          <div class="success-details">
            <p><strong>Contract Address:</strong> 
              <code>${result.contractAddress}</code>
              <button onclick="navigator.clipboard.writeText('${result.contractAddress}')">📋</button>
            </p>
            <p><strong>Transaction Hash:</strong> 
              <code>${result.transactionHash}</code>
            </p>
            <p><strong>Blockchain:</strong> ${result.blockchain}</p>
            <p><strong>Gas Used:</strong> ${result.gasUsed} units</p>
          </div>
          <div class="success-actions">
            <a href="${result.explorerUrl}" target="_blank" class="btn primary">
              🔍 View on Explorer
            </a>
            <button class="btn secondary" onclick="VoiceDeploySystem.startNewDeployment()">
              🎤 Deploy Another Contract
            </button>
          </div>
        </div>
      `;
      
      // Stop recording and reset
      this.stopRecording();
      this.updateStatus('✅ Deployment complete! Ready for next voice command.');
    }

    // ========================================================================
    // 🎤 SPEECH RECOGNITION SETUP
    // ========================================================================
    
    initSpeechRecognition() {
      // Check for Web Speech API support
      if (!('webkitSpeechRecognition' in window) && !('SpeechRecognition' in window)) {
        console.error('❌ Web Speech API not supported');
        this.showError('Voice recognition not supported in this browser. Please use Chrome, Edge, or Safari.');
        return;
      }

      // Initialize Speech Recognition
      const SpeechRecognition = window.SpeechRecognition || window.webkitSpeechRecognition;
      this.recognition = new SpeechRecognition();
      
      // Configure speech recognition
      this.recognition.continuous = true;
      this.recognition.interimResults = true;
      this.recognition.lang = this.currentLanguage;
      this.recognition.maxAlternatives = 3;

      // Speech recognition event handlers
      this.recognition.onstart = () => {
        console.log('🎤 Voice recognition started');
        this.updateStatus('Listening for voice commands...');
        this.isRecording = true;
        this.updateRecordButton();
      };

      this.recognition.onresult = (event) => {
        let finalTranscript = '';
        let interimTranscript = '';

        for (let i = event.resultIndex; i < event.results.length; i++) {
          const transcript = event.results[i][0].transcript;
          if (event.results[i].isFinal) {
            finalTranscript += transcript;
          } else {
            interimTranscript += transcript;
          }
        }

        this.updateTranscript(finalTranscript, interimTranscript);
        
        // Process final transcript for Web3 commands
        if (finalTranscript) {
          this.processVoiceCommand(finalTranscript);
        }
      };

      this.recognition.onerror = (event) => {
        console.error('🚨 Speech recognition error:', event.error);
        this.handleSpeechError(event.error);
      };

      this.recognition.onend = () => {
        console.log('🎤 Voice recognition ended');
        this.isRecording = false;
        this.updateRecordButton();
        this.updateStatus('Click microphone to start voice deployment');
      };
    }

    // ========================================================================
    // 🌊 AUDIO VISUALIZATION
    // ========================================================================
    
    async initAudioVisualization() {
      try {
        // Create waveform visualization
        this.createWaveformBars();
        
        // Start ambient animation
        this.startAmbientAnimation();
        
      } catch (error) {
        console.error('❌ Audio visualization error:', error);
      }
    }

    createWaveformBars() {
      const waveform = document.getElementById('voiceWaveform');
      waveform.innerHTML = '';
      
      // Create 64 bars for waveform
      for (let i = 0; i < 64; i++) {
        const bar = document.createElement('div');
        bar.className = 'voice-bar';
        bar.style.animationDelay = `${i * 0.05}s`;
        waveform.appendChild(bar);
        this.waveformBars.push(bar);
      }
    }

    startAmbientAnimation() {
      // Ambient waveform animation when not recording
      setInterval(() => {
        if (!this.isRecording) {
          this.waveformBars.forEach((bar, index) => {
            const height = 20 + Math.sin(Date.now() / 1000 + index * 0.1) * 15;
            bar.style.height = `${height}px`;
          });
        }
      }, 100);
    }

    async startAudioCapture() {
      try {
        this.audioStream = await navigator.mediaDevices.getUserMedia({ audio: true });
        
        // Create audio context for real-time analysis
        this.audioContext = new (window.AudioContext || window.webkitAudioContext)();
        const source = this.audioContext.createMediaStreamSource(this.audioStream);
        const analyser = this.audioContext.createAnalyser();
        
        analyser.fftSize = 128;
        source.connect(analyser);
        
        const dataArray = new Uint8Array(analyser.frequencyBinCount);
        
        // Real-time waveform visualization
        const updateWaveform = () => {
          if (this.isRecording) {
            analyser.getByteFrequencyData(dataArray);
            
            this.waveformBars.forEach((bar, index) => {
              if (index < dataArray.length) {
                const height = Math.max(20, (dataArray[index] / 255) * 120);
                bar.style.height = `${height}px`;
              }
            });
            
            requestAnimationFrame(updateWaveform);
          }
        };
        
        updateWaveform();
        
      } catch (error) {
        console.error('❌ Audio capture error:', error);
        this.showError('Microphone access required for voice deployment');
      }
    }

    stopAudioCapture() {
      if (this.audioStream) {
        this.audioStream.getTracks().forEach(track => track.stop());
        this.audioStream = null;
      }
      
      if (this.audioContext) {
        this.audioContext.close();
        this.audioContext = null;
      }
    }

    // ========================================================================
    // 🧠 VOICE COMMAND PROCESSING
    // ========================================================================
    
    async processVoiceCommand(transcript) {
      console.log('🎙️ Processing voice command:', transcript);
      
      try {
        // Show processing indicator
        this.updateStatus('🤖 AI is analyzing your voice command...');
        
        // Connect to AI Voice Canister for real processing
        if (!global.actors?.ai_canister) {
          throw new Error('AI Voice system not connected. Please connect your wallet first.');
        }
        
        // Process voice command through AI canister
        const deploymentPlan = await global.actors.ai_canister.processVoiceDeploymentCommand(
          global.state?.principal?.toString() || 'anonymous',
          this.encodeAudioData(transcript), // Convert transcript to audio data format
          this.currentLanguage,
          this.getSelectedChain()
        );
        
        if (deploymentPlan.ok) {
          console.log('✅ AI Voice processing successful:', deploymentPlan.ok);
          await this.handleDeploymentPlan(deploymentPlan.ok);
        } else {
          throw new Error(deploymentPlan.err);
        }
        
        // Parse Web3 intent from voice command (fallback)
        const intent = await this.parseWeb3Intent(transcript);
        
        if (intent.confidence > 0.7) {
          console.log('✅ High confidence Web3 intent detected:', intent);
          
          // Show parsed intent to user
          this.showParsedIntent(intent);
          
          // Generate deployment preview
          await this.generateDeploymentPreview(intent);
          
        } else {
          console.log('⚠️ Low confidence intent, asking for clarification');
          this.askForClarification(transcript);
        }
        
      } catch (error) {
        console.error('❌ Voice command processing error:', error);
        this.showError('Failed to process voice command. Please try again.');
      }
    }

    async parseWeb3Intent(transcript) {
      // Advanced NLP for Web3 command parsing
      const text = transcript.toLowerCase();
      
      let intent = {
        action: '',
        contractType: '',
        parameters: {},
        confidence: 0,
        originalText: transcript
      };

      // 🌐 DOMAIN OPERATIONS DETECTION
      if (this.isDomainCommand(text)) {
        return await this.parseDomainIntent(text, transcript);
      }

      // Contract type detection
      if (text.includes('token') && !text.includes('nft')) {
        intent.contractType = 'token';
        intent.confidence += 0.3;
      } else if (text.includes('nft') || text.includes('collection') || text.includes('collectible')) {
        intent.contractType = 'nft';
        intent.confidence += 0.3;
      } else if (text.includes('defi') || text.includes('liquidity') || text.includes('yield') || text.includes('staking')) {
        intent.contractType = 'defi';
        intent.confidence += 0.3;
      }

      // Action detection
      if (text.includes('deploy') || text.includes('create') || text.includes('launch') || text.includes('make')) {
        intent.action = 'deploy';
        intent.confidence += 0.2;
      }

      // Parameter extraction
      intent.parameters = this.extractParameters(text, intent.contractType);
      
      // Boost confidence based on parameter quality
      const paramCount = Object.keys(intent.parameters).length;
      intent.confidence += Math.min(paramCount * 0.1, 0.5);

      return intent;
    }

    // 🌐 DOMAIN COMMAND DETECTION
    isDomainCommand(text) {
      const domainKeywords = [
        'domain', 'website', 'site', 'url', 'web address',
        'register', 'buy domain', 'purchase domain', 'get domain',
        'create domain', 'setup domain', 'find domain',
        'check domain', 'search domain', 'migrate domain',
        '.com', '.org', '.net', '.btc', '.eth', '.sol', '.polygon'
      ];
      
      return domainKeywords.some(keyword => text.includes(keyword));
    }

    // 🌐 DOMAIN INTENT PARSING
    async parseDomainIntent(text, originalTranscript) {
      let intent = {
        action: 'domain',
        contractType: 'domain',
        parameters: {},
        confidence: 0.8,
        originalText: originalTranscript
      };

      // Domain action detection
      if (text.includes('register') || text.includes('buy') || text.includes('purchase') || text.includes('get')) {
        intent.action = 'register_domain';
        intent.confidence += 0.1;
      } else if (text.includes('search') || text.includes('find') || text.includes('check') || text.includes('look for')) {
        intent.action = 'search_domain';
        intent.confidence += 0.1;
      } else if (text.includes('migrate') || text.includes('transfer') || text.includes('move')) {
        intent.action = 'migrate_domain';
        intent.confidence += 0.1;
      } else if (text.includes('create') || text.includes('setup') || text.includes('make')) {
        intent.action = 'create_domain';
        intent.confidence += 0.1;
      }

      // Extract domain name
      const domainMatch = text.match(/(?:domain\s+|called\s+|named\s+|for\s+)?([a-zA-Z0-9-]+)\.([a-zA-Z]{2,})/);
      if (domainMatch) {
        intent.parameters.domainName = domainMatch[1];
        intent.parameters.tld = domainMatch[2];
        intent.parameters.fullDomain = `${domainMatch[1]}.${domainMatch[2]}`;
        intent.confidence += 0.15;
      } else {
        // Extract domain name without TLD
        const nameMatch = text.match(/(?:domain\s+|called\s+|named\s+|for\s+)([a-zA-Z0-9-]+)/);
        if (nameMatch) {
          intent.parameters.domainName = nameMatch[1];
        }
      }

      // Extract TLD preferences
      const tldMatches = text.match(/\.(com|org|net|edu|gov|btc|eth|sol|polygon|matic|avax|dot|ada|near|icp|atom)/g);
      if (tldMatches) {
        intent.parameters.preferredTlds = tldMatches.map(tld => tld.substring(1));
        intent.confidence += 0.1;
      }

      // Price detection
      const priceMatch = text.match(/(?:under|less than|maximum|max|budget)\s*\$?(\d+(?:\.\d+)?)/);
      if (priceMatch) {
        intent.parameters.maxPrice = parseFloat(priceMatch[1]);
        intent.confidence += 0.05;
      }

      // Payment method detection
      const paymentMethods = ['bitcoin', 'btc', 'ethereum', 'eth', 'poly', 'usdc', 'ckbtc', 'cketh', 'ckusdc'];
      for (const method of paymentMethods) {
        if (text.includes(method)) {
          intent.parameters.paymentMethod = method.toUpperCase();
          intent.confidence += 0.05;
          break;
        }
      }

      return intent;
    }

    extractParameters(text, contractType) {
      const params = {};
      
      // Common parameter patterns
      const nameMatch = text.match(/called?\s+([a-zA-Z0-9\s]+?)(?:\s+with|\s+on|\s+$)/);
      if (nameMatch) {
        params.name = nameMatch[1].trim();
      }

      const supplyMatch = text.match(/(\d+(?:,\d+)*(?:\.\d+)?)\s*(?:million|billion|thousand)?\s*(?:total\s*)?supply/);
      if (supplyMatch) {
        let supply = parseFloat(supplyMatch[1].replace(/,/g, ''));
        if (text.includes('million')) supply *= 1000000;
        if (text.includes('billion')) supply *= 1000000000;
        if (text.includes('thousand')) supply *= 1000;
        params.supply = supply.toString();
      }

      // Chain detection - Universal multi-chain support (30+ blockchains)
      const chains = [
        'ethereum', 'eth',
        'polygon', 'matic', 
        'binance', 'bsc', 'bnb',
        'avalanche', 'avax',
        'arbitrum', 'arb',
        'optimism', 'op',
        'base',
        'fantom', 'ftm',
        'solana', 'sol',
        'cardano', 'ada',
        'internet computer', 'ic', 'icp',
        'near', 'near protocol',
        'cosmos', 'atom',
        'polkadot', 'dot',
        'sui',
        'aptos', 'apt',
        'starknet', 'stark',
        'hedera', 'hbar',
        'bitcoin', 'btc', 'bitcoin runes', 'runes',
        'lightning', 'lightning network',
        'liquid', 'liquid bitcoin',
        'rsk', 'rootstock',
        'stacks', 'stx',
        'sei',
        'celestia', 'tia',
        'dymension', 'dym',
        'injective', 'inj',
        'osmosis', 'osmo',
        'juno',
        'kava',
        'secret network', 'secret', 'scrt',
        'akash', 'akt',
        'terra', 'luna',
        'cronos', 'cro'
      ];
      
      for (const chain of chains) {
        if (text.toLowerCase().includes(chain.toLowerCase())) {
          // Normalize chain names
          if (['eth', 'ethereum'].includes(chain.toLowerCase())) params.chain = 'ethereum';
          else if (['matic', 'polygon'].includes(chain.toLowerCase())) params.chain = 'polygon';
          else if (['bsc', 'bnb', 'binance'].includes(chain.toLowerCase())) params.chain = 'binance';
          else if (['avax', 'avalanche'].includes(chain.toLowerCase())) params.chain = 'avalanche';
          else if (['arb', 'arbitrum'].includes(chain.toLowerCase())) params.chain = 'arbitrum';
          else if (['op', 'optimism'].includes(chain.toLowerCase())) params.chain = 'optimism';
          else if (['ftm', 'fantom'].includes(chain.toLowerCase())) params.chain = 'fantom';
          else if (['sol', 'solana'].includes(chain.toLowerCase())) params.chain = 'solana';
          else if (['ada', 'cardano'].includes(chain.toLowerCase())) params.chain = 'cardano';
          else if (['ic', 'icp', 'internet computer'].includes(chain.toLowerCase())) params.chain = 'ic';
          else if (['near', 'near protocol'].includes(chain.toLowerCase())) params.chain = 'near';
          else if (['atom', 'cosmos'].includes(chain.toLowerCase())) params.chain = 'cosmos';
          else if (['dot', 'polkadot'].includes(chain.toLowerCase())) params.chain = 'polkadot';
          else if (['apt', 'aptos'].includes(chain.toLowerCase())) params.chain = 'aptos';
          else if (['stark', 'starknet'].includes(chain.toLowerCase())) params.chain = 'starknet';
          else if (['hbar', 'hedera'].includes(chain.toLowerCase())) params.chain = 'hedera';
          else if (['btc', 'bitcoin', 'bitcoin runes', 'runes'].includes(chain.toLowerCase())) params.chain = 'bitcoin';
          else if (['lightning', 'lightning network'].includes(chain.toLowerCase())) params.chain = 'lightning';
          else if (['liquid', 'liquid bitcoin'].includes(chain.toLowerCase())) params.chain = 'liquid';
          else if (['rsk', 'rootstock'].includes(chain.toLowerCase())) params.chain = 'rsk';
          else if (['stx', 'stacks'].includes(chain.toLowerCase())) params.chain = 'stacks';
          else if (['tia', 'celestia'].includes(chain.toLowerCase())) params.chain = 'celestia';
          else if (['dym', 'dymension'].includes(chain.toLowerCase())) params.chain = 'dymension';
          else if (['inj', 'injective'].includes(chain.toLowerCase())) params.chain = 'injective';
          else if (['osmo', 'osmosis'].includes(chain.toLowerCase())) params.chain = 'osmosis';
          else if (['scrt', 'secret', 'secret network'].includes(chain.toLowerCase())) params.chain = 'secret';
          else if (['akt', 'akash'].includes(chain.toLowerCase())) params.chain = 'akash';
          else if (['luna', 'terra'].includes(chain.toLowerCase())) params.chain = 'terra';
          else if (['cro', 'cronos'].includes(chain.toLowerCase())) params.chain = 'cronos';
          else params.chain = chain.toLowerCase();
          break;
        }
      }

      // Contract-specific parameters
      if (contractType === 'nft') {
        const itemsMatch = text.match(/(\d+(?:,\d+)*)\s*(?:items?|pieces?|nfts?)/);
        if (itemsMatch) {
          params.totalItems = itemsMatch[1].replace(/,/g, '');
        }
      }

      if (contractType === 'defi') {
        const apyMatch = text.match(/(\d+(?:\.\d+)?)\s*%?\s*apy/);
        if (apyMatch) {
          params.apy = apyMatch[1];
        }
      }

      return params;
    }

    // ========================================================================
    // 💰 PAYMENT PROCESSING
    // ========================================================================
    
    async initPaymentSystem() {
      console.log('💰 Initializing payment system...');
      
      // Update payment amounts based on current prices
      await this.updatePaymentAmounts();
      
      // Setup payment event listeners
      this.setupPaymentEventListeners();
    }

    async updatePaymentAmounts() {
      try {
        // In a real implementation, fetch current token prices
        // For now, using mock prices from config
        
        for (const [token, config] of Object.entries(this.paymentMethods)) {
          const element = document.getElementById(`${token.toLowerCase()}Amount`);
          if (element) {
            const amount = (this.currentPrice / config.price).toFixed(config.decimals === 6 ? 2 : 6);
            element.textContent = `${amount} ${config.symbol}`;
          }
        }
      } catch (error) {
        console.error('❌ Payment amount update error:', error);
      }
    }

    setupPaymentEventListeners() {
      // Payment method selection
      document.querySelectorAll('input[name="paymentMethod"]').forEach(radio => {
        radio.addEventListener('change', (e) => {
          this.updatePaymentAmounts();
        });
      });
    }

    async processVoicePayment() {

    
    // ========================================================================
    // 🧠 VOICE COMMAND PROCESSING 
    // ========================================================================
    
    async processVoiceCommand(transcript) {
      console.log('🎙️ Processing voice command:', transcript);
      
      try {
        // Show processing indicator
        this.updateStatus('🤖 AI is analyzing your voice command...');
        
        // Use Voice Deploy Service for AI processing
        const result = await VoiceDeployService.processVoiceDeploymentCommand(transcript, this.currentLanguage);
        
        if (result.success) {
          console.log('✅ Voice processing successful:', result.plan);
          await this.handleDeploymentPlan(result.plan);
        } else {
          // Fallback to local parsing
          console.log('⚠️ AI processing failed, using fallback:', result.error);
          const intent = await this.parseWeb3Intent(transcript);
          this.displayParsedIntent(intent);
        }
        
      } catch (error) {
        console.error('❌ Voice command processing failed:', error);
        this.showError('Voice processing failed: ' + error.message);
      }
    }
    
    async handleDeploymentPlan(plan) {
      console.log('🎯 Handling deployment plan:', plan);
      
      // Display deployment plan to user  
      this.showDeploymentPlan(plan);
    }
    
    showDeploymentPlan(plan) {
      const transcript = document.getElementById('voiceTranscript');
      transcript.innerHTML = `
        <div class="deployment-plan">
          <h3>🤖 AI Deployment Plan Generated</h3>
          <div class="plan-details">
            <p><strong>Contract Type:</strong> ${plan.targetChain} Smart Contract</p>
            <p><strong>Estimated Cost:</strong> $${plan.estimatedCost}</p>
            <p><strong>Gas Estimate:</strong> ${plan.estimatedGas} units</p>
            <p><strong>Deploy Time:</strong> ~${plan.timeEstimate} minutes</p>
            <p><strong>Security Score:</strong> ${plan.securityAnalysis?.score || 'Analyzing...'}</p>
          </div>
          <div class="generated-code">
            <h4>Generated Smart Contract:</h4>
            <pre class="code-preview">${plan.contractCode.substring(0, 200)}...</pre>
          </div>
          <div class="plan-actions">
            <button class="btn primary" onclick="VoiceDeploySystem.executeDeployment('${plan.planId}')">
              ✅ Approve & Deploy
            </button>
            <button class="btn secondary" onclick="VoiceDeploySystem.startNewDeployment()">
              🎤 Try Different Command
            </button>
          </div>
        </div>
      `;
    }
    
    async executeDeployment(planId) {
      try {
        this.updateStatus('🚀 Deploying smart contract to blockchain...');
        
        // Use Voice Deploy Service for deployment
        const deployResult = await VoiceDeployService.executeVoiceDeployment(
          planId,
          this.getSelectedPaymentMethod(),
          global.state?.principal?.toString()
        );
        
        if (deployResult.success) {
          this.showDeploymentSuccess(deployResult);
        } else {
          throw new Error(deployResult.error);
        }
        
      } catch (error) {
        console.error('❌ Deployment failed:', error);
        this.showError('Deployment failed: ' + error.message);
      }
    }
    
    showDeploymentSuccess(result) {
      const transcript = document.getElementById('voiceTranscript');
      transcript.innerHTML = `
        <div class="deployment-success">
          <div class="success-details">
            <p><strong>Contract Address:</strong> 
              <code>${result.contractAddress}</code>
              <button onclick="navigator.clipboard.writeText('${result.contractAddress}')">📋</button>
            </p>
            <p><strong>Transaction Hash:</strong> 
              <code>${result.transactionHash}</code>
            </p>
            <p><strong>Blockchain:</strong> ${result.blockchain}</p>
            <p><strong>Gas Used:</strong> ${result.gasUsed} units</p>
          </div>
          <div class="success-actions">
            <a href="${result.explorerUrl}" target="_blank" class="btn primary">
              🔍 View on Explorer
            </a>
            <button class="btn secondary" onclick="VoiceDeploySystem.startNewDeployment()">
              🎤 Deploy Another Contract
            </button>
          </div>
        </div>
      `;
      
      // Stop recording and reset
      this.stopRecording();
      this.updateStatus('✅ Deployment complete! Ready for next voice command.');
    }
    
    // ========================================================================
    // 💰 PAYMENT PROCESSING (Enhanced)
    // ========================================================================
    
    async processVoicePayment() {
      const confirmBtn = document.getElementById('confirmPaymentBtn');
      const selectedPayment = document.querySelector('input[name="paymentMethod"]:checked');
      
        this.showError('Please select a payment method');
        return;
      }

      try {
        confirmBtn.disabled = true;
        confirmBtn.textContent = 'Processing Payment...';
        
        // Use Voice Deploy Service for payment processing
        const paymentResult = await VoiceDeployService.processVoicePayment(
          this.currentService,
          selectedPayment.value,
          this.currentPrice
        );
        
        if (paymentResult.success) {
          // Close payment modal
          this.closePaymentModal();
          
          // Show success message
          this.showSuccessMessage('Payment successful! Voice Deploy is now active!');
          
          // Update UI
          this.updateUIForActiveService();
          
          // Auto-start voice recording
          setTimeout(() => {
            this.startRecording();
            this.updateStatus('Voice Deploy activated! Start speaking your deployment commands...');
          }, 2000);
          
        } else {
          throw new Error(paymentResult.error || 'Payment failed');
        }
        
      } catch (error) {
        console.error('Payment failed:', error);
        this.showError('Payment failed: ' + error.message);
        
        confirmBtn.disabled = false;
        confirmBtn.textContent = 'Activate Voice Deploy';
      }
    }
    
    updateUIForActiveService() {
      const activation = VoiceDeployService.getActiveVoiceService();
      
      const serviceNames = {
        'voice-token': 'Voice Token Deploy',
        'voice-nft': 'Voice NFT Deploy', 
        'voice-defi': 'Voice DeFi Deploy',
        'premium-voice': 'Premium Voice AI'
      };
      
      const statusElement = document.getElementById('voiceStatus');
      statusElement.innerHTML = `
        <div class="service-active">
          ✅ <strong>${serviceNames[activation.service]}</strong> Active
          <br><small>Ready for voice commands</small>
        </div>
      `;
      
      // Update pricing cards
      const serviceCard = document.querySelector(`[data-service="${activation.service}"]`);
      if (serviceCard) {
        const button = serviceCard.querySelector('.voice-deploy-button');
        button.textContent = '✅ Active';
        button.disabled = true;
        button.style.background = '#4CAF50';
      }
    }
    
    getSelectedPaymentMethod() {
      const selectedPayment = document.querySelector('input[name="paymentMethod"]:checked');
      return selectedPayment ? selectedPayment.value : 'POLY';
    }
    
    startNewDeployment() {
      // Reset transcript
      const transcript = document.getElementById('voiceTranscript');
      transcript.innerHTML = `
        Your voice commands will appear here...
        
        <p><strong>Try saying:</strong></p>
        <p>• \"Deploy a token called SuperCoin with 1 million supply on Ethereum\"</p>
        <p>• \"Create an NFT collection with 10,000 items called CoolApes on Polygon\"</p>
        <p>• \"Launch a DeFi protocol with liquidity pools on Arbitrum\"</p>
        <p>• \"Deploy governance token on Optimism with 5 million supply\"</p>
        <p>• \"Create NFT marketplace on Base blockchain\"</p>
        <p>• \"Launch yield farming protocol on Fantom\"</p>
        <p>• \"Deploy Solana token with automatic burns\"</p>
        <p>• \"Create IC canister with token functionality\"</p>
        <p>• \"Deploy Sui Move contract with 2 million tokens\"</p>
        <p>• \"Launch Aptos token with staking rewards\"</p>
        <p>• \"Create Starknet zk-rollup contract\"</p>
        <p>• \"Deploy Hedera token with consensus service\"</p>
        <p>• \"Launch Bitcoin Runes token with ordinals\"</p>
        <p>• \"Create Lightning Network payment channel\"</p>
        <p>• \"Deploy Sei DeFi protocol with native yield\"</p>
        <p>• \"Launch Celestia modular token with data availability\"</p>
        <p>• \"Create Dymension RollApp with custom logic\"</p>
        <p>• \"Deploy Injective perpetuals contract\"</p>
        <p>• \"Launch Osmosis AMM pool with OSMO rewards\"</p>
        <p>• \"Create Secret Network privacy token\"</p>
      `;
      
      // Start recording
      this.startRecording();
    }
      const confirmBtn = document.getElementById('confirmPaymentBtn');
      const selectedPayment = document.querySelector('input[name="paymentMethod"]:checked');
      
      if (!selectedPayment) {
        this.showError('Please select a payment method');
        return;
      }

      try {
        confirmBtn.disabled = true;
        confirmBtn.textContent = 'Processing Payment...';
        
        // Ensure wallet is connected
        if (!global.actors || !global.state || !global.state.principal) {
          throw new Error('Please connect your wallet first');
        }
        
        const paymentMethod = selectedPayment.value;
        const paymentInfo = this.paymentMethods[paymentMethod];
        const usdAmount = this.currentPrice;
        const tokenAmount = this.calculateTokenAmount(usdAmount, paymentInfo.price, paymentInfo.decimals);
        
        console.log('Processing payment:', {
          method: paymentMethod,
          usdAmount: usdAmount,
          tokenAmount: tokenAmount.toString(),
          service: this.currentService
        });
        
        // Process payment through appropriate ledger
        const paymentResult = await this.executePayment(paymentMethod, tokenAmount);
        
        if (paymentResult.success) {
          // Payment successful - activate voice deploy service
          await this.activateVoiceService(this.currentService, paymentResult.transactionId);
          
          // Close payment modal
          this.closePaymentModal();
          
          // Show success message
          this.showSuccessMessage('Payment successful! Voice Deploy is now active!');
          
          // Auto-start voice recording
          setTimeout(() => {
            this.startRecording();
            this.updateStatus('Voice Deploy activated! Start speaking your deployment commands...');
          }, 2000);
          
        } else {
          throw new Error(paymentResult.error || 'Payment failed');
        }
        
      } catch (error) {
        console.error('Payment failed:', error);
        this.showError('Payment failed: ' + error.message);
        
        confirmBtn.disabled = false;
        confirmBtn.textContent = 'Activate Voice Deploy';
      }
    }
        confirmBtn.textContent = 'Processing Payment...';

        // Connect wallet if not connected
        if (!global.state?.principal) {
          await global.WalletService.connectWallet();
        }

        const paymentToken = selectedPayment.value;
        const tokenConfig = this.paymentMethods[paymentToken];
        const amount = this.currentPrice / tokenConfig.price;

        console.log(`💰 Processing payment: ${amount} ${paymentToken} for ${this.currentService}`);

        // Process payment through wallet service
        const paymentResult = await this.processTokenPayment(paymentToken, amount);
        
        if (paymentResult.success) {
          console.log('✅ Payment successful!');
          
          // Activate voice deploy service
          await this.activateVoiceService(this.currentService, paymentResult.transactionId);
          
          this.closePaymentModal();
          this.showSuccessMessage('Voice Deploy activated! Start speaking your commands.');
          
        } else {
          throw new Error(paymentResult.error || 'Payment failed');
        }

      } catch (error) {
        console.error('❌ Payment error:', error);
        this.showError(`Payment failed: ${error.message}`);
      } finally {
        confirmBtn.disabled = false;
        confirmBtn.textContent = 'Activate Voice Deploy';
      }
    }

    async processTokenPayment(token, amount) {
      try {
        // Mock payment processing - integrate with actual wallet service
        console.log(`Processing ${amount} ${token} payment...`);
        
        // Simulate payment delay
        await new Promise(resolve => setTimeout(resolve, 2000));
        
        return {
          success: true,
          transactionId: `voice_deploy_${Date.now()}`,
          amount: amount,
          token: token
        };
        
      } catch (error) {
        return {
          success: false,
          error: error.message
        };
      }
    }

    async activateVoiceService(service, transactionId) {
      console.log(`🎤 Activating voice service: ${service}`);
      
      // Store service activation
      global.sessionStorage.setItem('voiceServiceActive', JSON.stringify({
        service: service,
        transactionId: transactionId,
        activatedAt: Date.now()
      }));
      
      // Enable voice recording
      this.enableVoiceRecording();
    }

    enableVoiceRecording() {
      const recordButton = document.getElementById('recordButton');
      recordButton.style.display = 'block';
      
      this.updateStatus('🎉 Voice Deploy activated! Click microphone to start.');
    }

    // ========================================================================
    // 🎯 EVENT HANDLERS
    // ========================================================================
    
    setupEventListeners() {
      // Record button
      const recordButton = document.getElementById('recordButton');
      recordButton.addEventListener('click', () => this.toggleRecording());

      // Service selection buttons
      document.querySelectorAll('.voice-deploy-button').forEach(button => {
        button.addEventListener('click', (e) => {
          e.preventDefault();
          const card = e.target.closest('.voice-pricing-card');
          const service = card.dataset.service;
          const price = parseInt(e.target.textContent.match(/\$(\d+)/)?.[1] || '0');
          this.selectVoiceService(service, price);
        });
      });
    }

    async toggleRecording() {
      if (this.isRecording) {
        this.stopRecording();
      } else {
        await this.startRecording();
      }
    }

    async startRecording() {
      try {
        // Check if service is activated
        const serviceData = JSON.parse(global.sessionStorage.getItem('voiceServiceActive') || '{}');
        if (!serviceData.service) {
          this.showError('Please purchase a Voice Deploy service first');
          return;
        }

        console.log('🎤 Starting voice recording...');
        
        // Start audio capture
        await this.startAudioCapture();
        
        // Start speech recognition
        this.recognition.start();
        
      } catch (error) {
        console.error('❌ Recording start error:', error);
        this.showError('Failed to start recording. Please check microphone permissions.');
      }
    }

    stopRecording() {
      console.log('🛑 Stopping voice recording...');
      
      if (this.recognition) {
        this.recognition.stop();
      }
      
      this.stopAudioCapture();
    }

    // ========================================================================
    // 🎨 UI UPDATES
    // ========================================================================
    
    updateRecordButton() {
      const button = document.getElementById('recordButton');
      if (this.isRecording) {
        button.textContent = '⏹️';
        button.classList.add('recording');
      } else {
        button.textContent = '🎤';
        button.classList.remove('recording');
      }
    }

    updateStatus(message) {
      const status = document.getElementById('voiceStatus');
      if (status) {
        status.textContent = message;
      }
    }

    updateTranscript(finalText, interimText) {
      const transcript = document.getElementById('voiceTranscript');
      if (transcript) {
        transcript.innerHTML = `
          <div class="final-transcript">${finalText}</div>
          <div class="interim-transcript" style="color: rgba(255,255,255,0.6); font-style: italic;">${interimText}</div>
        `;
      }
    }

    showParsedIntent(intent) {
      const transcript = document.getElementById('voiceTranscript');
      if (transcript) {
        if (intent.contractType === 'domain') {
          this.showDomainIntent(intent);
        } else {
          transcript.innerHTML = `
            <div class="parsed-intent">
              <h4>🧠 AI Parsed Intent:</h4>
              <p><strong>Action:</strong> ${intent.action}</p>
              <p><strong>Type:</strong> ${intent.contractType}</p>
              <p><strong>Confidence:</strong> ${(intent.confidence * 100).toFixed(1)}%</p>
              <div class="parameters">
                <h5>Parameters:</h5>
                ${Object.entries(intent.parameters).map(([key, value]) => 
                  `<div>• ${key}: ${value}</div>`
                ).join('')}
              </div>
            </div>
          `;
        }
      }
    }

    // 🌐 DOMAIN-SPECIFIC INTENT DISPLAY
    showDomainIntent(intent) {
      const transcript = document.getElementById('voiceTranscript');
      const { parameters } = intent;
      
      let actionIcon = '🌐';
      let actionText = 'Domain Operation';
      
      switch (intent.action) {
        case 'register_domain':
          actionIcon = '📝';
          actionText = 'Register Domain';
          break;
        case 'search_domain':
          actionIcon = '🔍';
          actionText = 'Search Domains';
          break;
        case 'migrate_domain':
          actionIcon = '🔄';
          actionText = 'Migrate Domain';
          break;
        case 'create_domain':
          actionIcon = '✨';
          actionText = 'Create Domain';
          break;
      }

      transcript.innerHTML = `
        <div class="domain-intent">
          <h4>${actionIcon} AI Detected: ${actionText}</h4>
          <div class="domain-details">
            <p><strong>Confidence:</strong> ${(intent.confidence * 100).toFixed(1)}%</p>
            ${parameters.fullDomain ? `<p><strong>Domain:</strong> ${parameters.fullDomain}</p>` : ''}
            ${parameters.domainName && !parameters.fullDomain ? `<p><strong>Name:</strong> ${parameters.domainName}</p>` : ''}
            ${parameters.preferredTlds ? `<p><strong>TLD Options:</strong> ${parameters.preferredTlds.map(tld => '.' + tld).join(', ')}</p>` : ''}
            ${parameters.maxPrice ? `<p><strong>Max Budget:</strong> $${parameters.maxPrice}</p>` : ''}
            ${parameters.paymentMethod ? `<p><strong>Payment:</strong> ${parameters.paymentMethod}</p>` : ''}
          </div>
          
          <div class="domain-actions">
            ${this.generateDomainActions(intent)}
          </div>
        </div>
      `;

      // Process domain request
      this.processDomainRequest(intent);
    }

    // 🌐 GENERATE DOMAIN ACTION BUTTONS
    generateDomainActions(intent) {
      const { parameters } = intent;
      
      switch (intent.action) {
        case 'search_domain':
          return `
            <button class="btn primary" onclick="VoiceDeploySystem.searchDomains('${parameters.domainName || ''}', ${JSON.stringify(parameters.preferredTlds || [])})">
              🔍 Search Available Domains
            </button>
            <button class="btn secondary" onclick="VoiceDeploySystem.openUniversalCreator()">
              🚀 Open Universal Creator
            </button>
          `;
          
        case 'register_domain':
          return `
            <button class="btn primary" onclick="VoiceDeploySystem.registerDomain('${parameters.fullDomain || parameters.domainName}', '${parameters.paymentMethod || 'POLY'}')">
              📝 Register ${parameters.fullDomain || parameters.domainName}
            </button>
            <button class="btn secondary" onclick="VoiceDeploySystem.checkDomainPrice('${parameters.fullDomain || parameters.domainName}')">
              💰 Check Price
            </button>
          `;
          
        case 'migrate_domain':
          return `
            <button class="btn primary" onclick="VoiceDeploySystem.startDomainMigration('${parameters.fullDomain || parameters.domainName}')">
              🔄 Start Migration
            </button>
            <button class="btn secondary" onclick="VoiceDeploySystem.checkMigrationStatus('${parameters.fullDomain || parameters.domainName}')">
              📊 Check Status
            </button>
          `;
          
        default:
          return `
            <button class="btn primary" onclick="VoiceDeploySystem.openUniversalCreator()">
              🚀 Universal Domain Creator
            </button>
            <button class="btn secondary" onclick="VoiceDeploySystem.openDomainManagement()">
              📊 Domain Management
            </button>
          `;
      }
    }

    // 🌐 PROCESS DOMAIN REQUEST
    async processDomainRequest(intent) {
      const { action, parameters } = intent;
      
      try {
        this.updateStatus('🌐 Processing domain request...');
        
        switch (action) {
          case 'search_domain':
            await this.performDomainSearch(parameters);
            break;
          case 'register_domain':
            await this.performDomainRegistration(parameters);
            break;
          case 'migrate_domain':
            await this.performDomainMigration(parameters);
            break;
          default:
            this.updateStatus('✅ Domain options ready!');
        }
      } catch (error) {
        console.error('❌ Domain processing error:', error);
        this.showError('Domain processing failed: ' + error.message);
      }
    }

    // 🔍 PERFORM DOMAIN SEARCH
    async performDomainSearch(parameters) {
      // Simulate domain availability check
      await new Promise(resolve => setTimeout(resolve, 1500));
      
      const searchResults = this.generateDomainSuggestions(parameters);
      this.displayDomainResults(searchResults);
    }

    // 📝 PERFORM DOMAIN REGISTRATION
    async performDomainRegistration(parameters) {
      if (parameters.fullDomain) {
        // Check domain availability first
        this.updateStatus(`🔍 Checking availability of ${parameters.fullDomain}...`);
        await new Promise(resolve => setTimeout(resolve, 1000));
        
        // Simulate availability check
        const isAvailable = Math.random() > 0.3; // 70% chance available
        
        if (isAvailable) {
          this.updateStatus(`✅ ${parameters.fullDomain} is available!`);
          this.showDomainPurchaseOptions(parameters);
        } else {
          this.updateStatus(`❌ ${parameters.fullDomain} is not available.`);
          const alternatives = this.generateDomainAlternatives(parameters.domainName, parameters.tld);
          this.displayDomainResults(alternatives);
        }
      } else {
        this.performDomainSearch(parameters);
      }
    }

    // 🔄 PERFORM DOMAIN MIGRATION
    async performDomainMigration(parameters) {
      if (parameters.fullDomain) {
        this.updateStatus(`🔄 Initiating migration for ${parameters.fullDomain}...`);
        
        // Open migration interface
        setTimeout(() => {
          window.location.href = `/domains/migration-status.html?domain=${encodeURIComponent(parameters.fullDomain)}`;
        }, 2000);
      } else {
        this.updateStatus('⚠️ Please specify the full domain name for migration.');
      }
    }

    // 💡 GENERATE DOMAIN SUGGESTIONS
    generateDomainSuggestions(parameters) {
      const baseName = parameters.domainName || 'mysite';
      const tlds = parameters.preferredTlds || ['com', 'org', 'net', 'btc', 'eth'];
      
      const suggestions = [];
      
      tlds.forEach(tld => {
        suggestions.push({
          domain: `${baseName}.${tld}`,
          available: Math.random() > 0.4,
          price: this.generateDomainPrice(tld),
          type: this.getDomainType(tld)
        });
        
        // Add variations
        suggestions.push({
          domain: `${baseName}web.${tld}`,
          available: Math.random() > 0.3,
          price: this.generateDomainPrice(tld),
          type: this.getDomainType(tld)
        });
      });
      
      return suggestions.filter(s => s.available).slice(0, 8);
    }

    // 🎯 GENERATE DOMAIN ALTERNATIVES
    generateDomainAlternatives(baseName, tld) {
      const alternatives = [
        `${baseName}web.${tld}`,
        `${baseName}site.${tld}`,
        `${baseName}app.${tld}`,
        `${baseName}pro.${tld}`,
        `get${baseName}.${tld}`,
        `${baseName}hq.${tld}`
      ];
      
      return alternatives.map(domain => ({
        domain,
        available: true,
        price: this.generateDomainPrice(tld),
        type: this.getDomainType(tld)
      }));
    }

    // 💰 GENERATE DOMAIN PRICE
    generateDomainPrice(tld) {
      const basePrices = {
        'com': 12, 'org': 14, 'net': 13, 'edu': 20, 'gov': 25,
        'btc': 50, 'eth': 45, 'sol': 35, 'polygon': 30, 'matic': 30,
        'avax': 40, 'dot': 38, 'ada': 32, 'near': 28, 'icp': 42,
        'atom': 36
      };
      
      return basePrices[tld] || 15;
    }

    // 🏷️ GET DOMAIN TYPE
    getDomainType(tld) {
      const cryptoTlds = ['btc', 'eth', 'sol', 'polygon', 'matic', 'avax', 'dot', 'ada', 'near', 'icp', 'atom'];
      return cryptoTlds.includes(tld) ? 'crypto' : 'traditional';
    }

    // 📊 DISPLAY DOMAIN RESULTS
    displayDomainResults(results) {
      const transcript = document.getElementById('voiceTranscript');
      
      transcript.innerHTML = `
        <div class="domain-results">
          <h4>🔍 Available Domains Found</h4>
          <div class="results-grid">
            ${results.map(result => `
              <div class="domain-result-card ${result.type}">
                <div class="domain-name">${result.domain}</div>
                <div class="domain-price">$${result.price}/year</div>
                <div class="domain-type">${result.type}</div>
                <button class="btn small" onclick="VoiceDeploySystem.registerDomain('${result.domain}', 'POLY')">
                  Register Now
                </button>
              </div>
            `).join('')}
          </div>
          <div class="results-actions">
            <button class="btn primary" onclick="VoiceDeploySystem.openUniversalCreator()">
              🚀 Advanced Search
            </button>
            <button class="btn secondary" onclick="VoiceDeploySystem.startNewSearch()">
              🔍 New Search
            </button>
          </div>
        </div>
      `;
    }

    // 💳 SHOW DOMAIN PURCHASE OPTIONS
    showDomainPurchaseOptions(parameters) {
      const domain = parameters.fullDomain;
      const price = this.generateDomainPrice(parameters.tld);
      
      const transcript = document.getElementById('voiceTranscript');
      transcript.innerHTML = `
        <div class="domain-purchase">
          <h4>💰 Ready to Purchase: ${domain}</h4>
          <div class="purchase-details">
            <div class="price-display">$${price}/year</div>
            <div class="payment-options">
              <h5>Payment Methods:</h5>
              <div class="payment-grid">
                ${Object.entries(this.paymentMethods).map(([symbol, info]) => `
                  <button class="payment-method" onclick="VoiceDeploySystem.purchaseDomain('${domain}', '${symbol}')">
                    ${symbol} (${(price / info.price).toFixed(6)})
                  </button>
                `).join('')}
              </div>
            </div>
          </div>
          <div class="purchase-actions">
            <button class="btn primary large" onclick="VoiceDeploySystem.purchaseDomain('${domain}', 'POLY')">
              🚀 Purchase ${domain}
            </button>
            <button class="btn secondary" onclick="VoiceDeploySystem.openUniversalCreator()">
              🔧 Customize Setup
            </button>
          </div>
        </div>
      `;
    }

    // Static methods for global access
    static searchDomains(name, tlds) {
      window.voiceDeployInstance.performDomainSearch({ domainName: name, preferredTlds: tlds });
    }

    static registerDomain(domain, paymentMethod) {
      window.location.href = `/domains/universal-domain-creator.html?domain=${encodeURIComponent(domain)}&payment=${paymentMethod}`;
    }

    static startDomainMigration(domain) {
      window.location.href = `/domains/migration-status.html?domain=${encodeURIComponent(domain)}`;
    }

    static checkDomainPrice(domain) {
      alert(`Checking price for ${domain}...`);
    }

    static checkMigrationStatus(domain) {
      window.location.href = `/domains/migration-status.html?domain=${encodeURIComponent(domain)}`;
    }

    static openUniversalCreator() {
      window.location.href = '/domains/universal-domain-creator.html';
    }

    static openDomainManagement() {
      window.location.href = '/domains/domain-management.html';
    }

    static purchaseDomain(domain, paymentMethod) {
      window.location.href = `/domains/universal-domain-creator.html?domain=${encodeURIComponent(domain)}&payment=${paymentMethod}&action=purchase`;
    }

    static startNewSearch() {
      if (window.voiceDeployInstance) {
        window.voiceDeployInstance.startRecording();
      }
    }

    async generateDeploymentPreview(intent) {
      this.updateStatus('🤖 AI is generating your smart contract...');
      
      // Simulate AI processing
      await new Promise(resolve => setTimeout(resolve, 3000));
      
      this.updateStatus('✅ Smart contract ready for deployment!');
    }

    askForClarification(transcript) {
      this.updateStatus('🤔 Could you be more specific? Try: "Deploy a token called MyToken with 1M supply on Ethereum"');
    }

    handleSpeechError(error) {
      let message = 'Speech recognition error';
      
      switch (error) {
        case 'no-speech':
          message = 'No speech detected. Please try again.';
          break;
        case 'audio-capture':
          message = 'Microphone not accessible. Please check permissions.';
          break;
        case 'not-allowed':
          message = 'Microphone permission denied. Please allow microphone access.';
          break;
        case 'network':
          message = 'Network error. Please check your connection.';
          break;
        default:
          message = `Speech recognition error: ${error}`;
      }
      
      this.showError(message);
    }

    showError(message) {
      console.error('❌', message);
      // You could implement a toast notification system here
      alert(message);
    }

    showSuccessMessage(message) {
      console.log('✅', message);
      // You could implement a toast notification system here
      alert(message);
    }

    // Payment Modal Functions
    selectVoiceService(service, price) {
      this.currentService = service;
      this.currentPrice = price;
      
      // Update modal content
      const serviceNames = {
        'voice-token': 'Voice Token Deploy',
        'voice-nft': 'Voice NFT Deploy', 
        'voice-defi': 'Voice DeFi Deploy',
        'premium-voice': 'Premium Voice AI'
      };
      
      const serviceIcons = {
        'voice-token': '🪙',
        'voice-nft': '🖼️',
        'voice-defi': '⚡',
        'premium-voice': '🤖'
      };
      
      document.getElementById('paymentServiceIcon').textContent = serviceIcons[service];
      document.getElementById('paymentServiceName').textContent = serviceNames[service];
      document.getElementById('paymentAmount').textContent = `$${price} USD`;
      
      // Update payment amounts
      this.updatePaymentAmounts();
      
      // Show payment modal
      document.getElementById('paymentModal').classList.remove('hidden');
    }

    closePaymentModal() {
      document.getElementById('paymentModal').classList.add('hidden');
    }
  }

  // ============================================================================
  // 🚀 INITIALIZATION
  // ============================================================================
  
  // Initialize Voice Deploy System when DOM is loaded
  document.addEventListener('DOMContentLoaded', () => {
    console.log('🎙️ Initializing Voice Deploy System...');
    global.VoiceDeploySystem = new VoiceDeploySystem();
  });

  // Global functions for HTML onclick handlers
  global.selectVoiceService = (service, price) => {
    if (global.VoiceDeploySystem) {
      global.VoiceDeploySystem.selectVoiceService(service, price);
    }
  };

  global.closePaymentModal = () => {
    if (global.VoiceDeploySystem) {
      global.VoiceDeploySystem.closePaymentModal();
    }
  };

  global.processVoicePayment = () => {
    if (global.VoiceDeploySystem) {
      global.VoiceDeploySystem.processVoicePayment();
    }
  };

})(window);

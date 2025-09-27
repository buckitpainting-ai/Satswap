// 📱 MOBILE APP VOICE DOMAIN INTEGRATION
// React Native / Flutter compatible JavaScript bridge

class MobileVoiceDomainManager {
    constructor(config = {}) {
        this.config = {
            canisterId: 'cross-platform-voice-domain-system',
            defaultLanguage: config.language || 'en',
            voiceEnabled: config.voiceEnabled !== false,
            offlineMode: config.offlineMode || false,
            deviceId: config.deviceId || this.generateDeviceId(),
            userId: config.userId,
            ...config
        };

        this.isListening = false;
        this.recognition = null;
        this.synthesis = null;
        this.sessionId = null;

        this.initializeVoiceServices();
        this.initializeCanisterConnection();
    }

    // 🎤 INITIALIZE VOICE SERVICES
    async initializeVoiceServices() {
        try {
            // Initialize Speech Recognition
            if ('webkitSpeechRecognition' in window || 'SpeechRecognition' in window) {
                const SpeechRecognition = window.SpeechRecognition || window.webkitSpeechRecognition;
                this.recognition = new SpeechRecognition();
                this.recognition.continuous = false;
                this.recognition.interimResults = false;
                this.recognition.lang = this.config.defaultLanguage;

                this.recognition.onresult = (event) => this.handleVoiceResult(event);
                this.recognition.onerror = (event) => this.handleVoiceError(event);
                this.recognition.onend = () => this.handleVoiceEnd();
            }

            // Initialize Speech Synthesis
            if ('speechSynthesis' in window) {
                this.synthesis = window.speechSynthesis;
            }

            console.log('🎤 Mobile voice services initialized successfully');
        } catch (error) {
            console.error('❌ Failed to initialize voice services:', error);
        }
    }

    // 🔗 INITIALIZE CANISTER CONNECTION
    async initializeCanisterConnection() {
        try {
            // In real implementation, this would connect to the IC canister
            console.log('🔗 Connecting to cross-platform voice domain canister...');
            
            // Mock connection - replace with actual IC agent setup
            this.canisterActor = {
                processVoiceDomainCommand: async (userId, platform, audioData, language, deviceId, sessionId) => {
                    // This would be the actual canister call
                    console.log('📞 Calling canister with voice command');
                    return this.mockCanisterResponse(audioData);
                }
            };

            console.log('✅ Canister connection established');
        } catch (error) {
            console.error('❌ Failed to connect to canister:', error);
        }
    }

    // 🎤 START VOICE LISTENING
    async startVoiceListening(options = {}) {
        if (!this.recognition) {
            throw new Error('Voice recognition not available on this device');
        }

        if (this.isListening) {
            console.warn('Already listening for voice commands');
            return;
        }

        try {
            // Request microphone permission on mobile
            if (typeof DeviceMotionEvent !== 'undefined' && typeof DeviceMotionEvent.requestPermission === 'function') {
                const permission = await navigator.mediaDevices.getUserMedia({ audio: true });
            }

            this.isListening = true;
            this.recognition.lang = options.language || this.config.defaultLanguage;
            
            console.log('🎤 Starting voice listening...');
            this.recognition.start();

            // Show visual feedback
            this.showVoiceListeningUI();

            // Provide audio feedback
            if (this.config.voiceEnabled) {
                this.speak('I\'m listening. Tell me what you want to do with domains.');
            }

        } catch (error) {
            console.error('❌ Failed to start voice listening:', error);
            this.isListening = false;
            throw error;
        }
    }

    // 🛑 STOP VOICE LISTENING
    stopVoiceListening() {
        if (this.recognition && this.isListening) {
            this.recognition.stop();
            this.isListening = false;
            this.hideVoiceListeningUI();
            console.log('🛑 Voice listening stopped');
        }
    }

    // 🎯 HANDLE VOICE RECOGNITION RESULT
    async handleVoiceResult(event) {
        try {
            const transcript = event.results[0][0].transcript;
            const confidence = event.results[0][0].confidence;

            console.log('🎤 Voice recognized:', transcript, 'Confidence:', confidence);

            // Show transcript to user
            this.showTranscript(transcript, confidence);

            // Process with canister
            await this.processVoiceCommand(transcript, confidence);

        } catch (error) {
            console.error('❌ Error processing voice result:', error);
            this.showError('Failed to process voice command');
        }
    }

    // 🚀 PROCESS VOICE COMMAND WITH CANISTER
    async processVoiceCommand(transcript, confidence = 0.9) {
        try {
            console.log('🚀 Processing voice command with AI canister...');
            
            // Generate or use existing session ID
            if (!this.sessionId) {
                this.sessionId = this.config.userId + '_mobile_' + Date.now();
            }

            // Call the canister
            const response = await this.canisterActor.processVoiceDomainCommand(
                this.config.userId,
                'Mobile', // Platform
                transcript, // audioData (in real implementation, would be audio blob)
                this.config.defaultLanguage,
                this.config.deviceId,
                this.sessionId
            );

            // Handle the response
            if (response.ok) {
                await this.handleSuccessResponse(response.ok);
            } else {
                await this.handleErrorResponse(response.err);
            }

        } catch (error) {
            console.error('❌ Error calling canister:', error);
            this.showError('Failed to process command with AI system');
        }
    }

    // ✅ HANDLE SUCCESS RESPONSE
    async handleSuccessResponse(response) {
        console.log('✅ Voice command processed successfully:', response);

        // Update UI with response
        this.updateUI(response);

        // Provide audio feedback
        if (response.audioResponse && this.config.voiceEnabled) {
            await this.speak(response.audioResponse);
        }

        // Show action buttons
        if (response.actionButtons && response.actionButtons.length > 0) {
            this.showActionButtons(response.actionButtons);
        }

        // Handle platform-specific data
        this.handlePlatformSpecificData(response.platform_specific);

        // Show next steps
        if (response.nextSteps && response.nextSteps.length > 0) {
            this.showNextSteps(response.nextSteps);
        }
    }

    // ❌ HANDLE ERROR RESPONSE
    async handleErrorResponse(error) {
        console.error('❌ Voice command failed:', error);
        this.showError(error);

        if (this.config.voiceEnabled) {
            await this.speak('Sorry, I couldn\'t process that command. Please try again.');
        }
    }

    // 🎭 MOCK CANISTER RESPONSE (FOR DEMO)
    async mockCanisterResponse(transcript) {
        await new Promise(resolve => setTimeout(resolve, 1000)); // Simulate processing delay

        if (transcript.toLowerCase().includes('find') && transcript.toLowerCase().includes('domain')) {
            return {
                ok: {
                    responseId: 'mock_' + Date.now(),
                    success: true,
                    message: 'I found that mycompany.com is available for registration!',
                    audioResponse: 'Great news! Mycompany dot com is available. Would you like to register it?',
                    visualElements: JSON.stringify({
                        domain: 'mycompany.com',
                        available: true,
                        price: 12.99
                    }),
                    actionButtons: [
                        {
                            label: 'Register Now',
                            action: 'register_domain',
                            style: 'primary',
                            voiceCommand: 'Yes, register it',
                            enabled: true
                        },
                        {
                            label: 'Check Price',
                            action: 'check_price',
                            style: 'secondary',
                            voiceCommand: 'What\'s the price',
                            enabled: true
                        }
                    ],
                    nextSteps: ['Register domain', 'Check alternatives'],
                    estimatedTime: '2-3 minutes',
                    cost: 12.99,
                    platform_specific: [
                        ['mobile_optimized', 'true'],
                        ['push_notifications', 'enabled'],
                        ['offline_mode', 'supported']
                    ]
                }
            };
        } else if (transcript.toLowerCase().includes('register')) {
            return {
                ok: {
                    responseId: 'mock_reg_' + Date.now(),
                    success: true,
                    message: 'I\'ll help you register that domain for $12.99. Shall I proceed?',
                    audioResponse: 'I can register that domain for twelve ninety-nine. Should I proceed with the registration?',
                    actionButtons: [
                        {
                            label: 'Yes, Register',
                            action: 'confirm_registration',
                            style: 'primary',
                            voiceCommand: 'Yes, proceed',
                            enabled: true
                        },
                        {
                            label: 'Cancel',
                            action: 'cancel_registration',
                            style: 'danger',
                            voiceCommand: 'No, cancel',
                            enabled: true
                        }
                    ],
                    nextSteps: ['Confirm registration', 'Set up DNS'],
                    cost: 12.99
                }
            };
        } else {
            return {
                err: 'I didn\'t understand that command. Try saying something like "Find me a domain called mycompany.com"'
            };
        }
    }

    // 🗣️ TEXT-TO-SPEECH
    async speak(text) {
        if (!this.synthesis || !this.config.voiceEnabled) return;

        return new Promise((resolve) => {
            const utterance = new SpeechSynthesisUtterance(text);
            utterance.lang = this.config.defaultLanguage;
            utterance.rate = 0.9;
            utterance.pitch = 1.0;
            utterance.volume = 0.8;
            
            utterance.onend = () => resolve();
            utterance.onerror = (error) => {
                console.error('Speech synthesis error:', error);
                resolve();
            };

            this.synthesis.speak(utterance);
        });
    }

    // 🎨 UI MANAGEMENT METHODS
    updateUI(response) {
        // Update main message
        const messageElement = document.getElementById('domain-response-message');
        if (messageElement) {
            messageElement.textContent = response.message;
            messageElement.className = response.success ? 'success-message' : 'error-message';
        }

        // Update visual elements
        if (response.visualElements) {
            try {
                const data = JSON.parse(response.visualElements);
                this.updateVisualElements(data);
            } catch (e) {
                console.warn('Failed to parse visual elements:', e);
            }
        }

        // Show estimated time and cost
        this.updateTimeAndCost(response.estimatedTime, response.cost);
    }

    updateVisualElements(data) {
        if (data.domain) {
            const domainElement = document.getElementById('current-domain');
            if (domainElement) domainElement.textContent = data.domain;
        }

        if (typeof data.available !== 'undefined') {
            const statusElement = document.getElementById('domain-status');
            if (statusElement) {
                statusElement.textContent = data.available ? 'Available' : 'Taken';
                statusElement.className = data.available ? 'status-available' : 'status-taken';
            }
        }

        if (data.price) {
            const priceElement = document.getElementById('domain-price');
            if (priceElement) priceElement.textContent = `$${data.price}/year`;
        }
    }

    updateTimeAndCost(estimatedTime, cost) {
        const timeElement = document.getElementById('estimated-time');
        if (timeElement && estimatedTime) {
            timeElement.textContent = `Estimated time: ${estimatedTime}`;
        }

        const costElement = document.getElementById('total-cost');
        if (costElement && cost) {
            costElement.textContent = `Cost: $${cost}`;
        }
    }

    showActionButtons(buttons) {
        const buttonsContainer = document.getElementById('action-buttons');
        if (!buttonsContainer) return;

        buttonsContainer.innerHTML = '';

        buttons.forEach(button => {
            const buttonElement = document.createElement('button');
            buttonElement.textContent = button.label;
            buttonElement.className = `action-button ${button.style}`;
            buttonElement.disabled = !button.enabled;
            
            buttonElement.onclick = () => this.handleActionButton(button);
            
            // Add voice command tooltip
            buttonElement.title = `Voice command: "${button.voiceCommand}"`;
            
            buttonsContainer.appendChild(buttonElement);
        });
    }

    showNextSteps(steps) {
        const stepsContainer = document.getElementById('next-steps');
        if (!stepsContainer) return;

        stepsContainer.innerHTML = '<h3>Next Steps:</h3>';
        const stepsList = document.createElement('ul');
        
        steps.forEach(step => {
            const stepItem = document.createElement('li');
            stepItem.textContent = step;
            stepsList.appendChild(stepItem);
        });
        
        stepsContainer.appendChild(stepsList);
    }

    showVoiceListeningUI() {
        const listeningIndicator = document.getElementById('voice-listening-indicator');
        if (listeningIndicator) {
            listeningIndicator.style.display = 'block';
            listeningIndicator.innerHTML = '🎤 Listening... <div class="pulse-animation"></div>';
        }

        // Add visual pulsing effect
        document.body.classList.add('voice-listening');
    }

    hideVoiceListeningUI() {
        const listeningIndicator = document.getElementById('voice-listening-indicator');
        if (listeningIndicator) {
            listeningIndicator.style.display = 'none';
        }

        document.body.classList.remove('voice-listening');
    }

    showTranscript(transcript, confidence) {
        const transcriptElement = document.getElementById('voice-transcript');
        if (transcriptElement) {
            transcriptElement.textContent = `You said: "${transcript}" (${Math.round(confidence * 100)}% confidence)`;
            transcriptElement.style.display = 'block';
        }
    }

    showError(message) {
        const errorElement = document.getElementById('error-message');
        if (errorElement) {
            errorElement.textContent = message;
            errorElement.style.display = 'block';
            
            // Auto-hide after 5 seconds
            setTimeout(() => {
                errorElement.style.display = 'none';
            }, 5000);
        }

        // Also log to console
        console.error('🚨 Domain Voice Error:', message);
    }

    // 🎯 HANDLE ACTION BUTTON CLICKS
    async handleActionButton(button) {
        console.log('🎯 Action button clicked:', button.action);

        // Provide voice confirmation
        if (this.config.voiceEnabled) {
            await this.speak(`Executing ${button.label}`);
        }

        // Handle different actions
        switch (button.action) {
            case 'register_domain':
                await this.handleDomainRegistration();
                break;
            case 'check_price':
                await this.handlePriceCheck();
                break;
            case 'show_alternatives':
                await this.handleShowAlternatives();
                break;
            case 'confirm_registration':
                await this.handleConfirmRegistration();
                break;
            case 'cancel_registration':
                await this.handleCancelRegistration();
                break;
            default:
                console.warn('Unknown action:', button.action);
                await this.speak('I don\'t know how to handle that action yet.');
        }
    }

    // 🚀 ACTION HANDLERS
    async handleDomainRegistration() {
        console.log('📝 Starting domain registration process...');
        await this.speak('Starting domain registration. Please wait while I prepare everything.');
        
        // In real implementation, this would trigger the actual registration process
        setTimeout(async () => {
            await this.speak('Registration process started successfully. You will receive a confirmation email shortly.');
        }, 2000);
    }

    async handlePriceCheck() {
        console.log('💰 Checking domain prices...');
        await this.speak('Let me check the latest pricing for you.');
        
        // Mock price check
        setTimeout(async () => {
            await this.speak('The domain costs twelve ninety-nine per year, with renewal at the same price.');
        }, 1500);
    }

    async handleShowAlternatives() {
        console.log('🔍 Showing domain alternatives...');
        await this.speak('Here are some similar available domains for you.');
        
        // Show alternatives in UI
        this.showAlternativeDomains();
    }

    async handleConfirmRegistration() {
        console.log('✅ Confirming domain registration...');
        await this.speak('Excellent! I\'m processing your domain registration now. This will take just a moment.');
        
        // Show loading state
        this.showLoadingState('Processing registration...');
        
        setTimeout(async () => {
            this.hideLoadingState();
            await this.speak('Congratulations! Your domain has been registered successfully. Welcome to the future of domain management!');
            this.showSuccessState('Domain registered successfully!');
        }, 3000);
    }

    async handleCancelRegistration() {
        console.log('❌ Cancelling domain registration...');
        await this.speak('No problem. Registration cancelled. Is there anything else I can help you with?');
        this.resetUI();
    }

    // 🎨 ADDITIONAL UI METHODS
    showAlternativeDomains() {
        const alternativesContainer = document.getElementById('domain-alternatives');
        if (alternativesContainer) {
            alternativesContainer.innerHTML = `
                <h3>Alternative Domains Available:</h3>
                <div class="alternatives-list">
                    <div class="domain-option">mycompany.org - $14.99/year</div>
                    <div class="domain-option">mycompany.net - $13.99/year</div>
                    <div class="domain-option">mycompany.btc - $29.99/year</div>
                    <div class="domain-option">mycompany.eth - $34.99/year</div>
                </div>
            `;
            alternativesContainer.style.display = 'block';
        }
    }

    showLoadingState(message) {
        const loadingElement = document.getElementById('loading-state');
        if (loadingElement) {
            loadingElement.innerHTML = `<div class="loading-spinner"></div> ${message}`;
            loadingElement.style.display = 'block';
        }
    }

    hideLoadingState() {
        const loadingElement = document.getElementById('loading-state');
        if (loadingElement) {
            loadingElement.style.display = 'none';
        }
    }

    showSuccessState(message) {
        const successElement = document.getElementById('success-state');
        if (successElement) {
            successElement.textContent = message;
            successElement.style.display = 'block';
        }
    }

    resetUI() {
        // Reset all UI elements to default state
        const elements = ['domain-response-message', 'action-buttons', 'next-steps', 'domain-alternatives', 'loading-state', 'success-state'];
        elements.forEach(id => {
            const element = document.getElementById(id);
            if (element) {
                element.style.display = 'none';
                element.innerHTML = '';
            }
        });
    }

    // 🔧 UTILITY METHODS
    generateDeviceId() {
        return 'mobile_' + Math.random().toString(36).substring(2) + Date.now().toString(36);
    }

    handleVoiceError(event) {
        console.error('Voice recognition error:', event.error);
        this.isListening = false;
        this.hideVoiceListeningUI();
        
        let errorMessage = 'Voice recognition failed. ';
        switch (event.error) {
            case 'no-speech':
                errorMessage += 'Please try speaking again.';
                break;
            case 'audio-capture':
                errorMessage += 'Microphone access denied.';
                break;
            case 'not-allowed':
                errorMessage += 'Please allow microphone access.';
                break;
            default:
                errorMessage += 'Please try again.';
        }
        
        this.showError(errorMessage);
    }

    handleVoiceEnd() {
        this.isListening = false;
        this.hideVoiceListeningUI();
    }

    handlePlatformSpecificData(platformData) {
        if (!platformData) return;
        
        platformData.forEach(([key, value]) => {
            switch (key) {
                case 'push_notifications':
                    if (value === 'enabled') {
                        this.enablePushNotifications();
                    }
                    break;
                case 'offline_mode':
                    if (value === 'supported') {
                        this.enableOfflineMode();
                    }
                    break;
                case 'mobile_optimized':
                    if (value === 'true') {
                        document.body.classList.add('mobile-optimized');
                    }
                    break;
            }
        });
    }

    enablePushNotifications() {
        if ('Notification' in window && Notification.permission !== 'granted') {
            Notification.requestPermission();
        }
    }

    enableOfflineMode() {
        // Enable offline functionality
        console.log('📴 Offline mode enabled for voice domain management');
    }

    // 🔌 PUBLIC API METHODS
    async quickDomainSearch(domainName) {
        return await this.processVoiceCommand(`find domain ${domainName}`);
    }

    async quickDomainRegister(domainName) {
        return await this.processVoiceCommand(`register ${domainName}`);
    }

    toggleVoiceMode() {
        this.config.voiceEnabled = !this.config.voiceEnabled;
        console.log('🔊 Voice mode:', this.config.voiceEnabled ? 'enabled' : 'disabled');
        return this.config.voiceEnabled;
    }

    setLanguage(languageCode) {
        this.config.defaultLanguage = languageCode;
        if (this.recognition) {
            this.recognition.lang = languageCode;
        }
        console.log('🌍 Language changed to:', languageCode);
    }

    // 📊 ANALYTICS
    getUsageStats() {
        return {
            voiceCommandsUsed: this.voiceCommandsUsed || 0,
            averageConfidence: this.averageConfidence || 0,
            preferredLanguage: this.config.defaultLanguage,
            voiceEnabled: this.config.voiceEnabled,
            deviceId: this.config.deviceId
        };
    }
}

// 🌟 EXPORT FOR USE
if (typeof module !== 'undefined' && module.exports) {
    module.exports = MobileVoiceDomainManager;
} else if (typeof window !== 'undefined') {
    window.MobileVoiceDomainManager = MobileVoiceDomainManager;
}

// 📱 MOBILE-SPECIFIC INITIALIZATION
document.addEventListener('DOMContentLoaded', () => {
    console.log('📱 Mobile Voice Domain Manager ready to initialize');
    
    // Auto-initialize if configuration is provided
    if (typeof window !== 'undefined' && window.mobileVoiceDomainConfig) {
        window.voiceDomainManager = new MobileVoiceDomainManager(window.mobileVoiceDomainConfig);
        console.log('🚀 Mobile Voice Domain Manager auto-initialized');
    }
});

console.log('📱 Mobile Voice Domain Manager loaded successfully!');

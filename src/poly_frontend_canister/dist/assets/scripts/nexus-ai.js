// 🤖 NEXUS AI ASSISTANT - Bitcoin L2 Intelligence System
// Provides wallet guidance, trading assistance, bridgeless education, and security recommendations

class NexusAI {
  constructor() {
    this.isOpen = false;
    this.conversationHistory = [];
    this.knowledgeBase = this.initializeKnowledgeBase();
    this.init();
  }

  init() {
    this.createAssistantUI();
    this.bindEvents();
  }

  initializeKnowledgeBase() {
    return {
      wallets: {
        internetIdentity: {
          name: "Internet Identity",
          description: "Zero-knowledge authentication system by DFINITY",
          pros: ["Most secure", "No passwords needed", "Privacy-focused"],
          setup: "Click 'Connect Wallet' → Internet Identity → Create or use existing identity",
          bestFor: "Users who prioritize security and privacy"
        },
        plug: {
          name: "Plug Wallet",
          description: "Native Internet Computer wallet with DeFi integration",
          pros: ["ICP native", "Easy DeFi access", "Built-in DEX"],
          setup: "Install Plug extension → Connect to Bitcoin L2 pages",
          bestFor: "ICP ecosystem users and DeFi traders"
        },
        metamask: {
          name: "MetaMask",
          description: "Popular Ethereum wallet with multi-chain support",
          pros: ["Widely adopted", "Multi-chain", "Extensive dApp support"],
          setup: "Install MetaMask → Add custom networks → Connect",
          bestFor: "Ethereum users and cross-chain traders"
        }
      },
      bitcoinL2: {
        concept: "Bitcoin Layer 2 solutions enable fast, cheap transactions while maintaining Bitcoin's security",
        benefits: ["Instant transactions", "Low fees", "Bitcoin security", "DeFi capabilities"],
        useCases: ["Trading", "Staking", "Yield farming", "NFT minting", "Cross-chain bridges"],
        security: "Inherits Bitcoin's proof-of-work security while adding smart contract capabilities"
      },
      trading: {
        zenswap: {
          description: "Revolutionary DEX with bridgeless trading",
          features: ["No bridging required", "Multi-chain support", "AI-powered trading"],
          access: "Connect wallet → Visit ZenSwap DEX → Start trading"
        },
        strategies: {
          beginners: ["Start small", "Use recommended wallets", "Learn before investing"],
          advanced: ["Yield farming", "Liquidity providing", "Cross-chain arbitrage"]
        }
      },
      security: {
        bestPractices: [
          "Never share private keys",
          "Use hardware wallets for large amounts",
          "Verify contract addresses",
          "Start with small amounts",
          "Keep software updated"
        ],
        redFlags: [
          "Requests for private keys",
          "Too-good-to-be-true returns",
          "Unverified contracts",
          "Pressure to invest quickly"
        ]
      }
    };
  }

  createAssistantUI() {
    // Create floating assistant button
    const assistantButton = document.createElement('div');
    assistantButton.id = 'nexusAssistantBtn';
    assistantButton.innerHTML = '🤖';
    assistantButton.className = 'nexus-assistant-btn';
    
    // Create assistant panel
    const assistantPanel = document.createElement('div');
    assistantPanel.id = 'nexusAssistantPanel';
    assistantPanel.className = 'nexus-assistant-panel';
    assistantPanel.innerHTML = this.getAssistantHTML();

    // Add to page
    document.body.appendChild(assistantButton);
    document.body.appendChild(assistantPanel);

    // Add CSS
    this.addAssistantCSS();
  }

  getAssistantHTML() {
    return `
      <div class="nexus-header">
        <div class="nexus-title">
          <span class="nexus-icon">🤖</span>
          <span class="nexus-name">NEXUS AI</span>
        </div>
        <button class="nexus-close" onclick="nexusAI.close()">×</button>
      </div>
      
      <div class="nexus-conversation" id="nexusConversation">
        <div class="nexus-message nexus-assistant">
          <div class="nexus-avatar">🤖</div>
          <div class="nexus-content">
            <strong>Welcome to NEXUS AI!</strong><br>
            I'm your Bitcoin Layer 2 assistant. I can help you with:
            <ul>
              <li>🔗 Wallet connections and setup</li>
              <li>💰 Trading strategies and DeFi</li>
              <li>🛡️ Security best practices</li>
              <li>📚 Bitcoin L2 education</li>
              <li>🔄 ZenSwap DEX guidance</li>
            </ul>
            What would you like to know?
          </div>
        </div>
      </div>
      
      <div class="nexus-quick-actions">
        <button onclick="nexusAI.askQuestion('How do I connect my wallet?')" class="nexus-quick-btn">
          🔗 Connect Wallet
        </button>
        <button onclick="nexusAI.askQuestion('What is Bitcoin Layer 2?')" class="nexus-quick-btn">
          📚 Learn Bitcoin L2
        </button>
        <button onclick="nexusAI.askQuestion('How do I start trading?')" class="nexus-quick-btn">
          💰 Start Trading
        </button>
        <button onclick="nexusAI.askQuestion('Security tips?')" class="nexus-quick-btn">
          🛡️ Security Tips
        </button>
      </div>
      
      <div class="nexus-input-area">
        <input 
          type="text" 
          id="nexusInput" 
          placeholder="Ask me anything about Bitcoin L2..."
          onkeypress="if(event.key==='Enter') nexusAI.sendMessage()"
        >
        <button onclick="nexusAI.sendMessage()" class="nexus-send-btn">
          ⚡
        </button>
      </div>
    `;
  }

  addAssistantCSS() {
    const style = document.createElement('style');
    style.textContent = `
      .nexus-assistant-btn {
        position: fixed;
        bottom: 20px;
        right: 20px;
        width: 60px;
        height: 60px;
        background: linear-gradient(45deg, #F7931A, #FF8445);
        border-radius: 50%;
        display: flex;
        align-items: center;
        justify-content: center;
        font-size: 24px;
        cursor: pointer;
        z-index: 9999;
        box-shadow: 0 4px 20px rgba(247, 147, 26, 0.4);
        transition: all 0.3s ease;
        animation: nexusPulse 2s infinite;
      }

      .nexus-assistant-btn:hover {
        transform: scale(1.1);
        box-shadow: 0 6px 25px rgba(247, 147, 26, 0.6);
      }

      @keyframes nexusPulse {
        0%, 100% { box-shadow: 0 4px 20px rgba(247, 147, 26, 0.4); }
        50% { box-shadow: 0 4px 20px rgba(247, 147, 26, 0.8), 0 0 0 10px rgba(247, 147, 26, 0.1); }
      }

      .nexus-assistant-panel {
        position: fixed;
        bottom: 90px;
        right: 20px;
        width: 380px;
        height: 500px;
        background: linear-gradient(135deg, #1A1A2E, #16213E);
        border: 2px solid #F7931A;
        border-radius: 20px;
        z-index: 9998;
        display: none;
        flex-direction: column;
        box-shadow: 0 10px 50px rgba(0, 0, 0, 0.3);
        animation: nexusSlideIn 0.3s ease;
      }

      .nexus-assistant-panel.open {
        display: flex;
      }

      @keyframes nexusSlideIn {
        from { transform: translateY(20px) scale(0.95); opacity: 0; }
        to { transform: translateY(0) scale(1); opacity: 1; }
      }

      .nexus-header {
        display: flex;
        justify-content: space-between;
        align-items: center;
        padding: 1rem;
        border-bottom: 1px solid rgba(247, 147, 26, 0.3);
        background: linear-gradient(45deg, rgba(247, 147, 26, 0.1), rgba(255, 132, 69, 0.1));
        border-radius: 18px 18px 0 0;
      }

      .nexus-title {
        display: flex;
        align-items: center;
        gap: 0.5rem;
      }

      .nexus-name {
        color: #F7931A;
        font-weight: bold;
        font-size: 1.1rem;
      }

      .nexus-close {
        background: none;
        border: none;
        color: #CCCCCC;
        font-size: 1.5rem;
        cursor: pointer;
        transition: color 0.3s;
      }

      .nexus-close:hover {
        color: #F7931A;
      }

      .nexus-conversation {
        flex: 1;
        padding: 1rem;
        overflow-y: auto;
        max-height: 300px;
      }

      .nexus-message {
        display: flex;
        gap: 0.8rem;
        margin-bottom: 1rem;
        align-items: flex-start;
      }

      .nexus-avatar {
        width: 30px;
        height: 30px;
        border-radius: 50%;
        display: flex;
        align-items: center;
        justify-content: center;
        flex-shrink: 0;
        font-size: 1rem;
      }

      .nexus-assistant .nexus-avatar {
        background: #F7931A;
      }

      .nexus-user .nexus-avatar {
        background: #4CAF50;
      }

      .nexus-content {
        background: rgba(255, 255, 255, 0.05);
        padding: 0.8rem;
        border-radius: 12px;
        color: #FFFFFF;
        font-size: 0.9rem;
        line-height: 1.4;
        flex: 1;
      }

      .nexus-content ul {
        margin: 0.5rem 0;
        padding-left: 1.2rem;
      }

      .nexus-content li {
        margin-bottom: 0.3rem;
        color: #CCCCCC;
      }

      .nexus-quick-actions {
        padding: 0.5rem 1rem;
        display: flex;
        flex-wrap: wrap;
        gap: 0.5rem;
        border-top: 1px solid rgba(247, 147, 26, 0.2);
      }

      .nexus-quick-btn {
        background: rgba(247, 147, 26, 0.2);
        border: 1px solid rgba(247, 147, 26, 0.4);
        color: #FFFFFF;
        padding: 0.4rem 0.8rem;
        border-radius: 20px;
        font-size: 0.8rem;
        cursor: pointer;
        transition: all 0.3s ease;
        white-space: nowrap;
      }

      .nexus-quick-btn:hover {
        background: rgba(247, 147, 26, 0.3);
        border-color: #F7931A;
      }

      .nexus-input-area {
        padding: 1rem;
        border-top: 1px solid rgba(247, 147, 26, 0.3);
        display: flex;
        gap: 0.5rem;
      }

      .nexus-input-area input {
        flex: 1;
        background: rgba(255, 255, 255, 0.1);
        border: 1px solid rgba(247, 147, 26, 0.3);
        border-radius: 20px;
        padding: 0.8rem;
        color: #FFFFFF;
        font-size: 0.9rem;
      }

      .nexus-input-area input::placeholder {
        color: #CCCCCC;
      }

      .nexus-input-area input:focus {
        outline: none;
        border-color: #F7931A;
      }

      .nexus-send-btn {
        background: #F7931A;
        border: none;
        border-radius: 50%;
        width: 40px;
        height: 40px;
        display: flex;
        align-items: center;
        justify-content: center;
        cursor: pointer;
        transition: all 0.3s ease;
      }

      .nexus-send-btn:hover {
        background: #FF8445;
        transform: scale(1.05);
      }

      @media (max-width: 420px) {
        .nexus-assistant-panel {
          right: 10px;
          left: 10px;
          width: auto;
        }
      }
    `;
    document.head.appendChild(style);
  }

  bindEvents() {
    const button = document.getElementById('nexusAssistantBtn');
    button.addEventListener('click', () => this.toggle());
  }

  toggle() {
    const panel = document.getElementById('nexusAssistantPanel');
    if (this.isOpen) {
      this.close();
    } else {
      this.open();
    }
  }

  open() {
    const panel = document.getElementById('nexusAssistantPanel');
    panel.classList.add('open');
    this.isOpen = true;
  }

  close() {
    const panel = document.getElementById('nexusAssistantPanel');
    panel.classList.remove('open');
    this.isOpen = false;
  }

  askQuestion(question) {
    document.getElementById('nexusInput').value = question;
    this.sendMessage();
  }

  async sendMessage() {
    const input = document.getElementById('nexusInput');
    const question = input.value.trim();
    
    if (!question) return;

    // Add user message
    this.addMessage(question, 'user');
    input.value = '';

    // Add thinking indicator
    this.addMessage('🤖 Analyzing with Bitcoin L2 AI...', 'assistant');

    // Generate AI response
    try {
      const response = await this.generateResponse(question);
      // Replace thinking message with actual response
      const conversation = document.getElementById('nexusConversation');
      const lastMessage = conversation.lastElementChild;
      lastMessage.querySelector('.nexus-content').textContent = response;
    } catch (error) {
      console.error('Response generation failed:', error);
      this.addMessage('⚠️ Sorry, I encountered an issue. Please try again.', 'assistant');
    }
  }

  addMessage(content, type) {
    const conversation = document.getElementById('nexusConversation');
    const messageDiv = document.createElement('div');
    messageDiv.className = `nexus-message nexus-${type}`;
    
    const avatar = type === 'assistant' ? '🤖' : '👤';
    messageDiv.innerHTML = `
      <div class="nexus-avatar">${avatar}</div>
      <div class="nexus-content">${content}</div>
    `;
    
    conversation.appendChild(messageDiv);
    conversation.scrollTop = conversation.scrollHeight;
  }

  async generateResponse(question) {
    const q = question.toLowerCase();
    
    // Try to get real AI response first
    if (typeof BitcoinL2Service !== 'undefined' && global.actors?.ai_canister) {
      try {
        const aiResponse = await this.getAIResponse(question);
        if (aiResponse.success) {
          return aiResponse.response;
        }
      } catch (error) {
      }
    }
    
    // Wallet-related questions
    if (q.includes('wallet') || q.includes('connect')) {
      return this.getWalletGuidance(q);
    }
    
    // Check for specialized Bitcoin L2 features first
    const specializedResponse = await this.handleSpecializedQuestions(question);
    if (specializedResponse) {
      return specializedResponse;
    }

    // Bitcoin L2 questions with real data integration
    if (q.includes('bitcoin l2') || q.includes('layer 2') || q.includes('l2')) {
      return await this.getBitcoinL2Info();
    }
    
    // Trading questions
    if (q.includes('trade') || q.includes('trading') || q.includes('zenswap')) {
      return this.getTradingGuidance();
    }
    
    // Security questions
    if (q.includes('security') || q.includes('safe') || q.includes('tips')) {
      return this.getSecurityTips();
    }
    
    // Default response
    return this.getGeneralGuidance();
  }

  getWalletGuidance(question) {
    if (question.includes('recommend') || question.includes('best')) {
      return `
        <strong>🔗 Recommended Wallet Setup:</strong><br><br>
        <strong>1. Internet Identity (Most Secure)</strong><br>
        • Zero-knowledge authentication<br>
        • No passwords to remember<br>
        • Maximum privacy<br><br>
        
        <strong>2. Plug Wallet (ICP Native)</strong><br>
        • Built for Internet Computer<br>
        • Easy DeFi integration<br>
        • Native token support<br><br>
        
        <strong>3. MetaMask (Cross-Chain)</strong><br>
        • Multi-blockchain support<br>
        • Widely adopted<br>
        • Extensive dApp ecosystem<br><br>
        
        Click the "🔗 Connect Wallet" button in the navigation to get started!
      `;
    }
    
    return `
      <strong>🔗 Wallet Connection Help:</strong><br><br>
      
      <strong>Quick Start:</strong><br>
      1. Click "Connect Wallet" in the top navigation<br>
      2. Choose your preferred wallet<br>
      3. Follow the connection prompts<br>
      4. Your wallet will be connected across all Bitcoin L2 pages<br><br>
      
      <strong>Need a wallet?</strong> I recommend Internet Identity for maximum security, or Plug for ICP users.
      
      <strong>Having issues?</strong> Make sure you have the wallet extension installed and your browser allows pop-ups.
    `;
  }

  getBitcoinL2Info() {
    return `
      <strong>⚡ Bitcoin Layer 2 Explained:</strong><br><br>
      
      Bitcoin L2 solutions enable fast, cheap transactions while keeping Bitcoin's security.<br><br>
      
      <strong>Key Benefits:</strong><br>
      • ⚡ Instant transactions (vs 10+ minutes)<br>
      • 💰 Low fees (vs $20+ on mainnet)<br>
      • 🔒 Bitcoin-level security<br>
      • 🤖 Smart contract capabilities<br>
      • 🌉 Cross-chain bridges<br><br>
      
      <strong>What You Can Do:</strong><br>
      • Trade on ZenSwap DEX<br>
      • Stake Bitcoin for yield<br>
      • Mint and trade NFTs<br>
      • Provide liquidity<br>
      • Bridge to other chains<br><br>
      
      Ready to explore? Connect your wallet to get started!
    `;
  }

  getTradingGuidance() {
    return `
      <strong>💰 Trading on Bitcoin L2:</strong><br><br>
      
      <strong>ZenSwap DEX Features:</strong><br>
      • 🌉 Bridgeless trading (no wrapped tokens!)<br>
      • 🤖 AI-powered trading assistance<br>
      • ⚡ Instant settlements<br>
      • 🔄 Multi-chain support<br><br>
      
      <strong>Getting Started:</strong><br>
      1. Connect your wallet<br>
      2. Visit ZenSwap DEX (in navigation)<br>
      3. Start with small amounts<br>
      4. Use the AI trading assistant<br><br>
      
      <strong>Beginner Tips:</strong><br>
      • Always start small<br>
      • Understand impermanent loss<br>
      • Check contract addresses<br>
      • Never invest more than you can lose<br><br>
      
      Want to access ZenSwap? Click the "ZenSwap DEX" link in the navigation!
    `;
  }

  getSecurityTips() {
    return `
      <strong>🛡️ Security Best Practices:</strong><br><br>
      
      <strong>Essential Rules:</strong><br>
      • 🔐 NEVER share private keys<br>
      • 🏦 Use hardware wallets for large amounts<br>
      • ✅ Always verify contract addresses<br>
      • 📱 Keep software updated<br>
      • 💰 Start with small test amounts<br><br>
      
      <strong>Red Flags to Avoid:</strong><br>
      • ⚠️ Requests for private keys<br>
      • 🎯 "Too good to be true" returns<br>
      • ❓ Unverified contracts<br>
      • ⏰ Pressure to invest quickly<br><br>
      
      <strong>Recommended Security Setup:</strong><br>
      1. Use Internet Identity for zero-knowledge auth<br>
      2. Enable 2FA where possible<br>
      3. Keep most funds in cold storage<br>
      4. Only connect to trusted dApps<br><br>
      
      Stay safe and trade responsibly! 🚀
    `;
  }

  getGeneralGuidance() {
    return `
      <strong>🤖 NEXUS AI at Your Service!</strong><br><br>
      
      I can help you with:<br><br>
      
      <strong>🔗 Wallet Support:</strong><br>
      • Connection troubleshooting<br>
      • Wallet recommendations<br>
      • Security setup<br><br>
      
      <strong>📚 Bitcoin L2 Education:</strong><br>
      • How Layer 2 works<br>
      • Benefits and use cases<br>
      • Technical explanations<br><br>
      
      <strong>💰 Trading Guidance:</strong><br>
      • ZenSwap DEX tutorial<br>
      • Trading strategies<br>
      • Risk management<br><br>
      
      <strong>🛡️ Security Tips:</strong><br>
      • Best practices<br>
      • Common scams to avoid<br>
      • Safe trading habits<br><br>
      
      Try asking me something specific like:<br>
      • "How do I connect MetaMask?"<br>
      • "What is bridgeless trading?"<br>
      • "How do I start yield farming?"<br>
      • "Security tips for DeFi?"
    `;
  }

  // ========================================================================
  // 🤖 REAL AI CANISTER INTEGRATION
  // ========================================================================

  async getAIResponse(question) {
    try {
      if (!global.actors?.ai_canister) {
        throw new Error('AI canister not connected');
      }

      // Process question through AI canister
      const aiResult = await global.actors.ai_canister.processAIRequest({
        domainExtraction: question
      });

      if (aiResult.ok) {
        return {
          success: true,
          response: `🤖 **AI Analysis**: ${aiResult.ok.data}\n\n**Confidence**: ${aiResult.ok.confidence}%\n\n**Recommendations**: ${aiResult.ok.recommendations?.join(', ') || 'None'}`
        };
      } else {
        throw new Error(aiResult.err);
      }
    } catch (error) {
      console.error('AI canister response failed:', error);
      return { success: false, error: error.message };
    }
  }

  async getBitcoinL2Info() {
    try {
      // Get real Bitcoin L2 system stats
      if (typeof BitcoinL2Service !== 'undefined') {
        const stats = await BitcoinL2Service.getSystemStats();
        const consensus = await BitcoinL2Service.getNeuralConsensusState();
        
        if (stats.success && consensus.success) {
          return `🟠 **Bitcoin L2 Live Status**\n\n` +
                 `📊 **Total Transactions**: ${stats.totalTransactions.toLocaleString()}\n` +
                 `🧱 **Current Block**: ${stats.currentBlock.toLocaleString()}\n` +
                 `🌍 **Carbon Offset**: ${stats.totalCarbonOffset} tons CO₂\n` +
                 `🧠 **AI Confidence**: ${consensus.aiConfidence}%\n` +
                 `⚛️ **Quantum Ready**: ${consensus.quantumReadiness ? 'Yes' : 'No'}\n\n` +
                 `💡 **Try asking**: "Generate quantum keys", "Analyze Bitcoin address", "Offset carbon", "Create time contract"`;
        }
      }

      // Fallback to static info
      return this.knowledgeBase.bitcoinL2.description;
    } catch (error) {
      console.error('Bitcoin L2 info failed:', error);
      return this.knowledgeBase.bitcoinL2.description;
    }
  }

  // Enhanced response handling with real canister integration
  async handleSpecializedQuestions(question) {
    const q = question.toLowerCase();

    // Quantum security questions
    if (q.includes('quantum') && typeof BitcoinL2Service !== 'undefined') {
      try {
        const keys = await BitcoinL2Service.generateQuantumKeys();
        if (keys.success) {
          return `⚛️ **Quantum Keys Generated!**\n\nAlgorithm: ${keys.algorithm}\nStrength: ${keys.keyStrength}\nQuantum Resistance: ${keys.quantumResistance}%\n\nYour Bitcoin is now future-proof against quantum computers!`;
        }
      } catch (error) {
      }
    }

    // Bitcoin archaeology questions
    if ((q.includes('analyze') || q.includes('archaeology')) && q.includes('address')) {
      return `🏛️ **Bitcoin Archaeology Available!**\n\nI can analyze any Bitcoin address for:\n• Historical significance\n• Dormancy analysis\n• Recovery probability\n• Vintage premium calculation\n\n💡 Try: "Analyze address 1A1zP1eP5QGefi2DMPTfTL5SLmv7DivfNa"`;
    }

    // Carbon offset questions
    if (q.includes('carbon') || q.includes('environment')) {
      return `🌍 **Carbon-Negative Bitcoin**\n\nMake your Bitcoin eco-friendly:\n• Real-time carbon offsetting\n• Verified carbon certificates\n• Tree planting projects\n• Renewable energy credits\n\n💡 Try: "Offset 0.1 Bitcoin carbon footprint"`;
    }

    // Streaming payments
    if (q.includes('stream') || q.includes('micropayment')) {
      return `💧 **Streaming Bitcoin Payments**\n\nPay-per-second Bitcoin streaming:\n• Satoshi-level precision\n• Real-time payments\n• Content monetization\n• Service subscriptions\n\n💡 Try: "Start streaming 100 sats per second"`;
    }

    return null; // No specialized handling
  }
}

// Initialize NEXUS AI when page loads
let nexusAI;
document.addEventListener('DOMContentLoaded', function() {
  nexusAI = new NexusAI();
});

// Global function for external access
window.initializeNexusAI = function() {
  if (!nexusAI) {
    nexusAI = new NexusAI();
  }
};

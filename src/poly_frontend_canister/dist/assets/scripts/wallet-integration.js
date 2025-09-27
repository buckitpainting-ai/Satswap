// 🎯 UNIVERSAL WALLET INTEGRATION SCRIPT
// Used across all Bitcoin L2 and celebrity BTC pages

// 🎯 WALLET MODAL FUNCTIONS
function openWalletModal() {
  document.getElementById('walletModal').classList.add('show');
}

function closeWalletModal() {
  document.getElementById('walletModal').classList.remove('show');
}

// Close modal when clicking outside
document.addEventListener('DOMContentLoaded', function() {
  const modal = document.getElementById('walletModal');
  if (modal) {
    modal.addEventListener('click', function(e) {
      if (e.target === this) {
        closeWalletModal();
      }
    });
  }

  // Check if wallet is already connected
  checkWalletConnection();
});

// 🔗 WALLET CONNECTION HANDLER
async function connectWallet(walletType) {
  const statusEl = document.getElementById('walletStatus');
  const messageEl = document.getElementById('walletStatusMessage');
  const connectBtn = document.getElementById('walletConnectBtn');

  try {
    statusEl.className = 'wallet-status';
    messageEl.textContent = `Connecting to ${walletType}...`;
    statusEl.style.display = 'block';

    // Initialize wallet service if not already done
    if (typeof WalletService === 'undefined') {
      throw new Error('WalletService not loaded');
    }

    // Connect using the wallet service
    let result;
    switch(walletType) {
      case 'internetIdentity':
        result = await WalletService.connect('internet-identity');
        break;
      case 'plug':
        result = await WalletService.connect('plug');
        break;
      case 'stoic':
        result = await WalletService.connect('stoic');
        break;
      case 'bitfinity':
        result = await WalletService.connect('bitfinity');
        break;
      case 'nfid':
        result = await WalletService.connect('nfid');
        break;
      case 'astrox':
        result = await WalletService.connect('astrox');
        break;
      case 'phantom':
        result = await WalletService.connect('phantom');
        break;
      case 'metamask':
        result = await WalletService.connect('metamask');
        break;
      case 'walletconnect':
        result = await WalletService.connect('walletconnect');
        break;
      default:
        throw new Error(`Unsupported wallet type: ${walletType}`);
    }

    if (result.ok) {
      messageEl.textContent = `✅ Connected to ${result.walletType}`;
      statusEl.classList.add('success');
      
      // Save wallet state
      saveWalletState(result.walletType, result.principal);
      
      // Update UI
      const connectBtn = document.getElementById('connect-wallet');
      if (connectBtn) {
        connectBtn.innerHTML = `<span class="wallet-icon">✅</span><span class="wallet-text">Connected</span>`;
        connectBtn.classList.add('connected');
      }
      
      // Update wallet info display
      const walletInfo = document.getElementById('wallet-info');
      if (walletInfo) {
        walletInfo.innerHTML = `
          <div class="wallet-balance">Principal: ${result.principal.substring(0, 8)}...</div>
          <button onclick="disconnectWallet()" class="disconnect-btn">Disconnect</button>
        `;
        walletInfo.classList.remove('hidden');
      }
      
      // Close modal after success
      setTimeout(() => {
        closeWalletModal();
        statusEl.style.display = 'none';
      }, 2000);
      
      // Set global state for blockchain functions
      if (!window.global) window.global = {};
      if (!window.global.state) window.global.state = {};
      window.global.state.principal = result.principal;
      
    } else {
      throw new Error(result.error || 'Connection failed');
    }
  } catch (error) {
    console.error('Wallet connection error:', error);
    statusEl.classList.add('error');
    messageEl.textContent = `❌ ${error.message}`;
  }
}

// 🎯 SELECT WALLET FUNCTION (Called by header modal buttons)
function selectWallet(walletType) {
  connectWallet(walletType);
}

// 🚀 CHECK EXISTING CONNECTION ON LOAD
function checkWalletConnection() {
  const walletState = localStorage.getItem('bitcoin_l2_wallet');
  const connectBtn = document.getElementById('walletConnectBtn');
  
  if (walletState && connectBtn) {
    try {
      const state = JSON.parse(walletState);
      updateConnectButton(connectBtn, true, state.address);
    } catch (e) {
      console.error('Error parsing wallet state:', e);
    }
  }
}

// 💾 SAVE WALLET STATE
function saveWalletState(walletType, address) {
  const state = {
    type: walletType,
    address: address,
    timestamp: Date.now()
  };
  localStorage.setItem('bitcoin_l2_wallet', JSON.stringify(state));
}

// 🎨 UPDATE CONNECT BUTTON
function updateConnectButton(button, connected, address = null) {
  if (connected) {
    button.textContent = address ? 
      `✅ ${address.substring(0, 6)}...${address.substring(address.length - 4)}` : 
      '✅ Wallet Connected';
    button.classList.add('connected');
  } else {
    button.textContent = '🔗 Connect Wallet';
    button.classList.remove('connected');
  }
}

// 🚪 DISCONNECT WALLET
function disconnectWallet() {
  localStorage.removeItem('bitcoin_l2_wallet');
  const connectBtn = document.getElementById('walletConnectBtn');
  if (connectBtn) {
    updateConnectButton(connectBtn, false);
  }
  
  // Reload page to reset state
  window.location.reload();
}

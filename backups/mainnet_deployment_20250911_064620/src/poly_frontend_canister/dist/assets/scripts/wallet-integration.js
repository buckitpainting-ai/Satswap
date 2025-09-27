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
        result = await WalletService.connectInternetIdentity();
        break;
      case 'plug':
        result = await WalletService.connectPlug();
        break;
      case 'stoic':
        result = await WalletService.connectStoic();
        break;
      case 'bitfinity':
        result = await WalletService.connectBitfinity();
        break;
      case 'nfid':
        result = await WalletService.connectNFID();
        break;
      case 'astrox':
        result = await WalletService.connectAstroX();
        break;
      case 'metamask':
        result = await WalletService.connectMetaMask();
        break;
      case 'phantom':
        result = await WalletService.connectPhantom();
        break;
      case 'walletconnect':
        result = await WalletService.connectWalletConnect();
        break;
      default:
        throw new Error('Unsupported wallet type');
    }

    if (result.success) {
      statusEl.className = 'wallet-status success';
      messageEl.textContent = `✅ Connected to ${walletType}! Address: ${result.address?.substring(0, 10)}...`;
      
      // Update connect button
      updateConnectButton(connectBtn, true, result.address);
      
      // Save connection state
      saveWalletState(walletType, result.address);
      
      // Close modal after 2 seconds
      setTimeout(() => {
        closeWalletModal();
      }, 2000);

    } else {
      throw new Error(result.error || 'Connection failed');
    }

  } catch (error) {
    console.error('Wallet connection error:', error);
    statusEl.className = 'wallet-status error';
    messageEl.textContent = `❌ ${error.message}`;
  }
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

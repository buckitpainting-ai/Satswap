// 🔥 UNIVERSAL WALLET FIX
// This script ensures wallet connectivity works across ALL pages


// Global wallet state
window.WALLET_STATE = {
    connected: false,
    address: null,
    type: null,
    balance: null
};

// Ensure WalletService is available globally
if (typeof window.WalletService === 'undefined') {
    
    window.WalletService = {
        // Internet Identity
        async connectInternetIdentity() {
            try {
                // Wait for dfinity-shim to finish loading AuthClient
                if (window.__dfinityReady) await window.__dfinityReady;

                const AuthClientClass = window.AuthClient
                    || (window.ic && window.ic.authClient && window.ic.authClient.AuthClient);

                if (!AuthClientClass) {
                    return { success: false, error: 'Internet Identity not available (AuthClient not loaded)' };
                }

                const authClient = await AuthClientClass.create();
                
                return new Promise((resolve) => {
                    authClient.login({
                        identityProvider: 'https://identity.ic0.app',
                        onSuccess: () => {
                            const identity = authClient.getIdentity();
                            const principal = identity.getPrincipal().toString();
                            resolve({ 
                                success: true, 
                                address: principal, 
                                walletType: 'internetIdentity',
                                principal: principal
                            });
                        },
                        onError: () => resolve({ success: false, error: 'Connection rejected' })
                    });
                });
            } catch (error) {
                return { success: false, error: 'Internet Identity not available' };
            }
        },

        // Plug Wallet
        async connectPlug() {
            try {
                if (!window.ic?.plug) {
                    window.open('https://plugwallet.ooo/', '_blank');
                    return { success: false, error: 'Please install Plug Wallet' };
                }
                
                const connected = await window.ic.plug.requestConnect({
                    whitelist: ['rdmx6-jaaaa-aaaah-aadma-cai', 'be2us-64aaa-aaaah-qabla-cai'],
                    host: 'https://ic0.app'
                });
                
                if (connected) {
                    const principal = await window.ic.plug.agent.getPrincipal();
                    return { 
                        success: true, 
                        address: principal.toString(), 
                        walletType: 'plug',
                        principal: principal.toString()
                    };
                }
                
                return { success: false, error: 'Connection rejected' };
            } catch (error) {
                return { success: false, error: error.message };
            }
        },

        // Stoic Wallet
        async connectStoic() {
            try {
                if (!window.ic?.stoic) {
                    window.open('https://www.stoicwallet.com/', '_blank');
                    return { success: false, error: 'Please install Stoic Wallet' };
                }
                
                const connected = await window.ic.stoic.requestConnect();
                if (connected) {
                    const principal = await window.ic.stoic.getPrincipal();
                    return { 
                        success: true, 
                        address: principal.toString(), 
                        walletType: 'stoic',
                        principal: principal.toString()
                    };
                }
                
                return { success: false, error: 'Connection rejected' };
            } catch (error) {
                return { success: false, error: error.message };
            }
        },

        // Bitfinity Wallet
        async connectBitfinity() {
            return { success: false, error: 'Bitfinity integration coming soon' };
        },

        // NFID
        async connectNFID() {
            return { success: false, error: 'NFID integration coming soon' };
        },

        // AstroX
        async connectAstroX() {
            return { success: false, error: 'AstroX integration coming soon' };
        },

        // MetaMask
        async connectMetaMask() {
            try {
                if (!window.ethereum) {
                    window.open('https://metamask.io/', '_blank');
                    return { success: false, error: 'Please install MetaMask' };
                }
                
                const accounts = await window.ethereum.request({ 
                    method: 'eth_requestAccounts' 
                });
                
                if (accounts.length > 0) {
                    return { 
                        success: true, 
                        address: accounts[0], 
                        walletType: 'metamask'
                    };
                }
                
                return { success: false, error: 'Connection rejected' };
            } catch (error) {
                return { success: false, error: error.message };
            }
        },

        // Phantom
        async connectPhantom() {
            try {
                if (!window.solana?.isPhantom) {
                    window.open('https://phantom.app/', '_blank');
                    return { success: false, error: 'Please install Phantom Wallet' };
                }
                
                const response = await window.solana.connect();
                if (response.publicKey) {
                    return { 
                        success: true, 
                        address: response.publicKey.toString(), 
                        walletType: 'phantom'
                    };
                }
                
                return { success: false, error: 'Connection rejected' };
            } catch (error) {
                return { success: false, error: error.message };
            }
        },

        // WalletConnect
        async connectWalletConnect() {
            return { success: false, error: 'WalletConnect integration coming soon' };
        }
    };
}

// Universal connectWallet function that works everywhere
if (typeof window.connectWallet === 'undefined') {
    
    window.connectWallet = async function(walletType) {
        try {
            
            // Show connecting state
            const statusEl = document.getElementById('walletStatus') || 
                           document.getElementById('walletStatusMessage') ||
                           document.querySelector('.wallet-status');
            
            const connectBtn = document.querySelector('.wallet-connect') || 
                             document.getElementById('walletConnectBtn') ||
                             document.querySelector('[onclick*="connectWallet"]');
            
            if (statusEl) {
                statusEl.textContent = `Connecting to ${walletType}...`;
                statusEl.style.display = 'block';
            }
            
            if (connectBtn) {
                connectBtn.disabled = true;
                connectBtn.innerHTML = '<i class="fas fa-spinner fa-spin"></i> Connecting...';
            }
            
            // Call appropriate wallet service
            let result;
            switch(walletType) {
                case 'internet-identity':
                case 'internetIdentity':
                case 'ii':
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
                // Update global state
                window.WALLET_STATE = {
                    connected: true,
                    address: result.address,
                    type: walletType,
                    principal: result.principal || result.address
                };
                
                // Update UI elements
                if (statusEl) {
                    statusEl.textContent = `✅ Connected! ${result.address.substring(0, 10)}...`;
                    statusEl.className = 'wallet-status success';
                }
                
                if (connectBtn) {
                    connectBtn.disabled = false;
                    connectBtn.innerHTML = `✅ ${result.address.substring(0, 8)}...`;
                    connectBtn.style.background = 'linear-gradient(45deg, #4ade80, #22c55e)';
                }
                
                // Close wallet modals
                const modal = document.getElementById('walletModal');
                if (modal) {
                    modal.style.display = 'none';
                    modal.classList.remove('show');
                }
                
                // Show success notification
                showWalletNotification(`${walletType} connected successfully!`, 'success');
                
                
            } else {
                throw new Error(result.error || 'Connection failed');
            }
            
        } catch (error) {
            console.error('❌ Wallet connection error:', error);
            
            // Reset UI
            const statusEl = document.getElementById('walletStatus') || 
                           document.getElementById('walletStatusMessage');
            const connectBtn = document.querySelector('.wallet-connect') || 
                             document.getElementById('walletConnectBtn');
            
            if (statusEl) {
                statusEl.textContent = `❌ Failed: ${error.message}`;
                statusEl.className = 'wallet-status error';
            }
            
            if (connectBtn) {
                connectBtn.disabled = false;
                connectBtn.innerHTML = 'Connect Wallet';
                connectBtn.style.background = '';
            }
            
            // Show error notification
            showWalletNotification(`Failed to connect ${walletType}: ${error.message}`, 'error');
        }
    };
}

// Universal notification function
function showWalletNotification(message, type = 'info') {
    // Remove any existing notifications
    const existingNotification = document.querySelector('.wallet-notification');
    if (existingNotification) {
        existingNotification.remove();
    }
    
    const notification = document.createElement('div');
    notification.className = `wallet-notification ${type}`;
    notification.innerHTML = `
        <div class="notification-content">
            <i class="fas ${type === 'success' ? 'fa-check-circle' : type === 'error' ? 'fa-exclamation-triangle' : 'fa-info-circle'}"></i>
            <span>${message}</span>
        </div>
    `;
    
    // Add styles
    notification.style.cssText = `
        position: fixed;
        top: 20px;
        right: 20px;
        background: ${type === 'success' ? '#4ade80' : type === 'error' ? '#ef4444' : '#3b82f6'};
        color: white;
        padding: 1rem 1.5rem;
        border-radius: 10px;
        box-shadow: 0 10px 30px rgba(0,0,0,0.2);
        z-index: 10000;
        animation: slideInRight 0.3s ease;
        display: flex;
        align-items: center;
        gap: 0.5rem;
        font-weight: 500;
    `;
    
    document.body.appendChild(notification);
    
    // Auto remove after 5 seconds
    setTimeout(() => {
        notification.style.animation = 'slideOutRight 0.3s ease';
        setTimeout(() => notification.remove(), 300);
    }, 5000);
}

// Add CSS animations if not already present
if (!document.querySelector('#wallet-notification-styles')) {
    const styles = document.createElement('style');
    styles.id = 'wallet-notification-styles';
    styles.textContent = `
        @keyframes slideInRight {
            from { transform: translateX(100%); opacity: 0; }
            to { transform: translateX(0); opacity: 1; }
        }
        @keyframes slideOutRight {
            from { transform: translateX(0); opacity: 1; }
            to { transform: translateX(100%); opacity: 0; }
        }
        .wallet-status.success { color: #4ade80; }
        .wallet-status.error { color: #ef4444; }
    `;
    document.head.appendChild(styles);
}


// UBER OF CRYPTO PAYMENTS - VALIDATOR DASHBOARD FRONTEND
// The "driver app" for validators to manage payments and earnings

import { html, css, LitElement } from 'lit';
import { customElement, state, property } from 'lit/decorators.js';
import { Actor } from '@dfinity/agent';

@customElement('validator-dashboard')
export class ValidatorDashboard extends LitElement {
    
    @state() private validatorProfile = null;
    @state() private stakeInfo = null;
    @state() private activeRequests = [];
    @state() private earnings = { daily: 0, monthly: 0, total: 0 };
    @state() private isOnline = false;
    @state() private loading = false;
    @state() private notifications = [];

    static styles = css`
        :host {
            display: block;
            padding: 20px;
            font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            min-height: 100vh;
            color: white;
        }

        .dashboard-container {
            max-width: 1200px;
            margin: 0 auto;
        }

        .header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 30px;
            padding: 20px;
            background: rgba(255, 255, 255, 0.1);
            border-radius: 15px;
            backdrop-filter: blur(10px);
        }

        .status-toggle {
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .toggle-switch {
            position: relative;
            width: 60px;
            height: 30px;
            background: rgba(255, 255, 255, 0.3);
            border-radius: 15px;
            cursor: pointer;
            transition: all 0.3s ease;
        }

        .toggle-switch.active {
            background: #4CAF50;
        }

        .toggle-slider {
            position: absolute;
            top: 3px;
            left: 3px;
            width: 24px;
            height: 24px;
            background: white;
            border-radius: 50%;
            transition: all 0.3s ease;
        }

        .toggle-switch.active .toggle-slider {
            transform: translateX(30px);
        }

        .stats-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
            gap: 20px;
            margin-bottom: 30px;
        }

        .stat-card {
            background: rgba(255, 255, 255, 0.1);
            padding: 20px;
            border-radius: 15px;
            backdrop-filter: blur(10px);
            text-align: center;
        }

        .stat-value {
            font-size: 2em;
            font-weight: bold;
            margin-bottom: 5px;
            color: #FFD700;
        }

        .stat-label {
            font-size: 0.9em;
            opacity: 0.8;
        }

        .main-content {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 30px;
        }

        .section {
            background: rgba(255, 255, 255, 0.1);
            padding: 25px;
            border-radius: 15px;
            backdrop-filter: blur(10px);
        }

        .section-title {
            font-size: 1.3em;
            margin-bottom: 20px;
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .request-card {
            background: rgba(255, 255, 255, 0.1);
            padding: 15px;
            border-radius: 10px;
            margin-bottom: 15px;
            cursor: pointer;
            transition: all 0.3s ease;
        }

        .request-card:hover {
            background: rgba(255, 255, 255, 0.2);
            transform: translateY(-2px);
        }

        .request-amount {
            font-size: 1.2em;
            font-weight: bold;
            color: #4CAF50;
        }

        .request-method {
            background: rgba(0, 0, 0, 0.3);
            padding: 5px 10px;
            border-radius: 15px;
            font-size: 0.8em;
            display: inline-block;
            margin-top: 5px;
        }

        .accept-btn {
            background: linear-gradient(45deg, #4CAF50, #45a049);
            color: white;
            border: none;
            padding: 8px 15px;
            border-radius: 20px;
            cursor: pointer;
            font-weight: bold;
            transition: all 0.3s ease;
            margin-top: 10px;
        }

        .accept-btn:hover {
            transform: scale(1.05);
            box-shadow: 0 5px 15px rgba(76, 175, 80, 0.4);
        }

        .stake-controls {
            display: flex;
            gap: 10px;
            margin-top: 15px;
        }

        .input-group {
            display: flex;
            flex-direction: column;
            gap: 5px;
            flex: 1;
        }

        .input-field {
            padding: 10px;
            border: none;
            border-radius: 10px;
            background: rgba(255, 255, 255, 0.2);
            color: white;
            font-size: 1em;
        }

        .input-field::placeholder {
            color: rgba(255, 255, 255, 0.7);
        }

        .btn {
            background: linear-gradient(45deg, #667eea, #764ba2);
            color: white;
            border: none;
            padding: 10px 20px;
            border-radius: 10px;
            cursor: pointer;
            font-weight: bold;
            transition: all 0.3s ease;
        }

        .btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 5px 15px rgba(0, 0, 0, 0.3);
        }

        .notification {
            background: rgba(255, 193, 7, 0.2);
            border-left: 4px solid #FFC107;
            padding: 15px;
            margin-bottom: 10px;
            border-radius: 5px;
            animation: slideIn 0.3s ease;
        }

        @keyframes slideIn {
            from { transform: translateX(-100%); opacity: 0; }
            to { transform: translateX(0); opacity: 1; }
        }

        .earnings-chart {
            height: 200px;
            background: rgba(255, 255, 255, 0.1);
            border-radius: 10px;
            margin-top: 15px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-style: italic;
            opacity: 0.7;
        }

        .reputation-bar {
            background: rgba(255, 255, 255, 0.3);
            height: 10px;
            border-radius: 5px;
            overflow: hidden;
            margin: 10px 0;
        }

        .reputation-fill {
            background: linear-gradient(90deg, #FF6B6B, #FFD93D, #6BCF7F);
            height: 100%;
            transition: width 0.5s ease;
        }

        @media (max-width: 768px) {
            .main-content {
                grid-template-columns: 1fr;
            }
            
            .stats-grid {
                grid-template-columns: repeat(2, 1fr);
            }
        }
    `;

    async connectedCallback() {
        super.connectedCallback();
        await this.loadValidatorData();
        this.startPolling();
    }

    async loadValidatorData() {
        this.loading = true;
        
        try {
            // Load validator profile, stake info, and recent requests
            // This would integrate with the Motoko canisters we built
            
            this.validatorProfile = {
                displayName: 'Crypto_Validator_Pro',
                reputation: 4.8,
                totalTransactions: 147,
                successRate: 98.6,
                responseTime: 3.2,
                supportedMethods: ['Venmo', 'CashApp', 'Zelle']
            };

            this.stakeInfo = {
                amount: 25000, // 25K ckUSDC
                capacity: 25000, // $25K daily capacity
                utilized: 18750, // $18.75K used today
                earnings: {
                    daily: 125,
                    monthly: 3750,
                    total: 18600
                }
            };

            this.activeRequests = [
                {
                    id: 1,
                    amount: 1000,
                    currency: 'USD',
                    method: 'Venmo',
                    buyer: 'alice.btc',
                    location: 'San Francisco, CA',
                    timePosted: '2 minutes ago',
                    estimatedFee: 5
                },
                {
                    id: 2,
                    amount: 500,
                    currency: 'USD',
                    method: 'CashApp',
                    buyer: 'bob.crypto',
                    location: 'Los Angeles, CA',
                    timePosted: '5 minutes ago',
                    estimatedFee: 2.5
                }
            ];

            this.earnings = this.stakeInfo.earnings;
            
        } catch (error) {
            console.error('Failed to load validator data:', error);
        }
        
        this.loading = false;
    }

    startPolling() {
        // Poll for new requests every 30 seconds
        setInterval(() => {
            this.checkForNewRequests();
        }, 30000);
    }

    async checkForNewRequests() {
        // Simulate new request notification
        if (Math.random() < 0.3) { // 30% chance every 30 seconds
            const newRequest = {
                id: Date.now(),
                amount: Math.floor(Math.random() * 2000) + 100,
                currency: 'USD',
                method: ['Venmo', 'CashApp', 'Zelle'][Math.floor(Math.random() * 3)],
                buyer: `user_${Math.floor(Math.random() * 1000)}`,
                location: 'Near you',
                timePosted: 'Just now',
                estimatedFee: Math.floor(Math.random() * 10) + 1
            };

            this.activeRequests = [newRequest, ...this.activeRequests];
            this.showNotification(`New ${newRequest.method} request: $${newRequest.amount}`);
        }
    }

    showNotification(message) {
        const notification = { id: Date.now(), message };
        this.notifications = [notification, ...this.notifications.slice(0, 4)];
        
        // Auto-remove after 5 seconds
        setTimeout(() => {
            this.notifications = this.notifications.filter(n => n.id !== notification.id);
        }, 5000);
    }

    toggleOnlineStatus() {
        this.isOnline = !this.isOnline;
        this.showNotification(this.isOnline ? 'You are now ONLINE and accepting requests' : 'You are now OFFLINE');
    }

    acceptRequest(request) {
        this.activeRequests = this.activeRequests.filter(r => r.id !== request.id);
        this.showNotification(`Request accepted! $${request.amount} via ${request.method}`);
        
        // In real implementation, this would call the PaymentMatcher canister
        console.log('Accepting request:', request);
    }

    async addStake() {
        const stakeAmount = this.shadowRoot.querySelector('#stakeAmount').value;
        if (!stakeAmount || isNaN(stakeAmount)) {
            this.showNotification('Please enter a valid stake amount');
            return;
        }

        this.showNotification(`Adding $${stakeAmount} to stake...`);
        
        // In real implementation, this would call the ValidatorStaking canister
        setTimeout(() => {
            this.stakeInfo.amount += parseInt(stakeAmount);
            this.stakeInfo.capacity += parseInt(stakeAmount);
            this.showNotification(`Successfully added $${stakeAmount} to stake!`);
            this.shadowRoot.querySelector('#stakeAmount').value = '';
        }, 2000);
    }

    render() {
        if (this.loading) {
            return html`<div style="text-align: center; padding: 50px;">Loading validator dashboard...</div>`;
        }

        const utilizationPercent = (this.stakeInfo.utilized / this.stakeInfo.capacity) * 100;
        const reputationPercent = (this.validatorProfile.reputation / 5) * 100;

        return html`
            <div class="dashboard-container">
                <!-- Header -->
                <div class="header">
                    <div>
                        <h1>🚀 Validator Dashboard</h1>
                        <p>Welcome back, ${this.validatorProfile.displayName}!</p>
                    </div>
                    <div class="status-toggle">
                        <span>${this.isOnline ? 'ONLINE' : 'OFFLINE'}</span>
                        <div class="toggle-switch ${this.isOnline ? 'active' : ''}" @click=${this.toggleOnlineStatus}>
                            <div class="toggle-slider"></div>
                        </div>
                    </div>
                </div>

                <!-- Notifications -->
                ${this.notifications.map(notification => html`
                    <div class="notification">
                        🔔 ${notification.message}
                    </div>
                `)}

                <!-- Stats Grid -->
                <div class="stats-grid">
                    <div class="stat-card">
                        <div class="stat-value">$${this.earnings.daily}</div>
                        <div class="stat-label">Daily Earnings</div>
                    </div>
                    <div class="stat-card">
                        <div class="stat-value">$${this.earnings.monthly}</div>
                        <div class="stat-label">Monthly Earnings</div>
                    </div>
                    <div class="stat-card">
                        <div class="stat-value">⭐ ${this.validatorProfile.reputation}</div>
                        <div class="stat-label">Reputation Score</div>
                    </div>
                    <div class="stat-card">
                        <div class="stat-value">${utilizationPercent.toFixed(1)}%</div>
                        <div class="stat-label">Capacity Used Today</div>
                    </div>
                </div>

                <!-- Main Content -->
                <div class="main-content">
                    <!-- Payment Requests -->
                    <div class="section">
                        <div class="section-title">
                            💰 Available Payment Requests
                        </div>
                        
                        ${this.activeRequests.length === 0 ? html`
                            <p style="text-align: center; opacity: 0.7; padding: 20px;">
                                No active requests. ${this.isOnline ? 'Waiting for new requests...' : 'Go online to see requests!'}
                            </p>
                        ` : ''}

                        ${this.activeRequests.map(request => html`
                            <div class="request-card">
                                <div class="request-amount">$${request.amount} ${request.currency}</div>
                                <div>👤 ${request.buyer} • 📍 ${request.location}</div>
                                <div>⏰ ${request.timePosted} • 💰 $${request.estimatedFee} fee</div>
                                <div class="request-method">${request.method}</div>
                                <button class="accept-btn" @click=${() => this.acceptRequest(request)}>
                                    Accept Request
                                </button>
                            </div>
                        `)}
                    </div>

                    <!-- Validator Stats & Controls -->
                    <div class="section">
                        <div class="section-title">
                            ⚡ Validator Stats & Controls
                        </div>
                        
                        <div style="margin-bottom: 20px;">
                            <strong>Stake Information:</strong>
                            <div>💎 Staked: $${this.stakeInfo.amount.toLocaleString()} ckUSDC</div>
                            <div>📊 Daily Capacity: $${this.stakeInfo.capacity.toLocaleString()}</div>
                            <div>🔥 Utilization: ${utilizationPercent.toFixed(1)}%</div>
                        </div>

                        <div style="margin-bottom: 20px;">
                            <strong>Reputation:</strong>
                            <div class="reputation-bar">
                                <div class="reputation-fill" style="width: ${reputationPercent}%"></div>
                            </div>
                            <div>⭐ ${this.validatorProfile.reputation}/5.0 • 🎯 ${this.validatorProfile.successRate}% success rate</div>
                        </div>

                        <div class="stake-controls">
                            <div class="input-group">
                                <input type="number" id="stakeAmount" class="input-field" placeholder="Amount to stake ($)">
                            </div>
                            <button class="btn" @click=${this.addStake}>Add Stake</button>
                        </div>

                        <div style="margin-top: 20px;">
                            <strong>Supported Payment Methods:</strong>
                            <div style="margin-top: 10px;">
                                ${this.validatorProfile.supportedMethods.map(method => html`
                                    <span class="request-method" style="margin-right: 10px;">${method}</span>
                                `)}
                            </div>
                        </div>

                        <div class="earnings-chart">
                            📈 Earnings Chart Coming Soon
                        </div>
                    </div>
                </div>
            </div>
        `;
    }
}

// Export for use in other modules
export { ValidatorDashboard };

// Initialize when DOM is ready
if (typeof window !== 'undefined') {
    window.customElements.define('validator-dashboard', ValidatorDashboard);
}

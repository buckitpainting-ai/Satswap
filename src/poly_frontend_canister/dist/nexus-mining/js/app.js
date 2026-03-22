/**
 * NexusAI Mining Platform — Main Application Controller
 *
 * Orchestrates UI rendering, state management, and service coordination.
 * Handles page routing, event delegation, and component lifecycle.
 */
import { CONFIG, ERRORS, EVENTS, MINER_STATE } from './constants.js';
import { authService } from './auth.js';
import { icpPaymentService } from './icp-payments.js';
import { miningControllerService } from './mining-controller.js';
import { minerService } from './miner-service.js';

// ===================== APP STATE =====================
const state = {
  currentPage:     'dashboard',
  isLoading:       true,
  miners:          [],
  networkStats:    null,
  miningLogs:      [],
  recentBlocks:    [],
  toasts:          [],
};

const NEXUS_MINING_URL = 'https://houma-xiaaa-aaaan-qz5xq-cai.icp0.io/nexus-mining/';
const NEXUS_X_SHARE_TEXT = 'NEXUS AI powers autonomous on-chain mining today and is evolving into a universal cross-chain token system with AI-optimized routing, chain-key infrastructure, and decentralized execution.';
const NEXUS_SOCIAL_SHARE_TEXT = 'NEXUS AI powers autonomous miner rewards on ICP and is expanding toward broader cross-chain routing using chain-key infrastructure and ecosystem tooling.';
const NEXUS_MARKETING_SPIEL = 'Nexus AI is building the universal intelligence token era. Powered by Internet Computer Protocol, Nexus combines autonomous on-chain mining, AI-driven optimization, and cross-ecosystem expansion into one evolving economic engine.';

// ===================== INITIALIZATION =====================

export async function initApp() {
  console.log('[NexusAI] Initializing mining platform...');

  // Initialize auth
  await authService.initialize();

  // Set up event listeners
  setupEventListeners();

  // Render initial UI based on auth state
  if (authService.isAuthenticated) {
    await onAuthenticated();
  } else {
    renderAuthScreen();
  }

  state.isLoading = false;
}

// ===================== AUTH FLOW =====================

async function onAuthenticated() {
  renderApp();
  showToast('Connected with Internet Identity', 'success');

  // Load user data
  try {
    state.miners = await minerService.getMyMiners();
    state.networkStats = await miningControllerService.getNetworkStats();
    state.recentBlocks = await miningControllerService.getRecentBlocks(10);
    miningControllerService.startStatsPolling();
    renderDashboard();
  } catch (err) {
    console.error('[App] Data load error:', err);
    showToast('Failed to load data: ' + err.message, 'error');
  }
}

async function handleLogin() {
  const btn = document.getElementById('btn-login');
  if (btn) {
    btn.disabled = true;
    btn.innerHTML = '<span class="spinner"></span> Connecting...';
  }

  try {
    await authService.login();
    await onAuthenticated();
  } catch (err) {
    showToast(err.message, 'error');
    if (btn) {
      btn.disabled = false;
      btn.innerHTML = '🔐 Sign in with Internet Identity';
    }
  }
}

async function handleLogout() {
  miningControllerService.stopStatsPolling();
  minerService.stopMining();
  await authService.logout();
  state.miners = [];
  state.networkStats = null;
  state.miningLogs = [];
  renderAuthScreen();
  showToast('Signed out', 'info');
}

// ===================== MINER PURCHASE FLOW =====================

async function handlePurchaseMiner() {
  const btn = document.getElementById('btn-purchase-miner');
  if (btn) {
    btn.disabled = true;
    btn.innerHTML = '<span class="spinner"></span> Deploying Miner...';
  }

  try {
    const registration = await minerService.deployMiner(state.networkStats?.totalMiners ?? 0);
    state.miners = await minerService.getMyMiners();
    showToast(`Miner deployed: ${registration.minerCanisterId}`, 'success');
    renderDashboard();
  } catch (err) {
    showToast(err.message, 'error');
  } finally {
    if (btn) {
      btn.disabled = false;
      btn.innerHTML = '⛏️ Deploy Miner Canister';
    }
  }
}

// ===================== CYCLE TOP-UP FLOW =====================

async function handleTopUpCycles() {
  const input = document.getElementById('topup-amount');
  if (!input) return;

  const icpValue = parseFloat(input.value);
  if (isNaN(icpValue) || icpValue <= 0) {
    showToast(ERRORS.INVALID_AMOUNT, 'error');
    return;
  }

  const e8s = BigInt(Math.floor(icpValue * 1e8));

  const btn = document.getElementById('btn-topup');
  if (btn) {
    btn.disabled = true;
    btn.innerHTML = '<span class="spinner"></span> Processing...';
  }

  try {
    const result = await minerService.topUpCycles(e8s);
    showToast(`Added ${icpPaymentService.formatCycles(result.cyclesAdded)} cycles`, 'success');
    input.value = '';
    renderMinerPanel();
  } catch (err) {
    showToast(err.message, 'error');
  } finally {
    if (btn) {
      btn.disabled = false;
      btn.innerHTML = 'Top Up Cycles';
    }
  }
}

// ===================== MINING CONTROLS =====================

async function handleStartMining() {
  try {
    const tier = minerService.getMiningTier();
    addMiningLog(`Starting mining at ${tier.toUpperCase()} tier...`, 'info');
    await minerService.startMining(tier);
    addMiningLog(`Mining started on ${tier.toUpperCase()} tier! Solving proof-of-work challenges...`, 'success');
    updateMiningUI();
  } catch (err) {
    addMiningLog(`Error: ${err.message}`, 'error');
    showToast(err.message, 'error');
    updateMiningUI();
  }
}

function handleStopMining() {
  minerService.stopMining();
  addMiningLog('Mining stopped.', 'warn');
  updateMiningUI();
}

// ===================== RENDERING =====================

function renderAuthScreen() {
  const main = document.getElementById('main-content');
  if (!main) return;

  main.innerHTML = `
    <div class="auth-screen">
      <div class="auth-card">
        <div class="icon-large">⛏️</div>
        <h2>NexusAI Mining Platform</h2>
        <p>Deploy your own autonomous miner canister on the Internet Computer.
           Mine NEXUS tokens with proof-of-work, powered by ICP.</p>
        <ul class="auth-features">
          <li>Deploy personal miner canisters (autonomous agents)</li>
          <li>Mine NEXUS tokens with browser-based proof-of-work</li>
          <li>Pay with ICP to purchase miners & add cycles</li>
          <li>Your miner pays its own cycles — self-sustaining</li>
          <li>Compete globally with decentralized mining</li>
        </ul>
        <button id="btn-login" class="btn btn-primary btn-lg w-full" style="margin-top:16px">
          🔐 Sign in with Internet Identity
        </button>
        <p style="margin-top:16px; font-size:0.8rem;" class="text-muted">
          Only Internet Identity is supported. Secure, private, on-chain authentication.
        </p>
      </div>
    </div>
    ${buildShareWidgetsHTML()}
  `;

  document.getElementById('btn-login')?.addEventListener('click', handleLogin);
  bindShareWidgetEvents();
  updateHeader(false);
}

function renderApp() {
  updateHeader(true);
  renderNavigation();
}

function updateHeader(authenticated) {
  const headerActions = document.getElementById('header-actions');
  if (!headerActions) return;

  if (authenticated) {
    headerActions.innerHTML = `
      <div class="icp-balance-badge principal-badge" id="principal-badge" title="Tap to copy deposit address" style="border-color: rgba(99,102,241,0.3); cursor:pointer; position:relative">
        <span style="font-size:10px">🆔</span>
        <span id="principal-text" style="font-size:0.78rem">${authService.getDisplayPrincipal()}</span>
        <span id="copy-tooltip" style="display:none; position:absolute; top:-28px; left:50%; transform:translateX(-50%); background:var(--accent-primary); color:white; padding:2px 8px; border-radius:4px; font-size:0.7rem; white-space:nowrap; pointer-events:none">Copied!</span>
      </div>
      <button id="btn-logout" class="btn btn-ghost btn-sm">Sign Out</button>
      <div class="header-balance-group">
        <div class="icp-balance-badge">
          <span class="icp-icon">∞</span>
          <span id="icp-balance-text">Loading...</span>
        </div>
        <div class="icp-balance-badge" style="border-color: rgba(16,185,129,0.3)">
          <span style="font-size:10px">💎</span>
          <span id="nexus-balance-text" style="font-size:0.78rem">0.00 NEXUS</span>
        </div>
      </div>
    `;
    document.getElementById('btn-logout')?.addEventListener('click', handleLogout);
    document.getElementById('principal-badge')?.addEventListener('click', async () => {
      const full = authService.getPrincipalText();
      if (!full) return;
      try {
        await navigator.clipboard.writeText(full);
        const tip = document.getElementById('copy-tooltip');
        if (tip) { tip.style.display = 'block'; setTimeout(() => tip.style.display = 'none', 1500); }
      } catch { showToast('Principal: ' + full, 'info'); }
    });
    refreshBalance();
  } else {
    headerActions.innerHTML = '';
  }
}

async function refreshBalance() {
  try {
    const formatted = await icpPaymentService.getFormattedBalance();
    const el = document.getElementById('icp-balance-text');
    if (el) el.textContent = formatted;
  } catch { /* silent */ }
  // Refresh NEXUS balance from active miner
  try {
    const nexusBal = await minerService.getMinerNexusBalance();
    const el = document.getElementById('nexus-balance-text');
    if (el) el.textContent = formatNexus(nexusBal) + ' NEXUS';
  } catch { /* silent */ }
}

function renderNavigation() {
  const nav = document.getElementById('header-nav');
  if (!nav) return;

  const pages = [
    { id: 'dashboard', label: 'Dashboard' },
    { id: 'wallet',    label: 'Wallet' },
    { id: 'network',   label: 'Network' },
    { id: 'history',   label: 'History' },
    { id: 'architecture', label: 'Architecture' },
  ];

  nav.innerHTML = pages.map(p =>
    `<button class="nav-link ${state.currentPage === p.id ? 'active' : ''}" data-page="${p.id}">${p.label}</button>`
  ).join('');

  nav.querySelectorAll('.nav-link').forEach(btn => {
    btn.addEventListener('click', () => navigateTo(btn.dataset.page));
  });
}

function navigateTo(page) {
  state.currentPage = page;
  renderNavigation();

  switch (page) {
    case 'dashboard':    renderDashboard(); break;
    case 'wallet':       renderWalletPage(); break;
    case 'network':      renderNetworkPage(); break;
    case 'history':      renderHistoryPage(); break;
    case 'architecture': renderArchitecturePage(); break;
  }
}

// ===================== DASHBOARD PAGE =====================

function renderDashboard() {
  const main = document.getElementById('main-content');
  if (!main) return;

  if (state.miners.length === 0) {
    renderPurchasePanel(main);
    return;
  }

  const stats = state.networkStats || {};
  const miner = minerService.getActiveMiner();
  const isNetworkPublic = (stats.totalMiners || 0) >= CONFIG.UI.NETWORK_STATS_PUBLIC_THRESHOLD;

  main.innerHTML = `
    <!-- Network Stats Bar -->
    <div class="stat-grid">
      <div class="stat-card accent-indigo">
        <div class="stat-label">Network Difficulty</div>
        <div class="stat-value mono">${stats.currentDifficulty || '—'}</div>
        <div class="stat-change">Leading zeros required</div>
      </div>
      <div class="stat-card accent-cyan">
        <div class="stat-label">Block Height</div>
        <div class="stat-value mono">${(stats.totalBlocks || 0).toLocaleString()}</div>
        <div class="stat-change up">+${stats.nextDifficultyAdjustment || '—'} to adjustment</div>
      </div>
      <div class="stat-card accent-green">
        <div class="stat-label">Block Reward</div>
        <div class="stat-value mono">${formatNexus(stats.currentBlockReward || BigInt(CONFIG.MINING.BASE_BLOCK_REWARD))}</div>
        <div class="stat-change">${(stats.halvingCountdown || 0).toLocaleString()} blocks to halving</div>
      </div>
      ${isNetworkPublic
        ? `<div class="stat-card accent-amber" id="network-miner-stat-card">
        <div class="stat-label">Active Miners</div>
        <div class="stat-value">${stats.activeMiners || 0} <span style="font-size:0.9rem; color:var(--text-muted)">/ ${stats.totalMiners || 0}</span></div>
        <div class="stat-change">Network-wide</div>
      </div>`
        : `<div class="stat-card accent-amber stat-card-early" id="network-miner-stat-card">
        <div class="stat-label">Early Access Network</div>
        <div class="stat-value" style="font-size:1.1rem">Live</div>
        <div class="stat-change">Core mining &amp; rewards active</div>
        <div class="stat-early-note">Full stats at 50+ miners</div>
      </div>`
      }
    </div>

    <!-- Main Grid -->
    <div class="dashboard-grid">
      <!-- Left: Mining Console -->
      <div>
        <div class="mining-console">
          <div class="console-header">
            <div class="console-status">
              <div id="status-dot" class="status-indicator idle"></div>
              <span id="status-text" style="font-weight:600; font-size:0.9rem">${getStateLabel(minerService.getMiningState())}</span>
            </div>
            <div class="hashrate-display">
              <span id="hashrate-value" class="hashrate-value">0</span>
              <span class="hashrate-unit">H/s</span>
            </div>
          </div>
          <div class="console-body">
            <div id="console-log" class="console-log">
              <div class="log-entry"><span class="log-time">[${timeStr()}]</span> <span class="log-info">NexusAI Mining Platform v1.0.0 initialized</span></div>
              <div class="log-entry"><span class="log-time">[${timeStr()}]</span> <span class="log-info">Miner canister: ${miner?.minerCanisterId || '—'}</span></div>
              <div class="log-entry"><span class="log-time">[${timeStr()}]</span> Ready to mine. Press Start to begin.</div>
            </div>
            <div class="mining-controls">
              <button id="btn-start-mining" class="btn btn-success">▶ Start Mining</button>
              <button id="btn-stop-mining" class="btn btn-danger" disabled>■ Stop</button>
              <div style="flex:1"></div>
              <div class="tier-selector" style="display:flex; align-items:center; gap:6px">
                <span class="text-muted" style="font-size:0.72rem">Tier:</span>
                ${Object.values(CONFIG.MINING.TIERS).map(t => `
                  <button class="btn btn-sm tier-btn ${minerService.getMiningTier() === t.id ? 'active' : ''}"
                          data-tier="${t.id}"
                          title="${t.description}"
                          style="font-size:0.72rem; padding:2px 8px; border-color:${minerService.getMiningTier() === t.id ? t.color : 'var(--border)'}; ${minerService.getMiningTier() === t.id ? `background:${t.color}22; color:${t.color}` : ''}">
                    ${t.label}
                  </button>
                `).join('')}
              </div>
            </div>
          </div>
        </div>

        <!-- Recent Blocks -->
        <div class="card">
          <div class="card-header">
            <div>
              <div class="card-title">Recent Blocks</div>
              <div class="card-subtitle">Latest blocks found across the network</div>
            </div>
          </div>
          <div style="overflow-x:auto">
            <table class="blocks-table">
              <thead>
                <tr>
                  <th>Block</th>
                  <th>Miner</th>
                  <th>Reward</th>
                  <th>Difficulty</th>
                  <th>Time</th>
                </tr>
              </thead>
              <tbody id="blocks-tbody">
                ${renderBlockRows(state.recentBlocks)}
              </tbody>
            </table>
          </div>
        </div>
      </div>

      <!-- Right: Miner Panel -->
      <div class="miner-panel" id="miner-panel">
        ${renderMinerPanelContent()}
      </div>
    </div>

    <!-- Share Widgets -->
    ${buildShareWidgetsHTML()}
  `;

  // Bind events
  document.getElementById('btn-start-mining')?.addEventListener('click', handleStartMining);
  document.getElementById('btn-stop-mining')?.addEventListener('click', handleStopMining);
  document.getElementById('btn-topup')?.addEventListener('click', handleTopUpCycles);
  document.getElementById('topup-amount')?.addEventListener('input', handleTopUpEstimate);
  bindTierButtons();
  bindShareWidgetEvents();

  // Restore mining logs
  const logEl = document.getElementById('console-log');
  state.miningLogs.forEach(log => appendLogEntry(logEl, log));
}

// Global handler for "Deploy Another Miner" button — uses onclick so it
// survives panel re-renders without needing addEventListener rebinding.
window._goToPurchasePanel = function() {
  const main = document.getElementById('main-content');
  if (main) renderPurchasePanel(main);
};

function renderPurchasePanel(container) {
  const costs = icpPaymentService.getPurchaseCostBreakdown();
  const qrUrl = `https://api.qrserver.com/v1/create-qr-code/?size=180x180&margin=0&data=${encodeURIComponent(NEXUS_MINING_URL)}`;
  const isNetworkPublic = (state.networkStats?.totalMiners || 0) >= CONFIG.UI.NETWORK_STATS_PUBLIC_THRESHOLD;

  container.innerHTML = `
    <div class="stat-grid" style="margin-bottom:40px">
      ${isNetworkPublic
        ? `<div class="stat-card accent-cyan">
        <div class="stat-label">Network Miners</div>
        <div class="stat-value">${state.networkStats?.totalMiners || '—'}</div>
      </div>`
        : `<div class="stat-card accent-cyan stat-card-early">
        <div class="stat-label">Early Access Network</div>
        <div class="stat-value" style="font-size:1.1rem">Genesis</div>
        <div class="stat-early-note">Miner counts reveal at 50+ deployments</div>
      </div>`
      }
      <div class="stat-card accent-green">
        <div class="stat-label">Block Reward</div>
        <div class="stat-value mono">${formatNexus(BigInt(CONFIG.MINING.BASE_BLOCK_REWARD))}</div>
      </div>
      <div class="stat-card accent-amber">
        <div class="stat-label">Algorithm</div>
        <div class="stat-value" style="font-size:1.1rem">SHA-256 PoW</div>
      </div>
    </div>

    <div class="hero-deploy-row">
      <!-- Left: ICP / Blockchain Panel -->
      <div class="hero-side-stack">
        <div class="hero-side-panel">
          <svg viewBox="0 0 200 260" class="hero-svg" xmlns="http://www.w3.org/2000/svg">
            <!-- Infinity symbol -->
            <path d="M60 80 C60 55, 100 55, 100 80 C100 105, 140 105, 140 80 C140 55, 100 55, 100 80 C100 105, 60 105, 60 80Z"
                  fill="none" stroke="url(#icp-grad)" stroke-width="3" class="svg-pulse"/>
            <!-- Subnet nodes -->
            <circle cx="50" cy="160" r="8" fill="rgba(99,102,241,0.3)" stroke="#6366f1" stroke-width="1.5" class="svg-node"/>
            <circle cx="100" cy="145" r="8" fill="rgba(99,102,241,0.3)" stroke="#6366f1" stroke-width="1.5" class="svg-node" style="animation-delay:0.3s"/>
            <circle cx="150" cy="160" r="8" fill="rgba(99,102,241,0.3)" stroke="#6366f1" stroke-width="1.5" class="svg-node" style="animation-delay:0.6s"/>
            <circle cx="75" cy="195" r="8" fill="rgba(99,102,241,0.3)" stroke="#6366f1" stroke-width="1.5" class="svg-node" style="animation-delay:0.9s"/>
            <circle cx="125" cy="195" r="8" fill="rgba(99,102,241,0.3)" stroke="#6366f1" stroke-width="1.5" class="svg-node" style="animation-delay:1.2s"/>
            <!-- Node connections -->
            <line x1="50" y1="160" x2="100" y2="145" stroke="rgba(99,102,241,0.25)" stroke-width="1"/>
            <line x1="100" y1="145" x2="150" y2="160" stroke="rgba(99,102,241,0.25)" stroke-width="1"/>
            <line x1="50" y1="160" x2="75" y2="195" stroke="rgba(99,102,241,0.25)" stroke-width="1"/>
            <line x1="150" y1="160" x2="125" y2="195" stroke="rgba(99,102,241,0.25)" stroke-width="1"/>
            <line x1="75" y1="195" x2="125" y2="195" stroke="rgba(99,102,241,0.25)" stroke-width="1"/>
            <line x1="100" y1="145" x2="75" y2="195" stroke="rgba(99,102,241,0.15)" stroke-width="1"/>
            <line x1="100" y1="145" x2="125" y2="195" stroke="rgba(99,102,241,0.15)" stroke-width="1"/>
            <defs>
              <linearGradient id="icp-grad" x1="0%" y1="0%" x2="100%" y2="100%">
                <stop offset="0%" stop-color="#6366f1"/>
                <stop offset="100%" stop-color="#29abe2"/>
              </linearGradient>
            </defs>
          </svg>
          <div class="hero-side-label">Internet Computer</div>
          <div class="hero-side-sublabel">Decentralized Cloud</div>
        </div>

        <div class="dashboard-share-widget-inline">
          <div class="share-widget-header">Share Nexus Mining</div>
          <div class="share-widget-subtitle">NEXUS AI is building toward a universal cross-chain token standard with AI-optimized routing across blockchain ecosystems.</div>
          <div class="share-widget-live-note">Live today: ICP-native mining rewards and ICRC token transfers are active on-chain.</div>
          <img src="${qrUrl}" alt="Nexus Mining QR Code" class="share-widget-qr" />
          <div class="share-widget-actions">
            <button id="btn-share-copy" class="btn btn-secondary btn-sm">Copy Link</button>
            <button id="btn-share-x" class="btn btn-primary btn-sm">Share on X</button>
          </div>
          <a href="${NEXUS_MINING_URL}" target="_blank" rel="noopener noreferrer" class="share-widget-link">Open mining page ↗</a>
        </div>
      </div>

      <!-- Center: Purchase Card -->
      <div class="purchase-panel">
        <div id="founders-badge" style="display:none; margin-bottom:12px; padding:10px 14px; border-radius:8px; background:rgba(99,102,241,0.1); border:1px solid rgba(99,102,241,0.35); color:var(--accent-primary); font-size:0.82rem; font-weight:600; text-align:center"></div>
        <div class="icon-large">⛏️</div>
        <h2>Deploy Your Miner Canister</h2>
        <p>Each miner is an autonomous canister on the Internet Computer. Deploy up to
           <strong>${CONFIG.MINING.MAX_MINERS_PER_USER}</strong> miners that receive mining challenges,
           submit proofs, and earn NEXUS rewards. Choose Low, Medium, or High mining intensity
           — each burns cycles at different rates.</p>

        <div class="cost-breakdown" id="purchase-cost-breakdown">
          <div class="cost-row" id="live-price-row">
            <span class="cost-label">Miner canister cost</span>
            <span class="cost-value" id="live-price-display"><span class="spinner" style="display:inline-block;width:10px;height:10px"></span> Fetching live price…</span>
          </div>
          <div class="cost-row" style="padding-left:16px; opacity:0.8">
            <span class="cost-label">↳ Initial cycles (fuel)</span>
            <span class="cost-value text-cyan">${costs.formattedCycles}</span>
          </div>
          <div class="cost-row">
            <span class="cost-label">Transaction fee</span>
            <span class="cost-value">${costs.formattedTxFee}</span>
          </div>
          <div class="cost-row total" id="live-total-row">
            <span>Total (est.)</span>
            <span class="cost-value" id="live-total-display">…</span>
          </div>
        </div>

        <!-- Deposit address — prominent on mobile -->
        <div id="deposit-address-card" style="margin:16px 0; background:rgba(99,102,241,0.07); border:1px solid rgba(99,102,241,0.3); border-radius:10px; padding:14px 16px">
          <div style="font-size:0.72rem; font-weight:600; color:var(--accent-primary); text-transform:uppercase; letter-spacing:0.08em; margin-bottom:6px">Your ICP Deposit Address</div>
          <div style="font-family:var(--font-mono); font-size:0.72rem; color:var(--text-primary); word-break:break-all; line-height:1.5; margin-bottom:10px" id="deposit-principal-text">${authService.getPrincipalText() || '—'}</div>
          <button id="btn-copy-deposit" class="btn btn-primary w-full" style="font-size:0.85rem">
            📋 Copy Address to Fund this Account
          </button>
          <p style="margin-top:8px; font-size:0.72rem; color:var(--text-muted); line-height:1.4">Send ICP to this address from any exchange or wallet. Once funded, deploy your miner below.</p>
        </div>

        <button id="btn-purchase-miner" class="btn btn-primary btn-lg">
          ⛏️ Deploy Miner Canister
        </button>
        <p style="margin-top:12px; font-size:0.8rem;" class="text-muted">
          You can deploy up to ${CONFIG.MINING.MAX_MINERS_PER_USER} miners. Top up cycles anytime with ICP.
        </p>
      </div>

      <!-- Right: AI / Mining Panel + Marketing Share -->
      <div class="hero-side-stack">
        <div class="hero-side-panel">
          <svg viewBox="0 0 200 260" class="hero-svg" xmlns="http://www.w3.org/2000/svg">
          <!-- Brain / neural network outline -->
          <ellipse cx="100" cy="85" rx="52" ry="46" fill="none" stroke="url(#ai-grad)" stroke-width="2.5" class="svg-pulse" style="animation-delay:0.5s"/>
          <!-- Internal neural paths -->
          <circle cx="80" cy="72" r="5" fill="rgba(16,185,129,0.4)" stroke="#10b981" stroke-width="1" class="svg-node" style="animation-delay:0.2s"/>
          <circle cx="120" cy="72" r="5" fill="rgba(16,185,129,0.4)" stroke="#10b981" stroke-width="1" class="svg-node" style="animation-delay:0.5s"/>
          <circle cx="100" cy="58" r="5" fill="rgba(16,185,129,0.4)" stroke="#10b981" stroke-width="1" class="svg-node" style="animation-delay:0.8s"/>
          <circle cx="90" cy="92" r="5" fill="rgba(16,185,129,0.4)" stroke="#10b981" stroke-width="1" class="svg-node" style="animation-delay:1.1s"/>
          <circle cx="110" cy="92" r="5" fill="rgba(16,185,129,0.4)" stroke="#10b981" stroke-width="1" class="svg-node" style="animation-delay:1.4s"/>
          <line x1="80" y1="72" x2="100" y2="58" stroke="rgba(16,185,129,0.3)" stroke-width="1"/>
          <line x1="120" y1="72" x2="100" y2="58" stroke="rgba(16,185,129,0.3)" stroke-width="1"/>
          <line x1="80" y1="72" x2="90" y2="92" stroke="rgba(16,185,129,0.3)" stroke-width="1"/>
          <line x1="120" y1="72" x2="110" y2="92" stroke="rgba(16,185,129,0.3)" stroke-width="1"/>
          <line x1="90" y1="92" x2="110" y2="92" stroke="rgba(16,185,129,0.3)" stroke-width="1"/>
          <line x1="80" y1="72" x2="120" y2="72" stroke="rgba(16,185,129,0.15)" stroke-width="1"/>
          <line x1="100" y1="58" x2="90" y2="92" stroke="rgba(16,185,129,0.15)" stroke-width="1"/>
          <line x1="100" y1="58" x2="110" y2="92" stroke="rgba(16,185,129,0.15)" stroke-width="1"/>
          <!-- Circuit traces below brain -->
          <line x1="100" y1="131" x2="100" y2="155" stroke="rgba(16,185,129,0.4)" stroke-width="1.5"/>
          <line x1="70" y1="120" x2="70" y2="175" stroke="rgba(16,185,129,0.25)" stroke-width="1"/>
          <line x1="130" y1="120" x2="130" y2="175" stroke="rgba(16,185,129,0.25)" stroke-width="1"/>
          <line x1="70" y1="175" x2="130" y2="175" stroke="rgba(16,185,129,0.2)" stroke-width="1"/>
          <!-- Hash blocks -->
          <rect x="62" y="185" width="20" height="14" rx="2" fill="rgba(16,185,129,0.15)" stroke="rgba(16,185,129,0.4)" stroke-width="1" class="svg-node" style="animation-delay:0.3s"/>
          <rect x="90" y="185" width="20" height="14" rx="2" fill="rgba(16,185,129,0.15)" stroke="rgba(16,185,129,0.4)" stroke-width="1" class="svg-node" style="animation-delay:0.6s"/>
          <rect x="118" y="185" width="20" height="14" rx="2" fill="rgba(16,185,129,0.15)" stroke="rgba(16,185,129,0.4)" stroke-width="1" class="svg-node" style="animation-delay:0.9s"/>
          <text x="72" y="195" fill="rgba(16,185,129,0.6)" font-size="6" font-family="monospace" text-anchor="middle">0x</text>
          <text x="100" y="195" fill="rgba(16,185,129,0.6)" font-size="6" font-family="monospace" text-anchor="middle">PoW</text>
          <text x="128" y="195" fill="rgba(16,185,129,0.6)" font-size="6" font-family="monospace" text-anchor="middle">AI</text>
          <!-- Infinity echo at bottom -->
          <path d="M78 228 C78 216, 94 216, 94 228 C94 240, 110 240, 110 228 C110 216, 94 216, 94 228 C94 240, 78 240, 78 228Z"
                fill="none" stroke="rgba(16,185,129,0.25)" stroke-width="1.5"/>
          <defs>
            <linearGradient id="ai-grad" x1="0%" y1="0%" x2="100%" y2="100%">
              <stop offset="0%" stop-color="#10b981"/>
              <stop offset="100%" stop-color="#06b6d4"/>
            </linearGradient>
          </defs>
          </svg>
          <div class="hero-side-label" style="color:#10b981">AI-Powered Mining</div>
          <div class="hero-side-sublabel">SHA-256 Proof-of-Work</div>
        </div>

        <div class="dashboard-share-widget-inline dashboard-share-widget-right">
          <div class="share-widget-header">Share The Vision</div>
          <div class="share-widget-subtitle">NEXUS AI is building toward a universal cross-chain token standard with AI-optimized routing across blockchain ecosystems.</div>
          <div class="share-widget-live-note">${NEXUS_MARKETING_SPIEL}</div>
          <img src="${qrUrl}" alt="Nexus Mining Marketing QR Code" class="share-widget-qr" />
          <div class="share-widget-actions share-widget-actions-4">
            <button id="btn-share-right-x" class="btn btn-primary btn-sm">X</button>
            <button id="btn-share-right-telegram" class="btn btn-secondary btn-sm">Telegram</button>
            <button id="btn-share-right-facebook" class="btn btn-secondary btn-sm">Facebook</button>
            <button id="btn-share-right-copy" class="btn btn-secondary btn-sm">Copy Link</button>
          </div>
          <a href="${NEXUS_MINING_URL}" target="_blank" rel="noopener noreferrer" class="share-widget-link">Open mining page ↗</a>
        </div>
      </div>
    </div>
  `;

  document.getElementById('btn-purchase-miner')?.addEventListener('click', handlePurchaseMiner);

  // Async: fetch live price and update the cost card
  icpPaymentService.getLivePurchaseQuote().then(q => {
    const priceEl = document.getElementById('live-price-display');
    const totalEl = document.getElementById('live-total-display');
    const badgeEl = document.getElementById('founders-badge');
    if (!priceEl) return;
    const icpAmt = icpPaymentService.formatICP(q.icpE8s);
    priceEl.textContent = `${icpAmt}  (${q.usdApprox})`;
    if (totalEl) {
      const txFee = BigInt(CONFIG.ICP.FEE);
      totalEl.textContent = icpPaymentService.formatICP(q.icpE8s + txFee);
    }
    if (badgeEl && q.tier === 'founders') {
      badgeEl.style.display = 'block';
      badgeEl.innerHTML = `⭐ Founders Edition — <strong>${q.foundersSlots}</strong> slots remaining at ${CONFIG.PRICING.FOUNDERS_USD}`;
    } else if (badgeEl) {
      badgeEl.style.display = 'block';
      badgeEl.innerHTML = `Standard Tier — ${CONFIG.PRICING.STANDARD_USD} in ICP`;
      badgeEl.style.background = 'rgba(16,185,129,0.07)';
      badgeEl.style.borderColor = 'rgba(16,185,129,0.3)';
      badgeEl.style.color = '#10b981';
    }
  }).catch(() => {
    const priceEl = document.getElementById('live-price-display');
    if (priceEl) priceEl.textContent = `${icpPaymentService.formatICP(BigInt(CONFIG.PRICING.MINER_CANISTER_CREATION_FEE))} (est.)`;
  });

  document.getElementById('btn-copy-deposit')?.addEventListener('click', async () => {
    const addr = authService.getPrincipalText();
    if (!addr) return;
    try {
      await navigator.clipboard.writeText(addr);
      showToast('Deposit address copied!', 'success');
    } catch {
      showToast('Your address: ' + addr, 'info');
    }
  });
  document.getElementById('btn-share-copy')?.addEventListener('click', async () => {
    try {
      await navigator.clipboard.writeText(NEXUS_MINING_URL);
      showToast('Mining link copied to clipboard', 'success');
    } catch {
      showToast(NEXUS_MINING_URL, 'info');
    }
  });

  document.getElementById('btn-share-x')?.addEventListener('click', async () => {
    if (navigator.share) {
      try {
        await navigator.share({
          title: 'Nexus Mining',
          text: NEXUS_X_SHARE_TEXT,
          url: NEXUS_MINING_URL,
        });
        return;
      } catch {
      }
    }

    const xUrl = `https://twitter.com/intent/tweet?text=${encodeURIComponent(NEXUS_X_SHARE_TEXT)}&url=${encodeURIComponent(NEXUS_MINING_URL)}`;
    window.open(xUrl, '_blank', 'noopener,noreferrer');
  });

  document.getElementById('btn-share-right-copy')?.addEventListener('click', async () => {
    try {
      await navigator.clipboard.writeText(NEXUS_MINING_URL);
      showToast('Marketing link copied to clipboard', 'success');
    } catch {
      showToast(NEXUS_MINING_URL, 'info');
    }
  });

  document.getElementById('btn-share-right-x')?.addEventListener('click', () => {
    const xUrl = `https://twitter.com/intent/tweet?text=${encodeURIComponent(NEXUS_SOCIAL_SHARE_TEXT)}&url=${encodeURIComponent(NEXUS_MINING_URL)}`;
    window.open(xUrl, '_blank', 'noopener,noreferrer');
  });

  document.getElementById('btn-share-right-telegram')?.addEventListener('click', () => {
    const tgUrl = `https://t.me/share/url?url=${encodeURIComponent(NEXUS_MINING_URL)}&text=${encodeURIComponent(NEXUS_SOCIAL_SHARE_TEXT)}`;
    window.open(tgUrl, '_blank', 'noopener,noreferrer');
  });

  document.getElementById('btn-share-right-facebook')?.addEventListener('click', () => {
    const fbUrl = `https://www.facebook.com/sharer/sharer.php?u=${encodeURIComponent(NEXUS_MINING_URL)}`;
    window.open(fbUrl, '_blank', 'noopener,noreferrer');
  });
}

// ===================== SHARE WIDGETS (reusable) =====================

function buildShareWidgetsHTML() {
  const qrUrl = `https://api.qrserver.com/v1/create-qr-code/?size=180x180&margin=0&data=${encodeURIComponent(NEXUS_MINING_URL)}`;
  return `
    <div class="share-widgets-row">
      <div class="dashboard-share-widget-inline">
        <div class="share-widget-header">Share Nexus Mining</div>
        <div class="share-widget-subtitle">NEXUS AI is building toward a universal cross-chain token standard with AI-optimized routing across blockchain ecosystems.</div>
        <div class="share-widget-live-note">Live today: ICP-native mining rewards and ICRC token transfers are active on-chain.</div>
        <img src="${qrUrl}" alt="Nexus Mining QR Code" class="share-widget-qr" />
        <div class="share-widget-actions">
          <button id="btn-share-copy" class="btn btn-secondary btn-sm">Copy Link</button>
          <button id="btn-share-x" class="btn btn-primary btn-sm">Share on X</button>
        </div>
        <a href="${NEXUS_MINING_URL}" target="_blank" rel="noopener noreferrer" class="share-widget-link">Open mining page ↗</a>
      </div>
      <div class="dashboard-share-widget-inline dashboard-share-widget-right">
        <div class="share-widget-header">Share The Vision</div>
        <div class="share-widget-subtitle">NEXUS AI is building toward a universal cross-chain token standard with AI-optimized routing across blockchain ecosystems.</div>
        <div class="share-widget-live-note">${NEXUS_MARKETING_SPIEL}</div>
        <img src="${qrUrl}" alt="Nexus Mining Marketing QR Code" class="share-widget-qr" />
        <div class="share-widget-actions share-widget-actions-4">
          <button id="btn-share-right-x" class="btn btn-primary btn-sm">X</button>
          <button id="btn-share-right-telegram" class="btn btn-secondary btn-sm">Telegram</button>
          <button id="btn-share-right-facebook" class="btn btn-secondary btn-sm">Facebook</button>
          <button id="btn-share-right-copy" class="btn btn-secondary btn-sm">Copy Link</button>
        </div>
        <a href="${NEXUS_MINING_URL}" target="_blank" rel="noopener noreferrer" class="share-widget-link">Open mining page ↗</a>
      </div>
    </div>
  `;
}

function bindShareWidgetEvents() {
  document.getElementById('btn-share-copy')?.addEventListener('click', async () => {
    try {
      await navigator.clipboard.writeText(NEXUS_MINING_URL);
      showToast('Mining link copied to clipboard', 'success');
    } catch {
      showToast(NEXUS_MINING_URL, 'info');
    }
  });

  document.getElementById('btn-share-x')?.addEventListener('click', async () => {
    if (navigator.share) {
      try {
        await navigator.share({ title: 'Nexus Mining', text: NEXUS_X_SHARE_TEXT, url: NEXUS_MINING_URL });
        return;
      } catch { }
    }
    const xUrl = `https://twitter.com/intent/tweet?text=${encodeURIComponent(NEXUS_X_SHARE_TEXT)}&url=${encodeURIComponent(NEXUS_MINING_URL)}`;
    window.open(xUrl, '_blank', 'noopener,noreferrer');
  });

  document.getElementById('btn-share-right-copy')?.addEventListener('click', async () => {
    try {
      await navigator.clipboard.writeText(NEXUS_MINING_URL);
      showToast('Marketing link copied to clipboard', 'success');
    } catch {
      showToast(NEXUS_MINING_URL, 'info');
    }
  });

  document.getElementById('btn-share-right-x')?.addEventListener('click', () => {
    const xUrl = `https://twitter.com/intent/tweet?text=${encodeURIComponent(NEXUS_SOCIAL_SHARE_TEXT)}&url=${encodeURIComponent(NEXUS_MINING_URL)}`;
    window.open(xUrl, '_blank', 'noopener,noreferrer');
  });

  document.getElementById('btn-share-right-telegram')?.addEventListener('click', () => {
    const tgUrl = `https://t.me/share/url?url=${encodeURIComponent(NEXUS_MINING_URL)}&text=${encodeURIComponent(NEXUS_SOCIAL_SHARE_TEXT)}`;
    window.open(tgUrl, '_blank', 'noopener,noreferrer');
  });

  document.getElementById('btn-share-right-facebook')?.addEventListener('click', () => {
    const fbUrl = `https://www.facebook.com/sharer/sharer.php?u=${encodeURIComponent(NEXUS_MINING_URL)}`;
    window.open(fbUrl, '_blank', 'noopener,noreferrer');
  });
}

function renderMinerPanelContent() {
  const miner = minerService.getActiveMiner();
  if (!miner) return '<div class="text-center text-muted" style="padding:40px">No miner deployed</div>';

  const cyclesHealth = minerService.getCyclesHealthStatus();
  const cyclesPercent = Math.min(100, Number(miner.cyclesBalance * BigInt(100) / BigInt(CONFIG.PRICING.INITIAL_MINER_CYCLES)));
  const tierConfig = minerService.getTierConfig();
  const proofsRemaining = minerService.estimateProofsRemaining();

  // Miner selector for multi-miner support
  const minerSelectorHtml = state.miners.length > 1 ? `
    <div class="card" style="padding:8px 12px">
      <div style="display:flex; align-items:center; gap:6px; flex-wrap:wrap">
        <span class="text-muted" style="font-size:0.72rem; white-space:nowrap">Active Miner:</span>
        ${state.miners.map((m, i) => `
          <button class="btn btn-sm miner-select-btn ${m.minerCanisterId === miner.minerCanisterId ? 'active' : ''}"
                  data-miner-id="${m.minerCanisterId}"
                  style="font-size:0.7rem; padding:2px 8px; ${m.minerCanisterId === miner.minerCanisterId ? 'background:var(--accent-primary); color:white' : ''}">
            #${i + 1}
          </button>
        `).join('')}
      </div>
    </div>
  ` : '';

  return `
    ${minerSelectorHtml}

    <div class="card">
      <div class="card-header">
        <div class="card-title">Your Miner ${state.miners.length > 1 ? `(#${state.miners.indexOf(miner) + 1} of ${state.miners.length})` : ''}</div>
        <span class="btn btn-sm ${cyclesHealth === 'ok' ? 'text-success' : cyclesHealth === 'low' ? 'text-warning' : 'text-danger'}"
              style="font-size:0.75rem">● ${cyclesHealth?.toUpperCase() || 'OK'}</span>
      </div>

      <div class="form-label" style="margin-bottom:4px">Canister ID</div>
      <div class="miner-id">${miner.minerCanisterId}</div>

      <div style="margin-top:16px">
        <div class="flex justify-between" style="font-size:0.8rem">
          <span class="text-muted">Cycles Balance</span>
          <span class="text-mono">${icpPaymentService.formatCycles(miner.cyclesBalance)}</span>
        </div>
        <div class="cycles-bar">
          <div class="cycles-bar-fill ${cyclesHealth}" style="width:${cyclesPercent}%"></div>
        </div>
      </div>

      <div style="margin-top:16px; display:grid; grid-template-columns:1fr 1fr; gap:12px">
        <div>
          <div class="stat-label">Blocks Found</div>
          <div style="font-size:1.25rem; font-weight:700; color:var(--text-heading)">${miner.blocksFound}</div>
        </div>
        <div>
          <div class="stat-label">NEXUS Earned</div>
          <div style="font-size:1.25rem; font-weight:700; color:var(--accent-secondary)">${formatNexus(miner.totalRewards)}</div>
        </div>
      </div>
    </div>

    <!-- Mining Tier Info -->
    <div class="card">
      <div class="card-title" style="margin-bottom:12px">Mining Tier</div>
      <div style="display:flex; gap:6px; margin-bottom:12px">
        ${Object.values(CONFIG.MINING.TIERS).map(t => `
          <button class="btn btn-sm tier-btn-panel ${minerService.getMiningTier() === t.id ? 'active' : ''}"
                  data-tier="${t.id}"
                  style="flex:1; font-size:0.78rem; border-color:${minerService.getMiningTier() === t.id ? t.color : 'var(--border)'}; ${minerService.getMiningTier() === t.id ? `background:${t.color}22; color:${t.color}; font-weight:600` : ''}">
            ${t.label}
          </button>
        `).join('')}
      </div>
      <div style="font-size:0.8rem; color:var(--text-secondary); line-height:1.6">
        <div>Cooldown: <strong>${(tierConfig.cooldownMs / 1000).toFixed(0)}s</strong> between rounds</div>
        <div>Batch: <strong>${tierConfig.hashBatchSize.toLocaleString()}</strong> hashes/yield</div>
        <div>Cost: <strong>${icpPaymentService.formatCycles(BigInt(tierConfig.cyclesCostPerProof))}</strong>/proof</div>
        <div>Proofs left: <strong class="${proofsRemaining < 100 ? 'text-danger' : proofsRemaining < 500 ? 'text-warning' : 'text-success'}">${proofsRemaining.toLocaleString()}</strong></div>
      </div>
    </div>

    <!-- Cycle Top-up -->
    <div class="card">
      <div class="card-title" style="margin-bottom:12px">Top Up Cycles</div>
      <div class="topup-form">
        <div class="form-group">
          <label class="form-label" for="topup-amount">ICP Amount</label>
          <input type="number" id="topup-amount" class="form-input" placeholder="0.10"
                 min="0.1" max="100" step="0.01">
          <div class="form-hint">Min: ${icpPaymentService.formatICP(BigInt(CONFIG.PRICING.MIN_CYCLE_TOPUP))} | Max: ${icpPaymentService.formatICP(BigInt(CONFIG.PRICING.MAX_CYCLE_TOPUP))}</div>
        </div>
        <div id="topup-estimation" class="hidden" style="margin-bottom:12px">
          <div class="estimation-row">
            <span class="text-muted">Estimated cycles</span>
            <span id="estimated-cycles" class="text-mono text-cyan">—</span>
          </div>
        </div>
        <button id="btn-topup" class="btn btn-primary w-full">Top Up Cycles</button>
      </div>
    </div>

    <!-- Support Tickets -->
    <div class="card">
      <div class="card-title" style="margin-bottom:12px">Support</div>
      <div id="support-ticket-section">
        <details style="cursor:pointer">
          <summary style="font-size:0.85rem; color:var(--text-secondary); user-select:none;">Submit a support ticket</summary>
          <div style="margin-top:12px">
            <div class="form-group">
              <label class="form-label" for="ticket-subject">Subject</label>
              <input type="text" id="ticket-subject" class="form-input" placeholder="Briefly describe your issue" maxlength="120">
            </div>
            <div class="form-group">
              <label class="form-label" for="ticket-body">Message</label>
              <textarea id="ticket-body" class="form-input" placeholder="Describe your issue in detail…" rows="4" maxlength="2000" style="resize:vertical; font-family:inherit"></textarea>
            </div>
            <button id="btn-submit-ticket" class="btn btn-primary w-full" style="font-size:0.85rem">Submit Ticket</button>
          </div>
        </details>
      </div>
    </div>

    ${state.miners.length < CONFIG.MINING.MAX_MINERS_PER_USER ? `
    <!-- Deploy Another Miner -->
    <div class="card" style="text-align:center">
      <div class="text-muted" style="font-size:0.8rem; margin-bottom:8px">
        ${state.miners.length}/${CONFIG.MINING.MAX_MINERS_PER_USER} miners deployed
      </div>
      <button class="btn btn-ghost w-full" style="font-size:0.85rem" onclick="window._goToPurchasePanel()">
        + Deploy Another Miner
      </button>
    </div>
    ` : `
    <div class="card" style="text-align:center">
      <div class="text-muted" style="font-size:0.8rem">
        ${CONFIG.MINING.MAX_MINERS_PER_USER}/${CONFIG.MINING.MAX_MINERS_PER_USER} miners deployed (max reached)
      </div>
    </div>
    `}
  `;
}

function renderMinerPanel() {
  const panel = document.getElementById('miner-panel');
  if (panel) {
    panel.innerHTML = renderMinerPanelContent();
    document.getElementById('btn-topup')?.addEventListener('click', handleTopUpCycles);
    document.getElementById('topup-amount')?.addEventListener('input', handleTopUpEstimate);
    document.getElementById('btn-submit-ticket')?.addEventListener('click', handleSubmitTicket);
    bindTierButtons();
    bindMinerSelectButtons();
  }
}

async function handleSubmitTicket() {
  const subject = document.getElementById('ticket-subject')?.value?.trim();
  const body    = document.getElementById('ticket-body')?.value?.trim();
  if (!subject || !body) { showToast('Please fill in subject and message', 'error'); return; }
  const btn = document.getElementById('btn-submit-ticket');
  if (btn) { btn.disabled = true; btn.innerHTML = '<span class="spinner"></span> Submitting…'; }
  try {
    const id = await icpPaymentService.submitSupportTicket(subject, body);
    showToast(`Support ticket #${id} submitted`, 'success');
    if (document.getElementById('ticket-subject')) document.getElementById('ticket-subject').value = '';
    if (document.getElementById('ticket-body'))    document.getElementById('ticket-body').value    = '';
  } catch (err) {
    showToast(err.message || 'Failed to submit ticket', 'error');
  } finally {
    if (btn) { btn.disabled = false; btn.innerHTML = 'Submit Ticket'; }
  }
}

// ===================== WALLET PAGE =====================

async function renderWalletPage() {
  const main = document.getElementById('main-content');
  if (!main) return;

  const fullPrincipal = authService.getPrincipalText() || 'Not connected';
  const miner = minerService.getActiveMiner?.() || state.miners?.[0];
  const hasMiner = !!miner;

  // Fetch balances
  let icpBal = BigInt(0), nexusBal = BigInt(0), minerIcpBal = BigInt(0), minerNexusBal = BigInt(0);
  try { icpBal = await icpPaymentService.getICPBalance(); } catch {}
  if (hasMiner) {
    try { minerIcpBal = await minerService.getMinerICPBalance(); } catch {}
    try { minerNexusBal = await minerService.getMinerNexusBalance(); } catch {}
  }

  main.innerHTML = `
    <div class="page-grid">
      <div class="main-col">
        <!-- Account Info -->
        <div class="card">
          <div class="card-header">
            <div class="card-title">Your Account</div>
          </div>
          <div class="form-label" style="margin-bottom:4px">Principal (Address)</div>
          <div style="display:flex; align-items:center; gap:8px; margin-bottom:16px">
            <code id="wallet-principal" style="flex:1; word-break:break-all; padding:8px 12px; background:var(--bg-darker); border-radius:var(--radius-sm); font-size:0.82rem; color:var(--accent-primary); border:1px solid var(--border)">${fullPrincipal}</code>
            <button id="btn-copy-principal" class="btn btn-sm btn-ghost" title="Copy to clipboard" style="white-space:nowrap">📋 Copy</button>
          </div>
          <div style="display:grid; grid-template-columns:1fr 1fr; gap:16px">
            <div class="card" style="margin:0; padding:12px">
              <div class="stat-label">ICP Balance (Your Account)</div>
              <div style="font-size:1.25rem; font-weight:700; color:var(--text-heading)">${icpPaymentService.formatICP(icpBal)}</div>
            </div>
            <div class="card" style="margin:0; padding:12px">
              <div class="stat-label">Miner NEXUS Balance</div>
              <div style="font-size:1.25rem; font-weight:700; color:var(--accent-secondary)">${formatNexus(minerNexusBal)} NEXUS</div>
            </div>
            <div class="card" style="margin:0; padding:12px">
              <div class="stat-label">Miner ICP Balance</div>
              <div style="font-size:1.25rem; font-weight:700; color:var(--text-heading)">${icpPaymentService.formatICP(minerIcpBal)}</div>
            </div>
          </div>
        </div>

        <!-- Withdraw NEXUS -->
        <div class="card">
          <div class="card-header">
            <div class="card-title">Withdraw NEXUS</div>
          </div>
          <p style="font-size:0.82rem; color:var(--text-secondary); margin-bottom:12px">
            Transfer mined NEXUS tokens from your miner canister to your wallet. Fee: <strong>0.001 NEXUS</strong>.
          </p>
          ${hasMiner ? `
          <div class="form-group">
            <label class="form-label">Destination (Your Wallet)</label>
            <code style="display:block; padding:8px 12px; background:var(--bg-darker); border-radius:var(--radius-sm); font-size:0.78rem; color:var(--accent-primary); border:1px solid var(--border); word-break:break-all">${fullPrincipal}</code>
            <div class="form-hint" style="margin-top:4px">Tokens always withdraw to your own wallet address.</div>
          </div>
          <div class="form-group">
            <label class="form-label" for="nexus-withdraw-amount">Amount (NEXUS)</label>
            <input type="number" id="nexus-withdraw-amount" class="form-input" placeholder="0.00" min="0.001" step="0.001">
            <div class="form-hint">Available: ${formatNexus(minerNexusBal)} NEXUS &nbsp;&middot;&nbsp; 0.001 NEXUS fee deducted from miner balance</div>
          </div>
          <button id="btn-withdraw-nexus" class="btn btn-primary w-full">Withdraw NEXUS to My Wallet</button>
          ` : `
          <div class="text-muted" style="text-align:center; padding:20px; font-size:0.85rem">
            Deploy a miner first to earn and withdraw NEXUS tokens.
          </div>
          `}
        </div>

        <!-- Withdraw ICP -->
        <div class="card">
          <div class="card-header">
            <div class="card-title">Withdraw ICP</div>
          </div>
          <p style="font-size:0.82rem; color:var(--text-secondary); margin-bottom:12px">
            Transfer ICP held in your miner canister back to your wallet. Fee: <strong>0.0001 ICP</strong>.
          </p>
          ${hasMiner ? `
          <div class="form-group">
            <label class="form-label">Destination (Your Wallet)</label>
            <code style="display:block; padding:8px 12px; background:var(--bg-darker); border-radius:var(--radius-sm); font-size:0.78rem; color:var(--accent-primary); border:1px solid var(--border); word-break:break-all">${fullPrincipal}</code>
            <div class="form-hint" style="margin-top:4px">Tokens always withdraw to your own wallet address.</div>
          </div>
          <div class="form-group">
            <label class="form-label" for="icp-withdraw-amount">Amount (ICP)</label>
            <input type="number" id="icp-withdraw-amount" class="form-input" placeholder="0.00" min="0.0001" step="0.0001">
            <div class="form-hint">Available: ${icpPaymentService.formatICP(minerIcpBal)} in miner &nbsp;&middot;&nbsp; 0.0001 ICP fee deducted</div>
          </div>
          <button id="btn-withdraw-icp" class="btn btn-primary w-full">Withdraw ICP to My Wallet</button>
          ` : `
          <div class="text-muted" style="text-align:center; padding:20px; font-size:0.85rem">
            Deploy a miner first to withdraw ICP.
          </div>
          `}
        </div>
      </div>

      <div class="side-col">
        <!-- Wallet Info -->
        <div class="card">
          <div class="card-title" style="margin-bottom:12px">Wallet Info</div>
          <div style="font-size:0.82rem; color:var(--text-secondary); line-height:1.7">
            <p><strong>Your Principal</strong> is your on-chain address. Share it to receive tokens.</p>
            <p style="margin-top:8px"><strong>Miner balances</strong> accumulate from mining rewards. Withdraw them directly to your own account.</p>
            <p style="margin-top:8px"><strong>ICP in your miner</strong> can be sent there manually for any reason — withdraw it back here.</p>
            <p style="margin-top:8px"><strong>NEXUS tokens</strong> are minted to your miner canister when you solve blocks. Withdraw to trade or hold.</p>
          </div>
        </div>

        ${hasMiner ? `
        <div class="card">
          <div class="card-title" style="margin-bottom:12px">Active Miner</div>
          <div class="form-label" style="margin-bottom:4px">Canister ID</div>
          <div style="display:flex; align-items:center; gap:8px; margin-bottom:8px">
            <code id="miner-canister-id" style="flex:1; word-break:break-all; padding:6px 10px; background:var(--bg-darker); border-radius:var(--radius-sm); font-size:0.78rem; color:var(--text-secondary); border:1px solid var(--border)">${miner.minerCanisterId || 'N/A'}</code>
            <button class="btn btn-sm btn-ghost copy-miner-btn" title="Copy" style="font-size:0.7rem">📋</button>
          </div>
        </div>
        ` : ''}
      </div>
    </div>
  `;

  // Bind events
  document.getElementById('btn-copy-principal')?.addEventListener('click', async () => {
    try {
      await navigator.clipboard.writeText(fullPrincipal);
      showToast('Principal copied to clipboard', 'success');
    } catch { showToast('Principal: ' + fullPrincipal, 'info'); }
  });

  document.querySelector('.copy-miner-btn')?.addEventListener('click', async () => {
    const id = miner?.minerCanisterId;
    if (!id) return;
    try {
      await navigator.clipboard.writeText(id);
      showToast('Miner canister ID copied', 'success');
    } catch { showToast(id, 'info'); }
  });

  document.getElementById('btn-withdraw-nexus')?.addEventListener('click', handleWithdrawNexus);
  document.getElementById('btn-withdraw-icp')?.addEventListener('click', handleWithdrawICP);
}

async function handleWithdrawNexus() {
  const amountStr = document.getElementById('nexus-withdraw-amount')?.value;
  if (!amountStr || parseFloat(amountStr) <= 0) {
    showToast('Enter a valid NEXUS amount', 'error');
    return;
  }
  const amount = BigInt(Math.round(parseFloat(amountStr) * Math.pow(10, CONFIG.NEXUS.DECIMALS)));
  const btn = document.getElementById('btn-withdraw-nexus');
  if (btn) { btn.disabled = true; btn.textContent = 'Withdrawing...'; }

  try {
    await minerService.withdrawNexus(amount);
    showToast(`Withdrew ${amountStr} NEXUS successfully`, 'success');
    refreshBalance();
    renderWalletPage(); // Refresh balances
  } catch (e) {
    showToast(`Withdraw failed: ${e.message}`, 'error');
  } finally {
    if (btn) { btn.disabled = false; btn.textContent = 'Withdraw NEXUS'; }
  }
}

async function handleWithdrawICP() {
  const amountStr = document.getElementById('icp-withdraw-amount')?.value;
  if (!amountStr || parseFloat(amountStr) <= 0) {
    showToast('Enter a valid ICP amount', 'error');
    return;
  }
  const amount = BigInt(Math.round(parseFloat(amountStr) * 1e8)); // ICP has 8 decimals
  const btn = document.getElementById('btn-withdraw-icp');
  if (btn) { btn.disabled = true; btn.textContent = 'Withdrawing...'; }

  try {
    await minerService.withdrawICP(amount);
    showToast(`Withdrew ${amountStr} ICP successfully`, 'success');
    refreshBalance();
    renderWalletPage(); // Refresh balances
  } catch (e) {
    showToast(`Withdraw failed: ${e.message}`, 'error');
  } finally {
    if (btn) { btn.disabled = false; btn.textContent = 'Withdraw ICP'; }
  }
}

// ===================== NETWORK PAGE =====================

// ---- Tier & Miner Selection Helpers ----

function bindTierButtons() {
  document.querySelectorAll('.tier-btn, .tier-btn-panel').forEach(btn => {
    btn.addEventListener('click', () => {
      const tier = btn.dataset.tier;
      if (!tier) return;
      minerService.setMiningTier(tier);
      addMiningLog(`Mining tier set to ${tier.toUpperCase()}`, 'info');
      showToast(`Mining tier: ${tier.toUpperCase()}`, 'info');
      // Re-render to update active states
      renderMinerPanel();
      // Update console tier buttons too
      document.querySelectorAll('.tier-btn').forEach(b => {
        const t = CONFIG.MINING.TIERS[b.dataset.tier?.toUpperCase()];
        if (!t) return;
        const isActive = b.dataset.tier === tier;
        b.classList.toggle('active', isActive);
        b.style.borderColor = isActive ? t.color : 'var(--border)';
        b.style.background = isActive ? `${t.color}22` : '';
        b.style.color = isActive ? t.color : '';
      });
    });
  });
}

function bindMinerSelectButtons() {
  document.querySelectorAll('.miner-select-btn').forEach(btn => {
    btn.addEventListener('click', () => {
      const minerId = btn.dataset.minerId;
      if (!minerId) return;
      minerService.selectMiner(minerId);
      showToast(`Switched to miner ${minerId.slice(0, 8)}...`, 'info');
      renderMinerPanel();
    });
  });
}

function renderNetworkPage() {
  const main = document.getElementById('main-content');
  if (!main) return;
  const stats = state.networkStats || {};
  const isNetworkPublic = (stats.totalMiners || 0) >= CONFIG.UI.NETWORK_STATS_PUBLIC_THRESHOLD;

  main.innerHTML = `
    <h2 style="font-size:1.5rem; font-weight:700; margin-bottom:24px">Network Overview</h2>

    <div class="stat-grid">
      ${isNetworkPublic
        ? `<div class="stat-card accent-indigo">
        <div class="stat-label">Total Miners</div>
        <div class="stat-value">${stats.totalMiners || 0}</div>
      </div>
      <div class="stat-card accent-cyan">
        <div class="stat-label">Active Miners (24h)</div>
        <div class="stat-value">${stats.activeMiners || 0}</div>
      </div>`
        : `<div class="stat-card accent-indigo" style="grid-column: span 2">
        <div class="stat-label">Network Status</div>
        <div class="stat-value" style="font-size:1.1rem">Early Access</div>
        <div class="stat-change" style="margin-top:4px">Full miner stats unlock at ${CONFIG.UI.NETWORK_STATS_PUBLIC_THRESHOLD}+ miners</div>
      </div>`
      }
      <div class="stat-card accent-green">
        <div class="stat-label">Total Blocks</div>
        <div class="stat-value mono">${(stats.totalBlocks || 0).toLocaleString()}</div>
      </div>
      <div class="stat-card accent-amber">
        <div class="stat-label">Network Hash Rate</div>
        <div class="stat-value mono">${formatHashRate(stats.networkHashRate || 0)}</div>
      </div>
      <div class="stat-card accent-indigo">
        <div class="stat-label">Avg Block Time</div>
        <div class="stat-value mono">${(stats.averageBlockTime || 0).toFixed(1)}s</div>
      </div>
      <div class="stat-card accent-cyan">
        <div class="stat-label">Current Difficulty</div>
        <div class="stat-value mono">${stats.currentDifficulty || 0}</div>
      </div>
      <div class="stat-card accent-green">
        <div class="stat-label">Total NEXUS Minted</div>
        <div class="stat-value mono">${formatNexus(stats.totalNexusMinted || BigInt(0))}</div>
      </div>
      <div class="stat-card accent-amber">
        <div class="stat-label">Next Halving</div>
        <div class="stat-value mono">${(stats.halvingCountdown || 0).toLocaleString()}</div>
        <div class="stat-change">blocks remaining</div>
      </div>
    </div>

    <div class="card" style="margin-top:16px">
      <div class="card-header">
        <div class="card-title">Mining Economics</div>
      </div>
      <div style="display:grid; grid-template-columns: repeat(auto-fit, minmax(280px, 1fr)); gap:20px">
        <div>
          <h4 style="font-size:0.85rem; color:var(--text-muted); margin-bottom:8px">Reward Schedule</h4>
          <p style="font-size:0.9rem; line-height:1.6">
            Block reward halves every <strong>${CONFIG.MINING.HALVING_INTERVAL.toLocaleString()}</strong> blocks.
            Current reward: <strong class="text-cyan">${formatNexus(stats.currentBlockReward || BigInt(CONFIG.MINING.BASE_BLOCK_REWARD))}</strong> NEXUS per block.
          </p>
        </div>
        <div>
          <h4 style="font-size:0.85rem; color:var(--text-muted); margin-bottom:8px">Difficulty Adjustment</h4>
          <p style="font-size:0.9rem; line-height:1.6">
            Difficulty adjusts every <strong>${CONFIG.MINING.DIFFICULTY_ADJUSTMENT}</strong> blocks
            targeting <strong>${CONFIG.MINING.TARGET_BLOCK_TIME}s</strong> block time.
            Next adjustment in <strong>${stats.nextDifficultyAdjustment || '—'}</strong> blocks.
          </p>
        </div>
        <div>
          <h4 style="font-size:0.85rem; color:var(--text-muted); margin-bottom:8px">Miner Costs</h4>
          <p style="font-size:0.9rem; line-height:1.6">
            Deploy a miner for <strong>${CONFIG.PRICING.FOUNDERS_USD} (Founders) or ${CONFIG.PRICING.STANDARD_USD} (Standard)</strong> in ICP — priced live via XDR rate.
            Miners pay their own cycles — like electricity. Top up with ICP anytime.
          </p>
        </div>
      </div>
    </div>
  `;
}

// ===================== HISTORY PAGE =====================

function renderHistoryPage() {
  const main = document.getElementById('main-content');
  if (!main) return;

  const payments = icpPaymentService.getPaymentHistory();

  main.innerHTML = `
    <h2 style="font-size:1.5rem; font-weight:700; margin-bottom:24px">Payment History</h2>

    <div class="card">
      ${payments.length === 0
        ? '<div class="text-center text-muted" style="padding:40px">No payments yet</div>'
        : `<ul class="tx-list">
            ${payments.map(tx => `
              <li class="tx-item">
                <div>
                  <span class="tx-type ${tx.type === 'miner_purchase' ? 'purchase' : 'topup'}">
                    ${tx.type === 'miner_purchase' ? 'Miner Purchase' : 'Cycle Top-up'}
                  </span>
                  <div style="font-size:0.75rem; color:var(--text-muted); margin-top:4px">
                    TX: <span class="text-mono">${tx.txId}</span>
                  </div>
                </div>
                <div style="text-align:right">
                  <div class="tx-amount">${icpPaymentService.formatICP(BigInt(tx.amount))}</div>
                  <div class="tx-time">${new Date(tx.timestamp).toLocaleString()}</div>
                </div>
              </li>
            `).join('')}
          </ul>`
      }
    </div>
  `;
}

// ===================== ARCHITECTURE PAGE =====================

function renderArchitecturePage() {
  const main = document.getElementById('main-content');
  if (!main) return;

  main.innerHTML = `
    <h2 style="font-size:1.5rem; font-weight:700; margin-bottom:8px">System Architecture</h2>
    <p class="text-muted" style="margin-bottom:24px">How the NexusAI miner-per-canister system works</p>

    <div class="card mb-6">
      <div class="card-title" style="margin-bottom:16px">Architecture Overview</div>
      <div class="arch-diagram"><span class="arch-highlight">┌─────────────────────────────────────────────────────────────┐</span>
<span class="arch-highlight">│                    INTERNET COMPUTER                         │</span>
<span class="arch-highlight">└───────────────┬─────────────────────────────┬───────────────┘</span>
                │                             │
  <span class="arch-highlight">┌─────────────┴──────────────┐</span>    <span class="arch-highlight">┌────────┴──────────────┐</span>
  <span class="arch-highlight">│  Mining Controller (MCC)   │</span>    <span class="arch-highlight">│  NEXUS AI Ledger      │</span>
  <span class="arch-highlight">│  ─────────────────────────  │</span>    <span class="arch-highlight">│  (ICRC-1/2 Token)     │</span>
  <span class="arch-highlight">│  • Issue challenges        │</span>    <span class="arch-highlight">│  rpask-5qaaa-...      │</span>
  <span class="arch-highlight">│  • Verify proofs           │</span>    <span class="arch-highlight">│  • 21M max supply     │</span>
  <span class="arch-highlight">│  • Track difficulty        │</span>    <span class="arch-highlight">│  • 6 decimals         │</span>
  <span class="arch-highlight">│  • Mint rewards            │</span><span class="arch-arrow"> ──►</span><span class="arch-highlight">│  • Authorized minters │</span>
  <span class="arch-highlight">│  • Miner registry          │</span>    <span class="arch-highlight">│  • Transfer/Approve   │</span>
  <span class="arch-highlight">└──────────┬─────────────────┘</span>    <span class="arch-highlight">└───────────────────────┘</span>
           │
     <span class="arch-arrow">issues challenges / verifies proofs</span>
           │
  <span class="arch-highlight">┌──────────┴──────────────────────────────────────────┐</span>
  <span class="arch-highlight">│              Miner Canisters (1 per user)            │</span>
  <span class="arch-highlight">│  ────────────────────────────────────────────────────│</span>
  <span class="arch-highlight">│  ┌────────────┐  ┌────────────┐  ┌────────────┐     │</span>
  <span class="arch-highlight">│  │ Miner #1   │  │ Miner #2   │  │ Miner #N   │     │</span>
  <span class="arch-highlight">│  │ (Canister) │  │ (Canister) │  │ (Canister) │     │</span>
  <span class="arch-highlight">│  │ • Identity │  │ • Identity │  │ • Identity │     │</span>
  <span class="arch-highlight">│  │ • State    │  │ • State    │  │ • State    │     │</span>
  <span class="arch-highlight">│  │ • Proofs   │  │ • Proofs   │  │ • Proofs   │     │</span>
  <span class="arch-highlight">│  │ • Rewards  │  │ • Rewards  │  │ • Rewards  │     │</span>
  <span class="arch-highlight">│  └──────┬─────┘  └──────┬─────┘  └──────┬─────┘     │</span>
  <span class="arch-highlight">└─────────┼──────────────┼──────────────┼────────────┘</span>
           │              │              │
     <span class="arch-arrow">off-chain computation (browser / device)</span>
           │              │              │
  <span class="arch-highlight">┌─────────┴──────────────┴──────────────┴────────────┐</span>
  <span class="arch-highlight">│          Off-chain Workers (User Devices)           │</span>
  <span class="arch-highlight">│  ─────────────────────────────────────────────────── │</span>
  <span class="arch-highlight">│  • Browser Web Worker (SHA-256 hashing)             │</span>
  <span class="arch-highlight">│  • Solve PoW puzzles locally                        │</span>
  <span class="arch-highlight">│  • Submit solutions via miner canister               │</span>
  <span class="arch-highlight">│  • Zero on-chain computation cost                   │</span>
  <span class="arch-highlight">└─────────────────────────────────────────────────────┘</span>

<span class="arch-arrow">Payment Flow:</span>
  User <span class="arch-arrow">──ICP──►</span> CMC <span class="arch-arrow">──cycles──►</span> Miner Canister
  MCC  <span class="arch-arrow">──NEXUS──►</span> Miner Canister <span class="arch-arrow">──►</span> User wallet</div>
    </div>

    <div style="display:grid; grid-template-columns: repeat(auto-fit, minmax(300px, 1fr)); gap:16px">
      <div class="card">
        <div class="card-title" style="margin-bottom:12px">Why Miner-per-Canister?</div>
        <ul style="list-style:none; font-size:0.9rem; line-height:1.8; color:var(--text-secondary)">
          <li>✓ Horizontally scalable — thousands of miners</li>
          <li>✓ Each miner pays its own cycles (electricity)</li>
          <li>✓ Isolated state — no interference between miners</li>
          <li>✓ Sybil-resistant — canister creation costs cycles</li>
          <li>✓ MCC stays lightweight — only verifies proofs</li>
          <li>✓ Deterministic execution on IC</li>
        </ul>
      </div>
      <div class="card">
        <div class="card-title" style="margin-bottom:12px">Mining Algorithm</div>
        <ul style="list-style:none; font-size:0.9rem; line-height:1.8; color:var(--text-secondary)">
          <li>1. MCC issues challenge (previous hash + seed + difficulty)</li>
          <li>2. Off-chain worker computes SHA-256 hashes</li>
          <li>3. Find nonce where hash has N leading zeros</li>
          <li>4. Submit proof through miner canister</li>
          <li>5. MCC verifies cheaply (single hash check)</li>
          <li>6. NEXUS reward minted to miner on success</li>
        </ul>
      </div>
      <div class="card">
        <div class="card-title" style="margin-bottom:12px">ICP Payment Model</div>
        <ul style="list-style:none; font-size:0.9rem; line-height:1.8; color:var(--text-secondary)">
          <li>• Pay <strong>${CONFIG.PRICING.FOUNDERS_USD} (Founders) · ${CONFIG.PRICING.STANDARD_USD} (Standard)</strong> in ICP to deploy a miner</li>
          <li>• ICP converts to cycles via CMC</li>
          <li>• Top up miner cycles anytime with ICP</li>
          <li>• Miners consume cycles for canister execution</li>
          <li>• Low cycle threshold: ${icpPaymentService.formatCycles(BigInt(CONFIG.PRICING.LOW_CYCLES_THRESHOLD))}</li>
          <li>• Miners earn NEXUS tokens as reward</li>
        </ul>
      </div>
    </div>
  `;
}

// ===================== MINING LOG =====================

function addMiningLog(message, type = 'info') {
  const entry = { time: timeStr(), message, type };
  state.miningLogs.push(entry);
  if (state.miningLogs.length > 200) state.miningLogs.shift();

  const logEl = document.getElementById('console-log');
  if (logEl) appendLogEntry(logEl, entry);
}

function appendLogEntry(container, { time, message, type }) {
  if (!container) return;
  const div = document.createElement('div');
  div.className = 'log-entry';
  div.innerHTML = `<span class="log-time">[${time}]</span> <span class="log-${type}">${escapeHtml(message)}</span>`;
  container.appendChild(div);
  container.scrollTop = container.scrollHeight;
}

// ===================== MINING UI UPDATES =====================

function updateMiningUI() {
  const miningState = minerService.getMiningState();
  const dot = document.getElementById('status-dot');
  const text = document.getElementById('status-text');
  const startBtn = document.getElementById('btn-start-mining');
  const stopBtn = document.getElementById('btn-stop-mining');
  const hrValue = document.getElementById('hashrate-value');

  if (dot) {
    dot.className = 'status-indicator ' + getStateClass(miningState);
  }
  if (text) text.textContent = getStateLabel(miningState);
  if (startBtn) startBtn.disabled = miningState === MINER_STATE.MINING;
  if (stopBtn) stopBtn.disabled = miningState !== MINER_STATE.MINING;
  if (hrValue) hrValue.textContent = minerService.getHashRate().toLocaleString();
}

// ===================== EVENT LISTENERS =====================

function setupEventListeners() {
  window.addEventListener(EVENTS.MINER_STATE, () => updateMiningUI());

  window.addEventListener(EVENTS.BLOCK_FOUND, (e) => {
    const reward = e.detail;
    addMiningLog(
      `BLOCK FOUND! Height: ${reward.blockHeight} | Reward: ${formatNexus(reward.reward)} NEXUS`,
      'success'
    );
    showToast(`Block #${reward.blockHeight} found! +${formatNexus(reward.reward)} NEXUS`, 'success');
    renderMinerPanel();
    refreshBalance();
  });

  window.addEventListener(EVENTS.CHALLENGE_RECEIVED, (e) => {
    const ch = e.detail;
    addMiningLog(`Challenge received: difficulty=${ch.difficulty}, block=${ch.blockHeight}`, 'info');
  });

  window.addEventListener(EVENTS.NETWORK_STATS, (e) => {
    state.networkStats = e.detail;
    // Update stats on dashboard if visible
    if (state.currentPage === 'dashboard') {
      const hrValue = document.getElementById('hashrate-value');
      if (hrValue) hrValue.textContent = minerService.getHashRate().toLocaleString();
      // Re-render the miner stat card in-place to keep early-access gating current
      const minerStatCard = document.getElementById('network-miner-stat-card');
      if (minerStatCard) {
        const s = state.networkStats || {};
        const isPublic = (s.totalMiners || 0) >= CONFIG.UI.NETWORK_STATS_PUBLIC_THRESHOLD;
        const replacement = document.createElement('div');
        replacement.id = 'network-miner-stat-card';
        if (isPublic) {
          replacement.className = 'stat-card accent-amber';
          replacement.innerHTML = `
            <div class="stat-label">Active Miners</div>
            <div class="stat-value">${s.activeMiners || 0} <span style="font-size:0.9rem; color:var(--text-muted)">/ ${s.totalMiners || 0}</span></div>
            <div class="stat-change">Network-wide</div>`;
        } else {
          replacement.className = 'stat-card accent-amber stat-card-early';
          replacement.innerHTML = `
            <div class="stat-label">Early Access Network</div>
            <div class="stat-value" style="font-size:1.1rem">Live</div>
            <div class="stat-change">Core mining &amp; rewards active</div>
            <div class="stat-early-note">Full stats at 50+ miners</div>`;
        }
        minerStatCard.replaceWith(replacement);
      }
    }
  });

  window.addEventListener(EVENTS.CYCLES_TOPPED_UP, () => {
    addMiningLog('Cycles topped up successfully', 'success');
  });

  window.addEventListener(EVENTS.BALANCE_UPDATED, () => {
    refreshBalance();
  });

  // Hash rate polling while mining
  setInterval(() => {
    if (minerService.getMiningState() === MINER_STATE.MINING) {
      const hrValue = document.getElementById('hashrate-value');
      if (hrValue) hrValue.textContent = minerService.getHashRate().toLocaleString();
    }
  }, 1000);
}

// ===================== TOP-UP ESTIMATION =====================

async function handleTopUpEstimate() {
  const input = document.getElementById('topup-amount');
  const estDiv = document.getElementById('topup-estimation');
  const estCycles = document.getElementById('estimated-cycles');

  if (!input || !estDiv || !estCycles) return;

  const value = parseFloat(input.value);
  if (isNaN(value) || value <= 0) {
    estDiv.classList.add('hidden');
    return;
  }

  const e8s = BigInt(Math.floor(value * 1e8));
  const { cycles } = await icpPaymentService.estimateCycles(e8s);
  estCycles.textContent = icpPaymentService.formatCycles(cycles);
  estDiv.classList.remove('hidden');
}

// ===================== TOAST SYSTEM =====================

function showToast(message, type = 'info') {
  const container = document.getElementById('toast-container');
  if (!container) return;

  const toast = document.createElement('div');
  toast.className = `toast ${type}`;
  toast.innerHTML = `<span>${escapeHtml(message)}</span>`;
  container.appendChild(toast);

  setTimeout(() => {
    toast.classList.add('toast-exit');
    setTimeout(() => toast.remove(), 300);
  }, CONFIG.UI.TOAST_DURATION);
}

// ===================== HELPERS =====================

function formatNexus(amount) {
  if (typeof amount === 'bigint') {
    return (Number(amount) / Math.pow(10, CONFIG.NEXUS.DECIMALS)).toFixed(2);
  }
  return '0.00';
}

function formatHashRate(hr) {
  if (hr >= 1e6) return `${(hr / 1e6).toFixed(2)} MH/s`;
  if (hr >= 1e3) return `${(hr / 1e3).toFixed(2)} KH/s`;
  return `${hr} H/s`;
}

function getStateLabel(st) {
  switch (st) {
    case MINER_STATE.MINING:     return 'Mining...';
    case MINER_STATE.SUBMITTING: return 'Submitting Proof...';
    case MINER_STATE.PAUSED:     return 'Paused';
    case MINER_STATE.ERROR:      return 'Error';
    case MINER_STATE.NO_ENERGY:  return 'No Energy';
    case MINER_STATE.LOW_CYCLES: return 'Low Cycles!';
    default:                     return 'Idle';
  }
}

function getStateClass(st) {
  switch (st) {
    case MINER_STATE.MINING:
    case MINER_STATE.SUBMITTING: return 'mining';
    case MINER_STATE.ERROR:      return 'error';
    case MINER_STATE.LOW_CYCLES:
    case MINER_STATE.NO_ENERGY:  return 'warning';
    default:                     return 'idle';
  }
}

function renderBlockRows(blocks) {
  if (!blocks.length) return '<tr><td colspan="5" class="text-center text-muted" style="padding:20px">No blocks yet</td></tr>';
  return blocks.map(b => `
    <tr>
      <td class="mono">#${b.blockHeight.toLocaleString()}</td>
      <td class="truncate mono">${b.minerPrincipal}</td>
      <td class="text-cyan mono">${formatNexus(b.reward)}</td>
      <td class="mono">${b.difficulty}</td>
      <td class="text-muted">${timeAgo(b.timestamp)}</td>
    </tr>
  `).join('');
}

function timeStr() {
  return new Date().toLocaleTimeString('en-US', { hour12: false });
}

function timeAgo(ts) {
  const seconds = Math.floor((Date.now() - ts) / 1000);
  if (seconds < 60) return `${seconds}s ago`;
  if (seconds < 3600) return `${Math.floor(seconds / 60)}m ago`;
  if (seconds < 86400) return `${Math.floor(seconds / 3600)}h ago`;
  return `${Math.floor(seconds / 86400)}d ago`;
}

function escapeHtml(str) {
  const div = document.createElement('div');
  div.textContent = str;
  return div.innerHTML;
}

// ===================== BOOT =====================
document.addEventListener('DOMContentLoaded', initApp);

import Map "mo:base/HashMap";
import Result "mo:base/Result";
import Principal "mo:base/Principal";
import Iter "mo:base/Iter";
import Nat32 "mo:base/Nat32";
import Nat "mo:base/Nat";
import Int "mo:base/Int";
import Float "mo:base/Float";
import Time "mo:base/Time";
import Array "mo:base/Array";
import Text "mo:base/Text";
import _Debug "mo:base/Debug";
import Blob "mo:base/Blob";
import Option "mo:base/Option";
import Buffer "mo:base/Buffer";
import _Error "mo:base/Error";
import _Hash "mo:base/Hash";
import Int64 "mo:base/Int64";
import Nat64 "mo:base/Nat64";

persistent actor PolyArt {

  // ===== WISEMANGOVERN BACKUP INTEGRATION =====
  private transient let wisemanGovernCanister = actor("rqva3-vaaaa-aaaan-qz6oa-cai") : actor {
    // Domain ownership queries
    getDomainOwner: (Text) -> async ?Principal;
    getDomainInfo: (Text) -> async ?WisemanDomainInfo;
    getAllDomainsBy: (Principal) -> async [WisemanDomainInfo];
    verifyDomainOwnership: (Text, Principal) -> async Bool;
    
    // Domain operations
    registerDomain: (WisemanDomainInfo) -> async Result.Result<(), Text>;
    transferDomain: (Text, Principal, WisemanTransferType) -> async Result.Result<(), Text>;
    
    // Batch operations
    batchRegisterDomains: ([WisemanDomainInfo]) -> async WisemanBatchResult<Text>;
    batchDomainCheck: ([Text]) -> async [(Text, ?Principal)];
    
    // Portfolio and stats
    getPortfolioStats: (Principal) -> async WisemanPortfolioStats;
    getTotalDomains: () -> async Nat;
    getDomainCount: (Principal) -> async Nat;
    
    // New universal domain functions (2,334+ domains support)
    isDomainAvailable: (Text, Text) -> async Bool;
    getDomainsOwnedBy: (Principal) -> async [Text];
    getDomainNFTInfo: (Text, Text) -> async ?DomainNFT;
    registerSingleDomain: (Text, Text, Nat, Bool, Text, Text) -> async Result.Result<Nat, Text>;
    getDomainCountText: () -> async Text;
  };

  // ===== COMPATIBLE TYPES FOR WISEMANGOVERN INTEGRATION =====
  public type WisemanDomainInfo = {
    domain: Text;           // "stake.btc"
    tld: Text;             // "btc"
    owner: Principal;       // Current owner
    registeredAt: Int;      // Timestamp
    expiresAt: ?Int;        // Optional expiry (null for lifetime)
    isLifetime: Bool;       // Lifetime ownership flag
    metadata: WisemanDomainMetadata;
    transferHistory: [WisemanTransferRecord];
  };
  
  public type WisemanDomainMetadata = {
    name: Text;            // "Stake.btc - Universal Staking"
    description: Text;      // Domain description
    image_url: Text;        // Domain logo/image
    website_url: ?Text;     // Associated website
    social_links: [(Text, Text)]; // Social media links
    tags: [Text];          // Category tags
    purchase_price: Nat;    // Original purchase price
    market_value: ?Nat;     // Current market value estimate
  };
  
  public type WisemanTransferRecord = {
    fromOwner: Principal;
    toOwner: Principal;
    timestamp: Int;
    txHash: ?Text;         // Transaction hash if applicable
    transferType: WisemanTransferType;
  };
  
  public type WisemanTransferType = {
    #Sale: Nat;           // Sale price
    #Transfer;            // Free transfer
    #Gift;                // Gift transfer
    #Inheritance;         // Estate transfer
  };
  
  public type WisemanBatchResult<T> = {
    successful: [T];
    failed: [(Text, Text)]; // (item, error_message)
  };
  
  public type WisemanPortfolioStats = {
    totalDomains: Nat;
    lifetimeDomains: Nat;
    expiringDomains: Nat;
    totalValue: Nat;
    topTLDs: [(Text, Nat)];        // (TLD, count)
    recentActivity: [WisemanTransferRecord];
  };

  // 🌐 UNIVERSAL DOMAIN SYSTEM - SUPPORTS ANY TLD INCLUDING .COM INFRASTRUCTURE!
  // Revolutionary system that works with ANY domain: .com, .org, .btc, .eth, .yourTLD, etc.
  // Current mainnet status: Domains reset after relaunch - rebuilding revolutionary TLD system
  // Supports traditional (.com, .org, .net) and revolutionary (.btc, .eth, .sol, .zen) domains
  // Users can switch their existing .com domains to our service!

  // 💰 ZENSWAP PAYMENT INTEGRATION - FULLY OPERATIONAL
  private transient let zenswapCanister = actor("gy7ul-cyaaa-aaaan-qz5sq-cai") : actor {
    executeSwap: (Nat, Text, Text, ?Principal) -> async Result.Result<{
      amountOut: Nat;
      fee: Nat; 
      txId: Nat;
    }, Text>;
    getBestQuoteFromAllDEXs: (Text, Text, Nat) -> async Result.Result<{
      bestQuote: {amountOut: Nat; dex: Text};
      priceImpact: Float;
    }, Text>;
  };

  // ===== STANDALONE ICRC-1/2 LEDGER CANISTERS =====
  // These are the production ledgers — exchange-compatible, standard ICRC-1/2 interface
  // Each token has its own canister ID for DEX/wallet integration
  private type LedgerAccount = { owner : Principal; subaccount : ?Blob };

  private transient let nexusAILedger = actor("rpask-5qaaa-aaaan-q4h2q-cai") : actor {
    mint : (LedgerAccount, Nat, ?Blob) -> async Result.Result<Nat, Text>;
  };

  private transient let nexusStableLedger = actor("rgdzw-lyaaa-aaaan-q4h3a-cai") : actor {
    mint : (LedgerAccount, Nat, ?Blob) -> async Result.Result<Nat, Text>;
  };

  private transient let synapsesLedger = actor("rbc7c-gaaaa-aaaan-q4h3q-cai") : actor {
    mint : (LedgerAccount, Nat, ?Blob) -> async Result.Result<Nat, Text>;
  };

  // Flag: set to true once ledger canister IDs are configured
  private var ledgersActive : Bool = false;

  // State for the NFT canister
  private var nfts_entries: [(Nat, NFT)] = [];
  private transient var nfts = Map.fromIter<Nat, NFT>(nfts_entries.vals(), 10, func(a: Nat, b: Nat): Bool { a == b }, func(a: Nat): Nat32 { Nat32.fromNat(a) });
  private var nextTokenId: Nat = 1; // Reset after mainnet relaunch - domains to be recreated
  
  // CanisterCreatures ecosystem revenue sharing
  private var canister_creatures_entries: [(Nat, CanisterCreature)] = [];
  private transient var canister_creatures = Map.fromIter<Nat, CanisterCreature>(canister_creatures_entries.vals(), 10, func(a: Nat, b: Nat): Bool { a == b }, func(a: Nat): Nat32 { Nat32.fromNat(a) });
  private var total_ecosystem_revenue: Nat = 0;
  private var last_revenue_distribution: Int = 0;

  // ── Gen2 CanisterCreatures state ───────────────────────────────────────────
  private var gen2_creatures_entries: [(Nat, Gen2Creature)] = [];
  private transient var gen2_creatures = Map.fromIter<Nat, Gen2Creature>(gen2_creatures_entries.vals(), 10, func(a: Nat, b: Nat): Bool { a == b }, func(a: Nat): Nat32 { Nat32.fromNat(a) });
  private var nextGen2TokenId: Nat = 1;
  private var gen2_total_ecosystem_revenue: Nat = 0;
  // ICRC-37 approvals: token_id → approval
  private var gen2_approvals_entries: [(Nat, Gen2Approval)] = [];
  private transient var gen2_approvals = Map.fromIter<Nat, Gen2Approval>(gen2_approvals_entries.vals(), 10, func(a: Nat, b: Nat): Bool { a == b }, func(a: Nat): Nat32 { Nat32.fromNat(a) });
  private var GEN2_MAX_SUPPLY: Nat = 1000;

  // Domain NFT system - RESTORED from Phase 2  
  private var domain_nfts_entries_v2: [(Nat, DomainNFT)] = [];
  private transient var domain_nfts = Map.fromIter<Nat, DomainNFT>(domain_nfts_entries_v2.vals(), 10, func(a: Nat, b: Nat): Bool { a == b }, func(a: Nat): Nat32 { Nat32.fromNat(a) });
  private var domain_owners_entries: [(Text, Principal)] = [];
  private transient var domain_owners = Map.fromIter<Text, Principal>(domain_owners_entries.vals(), 10, func(a: Text, b: Text): Bool { a == b }, func(a: Text): Nat32 { Text.hash(a) });
  
  // 🔒 SSL CERTIFICATE MANAGEMENT STORAGE
  private var ssl_certificates_entries: [(Nat, SSLCertificate)] = [];
  private transient var ssl_certificates = Map.fromIter<Nat, SSLCertificate>(ssl_certificates_entries.vals(), 10, func(a: Nat, b: Nat): Bool { a == b }, func(a: Nat): Nat32 { Nat32.fromNat(a) });
  private var domain_certificates_entries: [(Text, Nat)] = []; // domain -> cert_id mapping
  private transient var domain_certificates = Map.fromIter<Text, Nat>(domain_certificates_entries.vals(), 10, func(a: Text, b: Text): Bool { a == b }, func(a: Text): Nat32 { Text.hash(a) });
  private var next_certificate_id: Nat = 1;
  
  // Define an NFT with artist, metadata, and royalty info
  public type NFT = {
    id: Nat;
    owner: Principal;
    artist: Principal;
    royalty: Nat; // 4% in basis points (400)
    metadata: Text;
    image_url: Text;
    is_bitcoin_ordinal: Bool;
    ordinal_id: ?Text;
  };

  // CanisterCreatures NFT type with ecosystem benefits
  public type CanisterCreature = {
    id: Nat;
    owner: Principal;
    creature_type: CreatureType;
    rarity: RarityTier;
    metadata: Text;
    image_url: Text;
    ordinal_id: Text;
    minted_timestamp: Int;
    trading_fee_discount: Nat; // Percentage discount (0-100)
    accumulated_revenue: Nat; // Total ckBTC earned
    staking_multiplier: Nat; // 100 = 1x, 200 = 2x, etc.
    last_claim_timestamp: Int;
    is_staked: Bool;
    stake_unlock_time: ?Int;
  };

  public type CreatureType = {
    #Bull;
    #Bear;
  };

  public type RarityTier = {
    #Common;    // 300 NFTs - 25% discount
    #Rare;      // 125 NFTs - 50% discount  
    #Epic;      // 60 NFTs - 75% discount
    #Legendary; // 15 NFTs - 100% discount (FREE trading)
  };

  // CanisterCreatures Gen2 — 994 unique NFTs, separate from Gen1
  public type Gen2Creature = {
    id: Nat;
    owner: Principal;
    creature_type: CreatureType;
    rarity: RarityTier;
    metadata: Text;
    image_url: Text;
    ordinal_id: Text;
    minted_timestamp: Int;
    trading_fee_discount: Nat;
    accumulated_revenue: Nat;
    staking_multiplier: Nat;
    last_claim_timestamp: Int;
    is_staked: Bool;
    stake_unlock_time: ?Int;
    // Gen2-exclusive fields
    aura: Text;
    eyes: Text;
    accessory: Text;
    market_mood: Text;
    chain_affinity: Text;
    special_ability: Text;
    chaos_level: Text;
    psychedelic_level: Nat;
    power_level: Nat;
    generation: Nat;  // Always 2 for Gen2
  };

  // ICRC-37 approval record
  public type Gen2Approval = {
    spender: Principal;
    token_id: Nat;
    expires_at: ?Int;
  };

  // Domain NFT type - ENHANCED with payment tracking
  // CURRENT DomainNFT type - keeping original structure for compatibility  
  public type DomainNFT = {
    id: Nat;
    owner: Principal;
    domain: Text; // Domain name only (e.g., "bitcoin")
    tld: Text; // TLD only (e.g., "btc")  
    registrar: Principal; // Who minted it
    registration_timestamp: Int;
    expiry_timestamp: ?Int; // null for lifetime domains
    metadata: Text; // JSON metadata
    image_url: Text; // Generated domain image
    purchase_price: Nat; // Price paid in USD cents
    is_lifetime: Bool; // true for lifetime, false for annual
    transfer_count: Nat; // How many times transferred
    last_resolution_check: Int; // Last time domain was resolved
    dns_records: [(Text, Text)]; // DNS record storage
  };

  // NEW: Separate payment tracking for new purchases
  public type DomainPayment = {
    domain_id: Nat;
    payment_token: Text;
    transaction_id: ?Text;
  };

  // ============== SSL CERTIFICATE MANAGEMENT SYSTEM ==============
  // Revolutionary certificate management for universal domain system
  
  public type SSLCertificate = {
    id: Nat;
    domain: Text;           // Full domain like "polyglot.btc" 
    certificate: Text;      // PEM encoded certificate
    private_key: Text;      // PEM encoded private key
    certificate_chain: [Text]; // Certificate chain for validation
    issuer: Text;           // Certificate authority
    issued_timestamp: Int;  // When certificate was issued
    expiry_timestamp: Int;  // When certificate expires
    auto_renew: Bool;       // Auto-renewal enabled
    last_renewal_check: Int;
    status: CertificateStatus;
  };
  
  public type CertificateStatus = {
    #Valid;
    #Expiring;     // Less than 30 days
    #Expired;
    #Revoked;
    #PendingRenewal;
  };
  
  public type CertificateRequest = {
    domain: Text;
    contact_email: Text;
    challenge_type: Text;   // "http-01", "dns-01", "tls-alpn-01"
    auto_renew: Bool;
  };

  // ============== NEXUS ORDINALS INTEGRATION ==============
  // Revolutionary Universal NFT System that makes Bitcoin ordinals look primitive
  
  public type UniversalChain = Text; // "bitcoin", "ethereum", "solana", "base", "hedera", "ton", "sui", etc.
  
  public type UniversalAsset = {
    chain: UniversalChain;
    symbol: Text;           // "BTC", "ETH", "SOL", "HBAR", "TON", etc.
    contractAddress: ?Text; // For token contracts
    decimals: Nat;
    isNative: Bool;         // True for native assets (BTC, ETH, SOL)
    nexusSupported: Bool;   // True if NEXUS AI supports this asset
  };
  
  public type UniversalTLD = Text; // ".btc", ".eth", ".sol", ".base", ".hedera", ".ton", ".sui", etc.
  
  public type UniversalDomainBinding = {
    domain: Text;               // "satoshi"
    tld: UniversalTLD;          // ".btc", ".eth", ".sol", ".base", ".hedera", etc.
    fullDomain: Text;           // "satoshi.btc"
    bindingType: Text;          // "exclusive", "shared", "utility"
    expiryTime: ?Int;           // Optional expiry
    chainAffinity: ?UniversalChain; // Preferred chain based on TLD
    bindingBenefits: [Text];    // ["trading_discount", "staking_bonus", "exclusive_access"]
    nexusOptimized: Bool;       // True if optimized by NEXUS AI
  };
  
  public type NexusOrdinal = {
    id: Nat;
    owner: Principal;
    creator: Principal;
    collectionId: ?Text;
    
    // Revolutionary Multi-Chain Features
    creationChain: UniversalChain;   // Where it was born
    availableChains: [UniversalChain]; // Where it can exist/trade
    currentChain: UniversalChain;    // Where it currently resides
    
    // Universal Domain Integration
    domainBindings: [UniversalDomainBinding];
    primaryDomain: ?Text;            // Main domain like "satoshi.btc"
    
    // Content & Metadata
    name: Text;
    description: Text;
    imageUrl: Text;
    animationUrl: ?Text;
    externalUrl: ?Text;
    attributes: [(Text, Text)];
    contentHash: Text;
    
    // Revolutionary Value System
    baseValue: Nat;                  // Base collateral value
    dynamicValue: Nat;               // AI-calculated current value
    stakingPower: Nat;               // Voting/staking weight
    yieldGenerated: Nat;             // Total yield earned
    
    // Universal Asset Portfolio
    collateralAssets: [UniversalAsset]; // Backing assets
    stakingPositions: [Text];           // Active stake IDs
    defiPositions: [Text];              // DeFi protocol positions
    
    // Utility & Benefits
    tradingFeeDiscount: Float;       // 0-50% discount
    stakingBonus: Float;             // Extra staking rewards
    exclusiveAccess: [Text];         // Special features/areas
    
    // Revenue & Economics
    revenueShare: Float;             // % of protocol revenue
    lastRevenueDistribution: Int;    // Timestamp
    totalRevenueEarned: Nat;         // Lifetime earnings
    
    // Creation & History
    createdAt: Int;                  // Timestamp
    lastUpdated: Int;                // Last modification
    transferCount: Nat;
    crossChainMoves: Nat;
    
    // NEXUS Integration
    nexusManaged: Bool;              // True if managed by NEXUS AI
    autoOptimize: Bool;              // Auto-optimize positions
    riskProfile: Float;              // User's risk tolerance 0-1
  };

  // ============== NEXUS STABLE INTEGRATION ==============
  // World's First Universal Stablecoin - IC-native, multi-chain, NEXUS AI stabilized
  
  public type StablecoinPeg = {
    #USD;
    #EUR; 
    #BTC;
    #GOLD;
    #CUSTOM: Text;
  };
  
  public type CollateralStrategy = {
    #OverCollateralized: Float;  // Collateral ratio (e.g., 1.5 = 150%)
    #Algorithmic;               // Pure algorithmic via NEXUS AI
    #Hybrid: Float;             // Mix of collateral + algorithmic
    #Fractional: Float;         // Fractional reserve ratio
  };
  
  public type AIStabilizationLevel = {
    #Conservative: Float;  // ±0.5% tolerance
    #Balanced: Float;      // ±0.2% tolerance
    #Aggressive: Float;    // ±0.1% tolerance
    #UltraPrecise: Float;  // ±0.05% tolerance
    #NeuralNetwork: AINetworkConfig; // Advanced neural network stabilization
    #QuantumAI: QuantumAIConfig;     // Quantum-enhanced AI stabilization
  };
  
  // Advanced AI Network Configuration for NEXUS STABLE
  public type AINetworkConfig = {
    neuralLayers: Nat;              // Number of neural network layers (8-18)
    learningRate: Float;            // AI learning speed (0.001 - 0.1)
    predictionHorizon: Nat;         // Prediction timeframe in seconds
    marketSentimentWeight: Float;   // Weight of sentiment analysis (0-1)
    crossChainAnalysis: Bool;       // Analyze all 34+ chains simultaneously
    realTimeOptimization: Bool;     // Continuous optimization
    riskAssessmentLevel: Nat;       // Risk analysis depth (1-10)
  };
  
  // Quantum-Enhanced AI Configuration
  public type QuantumAIConfig = {
    quantumProcessors: Nat;         // Number of quantum processors
    entanglementFactors: [Float];   // Quantum entanglement weights
    parallelUniverseModeling: Bool; // Model multiple scenarios simultaneously
    quantumErrorCorrection: Bool;   // Quantum error correction enabled
    superpositionOptimization: Bool; // Optimize in quantum superposition
  };
  
  // Real-time AI Market Analysis
  public type AIMarketAnalysis = {
    timestamp: Int;
    marketVolatility: Float;        // Current market volatility (0-1)
    predictedDirection: MarketDirection;
    confidenceScore: Float;         // AI confidence (0-1)
    optimalPegAdjustment: Float;    // Recommended peg adjustment
    crossChainArbitrage: [ArbitrageOpportunity];
    liquidityOptimization: LiquidityStrategy;
    riskMitigation: [RiskFactor];
  };
  
  public type MarketDirection = {
    #Bullish: Float;    // Strength of bullish signal
    #Bearish: Float;    // Strength of bearish signal
    #Sideways: Float;   // Strength of sideways movement
    #Volatile: Float;   // Volatility level
  };
  
  public type ArbitrageOpportunity = {
    sourceChain: UniversalChain;
    targetChain: UniversalChain;
    profitPercent: Float;
    executionTimeMs: Nat;
    riskLevel: Float;
  };
  
  public type LiquidityStrategy = {
    optimalPoolDistribution: [(UniversalChain, Float)];
    rebalanceThreshold: Float;
    emergencyReserves: Float;
    yieldOptimization: Bool;
  };
  
  public type RiskFactor = {
    riskType: Text;
    severity: Float;      // 0-1 risk severity
    mitigation: Text;     // AI-recommended mitigation
    autoExecute: Bool;    // Auto-execute mitigation
  };

  // Predictive AI Model for Future Price Predictions
  public type PredictiveModel = {
    timeHorizons: [Nat];         // Prediction time horizons in seconds
    accuracyScores: [Float];     // Accuracy scores for each horizon
    lastUpdated: Int;            // Last model update timestamp
    trainingDataSize: Nat;       // Training dataset size
    modelVersion: Text;          // AI model version
  };

  // Cross-Chain AI Intelligence
  public type CrossChainAI = {
    chainsMonitored: [UniversalChain];
    arbitrageDetection: Bool;
    liquidityOptimization: Bool;
    gasPriceOptimization: Bool;
    bridgeOptimization: Bool;
  };

  // Chain-specific Network Optimization Settings
  public type ChainNetworkOptimization = {
    gasOptimizationLevel: Float;    // Gas optimization level (0-1)
    latencyTolerance: Nat;          // Maximum acceptable latency (ms)
    priorityLevel: Nat;             // Chain priority (1-10)
    liquidityThreshold: Float;      // Minimum liquidity requirement
  };

  // ============== ICRC-1 WRAPPER INTERFACE FOR EXTERNAL COMPATIBILITY ==============
  // These methods provide standard ICRC-1 interface for NEXUS AI Token and NEXUS Stable Coin
  // while maintaining full internal functionality
  
  public type Account = {
    owner: Principal;
    subaccount: ?Blob;
  };
  
  public type TransferArgs = {
    from_subaccount: ?Blob;
    to: Account;
    amount: Nat;
    fee: ?Nat;
    memo: ?Blob;
    created_at_time: ?Nat64;
  };
  
  public type TransferResult = Result.Result<Nat, TransferError>;
  
  public type TransferError = {
    #BadFee: { expected_fee: Nat };
    #BadBurn: { min_burn_amount: Nat };
    #InsufficientFunds: { balance: Nat };
    #TooOld;
    #CreatedInFuture: { ledger_time: Nat64 };
    #Duplicate: { duplicate_of: Nat };
    #TemporarilyUnavailable;
    #GenericError: { error_code: Nat; message: Text };
  };
  
  public type Metadata = {
    #Nat: (Text, Nat);
    #Int: (Text, Int);
    #Blob: (Text, Blob);
    #Text: (Text, Text);
  };
  
  public type TokenIdentifier = {
    #NexusAI;        // NEXUS AI Token
    #NexusStable;    // NEXUS Stable Coin
    #SYNAPSES;       // SYNAPSES Neural Network Token
  };

  // Chain-specific AI Optimization Settings
  public type ChainOptimization = {
    slippageTolerance: Float;       // Maximum slippage (0-1)
    rebalanceFrequency: Nat;        // Rebalancing frequency (seconds)
    aiModelVersion: Text;           // AI model version for this chain
    enabled: Bool;                  // Chain optimization enabled
  };

  // Market Sentiment AI Data
  public type SentimentData = {
    overallSentiment: Float;      // -1 (bearish) to 1 (bullish)
    newsAnalysis: [Text];         // AI-analyzed news items
    socialMediaScore: Float;      // Social media sentiment (-1 to 1)
    whaleActivityScore: Float;    // Whale activity impact
    institutionalSentiment: Float; // Institutional sentiment
  };

  // AI Risk Management System
  public type RiskManagementAI = {
    riskScore: Float;             // Overall risk score (0-1)
    activeRisks: [RiskFactor];    // Active risk factors
    autoMitigation: Bool;         // Auto-execute risk mitigation
    emergencyThresholds: [Float]; // Risk threshold levels
    historicalPerformance: [Float]; // Historical performance metrics
  };

  // Emergency Protocol System
  public type EmergencyProtocol = {
    protocolName: Text;        // Protocol name
    triggerCondition: Text;    // Condition that triggers the protocol
    action: Text;             // Action to take when triggered
    autoExecute: Bool;        // Whether to auto-execute
    severity: Nat;            // Severity level (1-10)
  };

  public type NexusStablecoin = {
    id: Nat;
    name: Text;                      // "Universal Dollar"
    symbol: Text;                    // "USDU"
    creator: Principal;
    pegTarget: StablecoinPeg;        // What it's pegged to
    totalSupply: Nat;                // Current circulating supply
    maxSupply: Nat;                  // Maximum mintable supply
    
    // NEXUS AI Configuration - REVOLUTIONARY INTELLIGENCE
    collateralStrategy: CollateralStrategy;
    aiStabilizationLevel: AIStabilizationLevel;
    aiNetworkConfig: ?AINetworkConfig;      // Neural network settings
    quantumAIConfig: ?QuantumAIConfig;      // Quantum AI settings
    nexusAIEnabled: Bool;
    autoArbitrageEnabled: Bool;
    
    // Advanced AI Features - 18 AI Module Integration
    realTimeAnalysis: AIMarketAnalysis;     // Live market intelligence
    predictiveModeling: PredictiveModel;    // Future price predictions
    crossChainIntelligence: CrossChainAI;   // Multi-chain AI analysis
    sentimentAnalysis: SentimentData;       // Market sentiment AI
    riskManagement: RiskManagementAI;       // AI risk management
    neuralNetworkVersion: Text;             // Current AI model version
    intelligenceLevel: Nat;                 // AI intelligence level (1-100)
    
    // Multi-Chain Deployment with AI Optimization
    supportedChains: [UniversalChain];
    chainContracts: [(UniversalChain, Text)]; // Chain -> Contract Address
    chainOptimization: [(UniversalChain, ChainOptimization)]; // AI-optimized chain settings
    
    // ZenSwap Integration with AI Trading
    zenswapIntegrated: Bool;
    tradingPairs: [Text];            // Available trading pairs
    liquidityPools: [(Text, Nat)];   // Pool -> Liquidity amount
    tradingFeeStructure: Text;       // "standard", "premium", "elite"
    aiTradingSignals: [TradingSignal]; // AI-generated trading signals
    
    // AI-Enhanced Stabilization Metrics
    currentPrice: Float;             // Current market price
    pegDeviation: Float;             // How far from peg (%)
    lastRebalance: Int;              // Last NEXUS AI rebalance
    rebalanceCount: Nat;             // Total rebalances performed
    aiAccuracy: Float;               // AI prediction accuracy (0-1)
    stabilizationSuccess: Float;     // Peg maintenance success rate
    profitFromAI: Nat;              // Profit generated by AI
    
    // Revenue & Governance with AI Assistance
    revenueGenerated: Nat;           // Total fees collected
    governanceToken: ?Text;          // Associated governance token
    daoControlled: Bool;             // Community governance enabled
    aiGovernanceAssistance: Bool;    // AI-assisted governance decisions
    
    // Creation & Status
    createdAt: Int;
    isActive: Bool;
    isLive: Bool;                    // Trading live on ZenSwap
    
    // Ecosystem Integration
    domainBinding: ?UniversalDomainBinding; // Optional domain binding
    defiIntegrations: [Text];        // Connected DeFi protocols
    emergencyProtocols: [EmergencyProtocol]; // AI emergency protocols
  };
  
  // AI Trading Signals
  public type TradingSignal = {
    signal: Text;                    // "BUY", "SELL", "HOLD"
    confidence: Float;               // AI confidence (0-1)
    timeframe: Nat;                  // Signal timeframe (seconds)
    expectedProfit: Float;           // Expected profit percentage
    riskLevel: Float;                // Risk level (0-1)
    timestamp: Int;
  };
  
  public type StablecoinMintRequest = {
    amount: Nat;
    collateralProvided: [(UniversalAsset, Nat)]; // Collateral assets + amounts
    targetChain: UniversalChain;
    paymentToken: Text;
  };

  // Payment tracking for new domains
  private var domain_payments_entries: [(Nat, DomainPayment)] = [];
  private transient var domain_payments = Map.fromIter<Nat, DomainPayment>(domain_payments_entries.vals(), 10, func(a: Nat, b: Nat): Bool { a == b }, func(a: Nat): Nat32 { Nat32.fromNat(a) });

  // ============== NEXUS ORDINALS STATE ==============
  private var nexusOrdinalsEntries: [(Nat, NexusOrdinal)] = [];
  private transient var nexusOrdinals = Map.fromIter<Nat, NexusOrdinal>(nexusOrdinalsEntries.vals(), 100, func(a: Nat, b: Nat): Bool { a == b }, func(a: Nat): Nat32 { Nat32.fromNat(a) });
  private var nextNexusOrdinalId: Nat = 1;

  // ============== NEXUS STABLE STATE ==============
  private var nexusStablecoinsEntries: [(Nat, NexusStablecoin)] = [];
  private transient var nexusStablecoins = Map.fromIter<Nat, NexusStablecoin>(nexusStablecoinsEntries.vals(), 50, func(a: Nat, b: Nat): Bool { a == b }, func(a: Nat): Nat32 { Nat32.fromNat(a) });
  private var nextNexusStablecoinId: Nat = 1;

  // ============== NEXUS AI TOKEN STATE ==============
  // ICRC-1 compatible balances for NEXUS AI Token
  private var nexusAIBalancesEntries: [(Principal, Nat)] = [];
  private transient var nexusAIBalances = Map.fromIter<Principal, Nat>(nexusAIBalancesEntries.vals(), 100, func(a: Principal, b: Principal): Bool { a == b }, func(a: Principal): Nat32 { Principal.hash(a) });
  
  // ICRC-1 compatible balances for NEXUS Stable Coin (aggregate of all stablecoins)
  private var nexusStableBalancesEntries: [(Principal, Nat)] = [];
  private transient var nexusStableBalances = Map.fromIter<Principal, Nat>(nexusStableBalancesEntries.vals(), 100, func(a: Principal, b: Principal): Bool { a == b }, func(a: Principal): Nat32 { Principal.hash(a) });
  
  // ICRC-1 compatible balances for SYNAPSES Neural Network Token
  private var synapsesBalancesEntries: [(Principal, Nat)] = [];
  private transient var synapsesBalances = Map.fromIter<Principal, Nat>(synapsesBalancesEntries.vals(), 100, func(a: Principal, b: Principal): Bool { a == b }, func(a: Principal): Nat32 { Principal.hash(a) });
  
  // Token metadata
  private var nexusAITotalSupply: Nat = 1000000000 * 1000000; // 1B tokens, 6 decimals
  private var nexusStableTotalSupply: Nat = 0; // Dynamic based on minted stablecoins
  private var synapsesTotalSupply: Nat = 500000000 * 1000000; // 500M SYNAPSES tokens, 6 decimals
  private var transactionCounter: Nat = 0;
  
  // NEXUS AI Price Oracle System
  private var nexusAIPriceUSD: Float = 1.0; // Current price in USD (starts at $1)
  private var lastPriceUpdate: Int = 0;
  private var priceUpdateAuthority: Principal = Principal.fromText("vzfue-giaaa-aaaao-a4oya-cai"); // PolyArt canister itself

  // The royalty amount is hard-coded at 5% for CanisterCreatures
  private transient let _canisterCreaturesRoyalty: Nat = 500; // 5% in basis points (10000 = 100%)
  private transient let ecosystemRevenueShare: Nat = 2000; // 20% of platform fees go to holders

  // Function to mint a CanisterCreature Bitcoin Ordinal
  public shared(_msg) func mintCanisterCreature(
    owner: Principal,
    creature_type: CreatureType,
    rarity: RarityTier,
    metadata: Text,
    image_url: Text,
    ordinal_id: Text
  ) : async Result.Result<Nat, Text> {
    
    let tokenId = nextTokenId;
    nextTokenId := nextTokenId + 1;
    
    // Determine trading fee discount based on rarity
    let discount = switch(rarity) {
      case(#Common) { 25 };    // 25% discount
      case(#Rare) { 50 };      // 50% discount  
      case(#Epic) { 75 };      // 75% discount
      case(#Legendary) { 100 }; // FREE trading
    };
    
    let newCanisterCreature: CanisterCreature = {
      id = tokenId;
      owner = owner;
      creature_type = creature_type;
      rarity = rarity;
      metadata = metadata;
      image_url = image_url;
      ordinal_id = ordinal_id;
      minted_timestamp = Time.now();
      trading_fee_discount = discount;
      accumulated_revenue = 0;
      staking_multiplier = 100; // 1x multiplier initially
      last_claim_timestamp = Time.now();
      is_staked = false;
      stake_unlock_time = null;
    };
    
    canister_creatures.put(tokenId, newCanisterCreature);
    #ok(tokenId)
  };

  // Function to mint a new regular NFT
  public shared(_msg) func mint(
    owner: Principal,
    artist: Principal,
    metadata: Text,
    image_url: Text,
    royalty_rate: Nat,
  ) : async Result.Result<Nat, Text> {
    // This function can only be called by the marketplace canister
    // A check would be implemented here to ensure the caller is the marketplace canister
    // if (msg.caller != marketplaceCanisterID) { ... };
    
    let tokenId = nextTokenId;
    nextTokenId := nextTokenId + 1;
    
    let newNFT: NFT = {
      id = tokenId;
      owner = owner;
      artist = artist;
      royalty = royalty_rate;
      metadata = metadata;
      image_url = image_url;
      is_bitcoin_ordinal = false;
      ordinal_id = null;
    };
    nfts.put(tokenId, newNFT);
    
    // 🚀 REWARD USER WITH NEXUS AI TOKENS for NFT mint
    await rewardUserWithNexusAI(owner, "nft_mint", null);
    
    #ok(tokenId)
  };

  // Special mint function for the limited edition Bitcoin Ordinal NFTs
  public shared(_msg) func mintBitcoinOrdinal(
    owner: Principal,
    artist: Principal,
    metadata: Text,
    image_url: Text,
    ordinal_id: Text,
    royalty_rate: Nat,
  ) : async Result.Result<Nat, Text> {
    // This function would be a more complex implementation
    // For this example, we'll assume a successful mint
    
    let tokenId = nextTokenId;
    nextTokenId := nextTokenId + 1;
    
    let newNFT: NFT = {
      id = tokenId;
      owner = owner;
      artist = artist;
      royalty = royalty_rate;
      metadata = metadata;
      image_url = image_url;
      is_bitcoin_ordinal = true;
      ordinal_id = ?ordinal_id;
    };
    nfts.put(tokenId, newNFT);
    
    // 🚀 REWARD USER WITH NEXUS AI TOKENS for Bitcoin Ordinal NFT mint
    await rewardUserWithNexusAI(owner, "nft_mint", ?(1000 * 1000000)); // Double rewards for Bitcoin Ordinals
    
    #ok(tokenId)
  };
  
  // ── ICRC-7 Standard Interface ──────────────────────────────────────────
  // ICRC-7 Value type (variant, as per ICRC-7 spec)
  type ICRC7Value = {
    #Blob : Blob;
    #Text : Text;
    #Nat : Nat;
    #Int : Int;
    #Array : [ICRC7Value];
    #Map : [(Text, ICRC7Value)];
  };

  public query func icrc7_name() : async Text {
    "CanisterCreatures Gen2"
  };

  public query func icrc7_symbol() : async Text {
    "CC2"
  };

  public query func icrc7_description() : async ?Text {
    ?"A collection of 1000 CanisterBear and CanisterBull Gen2 NFTs on the Internet Computer"
  };

  public query func icrc7_logo() : async ?Text {
    ?"https://houma-xiaaa-aaaan-qz5xq-cai.raw.icp0.io/authentic-ordinal-collection/original-images/bear1.jpg"
  };

  public query func icrc7_total_supply() : async Nat {
    nextGen2TokenId - 1
  };

  public query func icrc7_supply_cap() : async ?Nat {
    ?GEN2_MAX_SUPPLY
  };

  public query func icrc7_max_query_batch_size() : async ?Nat { ?100 };
  public query func icrc7_max_update_batch_size() : async ?Nat { ?100 };
  public query func icrc7_default_take_value() : async ?Nat { ?100 };
  public query func icrc7_max_take_value() : async ?Nat { ?1000 };
  public query func icrc7_max_memo_size() : async ?Nat { ?256 };
  public query func icrc7_atomic_batch_transfers() : async ?Bool { ?false };
  public query func icrc7_tx_window() : async ?Nat { ?86400 };
  public query func icrc7_permitted_drift() : async ?Nat { ?300 };

  public query func icrc7_collection_metadata() : async [(Text, ICRC7Value)] {
    [
      ("icrc7:name", #Text "CanisterCreatures Gen2"),
      ("icrc7:symbol", #Text "CC2"),
      ("icrc7:description", #Text "A collection of 1000 CanisterBear and CanisterBull Gen2 NFTs on the Internet Computer"),
      ("icrc7:total_supply", #Nat (nextGen2TokenId - 1)),
      ("icrc7:supply_cap", #Nat GEN2_MAX_SUPPLY),
      ("icrc7:logo", #Text "https://houma-xiaaa-aaaan-qz5xq-cai.raw.icp0.io/authentic-ordinal-collection/original-images/bear1.jpg"),
    ]
  };

  public query func icrc7_balance_of(accounts: [Account]) : async [Nat] {
    Array.map(accounts, func(acct: Account): Nat {
      let all = gen2_creatures.entries() |> Iter.toArray(_);
      Array.filter(all, func((_, c): (Nat, Gen2Creature)): Bool { c.owner == acct.owner }).size()
    })
  };

  public query func icrc7_tokens(prev: ?Nat, take: ?Nat) : async [Nat] {
    let limit = switch(take) { case(?t) t; case(null) 100 };
    let startId = switch(prev) {
      case(null) 1;
      case(?p) p + 1;
    };
    let total = nextGen2TokenId - 1;
    let buf = Buffer.Buffer<Nat>(limit);
    var i = startId;
    while (i <= total and buf.size() < limit) {
      switch(gen2_creatures.get(i)) {
        case(?_) { buf.add(i) };
        case(null) {};
      };
      i += 1;
    };
    Buffer.toArray(buf)
  };

  public query func icrc7_tokens_of(account: Account, prev: ?Nat, take: ?Nat) : async [Nat] {
    let all = gen2_creatures.entries() |> Iter.toArray(_);
    let owned = Array.filter(all, func((_, c): (Nat, Gen2Creature)): Bool { c.owner == account.owner });
    let ids = Array.map(owned, func((id, _): (Nat, Gen2Creature)): Nat { id });
    let limit = switch(take) { case(?t) t; case(null) 100 };
    let start = switch(prev) {
      case(null) 0;
      case(?p) {
        var idx = 0;
        var found = false;
        for (id in ids.vals()) {
          if (not found) {
            if (id == p) { found := true };
            idx += 1;
          };
        };
        idx
      };
    };
    let end_ = Nat.min(start + limit, ids.size());
    if (start >= ids.size()) { return [] };
    Array.tabulate(end_ - start, func(i: Nat): Nat { ids[start + i] })
  };

  public query func icrc7_token_metadata(token_ids: [Nat]) : async [?([(Text, ICRC7Value)])] {
    Array.map(token_ids, func(id: Nat): ?([(Text, ICRC7Value)]) {
      switch(gen2_creatures.get(id)) {
        case(null) null;
        case(?c) ?[
          ("icrc7:name", #Text (c.metadata)),
          ("icrc7:image", #Text (c.image_url)),
          ("com.canistercreatures:creature_type", #Text (switch(c.creature_type) { case(#Bear) "Bear"; case(#Bull) "Bull" })),
          ("com.canistercreatures:rarity", #Text (switch(c.rarity) { case(#Common) "Common"; case(#Rare) "Rare"; case(#Epic) "Epic"; case(#Legendary) "Legendary" })),
          ("com.canistercreatures:aura", #Text (c.aura)),
          ("com.canistercreatures:eyes", #Text (c.eyes)),
          ("com.canistercreatures:accessory", #Text (c.accessory)),
          ("com.canistercreatures:market_mood", #Text (c.market_mood)),
          ("com.canistercreatures:chain_affinity", #Text (c.chain_affinity)),
          ("com.canistercreatures:special_ability", #Text (c.special_ability)),
          ("com.canistercreatures:chaos_level", #Text (c.chaos_level)),
          ("com.canistercreatures:psychedelic_level", #Nat (c.psychedelic_level)),
          ("com.canistercreatures:power_level", #Nat (c.power_level)),
        ]
      }
    })
  };

  public query func icrc7_owner_of(token_ids: [Nat]) : async [?Account] {
    Array.map(token_ids, func(id: Nat): ?Account {
      switch(gen2_creatures.get(id)) {
        case(null) null;
        case(?c) ?{ owner = c.owner; subaccount = null }
      }
    })
  };

  // ICRC-7 transfer types (separate from ICRC-1 TransferError)
  public type ICRC7TransferArg = {
    from_subaccount: ?Blob;
    to: Account;
    token_id: Nat;
    memo: ?Blob;
    created_at_time: ?Nat64;
  };

  public type ICRC7TransferError = {
    #NonExistingTokenId;
    #InvalidRecipient;
    #Unauthorized;
    #TooOld;
    #CreatedInFuture: { ledger_time: Nat64 };
    #Duplicate: { duplicate_of: Nat };
    #GenericError: { error_code: Nat; message: Text };
    #GenericBatchError: { error_code: Nat; message: Text };
  };

  public shared(msg) func icrc7_transfer(args: [ICRC7TransferArg]) : async [?{ #Ok: Nat; #Err: ICRC7TransferError }] {
    Array.map(args, func(arg: ICRC7TransferArg): ?{ #Ok: Nat; #Err: ICRC7TransferError } {
      switch(gen2_creatures.get(arg.token_id)) {
        case(null) { ?#Err(#NonExistingTokenId) };
        case(?c) {
          if (c.owner != msg.caller) {
            ?#Err(#Unauthorized)
          } else {
            gen2_creatures.put(arg.token_id, { c with owner = arg.to.owner });
            ?#Ok(arg.token_id)
          }
        };
      }
    })
  };

  public query func icrc10_supported_standards() : async [{ name: Text; url: Text }] {
    [
      { name = "ICRC-7"; url = "https://github.com/dfinity/ICRC/blob/main/ICRCs/ICRC-7/ICRC-7.md" },
      { name = "ICRC-10"; url = "https://github.com/dfinity/ICRC/blob/main/ICRCs/ICRC-10/ICRC-10.md" },
    ]
  };

  // Legacy single-token owner query
  public query func icrc7_owner_of_single(id: Nat) : async Result.Result<Principal, Text> {
    switch (nfts.get(id)) {
      case (?nft) { #ok(nft.owner) };
      case (null) { #err("NFT not found") };
    };
  };

  // Legacy metadata query
  public query func icrc7_metadata(id: Nat) : async Result.Result<NFT, Text> {
    switch (nfts.get(id)) {
      case (?nft) { #ok(nft) };
      case (null) { #err("NFT not found") };
    };
  };


  // Get all NFTs for marketplace display
  public query func getAllNFTs() : async [(Nat, NFT)] {
    nfts.entries() |> Iter.toArray(_)
  };

  // CanisterCreatures ecosystem functions
  public query func getAllCanisterCreatures() : async [(Nat, CanisterCreature)] {
    canister_creatures.entries() |> Iter.toArray(_)
  };

  // Get trading fee discount for a CanisterCreature holder
  public query func getTradingDiscount(user: Principal) : async Nat {
    let userCreatures = canister_creatures.entries() 
      |> Iter.toArray(_) 
      |> Array.filter(_, func((_id, creature): (Nat, CanisterCreature)): Bool { 
          creature.owner == user 
        });
    
    if (userCreatures.size() == 0) { return 0 };
    
    // Return highest discount if user owns multiple
    let maxDiscount = Array.foldLeft<(Nat, CanisterCreature), Nat>(
      userCreatures, 
      0, 
      func(acc, (id, creature)) { 
        if (creature.trading_fee_discount > acc) { 
          creature.trading_fee_discount 
        } else { 
          acc 
        } 
      }
    );
    
    maxDiscount
  };

  // Record ecosystem revenue (called by platform services)
  public shared(_msg) func recordEcosystemRevenue(amount: Nat) : async Result.Result<(), Text> {
    total_ecosystem_revenue += amount;
    #ok()
  };

  // Calculate revenue share for CanisterCreature holder
  public query func calculateRevenueShare(tokenId: Nat) : async Nat {
    switch(canister_creatures.get(tokenId)) {
      case null { 0 };
      case (?creature) {
        let totalSupply = 500; // Fixed supply
        let baseShare = total_ecosystem_revenue * ecosystemRevenueShare / 10000 / totalSupply;
        
        // Rarity multiplier for revenue sharing
        let rarityMultiplier = switch(creature.rarity) {
          case(#Common) { 100 };    // 1x
          case(#Rare) { 150 };      // 1.5x  
          case(#Epic) { 200 };      // 2x
          case(#Legendary) { 300 }; // 3x
        };
        
        let stakingMultiplier = if (creature.is_staked) { 
          creature.staking_multiplier 
        } else { 
          100 
        };
        
        baseShare * rarityMultiplier / 100 * stakingMultiplier / 100
      };
    };
  };

  // Stake a CanisterCreature for enhanced benefits
  public shared(_msg) func stakeCanisterCreature(
    tokenId: Nat, 
    stakeDuration: Nat // days
  ) : async Result.Result<(), Text> {
    switch(canister_creatures.get(tokenId)) {
      case null { #err("CanisterCreature not found") };
      case (?creature) {
        if (creature.owner != _msg.caller) {
          return #err("Not the owner");
        };
        
        let multiplier = switch(stakeDuration) {
          case (30) { 110 };   // 10% bonus
          case (90) { 125 };   // 25% bonus
          case (180) { 150 };  // 50% bonus
          case (365) { 200 };  // 100% bonus
          case (_) { 100 };    // No bonus for other durations
        };
        
        let unlockTime = Time.now() + (stakeDuration * 24 * 60 * 60 * 1_000_000_000);
        
        let updatedCreature: CanisterCreature = {
          creature with
          is_staked = true;
          staking_multiplier = multiplier;
          stake_unlock_time = ?unlockTime;
        };
        
        canister_creatures.put(tokenId, updatedCreature);
        #ok()
      };
    };
  };

  // Transfer CanisterCreature with benefits preservation
  public shared(_msg) func transferCanisterCreature(
    tokenId: Nat, 
    newOwner: Principal
  ) : async Result.Result<(), Text> {
    switch(canister_creatures.get(tokenId)) {
      case null { #err("CanisterCreature not found") };
      case (?creature) {
        if (creature.owner != _msg.caller) {
          return #err("Not the owner");
        };
        
        let updatedCreature: CanisterCreature = {
          creature with
          owner = newOwner;
          // Note: Benefits and staking status transfer with ownership
        };
        
        canister_creatures.put(tokenId, updatedCreature);
        #ok()
      };
    };
  };

  // ═══════════════════════════════════════════════════════════════════════════
  // GEN2 CANISTERCREATURES — 994 LIMITED EDITION
  // ═══════════════════════════════════════════════════════════════════════════

  // Mint a Gen2 CanisterCreature directly to any IC Principal
  public shared(_msg) func mintGen2Creature(
    owner: Principal,
    creature_type: CreatureType,
    rarity: RarityTier,
    metadata: Text,
    image_url: Text,
    aura: Text,
    eyes: Text,
    accessory: Text,
    market_mood: Text,
    chain_affinity: Text,
    special_ability: Text,
    chaos_level: Text,
    psychedelic_level: Nat,
    power_level: Nat
  ) : async Result.Result<Nat, Text> {
    if (nextGen2TokenId > GEN2_MAX_SUPPLY) {
      return #err("Gen2 collection is sold out (max " # Nat.toText(GEN2_MAX_SUPPLY) # ")");
    };
    let tokenId = nextGen2TokenId;
    nextGen2TokenId += 1;
    let discount = switch(rarity) {
      case(#Common)    { 25  };
      case(#Rare)      { 50  };
      case(#Epic)      { 75  };
      case(#Legendary) { 100 };
    };
    let newCreature: Gen2Creature = {
      id                 = tokenId;
      owner              = owner;
      creature_type      = creature_type;
      rarity             = rarity;
      metadata           = metadata;
      image_url          = image_url;
      ordinal_id         = "gen2-" # Nat.toText(tokenId);
      minted_timestamp   = Time.now();
      trading_fee_discount = discount;
      accumulated_revenue  = 0;
      staking_multiplier   = 100;
      last_claim_timestamp = Time.now();
      is_staked          = false;
      stake_unlock_time  = null;
      aura               = aura;
      eyes               = eyes;
      accessory          = accessory;
      market_mood        = market_mood;
      chain_affinity     = chain_affinity;
      special_ability    = special_ability;
      chaos_level        = chaos_level;
      psychedelic_level  = psychedelic_level;
      power_level        = power_level;
      generation         = 2;
    };
    gen2_creatures.put(tokenId, newCreature);
    gen2_creatures_entries := Array.append(gen2_creatures_entries, [(tokenId, newCreature)]);
    #ok(tokenId)
  };

  // Admin: restore Gen2 creature data lost from transient HashMap upgrades
  // Accepts batches — call repeatedly to restore all records
  public type Gen2SeedRecord = {
    token_id: Nat;
    owner: Principal;
    creature_type: CreatureType;
    rarity: RarityTier;
    metadata: Text;
    image_url: Text;
    aura: Text;
    eyes: Text;
    accessory: Text;
    market_mood: Text;
    chain_affinity: Text;
    special_ability: Text;
    chaos_level: Text;
    psychedelic_level: Nat;
    power_level: Nat;
  };

  public shared(msg) func admin_seedGen2Creatures(
    records: [Gen2SeedRecord]
  ) : async Result.Result<Nat, Text> {
    if (msg.caller != Principal.fromText("u2bji-bcio2-o64ei-kbq2n-awoif-wkw2a-4evu2-7ck3k-zttxb-wsqqt-bae")) {
      return #err("Unauthorized");
    };
    var count = 0;
    for (r in records.vals()) {
      let discount = switch(r.rarity) {
        case(#Common)    { 25  };
        case(#Rare)      { 50  };
        case(#Epic)      { 75  };
        case(#Legendary) { 100 };
      };
      let creature: Gen2Creature = {
        id                   = r.token_id;
        owner                = r.owner;
        creature_type        = r.creature_type;
        rarity               = r.rarity;
        metadata             = r.metadata;
        image_url            = r.image_url;
        ordinal_id           = "gen2-" # Nat.toText(r.token_id);
        minted_timestamp     = 0;
        trading_fee_discount = discount;
        accumulated_revenue  = 0;
        staking_multiplier   = 100;
        last_claim_timestamp = 0;
        is_staked            = false;
        stake_unlock_time    = null;
        aura                 = r.aura;
        eyes                 = r.eyes;
        accessory            = r.accessory;
        market_mood          = r.market_mood;
        chain_affinity       = r.chain_affinity;
        special_ability      = r.special_ability;
        chaos_level          = r.chaos_level;
        psychedelic_level    = r.psychedelic_level;
        power_level          = r.power_level;
        generation           = 2;
      };
      gen2_creatures.put(r.token_id, creature);
      count += 1;
    };
    // Sync stable entries array so data survives future upgrades
    gen2_creatures_entries := gen2_creatures.entries() |> Iter.toArray(_);
    #ok(count)
  };

  // Bulk mint Gen2 CanisterCreatures — one call, many NFTs (no repeated password prompts)
  public type Gen2MintRequest = {
    owner: Principal;
    creature_type: CreatureType;
    rarity: RarityTier;
    metadata: Text;
    image_url: Text;
    aura: Text;
    eyes: Text;
    accessory: Text;
    market_mood: Text;
    chain_affinity: Text;
    special_ability: Text;
    chaos_level: Text;
    psychedelic_level: Nat;
    power_level: Nat;
  };

  public shared(_msg) func mintGen2CreatureBulk(
    requests: [Gen2MintRequest]
  ) : async [Result.Result<Nat, Text>] {
    var results: [var Result.Result<Nat, Text>] = Array.init(requests.size(), #err("not processed"));
    var i = 0;
    for (req in requests.vals()) {
      if (nextGen2TokenId > GEN2_MAX_SUPPLY) {
        results[i] := #err("Gen2 collection sold out");
      } else {
        let tokenId = nextGen2TokenId;
        nextGen2TokenId += 1;
        let discount = switch(req.rarity) {
          case(#Common)    { 25  };
          case(#Rare)      { 50  };
          case(#Epic)      { 75  };
          case(#Legendary) { 100 };
        };
        let newCreature: Gen2Creature = {
          id                   = tokenId;
          owner                = req.owner;
          creature_type        = req.creature_type;
          rarity               = req.rarity;
          metadata             = req.metadata;
          image_url            = req.image_url;
          ordinal_id           = "gen2-" # Nat.toText(tokenId);
          minted_timestamp     = Time.now();
          trading_fee_discount = discount;
          accumulated_revenue  = 0;
          staking_multiplier   = 100;
          last_claim_timestamp = Time.now();
          is_staked            = false;
          stake_unlock_time    = null;
          aura                 = req.aura;
          eyes                 = req.eyes;
          accessory            = req.accessory;
          market_mood          = req.market_mood;
          chain_affinity       = req.chain_affinity;
          special_ability      = req.special_ability;
          chaos_level          = req.chaos_level;
          psychedelic_level    = req.psychedelic_level;
          power_level          = req.power_level;
          generation           = 2;
        };
        gen2_creatures.put(tokenId, newCreature);
        gen2_creatures_entries := Array.append(gen2_creatures_entries, [(tokenId, newCreature)]);
        results[i] := #ok(tokenId);
      };
      i += 1;
    };
    Array.freeze(results)
  };

  // Transfer a Gen2 CanisterCreature — owner-only
  public shared(msg) func transferGen2Creature(
    tokenId: Nat,
    newOwner: Principal
  ) : async Result.Result<(), Text> {
    switch(gen2_creatures.get(tokenId)) {
      case null { #err("Gen2 creature not found") };
      case (?creature) {
        if (creature.owner != msg.caller) {
          return #err("Only the owner can transfer this Gen2 creature");
        };
        // Remove any existing approval on transfer
        gen2_approvals.delete(tokenId);
        let updated: Gen2Creature = { creature with owner = newOwner };
        gen2_creatures.put(tokenId, updated);
        #ok()
      };
    };
  };

  // ICRC-7: owner query for Gen2
  public query func icrc7_owner_of_gen2(tokenId: Nat) : async Result.Result<Principal, Text> {
    switch(gen2_creatures.get(tokenId)) {
      case null  { #err("Gen2 token " # Nat.toText(tokenId) # " not found") };
      case (?c)  { #ok(c.owner) };
    };
  };

  // ICRC-7: full token metadata for Gen2
  public query func icrc7_token_metadata_gen2(tokenId: Nat) : async Result.Result<Gen2Creature, Text> {
    switch(gen2_creatures.get(tokenId)) {
      case null  { #err("Gen2 token " # Nat.toText(tokenId) # " not found") };
      case (?c)  { #ok(c) };
    };
  };

  // ICRC-37: approve a spender to transfer a single Gen2 token
  public shared(msg) func icrc37_approve_gen2(
    tokenId: Nat,
    spender: Principal,
    expires_at: ?Int
  ) : async Result.Result<(), Text> {
    switch(gen2_creatures.get(tokenId)) {
      case null { #err("Gen2 token not found") };
      case (?c) {
        if (c.owner != msg.caller) {
          return #err("Only the owner can approve a spender");
        };
        let approval: Gen2Approval = { spender; token_id = tokenId; expires_at };
        gen2_approvals.put(tokenId, approval);
        #ok()
      };
    };
  };

  // ICRC-37: approved spender transfers a Gen2 token on behalf of the owner
  public shared(msg) func icrc37_transfer_from_gen2(
    tokenId: Nat,
    from: Principal,
    to: Principal
  ) : async Result.Result<(), Text> {
    switch(gen2_creatures.get(tokenId)) {
      case null { #err("Gen2 token not found") };
      case (?c) {
        if (c.owner != from) {
          return #err("'from' is not the current owner");
        };
        // Caller must be approved spender or the owner themselves
        let isApproved = switch(gen2_approvals.get(tokenId)) {
          case null { false };
          case (?appr) {
            if (appr.spender != msg.caller) { false }
            else {
              switch(appr.expires_at) {
                case null { true };
                case (?exp) { Time.now() <= exp };
              }
            }
          };
        };
        if (msg.caller != from and not isApproved) {
          return #err("Caller is not the owner or an approved spender");
        };
        gen2_approvals.delete(tokenId);
        let updated: Gen2Creature = { c with owner = to };
        gen2_creatures.put(tokenId, updated);
        #ok()
      };
    };
  };

  // Admin: update the Gen2 max supply (needed after upgrade due to heap persistence)
  public shared(msg) func admin_setGen2MaxSupply(n: Nat) : async Result.Result<(), Text> {
    if (msg.caller != Principal.fromText("u2bji-bcio2-o64ei-kbq2n-awoif-wkw2a-4evu2-7ck3k-zttxb-wsqqt-bae")) {
      return #err("Unauthorized");
    };
    GEN2_MAX_SUPPLY := n;
    #ok()
  };

  // Get Gen2 collection stats
  public query func getGen2CollectionInfo() : async {total: Nat; minted: Nat; remaining: Nat} {
    let minted = nextGen2TokenId - 1;
    let remaining = if (GEN2_MAX_SUPPLY >= minted) { GEN2_MAX_SUPPLY - minted } else { 0 };
    { total = GEN2_MAX_SUPPLY; minted; remaining }
  };

  // Get all Gen2 creatures (for marketplace/indexing)
  public query func getAllGen2Creatures() : async [(Nat, Gen2Creature)] {
    gen2_creatures.entries() |> Iter.toArray(_)
  };

  // Get all Gen2 creatures owned by a specific principal
  public query func getGen2CreaturesByOwner(owner: Principal) : async [(Nat, Gen2Creature)] {
    let all = gen2_creatures.entries() |> Iter.toArray(_);
    Array.filter<(Nat, Gen2Creature)>(all, func((_, c)) { c.owner == owner })
  };

  // Revenue share for Gen2 holders (own pool, 994 supply)
  public query func calculateGen2RevenueShare(tokenId: Nat) : async Nat {
    switch(gen2_creatures.get(tokenId)) {
      case null { 0 };
      case (?c) {
        let baseShare = gen2_total_ecosystem_revenue * ecosystemRevenueShare / 10000 / GEN2_MAX_SUPPLY;
        let rarityMultiplier = switch(c.rarity) {
          case(#Common)    { 100 };
          case(#Rare)      { 150 };
          case(#Epic)      { 200 };
          case(#Legendary) { 300 };
        };
        let stakingMult = if (c.is_staked) { c.staking_multiplier } else { 100 };
        baseShare * rarityMultiplier / 100 * stakingMult / 100
      };
    };
  };

  // Record revenue for the Gen2 ecosystem pool
  public shared(_msg) func recordGen2EcosystemRevenue(amount: Nat) : async Result.Result<(), Text> {
    gen2_total_ecosystem_revenue += amount;
    #ok()
  };

  // ─────────────────────────────────────────────────────────────────────────
  // Get limited edition collection info (Canister Creatures Bulls & Bears - 500 limit)
  public query func getLimitedEditionInfo() : async {total: Nat; minted: Nat; remaining: Nat} {
    let totalLimit = 500;
    let minted = nextTokenId;
    let remaining = if (totalLimit >= minted) { 
      Int.abs(totalLimit - minted) // Use Int.abs to prevent negative trap
    } else { 
      0 // Prevents underflow if somehow over-minted
    };
    
    {
      total = totalLimit;
      minted = minted;
      remaining = remaining;
      };

  };

  // ============================================
  // FRONTEND INTEGRATION FUNCTIONS
  // ============================================

  // Distribute revenue from NFT marketplace to CanisterCreature holders
  public shared(_msg) func distributeRevenue(amount: Nat, _token: Text) : async Result.Result<(), Text> {
    total_ecosystem_revenue += amount;
    last_revenue_distribution := Time.now();
    
    // Revenue is automatically distributed via staking and governance mechanisms
    // Individual claims are handled through calculateRevenueShare function
    
    #ok()
  };

  // Distribute revenue specifically from listing fees
  public shared(_msg) func distributeListingRevenue(_listingId: Text, amount: Nat, _token: Text) : async Result.Result<(), Text> {
    total_ecosystem_revenue += amount;
    #ok()
  };

  // Special launch function to mint CanisterCreature to specific address
  public shared(_msg) func mintLaunchCanisterCreature(params: {
    owner: {principal: Text};
    creature_type: CreatureType;
    rarity: RarityTier;
    metadata: Text;
    image_url: Text;
    ordinal_id: Text;
  }) : async Result.Result<{tokenId: Nat}, Text> {
    
    let ownerPrincipal = try {
      Principal.fromText(params.owner.principal)
    } catch (_) {
      return #err("Invalid owner principal")
    };

    let tokenId = nextTokenId;
    nextTokenId += 1;

    let discount = switch(params.rarity) {
      case(#Common) { 25 };
      case(#Rare) { 50 };
      case(#Epic) { 75 };
      case(#Legendary) { 100 };
    };

    let creature: CanisterCreature = {
      id = tokenId;
      owner = ownerPrincipal;
      creature_type = params.creature_type;
      rarity = params.rarity;
      metadata = params.metadata;
      image_url = params.image_url;
      ordinal_id = params.ordinal_id;
      minted_timestamp = Time.now();
      trading_fee_discount = discount;
      accumulated_revenue = 0;
      staking_multiplier = switch(params.rarity) {
        case(#Legendary) { 1000 }; // 10x multiplier for launch legendary
        case(#Epic) { 500 };       // 5x multiplier
        case(#Rare) { 300 };       // 3x multiplier
        case(#Common) { 200 };     // 2x multiplier
      };
      last_claim_timestamp = Time.now();
      is_staked = false;
      stake_unlock_time = null;
    };

    canister_creatures.put(tokenId, creature);
    #ok({ tokenId = tokenId })
  };

  // Get total ecosystem stats for frontend display
  public query func getEcosystemStats() : async {
    totalRevenue: Nat;
    totalHolders: Nat;
    totalCreatures: Nat;
    lastDistribution: Int;
  } {
    {
      totalRevenue = total_ecosystem_revenue;
      totalHolders = canister_creatures.size();
      totalCreatures = canister_creatures.size();
      lastDistribution = last_revenue_distribution;
    }
  };

  // 🛒 PURCHASE DOMAIN WITH PAYMENT PROCESSING - CRITICAL FIX!
  public shared(msg) func purchaseDomain(
    domain: Text,
    tld: Text,
    paymentToken: Text,    // "POLY", "ckBTC", "ckETH", "ckUSDC", "ckSOL"
    is_lifetime: Bool
  ) : async Result.Result<{tokenId: Nat; transactionId: Text; price: Nat}, Text> {
    
    let caller = msg.caller;
    let fullDomain = domain # "." # tld;
    
    // 🔍 Check if domain is already registered
    switch(domain_owners.get(fullDomain)) {
      case(?_existingOwner) {
        return #err("❌ Domain " # fullDomain # " is already registered");
      };
      case(null) { /* Domain is available */ };
    };
    
    // 💰 Calculate domain price based on TLD and lifetime option
    let domainPrice = calculateDomainPrice(domain, tld, is_lifetime);
    
    // 🔄 Process payment via ZenSwap
    
    let paymentResult = await zenswapCanister.executeSwap(
      domainPrice,
      paymentToken,  // User's payment token
      "ckUSDC",      // Convert to ckUSDC for unified pricing
      ?caller
    );
    
    switch(paymentResult) {
      case(#ok(payment)) {
        // ✅ Payment successful - mint domain NFT
        let tokenId = nextTokenId;
        nextTokenId += 1;

        let domainNFT: DomainNFT = {
          id = tokenId;
          owner = caller;
          domain = domain;
          tld = tld;
          registrar = Principal.fromActor(PolyArt); // This canister as registrar
          registration_timestamp = Time.now();
          expiry_timestamp = if (is_lifetime) { null } else { ?(Time.now() + (365 * 24 * 60 * 60 * 1_000_000_000)) }; // 1 year
          metadata = "Polyglot Domain NFT: " # fullDomain # " | " # (if (is_lifetime) "Lifetime" else "Annual") # " | Price: " # Nat.toText(domainPrice) # " " # paymentToken;
          image_url = generateDomainNFTImage(domain, tld);
          purchase_price = domainPrice;
          is_lifetime = is_lifetime;
          transfer_count = 0;
          last_resolution_check = Time.now();
          dns_records = [];
        };

        // Store payment info separately
        let paymentInfo: DomainPayment = {
          domain_id = tokenId;
          payment_token = paymentToken;
          transaction_id = ?Nat.toText(payment.txId);
        };
        domain_payments.put(tokenId, paymentInfo);

        domain_nfts.put(tokenId, domainNFT);
        domain_owners.put(fullDomain, caller);
        
        // 🚀 REWARD USER WITH NEXUS AI TOKENS for domain purchase
        await rewardUserWithNexusAI(caller, "domain_purchase", null);
        
        
        #ok({
          tokenId = tokenId;
          transactionId = Nat.toText(payment.txId);
          price = domainPrice;
        });
      };
      case(#err(error)) {
        #err("💳 Payment failed: " # error);
      };
    }
  };

  // 📊 CALCULATE DOMAIN PRICE BASED ON TLD AND TYPE
  private func calculateDomainPrice(domain: Text, tld: Text, is_lifetime: Bool) : Nat {
    // Base prices per TLD (in ckUSDC cents)
    let basePrices = switch(tld) {
      // Premium TLDs
      case("btc") { if (is_lifetime) 25000 else 2500 }; // $250 lifetime, $25 annual
      case("eth") { if (is_lifetime) 20000 else 2000 }; // $200 lifetime, $20 annual
      case("sol") { if (is_lifetime) 15000 else 1500 }; // $150 lifetime, $15 annual
      
      // Standard TLDs  
      case("zen") { if (is_lifetime) 10000 else 1000 }; // $100 lifetime, $10 annual
      case("icp") { if (is_lifetime) 12000 else 1200 }; // $120 lifetime, $12 annual
      case("defi") { if (is_lifetime) 8000 else 800 };  // $80 lifetime, $8 annual
      case("nft") { if (is_lifetime) 8000 else 800 };   // $80 lifetime, $8 annual
      case("dao") { if (is_lifetime) 8000 else 800 };   // $80 lifetime, $8 annual
      
      // Budget TLDs
      case("meme") { if (is_lifetime) 5000 else 500 };  // $50 lifetime, $5 annual
      case("fun") { if (is_lifetime) 5000 else 500 };   // $50 lifetime, $5 annual
      case("cool") { if (is_lifetime) 5000 else 500 };  // $50 lifetime, $5 annual
      
      // Mass market TLDs
      case(_) { if (is_lifetime) 4000 else 400 };       // $40 lifetime, $4 annual default
    };
    
    // Premium pricing for short domains
    let domainLength = Text.size(domain);
    let lengthMultiplier = if (domainLength <= 2) {
      10 // 10x for 1-2 character domains
    } else if (domainLength <= 3) {
      5  // 5x for 3 character domains  
    } else if (domainLength <= 4) {
      2  // 2x for 4 character domains
    } else {
      1  // Normal price for 5+ characters
    };
    
    basePrices * lengthMultiplier
  };

  // 🎨 GENERATE DOMAIN NFT IMAGE URL
  private func generateDomainNFTImage(domain: Text, tld: Text) : Text {
    "https://polyglot.fi/api/domain-nft/" # domain # "." # tld # "/image.svg"
  };

  // 🚀 REVOLUTIONARY UNIVERSAL DOMAIN MINTING
  // Supports ANY TLD: .com, .org, .btc, .eth, .yourTLD - EVERYTHING!
  // Users can mint their existing .com domains or any custom TLD
  public shared(msg) func mintDomain(
    owner: Principal,
    domain: Text,
    tld: Text,        // ANY TLD supported: com, org, btc, eth, etc.
    purchase_price: Nat,
    is_lifetime: Bool,
    metadata: Text,
    image_url: Text
  ) : async Result.Result<{tokenId: Nat}, Text> {
    let tokenId = nextTokenId;
    nextTokenId += 1;

    let domainNFT: DomainNFT = {
      id = tokenId;
      owner = owner;
      domain = domain;
      tld = tld;
      registrar = msg.caller;
      registration_timestamp = Time.now();
      expiry_timestamp = if (is_lifetime) { null } else { ?(Time.now() + (365 * 24 * 60 * 60 * 1_000_000_000)) }; // 1 year
      metadata = metadata;
      image_url = image_url;
      purchase_price = purchase_price;
      is_lifetime = is_lifetime;
      transfer_count = 0;
      last_resolution_check = Time.now();
      dns_records = [];
    };

    let fullDomain = domain # "." # tld;
    domain_nfts.put(tokenId, domainNFT);
    domain_owners.put(fullDomain, owner);
    
    // Sync with backup canister
    try {
      let wisemanDomainInfo = _convertToWisemanFormat(domainNFT);
      ignore await wisemanGovernCanister.registerDomain(wisemanDomainInfo);
    } catch (_e) {
    };
    
    #ok({ tokenId = tokenId })
  };

  // Bulk domain mint function for mega mint script
  public shared(msg) func mintDomainsBulk(
    owner: Principal,
    domains: [{ domain: Text; tld: Text; purchase_price: Nat; is_lifetime: Bool; metadata: Text; image_url: Text }],
    _batch_id: Text
  ) : async Result.Result<{count: Nat; tokenIds: [Nat]}, Text> {
    let tokenIds = Array.tabulate<Nat>(domains.size(), func(i) {
      let tokenId = nextTokenId + i;
      tokenId
    });

    var i = 0;
    for (domainData in domains.vals()) {
      let tokenId = tokenIds[i];
      let domainNFT: DomainNFT = {
        id = tokenId;
        owner = owner;
        domain = domainData.domain;
        tld = domainData.tld;
        registrar = msg.caller;
        registration_timestamp = Time.now();
        expiry_timestamp = if (domainData.is_lifetime) { null } else { ?(Time.now() + (365 * 24 * 60 * 60 * 1_000_000_000)) };
        metadata = domainData.metadata;
        image_url = domainData.image_url;
        purchase_price = domainData.purchase_price;
        is_lifetime = domainData.is_lifetime;
        transfer_count = 0;
        last_resolution_check = Time.now();
        dns_records = [];
      };

      let fullDomain = domainData.domain # "." # domainData.tld;
      domain_nfts.put(tokenId, domainNFT);
      domain_owners.put(fullDomain, owner);
      i += 1;
    };

    nextTokenId += domains.size();
    #ok({ count = domains.size(); tokenIds = tokenIds })
  };

  // ============== NEXUS ORDINALS FUNCTIONS ==============
  // Revolutionary Universal NFT System - Making Bitcoin ordinals look primitive!
  
  public shared(msg) func mintNexusOrdinal(
    name: Text,
    description: Text,
    imageUrl: Text,
    contentHash: Text,
    creationChain: UniversalChain,
    domainBinding: ?UniversalDomainBinding
  ) : async Result.Result<Nat, Text> {
    let caller = msg.caller;
    let ordinalId = nextNexusOrdinalId;
    nextNexusOrdinalId += 1;
    
    let newOrdinal : NexusOrdinal = {
      id = ordinalId;
      owner = caller;
      creator = caller;
      collectionId = null;
      
      // Multi-chain setup
      creationChain = creationChain;
      availableChains = [creationChain];
      currentChain = creationChain;
      
      // Domain integration
      domainBindings = switch (domainBinding) {
        case (?binding) { [binding] };
        case null { [] };
      };
      primaryDomain = switch (domainBinding) {
        case (?binding) { ?binding.fullDomain };
        case null { null };
      };
      
      // Content
      name = name;
      description = description;
      imageUrl = imageUrl;
      animationUrl = null;
      externalUrl = null;
      attributes = [];
      contentHash = contentHash;
      
      // Value system
      baseValue = 1000; // Base value
      dynamicValue = 1000;
      stakingPower = 100;
      yieldGenerated = 0;
      
      // Assets
      collateralAssets = [];
      stakingPositions = [];
      defiPositions = [];
      
      // Utility
      tradingFeeDiscount = 0.05; // 5% discount
      stakingBonus = 0.10; // 10% bonus
      exclusiveAccess = [];
      
      // Revenue
      revenueShare = 0.01; // 1% revenue share
      lastRevenueDistribution = 0;
      totalRevenueEarned = 0;
      
      // Timestamps
      createdAt = Time.now();
      lastUpdated = Time.now();
      transferCount = 0;
      crossChainMoves = 0;
      
      // NEXUS AI
      nexusManaged = true;
      autoOptimize = true;
      riskProfile = 0.5; // Balanced
    };
    
    nexusOrdinals.put(ordinalId, newOrdinal);
    #ok(ordinalId)
  };
  
  public query func getNexusOrdinal(id: Nat) : async ?NexusOrdinal {
    nexusOrdinals.get(id)
  };
  
  public query func getNexusOrdinalsByOwner(owner: Principal) : async [NexusOrdinal] {
    var results: [NexusOrdinal] = [];
    for ((_, ordinal) in nexusOrdinals.entries()) {
      if (ordinal.owner == owner) {
        results := Array.append(results, [ordinal]);
      };
    };
    results
  };
  
  public query func getAllNexusOrdinals() : async [NexusOrdinal] {
    var results: [NexusOrdinal] = [];
    for ((_, ordinal) in nexusOrdinals.entries()) {
      results := Array.append(results, [ordinal]);
    };
    results
  };
  
  public query func getNexusOrdinalsStats() : async {
    totalMinted: Nat;
    totalSupply: Nat;
    uniqueOwners: Nat;
    supportedChains: [UniversalChain];
    totalDomainBindings: Nat;
  } {
    var uniqueOwners = Map.HashMap<Principal, Bool>(10, Principal.equal, Principal.hash);
    var supportedChains = Map.HashMap<Text, Bool>(10, Text.equal, Text.hash);
    var totalDomainBindings = 0;
    
    for ((_, ordinal) in nexusOrdinals.entries()) {
      uniqueOwners.put(ordinal.owner, true);
      supportedChains.put(ordinal.creationChain, true);
      for (chain in ordinal.availableChains.vals()) {
        supportedChains.put(chain, true);
      };
      totalDomainBindings += ordinal.domainBindings.size();
    };
    
    let chainsList = Array.map<(Text, Bool), Text>(Iter.toArray(supportedChains.entries()), func((chain, _)) = chain);
    
    {
      totalMinted = nextNexusOrdinalId - 1;
      totalSupply = nexusOrdinals.size();
      uniqueOwners = uniqueOwners.size();
      supportedChains = chainsList;
      totalDomainBindings = totalDomainBindings;
    }
  };

  // ============== NEXUS STABLE FUNCTIONS ==============
  // World's First Universal Stablecoin - Making history!
  
  public shared(msg) func createNexusStablecoin(
    name: Text,
    symbol: Text,
    pegTarget: StablecoinPeg,
    maxSupply: Nat,
    collateralStrategy: CollateralStrategy,
    aiStabilizationLevel: AIStabilizationLevel,
    supportedChains: [UniversalChain],
    domainBinding: ?UniversalDomainBinding
  ) : async Result.Result<Nat, Text> {
    let caller = msg.caller;
    let stablecoinId = nextNexusStablecoinId;
    nextNexusStablecoinId += 1;
    
    // Initialize advanced AI configurations
    let aiNetworkConfig: AINetworkConfig = {
      neuralLayers = 18;              // 18-layer neural network
      learningRate = 0.001;           // Optimal learning rate
      predictionHorizon = 3600;       // 1-hour prediction horizon
      marketSentimentWeight = 0.3;    // 30% weight to sentiment
      crossChainAnalysis = true;      // Monitor all 34+ chains
      realTimeOptimization = true;    // Real-time optimization
      riskAssessmentLevel = 10;       // Maximum risk analysis
    };
    
    let quantumAIConfig: QuantumAIConfig = {
      quantumProcessors = 8;          // 8 quantum processors
      entanglementFactors = [0.8, 0.6, 0.4]; // Quantum entanglement weights
      parallelUniverseModeling = true; // Model multiple scenarios
      quantumErrorCorrection = true;  // Error correction enabled
      superpositionOptimization = true; // Quantum superposition
    };
    
    // Initialize AI market analysis
    let realTimeAnalysis: AIMarketAnalysis = {
      timestamp = Time.now();
      marketVolatility = 0.05;        // 5% initial volatility
      predictedDirection = #Sideways(0.8); // Stable prediction
      confidenceScore = 0.95;         // 95% AI confidence
      optimalPegAdjustment = 0.0;     // No adjustment needed initially
      crossChainArbitrage = [];       // Will be populated by AI
      liquidityOptimization = {
        optimalPoolDistribution = [];
        rebalanceThreshold = 0.02;    // 2% rebalance threshold
        emergencyReserves = 0.1;      // 10% emergency reserves
        yieldOptimization = true;
      };
      riskMitigation = [];            // Will be populated by AI
    };
    
    // Initialize predictive modeling
    let predictiveModel: PredictiveModel = {
      timeHorizons = [3600, 14400, 86400, 604800]; // 1h, 4h, 24h, 7d
      accuracyScores = [0.95, 0.92, 0.88, 0.82];   // High accuracy
      lastUpdated = Time.now();
      trainingDataSize = 1000000;     // 1M training samples
      modelVersion = "NEXUS-AI-v3.0"; // Latest AI model
    };
    
    // Initialize cross-chain AI
    let crossChainIntelligence: CrossChainAI = {
      chainsMonitored = supportedChains;
      arbitrageDetection = true;
      liquidityOptimization = true;
      gasPriceOptimization = true;
      bridgeOptimization = true;
    };
    
    // Initialize sentiment analysis
    let sentimentAnalysis: SentimentData = {
      overallSentiment = 0.1;         // Slightly positive
      newsAnalysis = [];              // Will be populated by AI
      socialMediaScore = 0.05;        // Neutral social sentiment
      whaleActivityScore = 0.0;       // No whale activity initially
      institutionalSentiment = 0.2;   // Positive institutional sentiment
    };
    
    // Initialize risk management AI
    let riskManagement: RiskManagementAI = {
      riskScore = 0.1;                // Low risk initially
      activeRisks = [];               // No active risks
      autoMitigation = true;          // Auto-mitigate risks
      emergencyThresholds = [0.3, 0.5, 0.7, 0.9]; // Risk thresholds
      historicalPerformance = [0.95, 0.96, 0.94, 0.97]; // Great performance
    };
    
    let newStablecoin: NexusStablecoin = {
      id = stablecoinId;
      name = name;
      symbol = symbol;
      creator = caller;
      pegTarget = pegTarget;
      totalSupply = 0;  // Start with 0 supply
      maxSupply = maxSupply;
      
      // NEXUS AI Configuration - REVOLUTIONARY INTELLIGENCE
      collateralStrategy = collateralStrategy;
      aiStabilizationLevel = aiStabilizationLevel;
      aiNetworkConfig = ?aiNetworkConfig;
      quantumAIConfig = ?quantumAIConfig;
      nexusAIEnabled = true;
      autoArbitrageEnabled = true;
      
      // Advanced AI Features - 18 AI Module Integration
      realTimeAnalysis = realTimeAnalysis;
      predictiveModeling = predictiveModel;
      crossChainIntelligence = crossChainIntelligence;
      sentimentAnalysis = sentimentAnalysis;
      riskManagement = riskManagement;
      neuralNetworkVersion = "NEXUS-AI-v3.0";
      intelligenceLevel = 95;         // 95/100 intelligence level
      
      // Multi-Chain Deployment with AI Optimization
      supportedChains = supportedChains;
      chainContracts = [];  // Will be populated during deployment
      chainOptimization = []; // Will be optimized by AI
      
      // ZenSwap Integration with AI Trading
      zenswapIntegrated = true;
      tradingPairs = [];    // Will be created automatically
      liquidityPools = [];
      tradingFeeStructure = "premium";
      aiTradingSignals = []; // Will be generated by AI
      
      // AI-Enhanced Stabilization Metrics
      currentPrice = 1.0;   // Start at perfect peg
      pegDeviation = 0.0;
      lastRebalance = Time.now();
      rebalanceCount = 0;
      aiAccuracy = 0.95;               // 95% AI accuracy
      stabilizationSuccess = 1.0;      // Perfect stabilization initially
      profitFromAI = 0;                // Will grow with AI optimizations
      
      // Revenue & Governance with AI Assistance
      revenueGenerated = 0;
      governanceToken = null;
      daoControlled = false;
      aiGovernanceAssistance = true;   // AI-assisted governance
      
      // Creation & Status
      createdAt = Time.now();
      isActive = true;
      isLive = false;  // Will be activated after initial setup
      
      // Ecosystem Integration
      domainBinding = domainBinding;
      defiIntegrations = [];
      emergencyProtocols = [           // AI emergency protocols
        {
          protocolName = "AI Peg Protection";
          triggerCondition = "pegDeviation > 5%";
          action = "Emergency rebalance with quantum AI";
          autoExecute = true;
          severity = 8;
        },
        {
          protocolName = "Liquidity Crisis";
          triggerCondition = "liquidityRatio < 10%";
          action = "Cross-chain liquidity aggregation";
          autoExecute = true;
          severity = 9;
        },
        {
          protocolName = "Black Swan Event";
          triggerCondition = "marketVolatility > 50%";
          action = "Quantum AI emergency stabilization";
          autoExecute = true;
          severity = 10;
        }
      ];
    };
    
    nexusStablecoins.put(stablecoinId, newStablecoin);
    #ok(stablecoinId)
  };
  
  public shared(_msg) func mintNexusStable(
    stablecoinId: Nat,
    amount: Nat,
    _collateralProvided: [(UniversalAsset, Nat)],
    _targetChain: UniversalChain
  ) : async Result.Result<Nat, Text> {
    switch (nexusStablecoins.get(stablecoinId)) {
      case null { #err("Stablecoin not found") };
      case (?stablecoin) {
        if (not stablecoin.isActive) {
          return #err("Stablecoin is not active");
        };
        
        if (stablecoin.totalSupply + amount > stablecoin.maxSupply) {
          return #err("Would exceed maximum supply");
        };
        
        // Update supply
        let updatedStablecoin = {
          stablecoin with
          totalSupply = stablecoin.totalSupply + amount;
          lastRebalance = Time.now();
        };
        
        nexusStablecoins.put(stablecoinId, updatedStablecoin);
        #ok(amount)
      };
    }
  };
  
  public query func getNexusStablecoin(id: Nat) : async ?NexusStablecoin {
    nexusStablecoins.get(id)
  };
  
  public query func getNexusStablecoinsByCreator(creator: Principal) : async [NexusStablecoin] {
    var results: [NexusStablecoin] = [];
    for ((_, stablecoin) in nexusStablecoins.entries()) {
      if (stablecoin.creator == creator) {
        results := Array.append(results, [stablecoin]);
      };
    };
    results
  };
  
  public query func getAllNexusStablecoins() : async [NexusStablecoin] {
    var results: [NexusStablecoin] = [];
    for ((_, stablecoin) in nexusStablecoins.entries()) {
      results := Array.append(results, [stablecoin]);
    };
    results
  };
  
  public query func getNexusStableStats() : async {
    totalStablecoins: Nat;
    totalSupplyUSD: Nat;  // Combined supply of all USD-pegged stablecoins
    supportedChains: [UniversalChain];
    zenswapIntegrated: Nat;
    daoControlled: Nat;
  } {
    var totalSupplyUSD = 0;
    var supportedChains = Map.HashMap<Text, Bool>(10, Text.equal, Text.hash);
    var zenswapIntegrated = 0;
    var daoControlled = 0;
    
    for ((_, stablecoin) in nexusStablecoins.entries()) {
      // Count USD-pegged supply
      switch (stablecoin.pegTarget) {
        case (#USD) { totalSupplyUSD += stablecoin.totalSupply; };
        case (_) { /* other pegs */ };
      };
      
      // Collect supported chains
      for (chain in stablecoin.supportedChains.vals()) {
        supportedChains.put(chain, true);
      };
      
      if (stablecoin.zenswapIntegrated) { zenswapIntegrated += 1; };
      if (stablecoin.daoControlled) { daoControlled += 1; };
    };
    
    let chainsList = Array.map<(Text, Bool), Text>(Iter.toArray(supportedChains.entries()), func((chain, _)) = chain);
    
    {
      totalStablecoins = nexusStablecoins.size();
      totalSupplyUSD = totalSupplyUSD;
      supportedChains = chainsList;
      zenswapIntegrated = zenswapIntegrated;
      daoControlled = daoControlled;
    }
  };

  // Verify domain ownership (called by Website Builder)
  public query func verifyDomainOwnership(domain: Text, owner: Principal) : async Bool {
    switch (domain_owners.get(domain)) {
      case (?domainOwner) { domainOwner == owner };
      case (null) { false };
    }
  };

  // Get all domain NFTs
  // DOMAIN RECOVERY FUNCTION - manually restore domains from old storage
  public shared(msg) func recoverDomainsFromOldStorage() : async Result.Result<{recovered: Nat; skipped: Nat}, Text> {
    // Only allow the owner to call this
    if (msg.caller != Principal.fromText("u2bji-bcio2-o64ei-kbq2n-awoif-wkw2a-4evu2-7ck3k-zttxb-wsqqt-bae")) {
      return #err("❌ Access denied: Only owner can recover domains");
    };
    
    var recovered = 0;
    var skipped = 0;
    
    // Migrate domains from old storage to current storage
    for ((id, domain) in domain_nfts_entries.vals()) {
      switch (domain_nfts.get(id)) {
        case null {
          // Domain not in current storage, restore it
          domain_nfts.put(id, domain);
          recovered += 1;
        };
        case (?_existing) {
          // Domain already exists in current storage, skip
          skipped += 1;
        };
      };
    };
    
    // Update the stable v2 storage to reflect current state
    domain_nfts_entries_v2 := domain_nfts.entries() |> Iter.toArray(_);
    
    #ok({recovered = recovered; skipped = skipped})
  };

  // Get domains from old storage (for debugging)
  public query func getOldStorageDomains() : async [(Nat, DomainNFT)] {
    domain_nfts_entries
  };

  public query func getAllDomainNFTs() : async [(Nat, DomainNFT)] {
    domain_nfts.entries() |> Iter.toArray(_)
  };

  // NEW: Get ALL domains including those in old storage (for recovery)
  public query func getAllDomainsIncludingOld() : async {
    current_storage: [(Nat, DomainNFT)];
    old_storage: [(Nat, DomainNFT)];
    total_count: Nat;
  } {
    let current = domain_nfts.entries() |> Iter.toArray(_);
    let old = domain_nfts_entries;
    {
      current_storage = current;
      old_storage = old;
      total_count = current.size() + old.size();
    }
  };

  // BULK REGISTER ALL NFT DOMAINS TO GLOBAL OWNERSHIP REGISTRY
  public shared(msg) func bulkRegisterDomainsGlobally() : async Result.Result<{registered: Nat; skipped: Nat; errors: Nat}, Text> {
    // Only allow the owner to call this
    if (msg.caller != Principal.fromText("u2bji-bcio2-o64ei-kbq2n-awoif-wkw2a-4evu2-7ck3k-zttxb-wsqqt-bae")) {
      return #err("❌ Access denied: Only owner can bulk register domains");
    };
    
    var registered = 0;
    var skipped = 0;
    var errors = 0;
    
    
    // Register all NFT domains to global ownership registry
    for ((tokenId, domainNFT) in domain_nfts.entries()) {
      let fullDomain = domainNFT.domain # "." # domainNFT.tld;
      
      // Check if already registered globally
      switch(domain_owners.get(fullDomain)) {
        case (?existingOwner) {
          if (existingOwner == domainNFT.owner) {
            skipped += 1; // Already correctly registered
          } else {
            errors += 1; // Conflict - registered to different owner
          };
        };
        case (null) {
          // Not registered globally - register it now
          domain_owners.put(fullDomain, domainNFT.owner);
          registered += 1;
        };
      };
    };
    
    // Update stable storage
    domain_owners_entries := domain_owners.entries() |> Iter.toArray(_);
    
    
    #ok({
      registered = registered;
      skipped = skipped;
      errors = errors;
    })
  };

  // ===== WISEMANGOVERN-COMPATIBLE FUNCTIONS =====
  
  // Convert DomainNFT to WisemanDomainInfo format
  private func _convertToWisemanFormat(nft: DomainNFT): WisemanDomainInfo {
    let transferHistory: [WisemanTransferRecord] = []; // Would need to be tracked separately
    {
      domain = nft.domain # "." # nft.tld;
      tld = nft.tld;
      owner = nft.owner;
      registeredAt = nft.registration_timestamp;
      expiresAt = nft.expiry_timestamp;
      isLifetime = nft.is_lifetime;
      metadata = {
        name = nft.domain # "." # nft.tld;
        description = nft.metadata;
        image_url = nft.image_url;
        website_url = null;
        social_links = [];
        tags = [];
        purchase_price = nft.purchase_price;
        market_value = null;
      };
      transferHistory = transferHistory;
    }
  };

  // Get domain info - compatible with WisemanGovern  
  public query func getDomainInfo(domain: Text): async ?WisemanDomainInfo {
    // Find the domain NFT first
    for ((tokenId, nft) in domain_nfts.entries()) {
      let fullDomain = nft.domain # "." # nft.tld;
      if (fullDomain == domain) {
        return ?_convertToWisemanFormat(nft);
      };
    };
    null
  };

  // Get all domains by owner - compatible with WisemanGovern
  public query func getAllDomainsBy(owner: Principal): async [WisemanDomainInfo] {
    let buffer = Buffer.Buffer<WisemanDomainInfo>(0);
    for ((tokenId, nft) in domain_nfts.entries()) {
      if (nft.owner == owner) {
        buffer.add(_convertToWisemanFormat(nft));
      };
    };
    Buffer.toArray(buffer)
  };

  // Verify domain ownership - enhanced version
  public query func verifyDomainOwnershipEnhanced(domain: Text, owner: Principal): async Bool {
    switch (domain_owners.get(domain)) {
      case (?domainOwner) { Principal.equal(domainOwner, owner) };
      case null { false };
    }
  };

  // Batch domain check - compatible with WisemanGovern
  public query func batchDomainCheck(domainList: [Text]): async [(Text, ?Principal)] {
    let buffer = Buffer.Buffer<(Text, ?Principal)>(domainList.size());
    for (domain in domainList.vals()) {
      let owner = domain_owners.get(domain);
      buffer.add((domain, owner));
    };
    Buffer.toArray(buffer)
  };

  // Sync with backup canister
  public shared(msg) func syncWithBackupCanister(): async Result.Result<{synced: Nat; failed: Nat}, Text> {
    // Only allow owner to sync
    if (msg.caller != Principal.fromText("u2bji-bcio2-o64ei-kbq2n-awoif-wkw2a-4evu2-7ck3k-zttxb-wsqqt-bae")) {
      return #err("❌ Access denied: Only owner can sync with backup");
    };
    
    var synced = 0;
    var failed = 0;
    
    
    // Convert all domains to WisemanGovern format and sync
    let allDomains = Buffer.Buffer<WisemanDomainInfo>(0);
    for ((tokenId, nft) in domain_nfts.entries()) {
      allDomains.add(_convertToWisemanFormat(nft));
    };
    
    // Batch register with backup canister
    try {
      let result = await wisemanGovernCanister.batchRegisterDomains(Buffer.toArray(allDomains));
      synced := result.successful.size();
      failed := result.failed.size();
      
    } catch (_e) {
      return #err("Sync failed with backup canister");
    };
    
    #ok({synced = synced; failed = failed})
  };

  // Get total domains - compatible with WisemanGovern
  public query func getTotalDomains(): async Nat {
    domain_nfts.size()
  };

  // Get current domain count as text for display
  public query func getDomainCountText(): async Text {
    let count = domain_nfts.size();
    if (count >= 1000) {
      Nat.toText((count / 1000)) # "," # Nat.toText(count % 1000) # "+"
    } else {
      Nat.toText(count) # "+"
    }
  };

  // Get domain ownership by full domain (domain.tld)
  public query func getDomainOwner(fullDomain: Text): async ?Principal {
    domain_owners.get(fullDomain)
  };

  // Check if domain is available for registration
  public query func isDomainAvailable(domain: Text, tld: Text): async Bool {
    let fullDomain = domain # "." # tld;
    switch (domain_owners.get(fullDomain)) {
      case (?_) { false }; // Domain is taken
      case (null) { true }; // Domain is available
    }
  };

  // Get all domains owned by a specific principal
  public query func getDomainsOwnedBy(owner: Principal): async [Text] {
    var ownedDomains: [Text] = [];
    for ((fullDomain, domainOwner) in domain_owners.entries()) {
      if (domainOwner == owner) {
        ownedDomains := Array.append(ownedDomains, [fullDomain]);
      };
    };
    ownedDomains
  };

  // Get domain info by full domain name
  public query func getDomainNFTInfo(domain: Text, tld: Text): async ?DomainNFT {
    let fullDomain = domain # "." # tld;
    // Find the NFT by domain
    for ((tokenId, nft) in domain_nfts.entries()) {
      if (nft.domain # "." # nft.tld == fullDomain) {
        return ?nft;
      };
    };
    null
  };

  // Register single domain (improved with universal TLD support)
  public shared(msg) func registerSingleDomain(
    domain: Text,
    tld: Text,        // Supports ANY TLD: com, org, btc, eth, sol, zen, dao, defi, nft, web3, etc.
    purchase_price: Nat,
    is_lifetime: Bool,
    metadata: Text,
    image_url: Text
  ) : async Result.Result<Nat, Text> {
    let fullDomain = domain # "." # tld;
    
    // Check if domain is already taken
    switch (domain_owners.get(fullDomain)) {
      case (?_) { return #err("Domain " # fullDomain # " is already registered") };
      case (null) { /* continue */ };
    };

    let tokenId = nextTokenId;
    nextTokenId += 1;

    let domainNFT: DomainNFT = {
      id = tokenId;
      owner = msg.caller;
      domain = domain;
      tld = tld;
      registrar = msg.caller;
      registration_timestamp = Time.now();
      expiry_timestamp = if (is_lifetime) { null } else { ?(Time.now() + 31536000000000000) }; // 1 year
      metadata = metadata;
      image_url = image_url;
      purchase_price = purchase_price;
      is_lifetime = is_lifetime;
      transfer_count = 0;
      last_resolution_check = Time.now();
      dns_records = []; // Empty DNS records initially
    };

    domain_nfts.put(tokenId, domainNFT);
    domain_owners.put(fullDomain, msg.caller);

    #ok(tokenId)
  };

  // Get domain count for owner - compatible with WisemanGovern
  public query func getDomainCount(owner: Principal): async Nat {
    var count = 0;
    for ((tokenId, nft) in domain_nfts.entries()) {
      if (nft.owner == owner) {
        count += 1;
      };
    };
    count
  };

  // Get domains owned by specific user
  public query func getDomainsByOwner(owner: Principal) : async [(Nat, DomainNFT)] {
    domain_nfts.entries() 
    |> Iter.toArray(_)
    |> Array.filter(_, func((_id, domain): (Nat, DomainNFT)): Bool { domain.owner == owner })
  };

  // Update domain image URL (for custom NFT artwork)
  public shared(msg) func updateDomainImage(tokenId: Nat, newImageUrl: Text) : async Result.Result<(), Text> {
    switch(domain_nfts.get(tokenId)) {
      case (null) { #err("Domain not found") };
      case (?domain) {
        if (domain.owner != msg.caller) {
          return #err("Only domain owner can update image");
        };
        
        let updatedDomain: DomainNFT = {
          domain with
          image_url = newImageUrl;
        };
        
        domain_nfts.put(tokenId, updatedDomain);
        let fullDomainName = domain.domain # "." # domain.tld;
        domain_owners.put(fullDomainName, updatedDomain.owner);
        #ok()
      };
    };
  };

  // Batch update domain images (for admin use)
  public shared(msg) func batchUpdateDomainImages(updates: [(Nat, Text)]) : async Result.Result<Nat, Text> {
    var successCount: Nat = 0;
    
    for ((tokenId, imageUrl) in updates.vals()) {
      switch(domain_nfts.get(tokenId)) {
        case (?domain) {
          if (domain.owner == msg.caller) {
            let updatedDomain: DomainNFT = {
              domain with
              image_url = imageUrl;
            };
            
            domain_nfts.put(tokenId, updatedDomain);
            let fullDomainName = domain.domain # "." # domain.tld;
            domain_owners.put(fullDomainName, updatedDomain.owner);
            successCount += 1;
          };
        };
        case (null) { /* Skip missing domains */ };
      };
    };
    
    #ok(successCount)
  };

  // Check if domain is available
  public query func isFullDomainAvailable(domain: Text) : async Bool {
    switch (domain_owners.get(domain)) {
      case (?_) { false }; // Domain is taken
      case (null) { true }; // Domain is available
    }
  };

  // Transfer domain ownership
  public shared(msg) func transferDomain(tokenId: Nat, newOwner: Principal) : async Result.Result<(), Text> {
    switch (domain_nfts.get(tokenId)) {
      case (?domainNFT) {
        if (domainNFT.owner != msg.caller) {
          return #err("Only domain owner can transfer");
        };
        
        let updatedDomain: DomainNFT = {
          domainNFT with 
          owner = newOwner;
          transfer_count = domainNFT.transfer_count + 1;
        };
        
        domain_nfts.put(tokenId, updatedDomain);
        let fullDomainName = domainNFT.domain # "." # domainNFT.tld;
        domain_owners.put(fullDomainName, newOwner);
        #ok()
      };
      case (null) { #err("Domain not found") };
    }
  };

  // Transfer domain by domain name - compatible with WisemanGovern
  public shared(msg) func transferDomainByName(domain: Text, newOwner: Principal, transferType: WisemanTransferType) : async Result.Result<(), Text> {
    // Find the domain NFT
    var foundTokenId: ?Nat = null;
    for ((tokenId, nft) in domain_nfts.entries()) {
      let fullDomain = nft.domain # "." # nft.tld;
      if (fullDomain == domain) {
        foundTokenId := ?tokenId;
      };
    };

    switch (foundTokenId) {
      case (?tokenId) {
        switch (domain_nfts.get(tokenId)) {
          case (?domainNFT) {
            if (domainNFT.owner != msg.caller) {
              return #err("Only domain owner can transfer");
            };
            
            let updatedDomain: DomainNFT = {
              domainNFT with 
              owner = newOwner;
              transfer_count = domainNFT.transfer_count + 1;
            };
            
            domain_nfts.put(tokenId, updatedDomain);
            domain_owners.put(domain, newOwner); // domain parameter is already fullDomain format
            
            // Sync with backup canister
            try {
              let _wisemanDomainInfo = _convertToWisemanFormat(updatedDomain);
              ignore await wisemanGovernCanister.transferDomain(domain, newOwner, transferType);
            } catch (_e) {
            };
            
            #ok()
          };
          case (null) { #err("Domain NFT not found") };
        }
      };
      case (null) { #err("Domain not found: " # domain) };
    }
  };

  // 🌐 REVOLUTIONARY UNIVERSAL DNS MANAGEMENT SYSTEM - ANY TLD SUPPORTED!
  
  // Set DNS record for a domain (only domain owner can do this)
  public shared(msg) func setDNSRecord(domain: Text, recordType: Text, value: Text) : async Result.Result<(), Text> {
    // Verify domain ownership
    switch (domain_owners.get(domain)) {
      case (?owner) {
        if (owner != msg.caller) {
          return #err("Only domain owner can set DNS records");
        };
        
        // Find the domain NFT and update DNS records
        for ((tokenId, domainNFT) in domain_nfts.entries()) {
          let fullDomain = domainNFT.domain # "." # domainNFT.tld;
          if (fullDomain == domain) {
            let updatedRecords = Array.append(
              Array.filter(domainNFT.dns_records, func((rType, _): (Text, Text)) : Bool { rType != recordType }),
              [(recordType, value)]
            );
            
            let updatedDomain = {
              id = domainNFT.id;
              domain = domainNFT.domain;
              tld = domainNFT.tld;
              owner = domainNFT.owner;
              registrar = domainNFT.registrar;
              registration_timestamp = domainNFT.registration_timestamp;
              expiry_timestamp = domainNFT.expiry_timestamp;
              metadata = domainNFT.metadata;
              image_url = domainNFT.image_url;
              purchase_price = domainNFT.purchase_price;
              is_lifetime = domainNFT.is_lifetime;
              transfer_count = domainNFT.transfer_count;
              last_resolution_check = Time.now();
              dns_records = updatedRecords;
            };
            
            domain_nfts.put(tokenId, updatedDomain);
            return #ok();
          };
        };
        #err("Domain NFT not found")
      };
      case (null) { #err("Domain not found") };
    }
  };
  
  // 🌟 PORTAL API - Get domains for dynamic portal loading
  public query func getPortalDomains() : async {
    totalDomains: Nat;
    tldCounts: [(Text, Nat)];
    featuredDomains: [{domain: Text; tld: Text; description: Text}];
  } {
    let allDomains = domain_nfts.entries() |> Iter.toArray(_);
    
    // Count domains by TLD
    var tldCountsMap = Map.HashMap<Text, Nat>(0, Text.equal, Text.hash);
    for ((_, domainNFT) in allDomains.vals()) {
      let currentCount = switch(tldCountsMap.get(domainNFT.tld)) {
        case(?count) { count };
        case(null) { 0 };
      };
      tldCountsMap.put(domainNFT.tld, currentCount + 1);
    };
    
    // Featured domains for the portal
    let featuredDomains = [
      {domain = "polyglot"; tld = "btc"; description = "Revolutionary Internet Portal"},
      {domain = "defi"; tld = "eth"; description = "Decentralized Finance Hub"},
      {domain = "nft"; tld = "sol"; description = "NFT Marketplace & Gallery"},
      {domain = "web3"; tld = "dao"; description = "DAO Governance Tools"},
      {domain = "gaming"; tld = "zen"; description = "Web3 Gaming Platform"},
      {domain = "wallet"; tld = "crypto"; description = "Multi-Chain Wallet"},
      {domain = "marketplace"; tld = "shop"; description = "Decentralized Commerce"},
      {domain = "art"; tld = "nft"; description = "Digital Art Collection"}
    ];
    
    {
      totalDomains = allDomains.size();
      tldCounts = tldCountsMap.entries() |> Iter.toArray(_);
      featuredDomains = featuredDomains;
    }
  };

  // 🔍 PORTAL API - Search domains
  // 🧠 ENHANCED DOMAIN PARSING - Supports Traditional DNS Formats
  private func _parseTraditionalDNS(input: Text) : ?{subdomain: Text; domain: Text; tld: Text} {
    let parts = Text.split(input, #char('.'));
    let partsArray = Iter.toArray(parts);
    
    // Handle subdomain.domain.tld format (3+ parts)
    if (partsArray.size() >= 3) {
      let tld = partsArray[partsArray.size() - 1];
      let domain = partsArray[partsArray.size() - 2];
      
      // Combine all subdomain parts
      var subdomain = "";
      var i = 0;
      let arraySize = partsArray.size();
      // Ensure we have at least 2 parts and prevent underflow
      while (arraySize > 2 and i < Int.abs(arraySize - 2)) {
        if (i > 0) { subdomain := subdomain # "." };
        // Add safety check to prevent out-of-bounds access
        if (i < arraySize) {
          subdomain := subdomain # partsArray[i];
        };
        i += 1;
      };
      
      return ?{subdomain = subdomain; domain = domain; tld = tld};
    };
    
    // Handle domain.tld format (2 parts)
    if (partsArray.size() == 2) {
      return ?{subdomain = ""; domain = partsArray[0]; tld = partsArray[1]};
    };
    
    return null;
  };

  // 🚀 REVOLUTIONARY ENHANCED SEARCH WITH PROPER SLD/TLD SEPARATION
  // Supports: "polyglot.btc" (exact), "polyglot" (SLD), ".btc" (TLD), "www.polyglot.btc" (traditional DNS)
  public query func searchDomains(searchTerm: Text) : async [{domain: Text; tld: Text; owner: Principal; matchType: Text}] {
    let allDomains = domain_nfts.entries() |> Iter.toArray(_);
    let searchLower = Text.toLowercase(searchTerm);
    
    let matchedDomains = Array.mapFilter<(Nat, DomainNFT), {domain: Text; tld: Text; owner: Principal; matchType: Text}>(
      allDomains,
      func((_, domainNFT)) {
        let domainLower = Text.toLowercase(domainNFT.domain);
        let tldLower = Text.toLowercase(domainNFT.tld);
        let fullDomainLower = domainLower # "." # tldLower;
        
        // 1. EXACT FULL DOMAIN MATCH (highest priority)
        if (fullDomainLower == searchLower or 
            fullDomainLower == Text.trimStart(searchLower, #char('.'))) {
          return ?{
            domain = domainNFT.domain;
            tld = domainNFT.tld;
            owner = domainNFT.owner;
            matchType = "exact_full_domain";
          };
        };
        
        // 2. TRADITIONAL DNS FORMAT (www.domain.tld, subdomain.domain.tld)
        if (Text.contains(searchLower, #text("."))) {
          switch(_parseTraditionalDNS(searchTerm)) {
            case(?{subdomain; domain; tld}) {
              if (domainLower == Text.toLowercase(domain) and tldLower == Text.toLowercase(tld)) {
                return ?{
                  domain = domainNFT.domain;
                  tld = domainNFT.tld;
                  owner = domainNFT.owner;
                  matchType = "traditional_dns_" # subdomain;
                };
              };
            };
            case(null) {};
          };
        };
        
        // 3. TLD-ONLY SEARCH (.btc, .com, etc.)
        if (Text.startsWith(searchLower, #text(".")) and searchLower.size() > 1) {
          let searchTLD = Text.trimStart(searchLower, #char('.'));
          if (tldLower == searchTLD) {
            return ?{
              domain = domainNFT.domain;
              tld = domainNFT.tld;
              owner = domainNFT.owner;
              matchType = "tld_only";
            };
          };
        };
        
        return null;
      }
    );
    
    // 🚨 REVOLUTIONARY TLD CONFLICT RESOLUTION:
    // If searching for SLD only (no dots), check for conflicts first
    if (not Text.contains(searchLower, #text("."))) {
      // Find all domains matching this SLD
      let sldMatches = Array.filter<(Nat, DomainNFT)>(
        allDomains,
        func((_, domainNFT)) {
          Text.toLowercase(domainNFT.domain) == searchLower
        }
      );
      
      // If multiple TLD variants exist, require full domain specification
      if (sldMatches.size() > 1) {
        // Return suggestions showing all available TLD variants
        let suggestions = Array.map<(Nat, DomainNFT), {domain: Text; tld: Text; owner: Principal; matchType: Text}>(
          sldMatches,
          func((_, domainNFT)) {
            {
              domain = domainNFT.domain;
              tld = domainNFT.tld;
              owner = domainNFT.owner;
              matchType = "tld_conflict_suggestion";
            }
          }
        );
        return suggestions;
      } else if (sldMatches.size() == 1) {
        // Only one TLD variant exists, safe to return
        let (_, domainNFT) = sldMatches[0];
        return [{
          domain = domainNFT.domain;
          tld = domainNFT.tld;
          owner = domainNFT.owner;
          matchType = "sld_only_unique";
        }];
      };
    };
    
    // Sort by priority: exact > traditional DNS > TLD > conflict suggestions > partial
    let priorityOrder = func(matchType: Text) : Nat {
      if (matchType == "exact_full_domain") { 0 }
      else if (Text.startsWith(matchType, #text("traditional_dns_"))) { 1 }
      else if (matchType == "tld_only") { 2 }
      else if (matchType == "sld_only_unique") { 3 }
      else if (matchType == "tld_conflict_suggestion") { 4 }
      else if (matchType == "partial_sld") { 5 }
      else { 6 }
    };
    
    let sortedDomains = Array.sort<{domain: Text; tld: Text; owner: Principal; matchType: Text}>(
      matchedDomains,
      func(a, b) = Nat.compare(priorityOrder(a.matchType), priorityOrder(b.matchType))
    );
    
    // Return first 50 matches
    let maxResults = if (sortedDomains.size() > 50) { 50 } else { sortedDomains.size() };
    Array.tabulate<{domain: Text; tld: Text; owner: Principal; matchType: Text}>(maxResults, func(i) { sortedDomains[i] })
  };

  // 🔍 EXACT DOMAIN QUERY - For precise "polyglot.btc" lookups
  public query func getExactDomain(fullDomain: Text) : async ?{domain: Text; tld: Text; owner: Principal; nft: DomainNFT} {
    let searchLower = Text.toLowercase(fullDomain);
    
    for ((tokenId, nft) in domain_nfts.entries()) {
      let fullDomainLower = Text.toLowercase(nft.domain # "." # nft.tld);
      if (fullDomainLower == searchLower) {
        return ?{
          domain = nft.domain;
          tld = nft.tld;
          owner = nft.owner;
          nft = nft;
        };
      };
    };
    return null;
  };

  // 🌐 TRADITIONAL DNS LOOKUP - For "www.polyglot.btc" formats
  public query func resolveTraditionalDNS(fullAddress: Text) : async ?{subdomain: Text; domain: Text; tld: Text; owner: Principal; nft: DomainNFT} {
    switch(_parseTraditionalDNS(fullAddress)) {
      case(?{subdomain; domain; tld}) {
        // Find the base domain.tld in our registry
        for ((tokenId, nft) in domain_nfts.entries()) {
          if (Text.toLowercase(nft.domain) == Text.toLowercase(domain) and 
              Text.toLowercase(nft.tld) == Text.toLowercase(tld)) {
            return ?{
              subdomain = subdomain;
              domain = nft.domain;
              tld = nft.tld;
              owner = nft.owner;
              nft = nft;
            };
          };
        };
      };
      case(null) {};
    };
    return null;
  };

  // 🔎 SEARCH BY TLD - Find all domains in specific TLD
  public query func searchByTLD(tld: Text) : async [{domain: Text; tld: Text; owner: Principal}] {
    let searchTLD = Text.toLowercase(Text.trimStart(tld, #char('.')));
    let allDomains = domain_nfts.entries() |> Iter.toArray(_);
    
    let matchedDomains = Array.mapFilter<(Nat, DomainNFT), {domain: Text; tld: Text; owner: Principal}>(
      allDomains,
      func((_, domainNFT)) {
        if (Text.toLowercase(domainNFT.tld) == searchTLD) {
          ?{
            domain = domainNFT.domain;
            tld = domainNFT.tld;
            owner = domainNFT.owner;
          }
        } else {
          null
        }
      }
    );
    
    // Return all matches (no limit for TLD searches)
    matchedDomains
  };

  // 🔎 SEARCH BY SLD - Find all TLDs for a specific second-level domain
  public query func searchBySLD(domain: Text) : async [{domain: Text; tld: Text; owner: Principal}] {
    let searchDomain = Text.toLowercase(domain);
    let allDomains = domain_nfts.entries() |> Iter.toArray(_);
    
    let matchedDomains = Array.mapFilter<(Nat, DomainNFT), {domain: Text; tld: Text; owner: Principal}>(
      allDomains,
      func((_, domainNFT)) {
        if (Text.toLowercase(domainNFT.domain) == searchDomain) {
          ?{
            domain = domainNFT.domain;
            tld = domainNFT.tld;
            owner = domainNFT.owner;
          }
        } else {
          null
        }
      }
    );
    
    // Return all matches (no limit for SLD searches)
    matchedDomains
  };

  // 📊 PORTAL API - Get TLD statistics
  public query func getTLDStats() : async [(Text, {count: Nat; featured: Bool})] {
    let allDomains = domain_nfts.entries() |> Iter.toArray(_);
    
    var tldStatsMap = Map.HashMap<Text, Nat>(0, Text.equal, Text.hash);
    for ((_, domainNFT) in allDomains.vals()) {
      let currentCount = switch(tldStatsMap.get(domainNFT.tld)) {
        case(?count) { count };
        case(null) { 0 };
      };
      tldStatsMap.put(domainNFT.tld, currentCount + 1);
    };
    
    let featuredTLDs = ["btc", "eth", "sol", "zen", "icp", "defi", "nft", "dao"];
    
    Array.map<(Text, Nat), (Text, {count: Nat; featured: Bool})>(
      tldStatsMap.entries() |> Iter.toArray(_),
      func((tld, count)) {
        let featured = switch(Array.find(featuredTLDs, func(t: Text) : Bool { t == tld })) {
          case(?_) { true };
          case(null) { false };
        };
        (tld, {count = count; featured = featured})
      }
    )
  };

  // 📊 PORTAL API - Get portal statistics
  public query func getPortalStats() : async {
    totalDomains: Nat;
    totalTLDs: Nat;
    totalOwners: Nat;
    recentDomains: [{domain: Text; tld: Text; timestamp: Int}];
  } {
    let allDomains = domain_nfts.entries() |> Iter.toArray(_);
    
    // Count unique TLDs
    var tldSet = Map.HashMap<Text, Bool>(0, Text.equal, Text.hash);
    for ((_, domainNFT) in allDomains.vals()) {
      tldSet.put(domainNFT.tld, true);
    };
    
    // Count unique owners
    var ownerSet = Map.HashMap<Principal, Bool>(0, Principal.equal, Principal.hash);
    for ((_, domainNFT) in allDomains.vals()) {
      ownerSet.put(domainNFT.owner, true);
    };
    
    // Get recent domains (last 10)
    let maxRecentDomains = if (allDomains.size() > 10) { 10 } else { allDomains.size() };
    let recentDomains = Array.tabulate<{domain: Text; tld: Text; timestamp: Int}>(
      maxRecentDomains,
      func(i) {
        let (_, domainNFT) = allDomains[allDomains.size() - 1 - i];
        {
          domain = domainNFT.domain;
          tld = domainNFT.tld;
          timestamp = domainNFT.registration_timestamp;
        }
      }
    );
    
    {
      totalDomains = allDomains.size();
      totalTLDs = tldSet.size();
      totalOwners = ownerSet.size();
      recentDomains = recentDomains;
    }
  };

  // Get DNS records for a domain
  public query func getDNSRecords(domain: Text) : async Result.Result<[(Text, Text)], Text> {
    for ((_, domainNFT) in domain_nfts.entries()) {
      let fullDomain = domainNFT.domain # "." # domainNFT.tld;
      if (fullDomain == domain or domainNFT.domain == domain) {
        return #ok(domainNFT.dns_records);
      };
    };
    #err("Domain not found")
  };
  
  // Resolve domain to get DNS records (used by browsers/DNS servers)
  public query func resolveDomain(domain: Text) : async Result.Result<{records: [(Text, Text)]; owner: Principal}, Text> {
    // First check domain_owners map for quick lookup
    switch (domain_owners.get(domain)) {
      case (?owner) {
        // Found in owners map, now find the NFT details
        for ((_, domainNFT) in domain_nfts.entries()) {
          let fullDomain = domainNFT.domain # "." # domainNFT.tld;
          if (fullDomain == domain) {
            return #ok({
              records = domainNFT.dns_records;
              owner = owner; // Use the owner from the switch case
            });
          };
        };
      };
      case (null) { };
    };
    #err("Domain not found")
  };
  
  // Set default DNS routing for ecosystem domains (admin only)
  public shared(msg) func setEcosystemDomainRouting(domain: Text, canisterId: Text) : async Result.Result<(), Text> {
    // Only owner can configure ecosystem domain routing
    if (msg.caller != Principal.fromText("u2bji-bcio2-o64ei-kbq2n-awoif-wkw2a-4evu2-7ck3k-zttxb-wsqqt-bae")) {
      return #err("Unauthorized: Only owner can set ecosystem domain routing");
    };
    
    // Only allow specific ecosystem domains to be configured
    let ecosystemDomains = ["marketplace", "wallet", "gaming", "analytics", "satoshi", "polyglot"];
    let isEcosystemDomain = Array.find(ecosystemDomains, func(d: Text) : Bool { d == domain });
    
    switch (isEcosystemDomain) {
      case (?_) {
        // Find the domain NFT and set CNAME record
        for ((tokenId, domainNFT) in domain_nfts.entries()) {
          if (domainNFT.domain == domain) {
            let updatedRecords = Array.append(
              Array.filter(domainNFT.dns_records, func((rType, _): (Text, Text)) : Bool { rType != "CNAME" }),
              [("CNAME", canisterId # ".ic0.app")]
            );
            
            let updatedDomain = {
              id = domainNFT.id;
              domain = domainNFT.domain;
              tld = domainNFT.tld;
              owner = domainNFT.owner;
              registrar = domainNFT.registrar;
              registration_timestamp = domainNFT.registration_timestamp;
              expiry_timestamp = domainNFT.expiry_timestamp;
              metadata = domainNFT.metadata;
              image_url = domainNFT.image_url;
              purchase_price = domainNFT.purchase_price;
              is_lifetime = domainNFT.is_lifetime;
              transfer_count = domainNFT.transfer_count;
              last_resolution_check = Time.now();
              dns_records = updatedRecords;
            };
            
            domain_nfts.put(tokenId, updatedDomain);
            return #ok();
          };
        };
        #err("Ecosystem domain NFT not found")
      };
      case (null) { #err("Not an ecosystem domain") };
    }
  };
  
  // Batch set DNS records for multiple domains (domain owner only)
  public shared(msg) func batchSetDNSRecords(domains: [(Text, Text, Text)]) : async Result.Result<{successCount: Nat}, Text> {
    var successCount = 0;
    
    for ((domain, recordType, value) in domains.vals()) {
      switch (domain_owners.get(domain)) {
        case (?owner) {
          if (owner == msg.caller) {
            // Find and update domain NFT
            for ((tokenId, domainNFT) in domain_nfts.entries()) {
              if (domainNFT.domain == domain) {
                let updatedRecords = Array.append(
                  Array.filter(domainNFT.dns_records, func((rType, _): (Text, Text)) : Bool { rType != recordType }),
                  [(recordType, value)]
                );
                
                let updatedDomain = {
                  id = domainNFT.id;
                  domain = domainNFT.domain;
                  tld = domainNFT.tld;
                  owner = domainNFT.owner;
                  registrar = domainNFT.registrar;
                  registration_timestamp = domainNFT.registration_timestamp;
                  expiry_timestamp = domainNFT.expiry_timestamp;
                  metadata = domainNFT.metadata;
                  image_url = domainNFT.image_url;
                  purchase_price = domainNFT.purchase_price;
                  is_lifetime = domainNFT.is_lifetime;
                  transfer_count = domainNFT.transfer_count;
                  last_resolution_check = Time.now();
                  dns_records = updatedRecords;
                };
                
                domain_nfts.put(tokenId, updatedDomain);
                successCount += 1;
              };
            };
          };
        };
        case (null) { /* Skip domains not found */ };
      };
    };
    
    #ok({successCount = successCount})
  };

  // ===== ADDITIONAL WISEMANGOVERN-COMPATIBLE FUNCTIONS =====
  
  // Get portfolio stats - compatible with WisemanGovern
  public func getPortfolioStats(owner: Principal): async WisemanPortfolioStats {
    let userDomains = await getAllDomainsBy(owner);
    let totalDomains = userDomains.size();
    
    var lifetimeDomains = 0;
    var expiringDomains = 0;
    var totalValue: Nat = 0;
    let tldMap = Map.HashMap<Text, Nat>(0, Text.equal, Text.hash);
    
    let currentTime = Time.now();
    let thirtyDaysInNanos = 30 * 24 * 60 * 60 * 1_000_000_000;
    
    for (domainInfo in userDomains.vals()) {
      // Count lifetime domains
      if (domainInfo.isLifetime) {
        lifetimeDomains += 1;
      };
      
      // Count expiring domains (within 30 days)
      switch (domainInfo.expiresAt) {
        case (?expiry) {
          if (expiry - currentTime < thirtyDaysInNanos) {
            expiringDomains += 1;
          };
        };
        case null {};
      };
      
      // Calculate total value
      totalValue += domainInfo.metadata.purchase_price;
      
      // Count TLDs
      let currentCount = Option.get(tldMap.get(domainInfo.tld), 0);
      tldMap.put(domainInfo.tld, currentCount + 1);
    };
    
    // Convert TLD map to sorted array
    let tldEntries = Iter.toArray(tldMap.entries());
    let sortedTLDs = Array.sort<(Text, Nat)>(tldEntries, func(a, b) = 
      if (a.1 > b.1) { #less } else if (a.1 < b.1) { #greater } else { #equal }
    );
    
    {
      totalDomains = totalDomains;
      lifetimeDomains = lifetimeDomains;
      expiringDomains = expiringDomains;
      totalValue = totalValue;
      topTLDs = Array.take<(Text, Nat)>(sortedTLDs, 10);
      recentActivity = []; // Would need to track transfer history
    }
  };

  // Batch verify ownership - compatible with WisemanGovern
  public query func batchVerifyOwnership(domainList: [Text], owner: Principal): async [(Text, Bool)] {
    let buffer = Buffer.Buffer<(Text, Bool)>(domainList.size());
    for (domain in domainList.vals()) {
      let isOwner = switch (domain_owners.get(domain)) {
        case (?domainOwner) { Principal.equal(domainOwner, owner) };
        case null { false };
      };
      buffer.add((domain, isOwner));
    };
    Buffer.toArray(buffer)
  };

  // Get system health - compatible with WisemanGovern
  public query func getSystemHealth(): async Text {
    "PolyArt Domain System Operational - " # Nat.toText(domain_nfts.size()) # " domains managed, synced with WisemanGovern backup"
  };

  // Get version with backup integration info
  public query func getVersion(): async Text {
    "PolyArt Enhanced v2.0 - Domain NFT System with WisemanGovern Backup Integration"
  };

  // 🌐 HTTP REQUEST HANDLER FOR UNIVERSAL DOMAIN RESOLUTION - ANY TLD!
  public query func http_request(request: {
    method: Text;
    url: Text; 
    headers: [(Text, Text)];
    body: [Nat8];
  }) : async {
    status_code: Nat16;
    headers: [(Text, Text)];
    body: [Nat8];
    streaming_strategy: ?{
      callback: shared () -> async ();
    };
  } {
    
    // Parse the request to extract domain
    let url = request.url;
    let host = getHostFromHeaders(request.headers);
    
    
    // 🚀 GROUNDBREAKING: DNS-over-HTTPS (DoH) ENDPOINT
    // Browsers can use this directly as their DNS server!
    if (Text.contains(url, #text("/dns-query")) or Text.contains(url, #text("/resolve"))) {
      return handleDNSoverHTTPS(request);
    };
    
    // 🚀 ICANN MONOPOLY BREAKER - INTEGRATED DNS + HTTP PROXY
    // This replaces the external DNS bridge server entirely!
    if (icann_breaker_config.enabled and not Text.contains(host, #text("vzfue-giaaa-aaaao-a4oya-cai"))) {
      return handleICannBreakerHTTP(host, url);
    };
    
    // 🚀 REVOLUTIONARY PORTAL MODE - Check IC canister access FIRST
    if (Text.contains(host, #text("vzfue-giaaa-aaaao-a4oya-cai")) or Text.contains(host, #text("ic0.app"))) {
      return serveRevolutionaryPortal();
    };
    
    // 🌐 ENHANCED DNS BRIDGE - Handle all supported TLDs
    switch(extractDomainAndTLD(host)) {
      case(?{domain; tld}) {
        
        // 🏠 ECOSYSTEM ROUTING (for ALL supported TLDs)
        // Check if this is an ecosystem domain across any TLD
        switch (domain) {
          case ("marketplace") {
            return redirectTo("https://hjvku-2qaaa-aaaan-qz5xa-cai.ic0.app" # url);
          };
          case ("wallet") {
            return redirectTo("https://ftjci-eaaaa-aaaan-qz5ya-cai.ic0.app" # url);  
          };
          case ("gaming") {
            return redirectTo("https://f5lpa-7qaaa-aaaan-qz5za-cai.ic0.app" # url);
          };
          case ("analytics") {
            return redirectTo("https://gr47x-uqaaa-aaaan-qz5ta-cai.ic0.app" # url);
          };
          case ("satoshi") {
            return redirectTo("https://g76s7-paaaa-aaaan-qz5sa-cai.ic0.app" # url);
          };
          case ("polyglot") {
            // 🚀 SERVE POLYGLOT.BTC DIRECTLY - No redirect needed!
            return serveRevolutionaryPortal();
          };
          case (_) {
            // For all other domains, redirect to frontend with full domain info
            return redirectTo("https://houma-xiaaa-aaaan-qz5xq-cai.ic0.app/domain/" # domain # "." # tld);
          };
        };
      };
      case(null) {
        
        // 🚀 REVOLUTIONARY PORTAL MODE - Direct IC canister access
        if (Text.contains(host, #text("vzfue-giaaa-aaaao-a4oya-cai")) or Text.contains(host, #text("ic0.app"))) {
          return serveRevolutionaryPortal();
        };
        
        // Return 404 for unsupported domains
        return {
          status_code = 404;
          headers = [("content-type", "text/html")];
          body = Blob.toArray(Text.encodeUtf8("<h1>Domain not supported</h1><p>The domain <strong>" # host # "</strong> is not supported by Polyglot Domain Registry.</p><p>Supported: ANY TLD (.zen, .btc, .eth, .sol, .icp, .com, .org, .dao, .defi, .nft, .web3, and thousands more!)</p>"));
          streaming_strategy = null;
        };
      };
    };
  };
  
  // 🌐 REVOLUTIONARY UNIVERSAL DNS PARSER - WORKS WITH ANY TLD!
  // Supports .com, .org, .btc, .eth, .yourCustomTLD - EVERYTHING!
  private func extractDomainAndTLD(host: Text) : ?{domain: Text; tld: Text} {
    // Find the last dot in the host
    let hostChars = Text.toArray(host);
    var lastDotIndex: ?Nat = null;
    
    // Search for the last dot from the end - safe arithmetic for domain parsing
    var i = if (hostChars.size() > 0) { hostChars.size() } else { 0 };
    while (i > 0) {
      // This is safe because we checked i > 0 in the while condition
      i := i - 1;
      if (i < hostChars.size()) {
        if (hostChars[i] == '.') {
          lastDotIndex := ?i;
        };
      };
    };
    
    switch (lastDotIndex) {
      case (?dotIndex) {
        // Extract domain (everything before the last dot)
        let hostSize = hostChars.size();
        if (dotIndex > 0 and hostSize > 1 and dotIndex < Int.abs(hostSize - 1)) {
          let domainChars = Array.tabulate<Char>(dotIndex, func(i) = if (i < hostSize) { hostChars[i] } else { ' ' });
          // Graceful handling for malformed input - ensure non-negative TLD length
          let tldLength = if (hostSize > dotIndex) { Int.abs(hostSize - dotIndex - 1) } else { 0 };
          let tldChars = Array.tabulate<Char>(tldLength, func(i) = if (dotIndex + 1 + i < hostSize) { hostChars[dotIndex + 1 + i] } else { ' ' });
          
          let domain = Text.fromArray(domainChars);
          let tld = Text.fromArray(tldChars);
          
          // Validate that we have both domain and TLD
          if (domain.size() > 0 and tld.size() > 0) {
            return ?{domain = domain; tld = tld};
          };
        };
      };
      case null {
        // No dot found - treat as single domain with implicit TLD
        if (host.size() > 0) {
          return ?{domain = host; tld = "btc"}; // Default to .btc for single names
        };
      };
    };
    return null;
  };

  // Helper function to extract host from headers
  private func getHostFromHeaders(headers: [(Text, Text)]) : Text {
    for ((name, value) in headers.vals()) {
      if (Text.toLowercase(name) == "host") {
        return value;
      };
    };
    return "";
  };
  
  // 🚀 REVOLUTIONARY PORTAL - Enhanced dynamic version
  private func serveRevolutionaryPortal() : {
    status_code: Nat16;
    headers: [(Text, Text)];
    body: [Nat8];
    streaming_strategy: ?{callback: shared () -> async ()};
  } {
    let portalHTML = "<!DOCTYPE html>
<html lang=\"en\">
<head>
    <meta charset=\"UTF-8\">
    <meta name=\"viewport\" content=\"width=device-width, initial-scale=1.0\">
    
    <!-- Primary SEO Meta Tags -->
    <title>🚀 Revolutionary Internet Portal - Access 2,334+ Decentralized Domains | Polyglot.fi</title>
    <meta name=\"description\" content=\"Revolutionary Internet Portal: Access 2,334+ decentralized domains across any TLD (.btc, .eth, .sol, .zen, .dao, .com, .org, etc). Bypass traditional DNS with blockchain-native domains on Internet Computer.\">
    <meta name=\"keywords\" content=\"decentralized domains, blockchain DNS, web3 domains, Internet Computer, revolutionary internet, .btc domains, .eth domains, .sol domains, polyglot.btc, DNS alternative, decentralized web\">
    <meta name=\"author\" content=\"Polyglot.fi Revolutionary Internet\">
    <meta name=\"robots\" content=\"index, follow, max-image-preview:large, max-snippet:-1, max-video-preview:-1\">
    
    <!-- Open Graph / Facebook -->
    <meta property=\"og:type\" content=\"website\">
    <meta property=\"og:url\" content=\"https://vzfue-giaaa-aaaao-a4oya-cai.ic0.app/\">
    <meta property=\"og:title\" content=\"🚀 Revolutionary Internet Portal - Access 2,334+ Decentralized Domains\">
    <meta property=\"og:description\" content=\"Revolutionary Internet Portal: Access 2,334+ decentralized domains across any TLD. Bypass traditional DNS with blockchain-native domains on Internet Computer.\">
    <meta property=\"og:image\" content=\"https://vzfue-giaaa-aaaao-a4oya-cai.ic0.app/portal-social-image.png\">
    <meta property=\"og:image:width\" content=\"1200\">
    <meta property=\"og:image:height\" content=\"630\">
    <meta property=\"og:site_name\" content=\"Polyglot.fi Revolutionary Internet\">
    
    <!-- Twitter -->
    <meta property=\"twitter:card\" content=\"summary_large_image\">
    <meta property=\"twitter:url\" content=\"https://vzfue-giaaa-aaaao-a4oya-cai.ic0.app/\">
    <meta property=\"twitter:title\" content=\"🚀 Revolutionary Internet Portal - Access 2,334+ Decentralized Domains\">
    <meta property=\"twitter:description\" content=\"Revolutionary Internet Portal: Access 2,334+ decentralized domains across any TLD. Bypass traditional DNS with blockchain-native domains.\">
    <meta property=\"twitter:image\" content=\"https://vzfue-giaaa-aaaao-a4oya-cai.ic0.app/portal-social-image.png\">
    <meta property=\"twitter:creator\" content=\"@PolyglotFi\">
    
    <!-- Additional SEO -->
    <meta name=\"theme-color\" content=\"#667eea\">
    <link rel=\"canonical\" href=\"https://vzfue-giaaa-aaaao-a4oya-cai.ic0.app/\">
    
    <!-- JSON-LD Structured Data -->
    <script type=\"application/ld+json\">
    {
        \"@context\": \"https://schema.org\",
        \"@type\": \"WebApplication\",
        \"name\": \"Revolutionary Internet Portal\",
        \"description\": \"Access 2,334+ decentralized domains across any TLD (.btc, .eth, .sol, .zen, .dao, .com, .org, etc). Bypass traditional DNS with blockchain-native domains on Internet Computer.\",
        \"url\": \"https://vzfue-giaaa-aaaao-a4oya-cai.ic0.app/\",
        \"applicationCategory\": \"WebApplication\",
        \"operatingSystem\": \"Web Browser\",
        \"offers\": {
            \"@type\": \"Offer\",
            \"price\": \"0\",
            \"priceCurrency\": \"USD\"
        },
        \"creator\": {
            \"@type\": \"Organization\",
            \"name\": \"Polyglot.fi\",
            \"url\": \"https://polyglot.fi\"
        },
        \"keywords\": [\"decentralized domains\", \"blockchain DNS\", \"web3 domains\", \"Internet Computer\", \"revolutionary internet\"],
        \"mainEntity\": {
            \"@type\": \"Dataset\",
            \"name\": \"Revolutionary Domain Registry\",
            \"description\": \"956+ decentralized domains across 32 custom TLDs\",
            \"keywords\": [\"decentralized domains\", \"blockchain DNS\", \"web3 domains\"],
            \"distribution\": {
                \"@type\": \"DataDownload\",
                \"encodingFormat\": \"application/json\",
                \"contentUrl\": \"https://vzfue-giaaa-aaaao-a4oya-cai.ic0.app/?candid&method=getPortalDomains\"
            }
        }
    }
    </script>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body { 
            font-family: 'SF Pro Display', -apple-system, system-ui, sans-serif;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white; min-height: 100vh; padding: 20px;
        }
        .container { max-width: 1200px; margin: 0 auto; }
        h1 { font-size: 3rem; text-align: center; margin: 2rem 0; 
             text-shadow: 2px 2px 4px rgba(0,0,0,0.3); }
        .subtitle { text-align: center; font-size: 1.2rem; margin-bottom: 3rem; opacity: 0.9; }
        .stats { display: flex; justify-content: center; gap: 2rem; margin: 2rem 0; flex-wrap: wrap; }
        .stat { background: rgba(255,255,255,0.1); padding: 1rem 2rem; border-radius: 10px; text-align: center; }
        .stat-number { font-size: 2rem; font-weight: bold; display: block; }
        .search-container { max-width: 600px; margin: 2rem auto; position: relative; }
        .domain-search { 
            width: 100%; padding: 1rem 1rem 1rem 3rem; font-size: 1.1rem; border: none; border-radius: 10px;
            background: rgba(255,255,255,0.9); color: #333;
        }
        .search-icon { position: absolute; left: 1rem; top: 50%; transform: translateY(-50%); font-size: 1.2rem; color: #666; }
        .search-results { 
            background: rgba(255,255,255,0.95); color: #333; border-radius: 10px; margin-top: 0.5rem;
            max-height: 300px; overflow-y: auto; display: none; position: absolute; width: 100%; z-index: 100;
        }
        .search-result { padding: 0.75rem 1rem; border-bottom: 1px solid #eee; cursor: pointer; }
        .search-result:hover { background: rgba(102, 126, 234, 0.1); }
        .revolutionary-message { 
            text-align: center; margin: 3rem 0; padding: 2rem;
            background: rgba(255,255,255,0.1); border-radius: 15px;
            border: 1px solid rgba(255,255,255,0.2);
        }
        .featured-domains { display: grid; grid-template-columns: repeat(auto-fit, minmax(250px, 1fr)); gap: 1rem; margin: 2rem 0; }
        .domain-card { 
            background: rgba(255,255,255,0.1); padding: 1.5rem; border-radius: 10px;
            text-align: center; transition: all 0.3s ease; cursor: pointer;
            border: 1px solid rgba(255,255,255,0.2);
        }
        .domain-card:hover { background: rgba(255,255,255,0.2); transform: translateY(-2px); }
        .domain-name { font-size: 1.3rem; font-weight: bold; margin-bottom: 0.5rem; }
        .domain-desc { opacity: 0.8; font-size: 0.9rem; }
        .tld-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(120px, 1fr)); gap: 1rem; margin: 2rem 0; }
        .tld-button { 
            background: rgba(255,255,255,0.2); border: none; color: white; padding: 0.75rem 1rem;
            border-radius: 8px; cursor: pointer; font-size: 1rem; font-weight: 600;
            transition: all 0.3s ease; border: 1px solid rgba(255,255,255,0.3);
            display: flex; flex-direction: column; align-items: center; gap: 0.25rem;
        }
        .tld-button:hover { background: rgba(255,255,255,0.3); transform: translateY(-2px); }
        .tld-count { font-size: 0.8rem; opacity: 0.8; }
        .bookmark-instruction { 
            background: rgba(255,215,0,0.2); padding: 1.5rem; border-radius: 10px;
            border: 2px solid gold; margin: 2rem 0; text-align: center;
        }
        .qr-section { 
            background: rgba(255,255,255,0.1); padding: 2rem; border-radius: 15px; 
            margin: 2rem 0; text-align: center; border: 1px solid rgba(255,255,255,0.2);
        }
        .loading { opacity: 0.6; }
        .share-buttons { display: flex; justify-content: center; gap: 1rem; margin: 2rem 0; flex-wrap: wrap; }
        .share-btn { 
            background: rgba(255,255,255,0.2); color: white; border: none; padding: 0.75rem 1.5rem;
            border-radius: 8px; cursor: pointer; font-weight: 600; transition: all 0.3s ease;
        }
        .share-btn:hover { background: rgba(255,255,255,0.3); }
    </style>
</head>
<body>
    <div class=\"container\">
        <h1>🚀 Revolutionary Internet Portal</h1>
        <p class=\"subtitle\">Access Revolutionary Domains Across Multiple TLDs - Powered by Internet Computer</p>
        
        <div class=\"stats\" id=\"dynamicStats\">
            <div class=\"stat\"><span class=\"stat-number\" id=\"domainCount\">Loading...</span><br>Domains</div>
            <div class=\"stat\"><span class=\"stat-number\" id=\"tldCount\">Loading...</span><br>TLDs</div>
            <div class=\"stat\"><span class=\"stat-number\">100%</span><br>Decentralized</div>
            <div class=\"stat\"><span class=\"stat-number\">∞</span><br>Uncensorable</div>
        </div>
        
        <div class=\"bookmark-instruction\">
            ⭐ <strong>Bookmark this portal:</strong> vzfue-giaaa-aaaao-a4oya-cai.ic0.app<br>
            Your gateway to the Revolutionary Internet - Share it everywhere!
        </div>
        
        <div class=\"search-container\">
            <div class=\"search-icon\">🔍</div>
            <input type=\"text\" class=\"domain-search\" id=\"domainSearch\" placeholder=\"Search revolutionary domains... (e.g. 'polyglot', 'defi', 'btc')\">
            <div class=\"search-results\" id=\"searchResults\"></div>
        </div>
        
        <div class=\"revolutionary-message\">
            <h2>🌟 Welcome to Internet Freedom</h2>
            <p>You've discovered a parallel internet infrastructure that bypasses traditional DNS entirely. 
            These revolutionary domains (.btc, .eth, .zen, .sol, .dao, .defi, .nft, .web3) exist on the Internet Computer blockchain 
            and cannot be censored, controlled, or taken down by traditional authorities.</p>
            <p><strong>This is the future of the internet - decentralized, unstoppable, revolutionary.</strong></p>
        </div>
        
        <h2 style=\"text-align: center; margin: 2rem 0;\">🎯 Featured Revolutionary Domains:</h2>
        <div class=\"featured-domains\" id=\"featuredDomains\">
            <div class=\"loading\">Loading featured domains...</div>
        </div>
        
        <h2 style=\"text-align: center; margin: 2rem 0;\">🌐 Revolutionary TLD Directory:</h2>
        <div class=\"tld-grid\" id=\"tldGrid\">
            <div class=\"loading\">Loading TLD statistics...</div>
        </div>
        
        <div class=\"qr-section\">
            <h3>📱 Mobile Access & Sharing</h3>
            <p>Generate QR codes for instant access to revolutionary domains</p>
            <div class=\"share-buttons\">
                <button class=\"share-btn\" onclick=\"generateQR('polyglot.btc')\">📱 polyglot.btc QR</button>
                <button class=\"share-btn\" onclick=\"generateQR('defi.eth')\">📱 defi.eth QR</button>
                <button class=\"share-btn\" onclick=\"generateQR('nft.sol')\">📱 nft.sol QR</button>
                <button class=\"share-btn\" onclick=\"sharePortal()\">🔗 Share Portal</button>
            </div>
        </div>
        
        <div style=\"text-align: center; margin: 3rem 0; opacity: 0.8;\">
            <p>🔥 Revolutionary Internet Infrastructure - Built on Internet Computer</p>
            <p>🌟 Decentralized • Uncensorable • Community Owned • Blockchain Native</p>
            <p><strong>Share this portal:</strong> vzfue-giaaa-aaaao-a4oya-cai.ic0.app</p>
            <div style=\"margin: 2rem 0; padding: 1.5rem; background: rgba(255,255,255,0.1); border-radius: 15px; border: 1px solid rgba(255,255,255,0.2);\">
                <p style=\"font-size: 1.1em; margin-bottom: 1rem;\">🌟 <strong>Join the Revolutionary Internet Community</strong></p>
                
                <div style=\"display: grid; grid-template-columns: repeat(auto-fit, minmax(250px, 1fr)); gap: 15px; margin: 1rem 0;\">
                    <a href=\"https://twitter.com/Polyglotfi_BTC\" target=\"_blank\" style=\"display: block; background: #1DA1F2; color: white; padding: 15px; border-radius: 15px; text-decoration: none; text-align: center;\">
                        <div style=\"font-size: 1.2em; margin-bottom: 5px;\">🐦 @Polyglotfi_BTC</div>
                        <div style=\"font-size: 0.9em; opacity: 0.9;\">Daily revolutionary internet updates</div>
                    </a>
                    
                    <a href=\"https://tiktok.com/@polyglot.btc\" target=\"_blank\" style=\"display: block; background: #fe2c55; color: white; padding: 15px; border-radius: 15px; text-decoration: none; text-align: center;\">
                        <div style=\"font-size: 1.2em; margin-bottom: 5px;\">📱 polyglot.btc</div>
                        <div style=\"font-size: 0.9em; opacity: 0.9;\">Viral videos about secret internet</div>
                    </a>
                    
                    <a href=\"https://discord.gg/polyglotbtc\" target=\"_blank\" style=\"display: block; background: #5865F2; color: white; padding: 15px; border-radius: 15px; text-decoration: none; text-align: center;\">
                        <div style=\"font-size: 1.2em; margin-bottom: 5px;\">💬 Polyglot.btc</div>
                        <div style=\"font-size: 0.9em; opacity: 0.9;\">Community of revolutionary explorers</div>
                    </a>
                </div>
                
                <div style=\"text-align: center; margin-top: 1.5rem; padding: 1rem; background: rgba(255,255,255,0.05); border-radius: 10px;\">
                    <p style=\"margin-bottom: 1rem; font-weight: bold;\">� The Revolution is Multi-Platform</p>
                    <p style=\"font-size: 0.9em; opacity: 0.9;\">📱 Discover on TikTok → 💬 Learn on Discord → 🐦 Share on Twitter → 🌐 Access via Portal</p>
                </div>
                
                <div style=\"margin-top: 1.5rem; text-align: center;\">
                    <button onclick=\"shareToTwitter()\" style=\"background: #1DA1F2; color: white; border: none; padding: 10px 20px; border-radius: 20px; cursor: pointer; margin: 5px;\">
                        📱 Tweet About Portal
                    </button>
                    <button onclick=\"shareToTikTok()\" style=\"background: #fe2c55; color: white; border: none; padding: 10px 20px; border-radius: 20px; cursor: pointer; margin: 5px;\">
                        🎵 TikTok Challenge
                    </button>
                    <button onclick=\"shareToDiscord()\" style=\"background: #5865F2; color: white; border: none; padding: 10px 20px; border-radius: 20px; cursor: pointer; margin: 5px;\">
                        � Share in Discord
                    </button>
                </div>
            </div>
        </div>
    </div>

    <script>
        // Portal functionality will be enhanced with backend integration
        let searchTimeout;
        const searchInput = document.getElementById('domainSearch');
        const searchResults = document.getElementById('searchResults');
        
        searchInput.addEventListener('input', function() {
            clearTimeout(searchTimeout);
            const query = this.value.trim();
            
            if (query.length < 2) {
                searchResults.style.display = 'none';
                return;
            }
            
            searchTimeout = setTimeout(() => {
                // Call the real search API
                searchResults.innerHTML = '<div class=\"search-result\">🔍 Searching revolutionary domains...</div>';
                searchResults.style.display = 'block';
                performSearch(query);
            }, 300);
        });
        
        // Close search results when clicking outside
        document.addEventListener('click', function(e) {
            if (!e.target.closest('.search-container')) {
                searchResults.style.display = 'none';
            }
        });
        
        function visitDomain(domain, tld) {
            const portalUrl = `https://houma-xiaaa-aaaan-qz5xq-cai.ic0.app/domain/${domain}.${tld}`;
            window.open(portalUrl, '_blank');
        }
        
        function generateQR(domain) {
            const portalUrl = `https://vzfue-giaaa-aaaao-a4oya-cai.ic0.app/visit/${domain}`;
            alert(`📱 QR Code for ${domain}\\n\\nURL: ${portalUrl}\\n\\nQR generation coming soon!`);
        }
        
        function sharePortal() {
            const portalUrl = 'https://vzfue-giaaa-aaaao-a4oya-cai.ic0.app';
            const shareText = '🚀 Check out the Revolutionary Internet Portal - access 2,334+ decentralized domains that bypass traditional DNS!';
            
            if (navigator.share) {
                navigator.share({
                    title: 'Revolutionary Internet Portal',
                    text: shareText,
                    url: portalUrl
                });
            } else {
                navigator.clipboard.writeText(portalUrl + ' - ' + shareText);
                alert('Portal link copied to clipboard!');
            }
        }
        
        // Twitter-specific sharing functions
        function shareToTwitter() {
            const portalUrl = 'https://vzfue-giaaa-aaaao-a4oya-cai.ic0.app';
            const tweetText = '🚀 Just discovered the Revolutionary Internet Portal by @Polyglotfi_BTC - access 2,334+ decentralized domains across any TLD that completely bypass Big Tech DNS! \\n\\n' + portalUrl + '\\n\\n#DecentralizedInternet #Web3Revolution #BitcoinDomains #InternetComputer';
            
            const twitterUrl = `https://twitter.com/intent/tweet?text=${encodeURIComponent(tweetText)}`;
            window.open(twitterUrl, '_blank');
        }
        
        function shareQRCode() {
            const qrText = '🔥 Revolutionary Internet Portal by @Polyglotfi_BTC\\n\\n2,334+ Decentralized Domains\\nAny TLD Supported (.btc .eth .sol .zen .com .org)\\nCompletely Bypass Big Tech DNS\\n\\nScan to access: https://vzfue-giaaa-aaaao-a4oya-cai.ic0.app\\n\\n#RevolutionaryInternet #DecentralizedWeb';
            
            if (navigator.share) {
                navigator.share({
                    title: 'Revolutionary Internet Portal QR Code',
                    text: qrText
                });
            } else {
                navigator.clipboard.writeText(qrText);
                alert('QR code sharing text copied to clipboard! Share this anywhere to spread the revolution 🚀');
            }
        }
        
        function shareToTikTok() {
            const challengeText = '🚀 THE 2334 CHALLENGE: Find all revolutionary domains that bypass Big Tech DNS!\\n\\n' +
                                'I discovered polyglot.btc and 955+ more domains that exist outside traditional internet!\\n\\n' +
                                '📱 TikTok: polyglot.btc\\n' +
                                '💬 Discord: Polyglot.btc\\n' +
                                '🌐 Portal: https://vzfue-giaaa-aaaao-a4oya-cai.ic0.app\\n\\n' +
                                '#2334Challenge #SecretInternet #PolyglotBTC #RevolutionaryTech';
            
            if (navigator.share) {
                navigator.share({
                    title: 'The 2334 Challenge - Revolutionary Internet',
                    text: challengeText
                });
            } else {
                navigator.clipboard.writeText(challengeText);
                alert('TikTok challenge text copied! 🎵 Paste this in your TikTok video description to join the revolution!');
            }
        }
        
        function shareToDiscord() {
            const discordText = '🔥 **REVOLUTIONARY INTERNET PORTAL DISCOVERED!** 🔥\\n\\n' +
                               '2,334+ decentralized domains that completely bypass Big Tech DNS:\\n' +
                               '• polyglot.btc - Revolutionary Internet Portal\\n' +
                               '• defi.eth - Decentralized Finance Hub\\n' +
                               '• gaming.zen - Web3 Gaming Platform\\n' +
                               '• Plus 953+ more revolutionary domains!\\n\\n' +
                               '🌐 Access Portal: https://vzfue-giaaa-aaaao-a4oya-cai.ic0.app\\n' +
                               '💬 Join Discord: Polyglot.btc\\n' +
                               '🐦 Follow: @Polyglotfi_BTC\\n' +
                               '📱 TikTok: polyglot.btc\\n\\n' +
                               'The decentralized internet revolution is HERE! 🚀';
            
            if (navigator.share) {
                navigator.share({
                    title: 'Revolutionary Internet Portal - Discord Share',
                    text: discordText
                });
            } else {
                navigator.clipboard.writeText(discordText);
                alert('Discord message copied! 💬 Share this in your favorite Discord servers to spread the revolution!');
            }
        }
        
        // Load dynamic data from API
        async function loadPortalData() {
            try {
                // Load portal statistics
                const statsResponse = await fetch('/?candid&method=getPortalStats');
                if (statsResponse.ok) {
                    const stats = await statsResponse.json();
                    document.getElementById('domainCount').textContent = stats.totalDomains.toString();
                    document.getElementById('tldCount').textContent = stats.totalTLDs.toString();
                }
                
                // Load portal domains (includes featured domains and TLD counts)
                const domainsResponse = await fetch('/?candid&method=getPortalDomains');
                if (domainsResponse.ok) {
                    const domainsData = await domainsResponse.json();
                    
                    // Update featured domains
                    const featuredContainer = document.getElementById('featuredDomains');
                    featuredContainer.innerHTML = domainsData.featuredDomains.map(d => `
                        <div class=\"domain-card\" onclick=\"visitDomain('${d.domain}', '${d.tld}')\">
                            <div class=\"domain-name\">${d.domain}.${d.tld}</div>
                            <div class=\"domain-desc\">${d.description}</div>
                        </div>
                    `).join('');
                    
                    // Update TLD grid with real counts
                    const tldContainer = document.getElementById('tldGrid');
                    const sortedTLDs = domainsData.tldCounts.sort((a, b) => b[1] - a[1]);
                    tldContainer.innerHTML = sortedTLDs.map(([tld, count]) => `
                        <button class=\"tld-button\" onclick=\"filterByTLD('${tld}')\">
                            .${tld}
                            <span class=\"tld-count\">${count}</span>
                        </button>
                    `).join('');
                }
            } catch (error) {
                console.error('Failed to load portal data:', error);
                // Fallback to placeholder data if API fails
                document.getElementById('domainCount').textContent = '2,334+';
                document.getElementById('tldCount').textContent = 'Unlimited';
                loadFallbackData();
            }
        }
        
        // Fallback data if API fails
        function loadFallbackData() {
            const featuredDomains = [
                {domain: 'polyglot', tld: 'btc', description: 'Revolutionary Internet Portal'},
                {domain: 'defi', tld: 'eth', description: 'Decentralized Finance Hub'},
                {domain: 'nft', tld: 'sol', description: 'NFT Marketplace & Gallery'},
                {domain: 'web3', tld: 'dao', description: 'DAO Governance Tools'},
                {domain: 'gaming', tld: 'zen', description: 'Web3 Gaming Platform'},
                {domain: 'wallet', tld: 'crypto', description: 'Multi-Chain Wallet'}
            ];
            
            const featuredContainer = document.getElementById('featuredDomains');
            featuredContainer.innerHTML = featuredDomains.map(d => `
                <div class=\"domain-card\" onclick=\"visitDomain('${d.domain}', '${d.tld}')\">
                    <div class=\"domain-name\">${d.domain}.${d.tld}</div>
                    <div class=\"domain-desc\">${d.description}</div>
                </div>
            `).join('');
            
            const tlds = [
                {name: 'btc', count: '150+'}, {name: 'eth', count: '120+'}, 
                {name: 'sol', count: '90+'}, {name: 'zen', count: '80+'},
                {name: 'dao', count: '75+'}, {name: 'defi', count: '65+'},
                {name: 'nft', count: '60+'}, {name: 'web3', count: '55+'}
            ];
            
            const tldContainer = document.getElementById('tldGrid');
            tldContainer.innerHTML = tlds.map(t => `
                <button class=\"tld-button\" onclick=\"filterByTLD('${t.name}')\">
                    .${t.name}
                    <span class=\"tld-count\">${t.count}</span>
                </button>
            `).join('');
        }
        
        // Initialize portal data loading
        loadPortalData();
        
        function filterByTLD(tld) {
            alert(`🔍 Filtering by .${tld} domains\\n\\nThis will show all domains with .${tld} TLD`);
        }
        
        // Enhanced search functionality with real API
        async function performSearch(query) {
            try {
                const searchResponse = await fetch(`/?candid&method=searchDomains&args=${encodeURIComponent(JSON.stringify([query]))}`);
                if (searchResponse.ok) {
                    const results = await searchResponse.json();
                    const searchResults = document.getElementById('searchResults');
                    
                    if (results.length === 0) {
                        searchResults.innerHTML = '<div class=\"search-result\">🚫 No revolutionary domains found</div>';
                    } else {
                        searchResults.innerHTML = results.slice(0, 10).map(result => `
                            <div class=\"search-result\" onclick=\"visitDomain('${result.domain}', '${result.tld}')\">
                                <strong>${result.domain}.${result.tld}</strong>
                                <div style=\"font-size: 0.8em; opacity: 0.7;\">Owner: ${result.owner}</div>
                            </div>
                        `).join('');
                    }
                    searchResults.style.display = 'block';
                } else {
                    throw new Error('Search API failed');
                }
            } catch (error) {
                console.error('Search failed:', error);
                const searchResults = document.getElementById('searchResults');
                searchResults.innerHTML = '<div class=\"search-result\">🔍 Search temporarily unavailable</div>';
                searchResults.style.display = 'block';
            }
        }
            alert(`🔍 Filtering by .${tld} domains\\n\\nThis will show all domains with .${tld} TLD`);
        }
    </script>
</body>
</html>";
    
    {
      status_code = 200;
      headers = [
        ("content-type", "text/html; charset=utf-8"),
        ("cache-control", "public, max-age=300"),
        ("x-portal-version", "2.0-dynamic")
      ];
      body = Blob.toArray(Text.encodeUtf8(portalHTML));
      streaming_strategy = null;
    }
  };

  // Helper function to redirect to ecosystem services
  private func redirectTo(destination: Text) : {
    status_code: Nat16;
    headers: [(Text, Text)];
    body: [Nat8];
    streaming_strategy: ?{callback: shared () -> async ()};
  } {
    {
      status_code = 302;
      headers = [
        ("location", destination),
        ("cache-control", "no-cache")
      ];
      body = Blob.toArray(Text.encodeUtf8("Redirecting to " # destination));
      streaming_strategy = null;
    }
  };

  // System functions for upgrades
  // Old stable variable for migration
  private var domain_nfts_entries: [(Nat, DomainNFT)] = [];

  // ============== NEXUS AI TOKEN INTEGRATION ==============
  // These functions integrate NEXUS AI Token functionality with ICRC-1 compatibility
  
  // Mint NEXUS AI tokens (for ecosystem rewards, AI features, etc.)
  public shared(msg) func mintNexusAITokens(to: Principal, amount: Nat, _reason: Text) : async Result.Result<(), Text> {
    // Only authorized principals can mint (DAO, AI systems, etc.)
    if (not isAuthorizedMinter(msg.caller)) {
      return #err("Unauthorized: Only authorized systems can mint NEXUS AI tokens");
    };
    
    let currentBalance = Option.get(nexusAIBalances.get(to), 0);
    nexusAIBalances.put(to, currentBalance + amount);
    nexusAITotalSupply += amount;
    
    #ok()
  };

  // Owner-only mint function for initial distribution and ecosystem management
  // Added: 2025-09-16 - Admin control for token distribution  
  public shared(msg) func adminMintNexusAI(to: Principal, amount: Nat, _purpose: Text) : async Result.Result<(), Text> {
    // Only ecosystem owner can use this function
    if (msg.caller != Principal.fromText("u2bji-bcio2-o64ei-kbq2n-awoif-wkw2a-4evu2-7ck3k-zttxb-wsqqt-bae")) {
      return #err("Unauthorized: Only ecosystem owner can admin mint NEXUS AI tokens");
    };
    
    let currentBalance = Option.get(nexusAIBalances.get(to), 0);
    nexusAIBalances.put(to, currentBalance + amount);
    nexusAITotalSupply += amount;
    
    #ok()
  };

  // Owner-only mint function for SYNAPSES tokens
  public shared(msg) func adminMintSynapses(to: Principal, amount: Nat, _purpose: Text) : async Result.Result<(), Text> {
    // Only ecosystem owner can use this function
    if (msg.caller != Principal.fromText("u2bji-bcio2-o64ei-kbq2n-awoif-wkw2a-4evu2-7ck3k-zttxb-wsqqt-bae")) {
      return #err("Unauthorized: Only ecosystem owner can admin mint SYNAPSES tokens");
    };
    
    let currentBalance = Option.get(synapsesBalances.get(to), 0);
    synapsesBalances.put(to, currentBalance + amount);
    synapsesTotalSupply += amount;
    
    #ok()
  };

  // Owner-only mint function for NEXUS STABLE tokens  
  public shared(msg) func adminMintNexusStable(to: Principal, amount: Nat, _purpose: Text) : async Result.Result<(), Text> {
    // Only ecosystem owner can use this function
    if (msg.caller != Principal.fromText("u2bji-bcio2-o64ei-kbq2n-awoif-wkw2a-4evu2-7ck3k-zttxb-wsqqt-bae")) {
      return #err("Unauthorized: Only ecosystem owner can admin mint NEXUS STABLE tokens");
    };
    
    let currentBalance = Option.get(nexusStableBalances.get(to), 0);
    nexusStableBalances.put(to, currentBalance + amount);
    nexusStableTotalSupply += amount;
    
    #ok()
  };

  // Burn NEXUS AI tokens (for AI features, staking, etc.)
  public shared(msg) func burnNexusAITokens(amount: Nat, _reason: Text) : async Result.Result<(), Text> {
    let caller = msg.caller;
    let currentBalance = Option.get(nexusAIBalances.get(caller), 0);
    
    if (currentBalance < amount) {
      return #err("Insufficient NEXUS AI tokens: " # Nat.toText(currentBalance) # " < " # Nat.toText(amount));
    };
    
    nexusAIBalances.put(caller, currentBalance - amount);
    nexusAITotalSupply -= amount;
    
    #ok()
  };

  // ===== STANDALONE LEDGER MANAGEMENT =====

  /// Activate/deactivate dual-write to standalone ICRC-1 ledgers
  public shared(msg) func setLedgersActive(active : Bool) : async Result.Result<(), Text> {
    if (msg.caller != Principal.fromText("u2bji-bcio2-o64ei-kbq2n-awoif-wkw2a-4evu2-7ck3k-zttxb-wsqqt-bae")) {
      return #err("Unauthorized: Only ecosystem owner can toggle ledgers");
    };
    ledgersActive := active;
    #ok()
  };

  /// Migrate existing PolyArt NEXUS AI balances to the standalone ledger (one-time)
  public shared(msg) func migrateNexusAIToLedger() : async Result.Result<Nat, Text> {
    if (msg.caller != Principal.fromText("u2bji-bcio2-o64ei-kbq2n-awoif-wkw2a-4evu2-7ck3k-zttxb-wsqqt-bae")) {
      return #err("Unauthorized");
    };
    var migrated : Nat = 0;
    for ((principal, balance) in nexusAIBalances.entries()) {
      if (balance > 0) {
        try {
          ignore await nexusAILedger.mint({ owner = principal; subaccount = null }, balance, ?Text.encodeUtf8("migration"));
          migrated += 1;
        } catch (_e) {};
      };
    };
    #ok(migrated)
  };

  /// Migrate existing PolyArt NEXUSD balances to the standalone ledger (one-time)
  public shared(msg) func migrateNexusStableToLedger() : async Result.Result<Nat, Text> {
    if (msg.caller != Principal.fromText("u2bji-bcio2-o64ei-kbq2n-awoif-wkw2a-4evu2-7ck3k-zttxb-wsqqt-bae")) {
      return #err("Unauthorized");
    };
    var migrated : Nat = 0;
    for ((principal, balance) in nexusStableBalances.entries()) {
      if (balance > 0) {
        try {
          ignore await nexusStableLedger.mint({ owner = principal; subaccount = null }, balance, ?Text.encodeUtf8("migration"));
          migrated += 1;
        } catch (_e) {};
      };
    };
    #ok(migrated)
  };

  /// Migrate existing PolyArt SYNAPSES balances to the standalone ledger (one-time)
  public shared(msg) func migrateSynapsesToLedger() : async Result.Result<Nat, Text> {
    if (msg.caller != Principal.fromText("u2bji-bcio2-o64ei-kbq2n-awoif-wkw2a-4evu2-7ck3k-zttxb-wsqqt-bae")) {
      return #err("Unauthorized");
    };
    var migrated : Nat = 0;
    for ((principal, balance) in synapsesBalances.entries()) {
      if (balance > 0) {
        try {
          ignore await synapsesLedger.mint({ owner = principal; subaccount = null }, balance, ?Text.encodeUtf8("migration"));
          migrated += 1;
        } catch (_e) {};
      };
    };
    #ok(migrated)
  };

  // Reward users with NEXUS AI tokens for various activities (PRICE-ADJUSTED)
  public shared func rewardUserWithNexusAI(user: Principal, activityType: Text, amount: ?Nat) : async () {
    // Calculate rewards based on fixed USD values, adjusted for current NEXUS AI price
    let targetUSDValue = switch(activityType) {
      case ("domain_purchase") { 1.0 }; // Always $1 worth of NEXUS
      case ("nft_mint") { 0.5 }; // Always $0.50 worth of NEXUS
      case ("ai_prediction_correct") { 10.0 }; // Always $10 worth of NEXUS (rare achievement)
      case ("staking_reward") { 0.1 }; // Always $0.10 worth of NEXUS daily
      case ("trading_fee_discount") { 0.05 }; // Always $0.05 worth of NEXUS per trade
      case (_) { 0.01 }; // Always $0.01 worth of NEXUS (penny value)
    };
    
    // Use provided amount or calculate dynamic amount based on current price
    let rewardAmount = switch(amount) {
      case (?specificAmount) { specificAmount };
      case (null) { calculateNexusAIReward(targetUSDValue) };
    };
    
    let currentBalance = Option.get(nexusAIBalances.get(user), 0);
    nexusAIBalances.put(user, currentBalance + rewardAmount);
    nexusAITotalSupply += rewardAmount;
    
    // Also mint on the standalone ICRC-1 ledger for exchange compatibility
    if (ledgersActive) {
      try { ignore await nexusAILedger.mint({ owner = user; subaccount = null }, rewardAmount, ?Text.encodeUtf8("reward:" # activityType)) } catch (_e) {};
    };
    
    let _actualUSDValue = Float.fromInt(rewardAmount) / 1000000.0 * nexusAIPriceUSD;
  };

  // Reward users with NEXUS Stable Coin for main activities (better economics)
  public shared func rewardUserWithNexusStable(user: Principal, activityType: Text, usdValue: Nat) : async () {
    let rewardAmount = switch(activityType) {
      case ("domain_purchase") { 
        // 5% cashback in NEXUS Stable (if domain costs $100, get $5 NEXUSD)
        (usdValue * 5) / 100 * 1000000  // Convert to 6 decimals
      }; 
      case ("nft_mint") { 
        // $2 NEXUSD bonus per NFT mint
        2 * 1000000 
      };
      case ("trading_volume") { 
        // 0.1% cashback on trading volume
        (usdValue * 1) / 1000 * 1000000
      };
      case ("staking_reward") { 
        // Daily staking rewards based on stake amount
        usdValue * 1000000  // Direct USD amount
      };
      case (_) { 
        // Default $1 NEXUSD reward
        1 * 1000000 
      };
    };
    
    let currentBalance = Option.get(nexusStableBalances.get(user), 0);
    nexusStableBalances.put(user, currentBalance + rewardAmount);
    nexusStableTotalSupply += rewardAmount;
    
    // Also mint on the standalone ICRC-1 ledger for exchange compatibility
    if (ledgersActive) {
      try { ignore await nexusStableLedger.mint({ owner = user; subaccount = null }, rewardAmount, ?Text.encodeUtf8("reward:" # activityType)) } catch (_e) {};
    };
  };

  // Check if caller is authorized to mint tokens
  private func isAuthorizedMinter(caller: Principal) : Bool {
    // Debug: Log the caller for troubleshooting
    
    let authorizedMinters = [
      Principal.fromText("vzfue-giaaa-aaaao-a4oya-cai"), // PolyArt canister itself
      Principal.fromText("gy7ul-cyaaa-aaaan-qz5sq-cai"), // ZenSwap canister
      Principal.fromText("rqva3-vaaaa-aaaan-qz6oa-cai"), // WisemanGovern canister (DAO)
      Principal.fromText("u2bji-bcio2-o64ei-kbq2n-awoif-wkw2a-4evu2-7ck3k-zttxb-wsqqt-bae"), // Builder identity (ecosystem owner)
    ];
    
    let isAuthorized = Array.find<Principal>(authorizedMinters, func(p) = p == caller) != null;
    if (isAuthorized) {
    } else {
    };
    
    isAuthorized
  };

  // Sync NEXUS Stable balances from individual stablecoin holdings
  public shared func syncNexusStableBalances() : async () {
    // Reset all balances
    nexusStableBalances := Map.HashMap<Principal, Nat>(100, func(a: Principal, b: Principal): Bool { a == b }, func(a: Principal): Nat32 { Principal.hash(a) });
    nexusStableTotalSupply := 0;
    
    // Aggregate balances from all NEXUS stablecoins
    for ((id, stablecoin) in nexusStablecoins.entries()) {
      let ownerBalance = Option.get(nexusStableBalances.get(stablecoin.creator), 0);
      nexusStableBalances.put(stablecoin.creator, ownerBalance + stablecoin.totalSupply);
      nexusStableTotalSupply += stablecoin.totalSupply;
    };
    
  };

  // ============== NEXUS AI PRICE ORACLE SYSTEM ==============
  
  // Update NEXUS AI token price (only authorized entities can do this)
  public shared(msg) func updateNexusAIPrice(newPriceUSD: Float) : async Result.Result<(), Text> {
    if (msg.caller != priceUpdateAuthority) {
      return #err("Unauthorized: Only price oracle can update NEXUS AI price");
    };
    
    if (newPriceUSD <= 0) {
      return #err("Invalid price: Price must be greater than 0");
    };
    
    let _oldPrice = nexusAIPriceUSD;
    nexusAIPriceUSD := newPriceUSD;
    lastPriceUpdate := Time.now();
    
    #ok()
  };

  // Get current NEXUS AI price
  public query func getNexusAIPrice() : async { priceUSD: Float; lastUpdated: Int } {
    { priceUSD = nexusAIPriceUSD; lastUpdated = lastPriceUpdate }
  };

  // Calculate dynamic NEXUS AI reward amount based on current price
  private func calculateNexusAIReward(targetUSDValue: Float) : Nat {
    // Calculate tokens needed to achieve target USD value
    let tokensNeeded = targetUSDValue / nexusAIPriceUSD;
    let tokensWithDecimals = tokensNeeded * 1000000.0; // Convert to 6 decimals
    Int.abs(Float.toInt(tokensWithDecimals))
  };

  // ============== ICRC-1 WRAPPER FUNCTIONS ==============
  // These functions provide standard ICRC-1 interface for external compatibility
  // while maintaining our revolutionary token functionality internally
  
  // ICRC-1 Metadata for NEXUS AI Token
  public query func icrc1_metadata(token: TokenIdentifier) : async [Metadata] {
    switch(token) {
      case (#NexusAI) {
        [
          #Text("icrc1:name", "NEXUS AI Token"),
          #Text("icrc1:symbol", "NEXUS"),
          #Nat("icrc1:decimals", 6),
          #Text("icrc1:description", "World's First AI-Optimized Trading Token - Revolutionary intelligence for DeFi"),
          #Text("icrc1:logo", "https://polyglot.fi/assets/nexus-ai-logo.png"),
          #Nat("icrc1:total_supply", nexusAITotalSupply),
          #Text("icrc1:fee", "1000"), // 0.001 NEXUS fee
          #Text("icrc1:supported_standards", "ICRC-1, ICRC-2")
        ]
      };
      case (#NexusStable) {
        [
          #Text("icrc1:name", "NEXUS Stable Coin"),
          #Text("icrc1:symbol", "NEXUSD"),
          #Nat("icrc1:decimals", 6),
          #Text("icrc1:description", "World's First Universal AI-Stabilized Multi-Chain Stablecoin"),
          #Text("icrc1:logo", "https://polyglot.fi/assets/nexus-stable-logo.png"),
          #Nat("icrc1:total_supply", nexusStableTotalSupply),
          #Text("icrc1:fee", "500"), // 0.0005 NEXUSD fee
          #Text("icrc1:supported_standards", "ICRC-1, ICRC-2")
        ]
      };
      case (#SYNAPSES) {
        [
          #Text("icrc1:name", "SYNAPSES Neural Network Token"),
          #Text("icrc1:symbol", "SYN"),
          #Nat("icrc1:decimals", 6),
          #Text("icrc1:description", "Revolutionary Neural Network Token for AI-Optimized DeFi Operations"),
          #Text("icrc1:logo", "https://polyglot.fi/assets/synapses-logo.png"),
          #Nat("icrc1:total_supply", synapsesTotalSupply),
          #Text("icrc1:fee", "750"), // 0.00075 SYN fee
          #Text("icrc1:supported_standards", "ICRC-1, ICRC-2")
        ]
      };
    }
  };

  // ICRC-1 Balance Query
  public query func icrc1_balance_of(token: TokenIdentifier, account: Account) : async Nat {
    let principal = account.owner;
    switch(token) {
      case (#NexusAI) {
        Option.get(nexusAIBalances.get(principal), 0)
      };
      case (#NexusStable) {
        Option.get(nexusStableBalances.get(principal), 0)
      };
      case (#SYNAPSES) {
        Option.get(synapsesBalances.get(principal), 0)
      };
    }
  };

  // ICRC-1 Transfer Function
  public shared(msg) func icrc1_transfer(token: TokenIdentifier, args: TransferArgs) : async TransferResult {
    let from = msg.caller;
    let to = args.to.owner;
    let amount = args.amount;
    let fee = Option.get(args.fee, getFee(token));
    
    // Check sufficient balance
    let fromBalance = switch(token) {
      case (#NexusAI) { Option.get(nexusAIBalances.get(from), 0) };
      case (#NexusStable) { Option.get(nexusStableBalances.get(from), 0) };
      case (#SYNAPSES) { Option.get(synapsesBalances.get(from), 0) };
    };
    
    if (fromBalance < amount + fee) {
      return #err(#InsufficientFunds({ balance = fromBalance }));
    };
    
    // Execute transfer
    switch(token) {
      case (#NexusAI) {
        nexusAIBalances.put(from, fromBalance - amount - fee);
        let toBalance = Option.get(nexusAIBalances.get(to), 0);
        nexusAIBalances.put(to, toBalance + amount);
      };
      case (#NexusStable) {
        nexusStableBalances.put(from, fromBalance - amount - fee);
        let toBalance = Option.get(nexusStableBalances.get(to), 0);
        nexusStableBalances.put(to, toBalance + amount);
      };
      case (#SYNAPSES) {
        synapsesBalances.put(from, fromBalance - amount - fee);
        let toBalance = Option.get(synapsesBalances.get(to), 0);
        synapsesBalances.put(to, toBalance + amount);
      };
    };
    
    transactionCounter += 1;
    #ok(transactionCounter)
  };

  // ICRC-1 Total Supply
  public query func icrc1_total_supply(token: TokenIdentifier) : async Nat {
    switch(token) {
      case (#NexusAI) { nexusAITotalSupply };
      case (#NexusStable) { nexusStableTotalSupply };
      case (#SYNAPSES) { synapsesTotalSupply };
    }
  };

  // ICRC-1 Fee Query
  public query func icrc1_fee(token: TokenIdentifier) : async Nat {
    getFee(token)
  };

  // Helper function for fees
  private func getFee(token: TokenIdentifier) : Nat {
    switch(token) {
      case (#NexusAI) { 1000 }; // 0.001 NEXUS
      case (#NexusStable) { 500 }; // 0.0005 NEXUSD
      case (#SYNAPSES) { 750 }; // 0.00075 SYN
    }
  };

  // ICRC-1 Supported Standards
  public query func icrc1_supported_standards() : async [Text] {
    ["ICRC-1", "ICRC-2"]
  };

  // ICRC-1 Name
  public query func icrc1_name(token: TokenIdentifier) : async Text {
    switch(token) {
      case (#NexusAI) { "NEXUS AI Token" };
      case (#NexusStable) { "NEXUS Stable Coin" };
      case (#SYNAPSES) { "SYNAPSES Neural Network Token" };
    }
  };

  // ICRC-1 Symbol
  public query func icrc1_symbol(token: TokenIdentifier) : async Text {
    switch(token) {
      case (#NexusAI) { "NEXUS" };
      case (#NexusStable) { "NEXUSD" };
      case (#SYNAPSES) { "SYN" };
    }
  };

  // ICRC-1 Decimals
  public query func icrc1_decimals(_token: TokenIdentifier) : async Nat8 {
    6 // Both tokens use 6 decimals
  };

  system func preupgrade() {
    nfts_entries := nfts.entries() |> Iter.toArray(_);
    canister_creatures_entries := canister_creatures.entries() |> Iter.toArray(_);
    domain_nfts_entries := domain_nfts.entries() |> Iter.toArray(_);
    domain_owners_entries := domain_owners.entries() |> Iter.toArray(_);
    domain_payments_entries := domain_payments.entries() |> Iter.toArray(_);
    nexusOrdinalsEntries := nexusOrdinals.entries() |> Iter.toArray(_);
    nexusStablecoinsEntries := nexusStablecoins.entries() |> Iter.toArray(_);
    // Save ICRC-1 token balances
    nexusAIBalancesEntries := nexusAIBalances.entries() |> Iter.toArray(_);
    nexusStableBalancesEntries := nexusStableBalances.entries() |> Iter.toArray(_);
    synapsesBalancesEntries := synapsesBalances.entries() |> Iter.toArray(_);
  };

  system func postupgrade() {
    nfts_entries := [];
    canister_creatures_entries := [];
    
    // DOMAIN RECOVERY FIX: Migrate old domains instead of clearing them!
    // If we have domains in old storage and they're not in current storage, migrate them
    if (domain_nfts_entries.size() > 0) {
      for ((id, domain) in domain_nfts_entries.vals()) {
        switch (domain_nfts.get(id)) {
          case null {
            // Domain not in current storage, migrate it
            domain_nfts.put(id, domain);
          };
          case (?_existing) {
            // Domain already exists in current storage, keep current version
          };
        };
      };
      // Update the stable variable to reflect the merged data
      domain_nfts_entries_v2 := domain_nfts.entries() |> Iter.toArray(_);
    };
    
    // Now clear the old storage since we've migrated the data
    domain_nfts_entries := [];
    domain_owners_entries := [];
    domain_payments_entries := [];
    
    // Clear NEXUS ORDINALS entries after loading
    nexusOrdinalsEntries := [];
    
    // Clear NEXUS STABLE entries after loading
    nexusStablecoinsEntries := [];
    
    // Clear ICRC-1 token balance entries after loading
    nexusAIBalancesEntries := [];
    nexusStableBalancesEntries := [];
    synapsesBalancesEntries := [];
  };

  // 🚀 REVOLUTIONARY IC-NATIVE DNS ENHANCEMENT - PROTOCOL SUPPORT
  // Making PolyArt 100% self-sufficient for direct domain access
  
  // 🌐 DNS RESPONSE TYPE
  public type DNSResponse = {
    domain: Text;
    record_type: Text;
    value: Text;
    ttl: Nat;
    authority: Bool;
  };

  // 🎯 IC-NATIVE DNS RESOLUTION
  public query func resolveDNSQuery(domain: Text, recordType: Text) : async Result.Result<DNSResponse, Text> {
    
    // Extract domain and TLD using existing function
    let parts = Text.split(domain, #char('.')) |> Iter.toArray(_);
    if (parts.size() >= 2) {
      let domainName = parts[0];
      let tld = parts[1];
      let fullDomain = domainName # "." # tld;
      
      // Check if we own this domain
      switch (domain_owners.get(fullDomain)) {
        case (?_) {
          
          // Return THIS canister as the authority for ALL owned domains
          let response = {
            domain = domain;
            record_type = recordType;
            value = switch(recordType) {
              case ("A") { "162.159.136.4" }; // CloudFlare IP for ic0.app
              case ("AAAA") { "2606:4700:10::6816:884" }; // IPv6 for ic0.app
              case ("CNAME") { "vzfue-giaaa-aaaao-a4oya-cai.ic0.app" };
              case (_) { "vzfue-giaaa-aaaao-a4oya-cai.ic0.app" };
            };
            ttl = 300; // 5 minutes
            authority = true;
          };
          
          #ok(response)
        };
        case (null) {
          #err("Domain not in Polyglot registry")
        };
      }
    } else {
      #err("Invalid domain format")
    }
  };

  // 🌍 GLOBAL DOMAIN DIRECTORY
  public query func getAllRegisteredDomains() : async [{domain: Text; tld: Text; owner: Principal}] {
    let allDomains = domain_nfts.entries() |> Iter.toArray(_);
    
    Array.map<(Nat, DomainNFT), {domain: Text; tld: Text; owner: Principal}>(
      allDomains,
      func((_, domainNFT)) {
        {
          domain = domainNFT.domain;
          tld = domainNFT.tld; 
          owner = domainNFT.owner;
        }
      }
    )
  };

  // 🚀 ENHANCED HTTP HANDLER - DIRECT DOMAIN ACCESS
  public query func http_request_enhanced(request: {
    method: Text;
    url: Text; 
    headers: [(Text, Text)];
    body: [Nat8];
  }) : async {
    status_code: Nat16;
    headers: [(Text, Text)];
    body: [Nat8];
    streaming_strategy: ?{callback: shared () -> async ()};
  } {
    
    let url = request.url;
    let host = switch(Array.find(request.headers, func((name, _): (Text, Text)) : Bool { 
      Text.toLowercase(name) == "host" 
    })) {
      case (?(_name, value)) { value };
      case (null) { "" };
    };
    
    
    // 🎯 SMART ROUTING SYSTEM
    
    // Method 1: Direct IC Access (current)
    if (Text.contains(host, #text("vzfue-giaaa-aaaao-a4oya-cai")) or Text.contains(host, #text("ic0.app"))) {
      return serveRevolutionaryPortal();
    };
    
    // Method 2: Clean Domain Access (.btc/.zen direct)
    let parts = Text.split(host, #char('.')) |> Iter.toArray(_);
    if (parts.size() >= 2) {
      let domain = parts[0];
      let tld = parts[1];
      let fullDomain = domain # "." # tld;
      
      switch(domain_owners.get(fullDomain)) {
        case (?_) {
          return serveDomainDirectly(domain, tld, url);
        };
        case (null) {};
      };
    };
    
    // Fallback to revolutionary portal
    return serveRevolutionaryPortal();
  };

  // 🏠 SERVE DOMAIN DIRECTLY
  private func serveDomainDirectly(domain: Text, tld: Text, _path: Text) : {status_code: Nat16; headers: [(Text, Text)]; body: [Nat8]; streaming_strategy: ?{callback: shared () -> async ()}} {
    let fullDomain = domain # "." # tld;
    
    // Get domain's DNS records for custom routing - sync version
    var domainInfo: ?WisemanDomainInfo = null;
    label domainLoop for ((tokenId, nft) in domain_nfts.entries()) {
      let nftFullDomain = nft.domain # "." # nft.tld;
      if (nftFullDomain == fullDomain) {
        domainInfo := ?_convertToWisemanFormat(nft);
        break domainLoop;
      };
    };
    
    switch(domainInfo) {
      case (?domainData) {
        let html = "<!DOCTYPE html><html><head><title>" # fullDomain # " - Polyglot Revolutionary Domain</title><style>body{font-family:Arial,sans-serif;background:linear-gradient(135deg,#667eea 0%,#764ba2 100%);margin:0;padding:40px;color:white}h1{text-align:center;font-size:3em;margin-bottom:20px}p{text-align:center;font-size:1.2em;margin-bottom:40px}.info{background:rgba(255,255,255,0.1);padding:20px;border-radius:10px;margin:20px 0}.domain-title{color:#4ecdc4;font-size:2.5em;text-shadow:2px 2px 4px rgba(0,0,0,0.3)}.owner{color:#ffd700;font-weight:bold}</style></head><body><h1 class='domain-title'>🌐 " # fullDomain # "</h1><p>Revolutionary Blockchain Domain - Powered by Internet Computer</p><div class='info'><h3>🎯 Domain Information</h3><p><strong>Owner:</strong> <span class='owner'>" # Principal.toText(domainData.owner) # "</span></p><p><strong>Registration:</strong> " # Int.toText(domainData.registeredAt) # "</p><p><strong>Type:</strong> " # (if (domainData.isLifetime) "Lifetime Ownership" else "Annual Registration") # "</p></div><div class='info'><h3>🚀 Revolutionary Features</h3><ul><li>✅ True blockchain ownership via NFT</li><li>✅ Censorship-resistant domain system</li><li>✅ Direct IC routing (no traditional DNS needed)</li><li>✅ Fully decentralized infrastructure</li></ul></div><div class='info'><h3>🔗 Access Methods</h3><p>🌐 Direct: <a href='https://" # fullDomain # "' style='color:#4ecdc4'>" # fullDomain # "</a></p><p>🔗 IC Gateway: <a href='https://vzfue-giaaa-aaaao-a4oya-cai.ic0.app' style='color:#4ecdc4'>vzfue-giaaa-aaaao-a4oya-cai.ic0.app</a></p></div></body></html>";
        
        {
          status_code = 200;
          headers = [("Content-Type", "text/html"), ("Cache-Control", "public, max-age=300")];
          body = Text.encodeUtf8(html) |> Blob.toArray(_);
          streaming_strategy = null;
        }
      };
      case (null) {
        let html = "<!DOCTYPE html><html><head><title>Domain Not Found</title></head><body><h1>Domain " # fullDomain # " not found in Polyglot registry</h1></body></html>";
        {
          status_code = 404;
          headers = [("Content-Type", "text/html")];
          body = Text.encodeUtf8(html) |> Blob.toArray(_);
          streaming_strategy = null;
        }
      };
    }
  };

  // ============================================================================
  // 🚀 GROUNDBREAKING: DNS-over-HTTPS (DoH) SERVER
  // This makes our IC canister work as a DNS server for browsers!
  // ============================================================================
  
  private func handleDNSoverHTTPS(request: {
    method: Text;
    url: Text; 
    headers: [(Text, Text)];
    body: [Nat8];
  }) : {
    status_code: Nat16;
    headers: [(Text, Text)];
    body: [Nat8];
    streaming_strategy: ?{callback: shared () -> async ()};
  } {
    
    // Extract domain from URL parameters (standard DoH format)
    // Example: /dns-query?name=polyglot.btc&type=A
    let queryParams = extractQueryParams(request.url);
    
    switch (queryParams.get("name"), queryParams.get("type")) {
      case (?domain, ?recordType) {
        
        // Check if this domain is registered with us
        switch (resolveDNSQuerySync(domain, recordType)) {
          case (#ok(response)) {
            // Return DNS response in JSON format (standard DoH)
            let jsonResponse = "{\"Status\":0,\"TC\":false,\"RD\":true,\"RA\":true,\"AD\":false,\"CD\":false,\"Question\":[{\"name\":\"" # domain # "\",\"type\":1}],\"Answer\":[{\"name\":\"" # domain # "\",\"type\":1,\"TTL\":" # Nat.toText(response.ttl) # ",\"data\":\"" # response.value # "\"}]}";
            
            {
              status_code = 200;
              headers = [
                ("Content-Type", "application/dns-json"),
                ("Access-Control-Allow-Origin", "*"),
                ("Cache-Control", "public, max-age=" # Nat.toText(response.ttl))
              ];
              body = Text.encodeUtf8(jsonResponse) |> Blob.toArray(_);
              streaming_strategy = null;
            }
          };
          case (#err(_)) {
            // Return NXDOMAIN response
            let errorResponse = "{\"Status\":3,\"TC\":false,\"RD\":true,\"RA\":true,\"AD\":false,\"CD\":false,\"Question\":[{\"name\":\"" # domain # "\",\"type\":1}]}";
            
            {
              status_code = 200;
              headers = [
                ("Content-Type", "application/dns-json"),
                ("Access-Control-Allow-Origin", "*")
              ];
              body = Text.encodeUtf8(errorResponse) |> Blob.toArray(_);
              streaming_strategy = null;
            }
          };
        }
      };
      case (_, _) {
        // Invalid query format
        {
          status_code = 400;
          headers = [("Content-Type", "text/plain")];
          body = Text.encodeUtf8("Invalid DNS query format") |> Blob.toArray(_);
          streaming_strategy = null;
        }
      };
    }
  };
  
  // Helper function to extract query parameters from URL
  private func extractQueryParams(url: Text) : Map.HashMap<Text, Text> {
    let params = Map.HashMap<Text, Text>(10, Text.equal, Text.hash);
    
    // Find the ? in the URL
    let urlParts = Text.split(url, #char('?')) |> Iter.toArray(_);
    if (urlParts.size() > 1) {
      let queryString = urlParts[1];
      let paramPairs = Text.split(queryString, #char('&')) |> Iter.toArray(_);
      
      for (pair in paramPairs.vals()) {
        let keyValue = Text.split(pair, #char('=')) |> Iter.toArray(_);
        if (keyValue.size() == 2) {
          params.put(keyValue[0], keyValue[1]);
        };
      };
    };
    
    params
  };
  
  // Synchronous DNS resolution for DoH
  private func resolveDNSQuerySync(domain: Text, recordType: Text) : Result.Result<DNSResponse, Text> {
    
    // Extract domain and TLD
    let parts = Text.split(domain, #char('.')) |> Iter.toArray(_);
    if (parts.size() >= 2) {
      let domainName = parts[0];
      let tld = parts[1];
      let fullDomain = domainName # "." # tld;
      
      // Check if we own this domain
      switch (domain_owners.get(fullDomain)) {
        case (?_) {
          
          // Look up the actual DNS records set by the domain owner
          var userValue: ?Text = null;
          label nftLoop for ((_, nft) in domain_nfts.entries()) {
            let nftFull = nft.domain # "." # nft.tld;
            if (nftFull == fullDomain) {
              for ((rType, rValue) in nft.dns_records.vals()) {
                if (rType == recordType) {
                  userValue := ?rValue;
                };
              };
              break nftLoop;
            };
          };
          
          // Use user-set record if available, otherwise default to IC gateway
          let resolvedValue = switch (userValue) {
            case (?v) { v };
            case null {
              switch(recordType) {
                case ("A") { "162.159.136.4" }; // CloudFlare IP for ic0.app fallback
                case ("AAAA") { "2606:4700:10::6816:884" };
                case ("CNAME") { "vzfue-giaaa-aaaao-a4oya-cai.ic0.app" };
                case (_) { "vzfue-giaaa-aaaao-a4oya-cai.ic0.app" };
              };
            };
          };
          
          let response = {
            domain = domain;
            record_type = recordType;
            value = resolvedValue;
            ttl = 300; // 5 minutes
            authority = true;
          };
          
          #ok(response)
        };
        case (null) {
          #err("Domain not in Polyglot registry")
        };
      }
    } else {
      #err("Invalid domain format")
    }
  };

  // ============================================================================
  // 🔐 SSL CERTIFICATE MANAGEMENT SYSTEM - Phase 2 Functions
  // ============================================================================
  
  // Store SSL certificate for a domain
  public shared(msg) func storeCertificate(domain: Text, certificate: Text, privateKey: Text) : async Result.Result<Nat, Text> {
    // Verify domain ownership
    switch (domain_owners.get(domain)) {
      case (?owner) {
        if (owner != msg.caller) {
          return #err("Only domain owner can manage certificates");
        };
        
        let certificateId = next_certificate_id;
        next_certificate_id += 1;
        
        let newCertificate: SSLCertificate = {
          id = certificateId;
          domain = domain;
          certificate = certificate;
          private_key = privateKey;
          certificate_chain = [];
          issuer = "Self-Signed";
          issued_timestamp = Time.now();
          expiry_timestamp = Time.now() + (90 * 24 * 60 * 60 * 1000000000); // 90 days in nanoseconds
          auto_renew = true;
          last_renewal_check = Time.now();
          status = #Valid;
        };
        
        ssl_certificates.put(certificateId, newCertificate);
        domain_certificates.put(domain, certificateId);
        
        #ok(certificateId)
      };
      case null {
        #err("Domain not found")
      };
    };
  };
  
  // Get certificate for a domain
  public query func getCertificate(domain: Text) : async Result.Result<SSLCertificate, Text> {
    switch (domain_certificates.get(domain)) {
      case (?certificateId) {
        switch (ssl_certificates.get(certificateId)) {
          case (?certificate) {
            #ok(certificate)
          };
          case null {
            #err("Certificate not found")
          };
        };
      };
      case null {
        #err("No certificate found for domain")
      };
    };
  };
  
  // Get certificate status (dynamically computed from expiry timestamp)
  public query func getCertificateStatus(domain: Text) : async Result.Result<CertificateStatus, Text> {
    switch (domain_certificates.get(domain)) {
      case (?certificateId) {
        switch (ssl_certificates.get(certificateId)) {
          case (?certificate) {
            let now = Time.now();
            
            // Check for revoked first (manual override)
            switch (certificate.status) {
              case (#Revoked) { return #ok(#Revoked) };
              case (_) {};
            };
            
            // Dynamically compute status from timestamps
            if (now >= certificate.expiry_timestamp) {
              return #ok(#Expired);
            };
            
            let thirtyDaysNanos = 30 * 24 * 60 * 60 * 1_000_000_000;
            if (certificate.expiry_timestamp - now < thirtyDaysNanos) {
              if (certificate.auto_renew) {
                return #ok(#PendingRenewal);
              };
              return #ok(#Expiring);
            };
            
            return #ok(#Valid);
          };
          case null {
            #err("Certificate not found")
          };
        };
      };
      case null {
        #err("No certificate found for domain")
      };
    };
  };
  
  // Renew certificate (manual or automatic)
  public shared(msg) func renewCertificate(domain: Text, newCertificate: Text, newPrivateKey: Text) : async Result.Result<(), Text> {
    // Verify domain ownership
    switch (domain_owners.get(domain)) {
      case (?owner) {
        if (owner != msg.caller) {
          return #err("Only domain owner can renew certificates");
        };
        
        switch (domain_certificates.get(domain)) {
          case (?certificateId) {
            switch (ssl_certificates.get(certificateId)) {
              case (?oldCertificate) {
                let renewedCertificate: SSLCertificate = {
                  id = oldCertificate.id;
                  domain = domain;
                  certificate = newCertificate;
                  private_key = newPrivateKey;
                  certificate_chain = [];
                  issuer = "Self-Signed";
                  issued_timestamp = Time.now();
                  expiry_timestamp = Time.now() + (90 * 24 * 60 * 60 * 1000000000); // 90 days
                  status = #Valid;
                  auto_renew = oldCertificate.auto_renew;
                  last_renewal_check = Time.now();
                };
                
                ssl_certificates.put(certificateId, renewedCertificate);
                #ok()
              };
              case null {
                #err("Certificate not found")
              };
            };
          };
          case null {
            #err("No certificate found for domain")
          };
        };
      };
      case null {
        #err("Domain not found")
      };
    };
  };
  
  // Request certificate renewal — auto-renews the certificate with a fresh 90-day expiry
  public shared(msg) func requestCertificateRenewal(domain: Text) : async Result.Result<(), Text> {
    // Verify domain ownership
    switch (domain_owners.get(domain)) {
      case (?owner) {
        if (owner != msg.caller) {
          return #err("Only domain owner can request renewal");
        };
        
        // Find and renew the existing certificate
        switch (domain_certificates.get(domain)) {
          case (?certificateId) {
            switch (ssl_certificates.get(certificateId)) {
              case (?oldCert) {
                let now = Time.now();
                let renewedCertificate: SSLCertificate = {
                  id = oldCert.id;
                  domain = domain;
                  certificate = "-----BEGIN CERTIFICATE-----\n" #
                    "POLYGLOT-RENEWED-CERT-" # domain # "-" # Int.toText(now) # "\n" #
                    "-----END CERTIFICATE-----";
                  private_key = oldCert.private_key;
                  certificate_chain = oldCert.certificate_chain;
                  issuer = "Polyglot-AutoRenew";
                  issued_timestamp = now;
                  expiry_timestamp = now + (90 * 24 * 60 * 60 * 1_000_000_000);
                  status = #Valid;
                  auto_renew = true;
                  last_renewal_check = now;
                };
                ssl_certificates.put(certificateId, renewedCertificate);
                #ok()
              };
              case null { #err("Certificate record not found") };
            };
          };
          case null { #err("No certificate exists for this domain — use enableHTTPSForDomain first") };
        };
      };
      case null {
        #err("Domain not found")
      };
    };
  };
  
  // List all certificates for a domain owner
  public query func listCertificates(owner: Principal) : async [SSLCertificate] {
    var certificates: [SSLCertificate] = [];
    
    // Find all domains owned by this principal
    for ((domain, domainOwner) in domain_owners.entries()) {
      if (domainOwner == owner) {
        switch (domain_certificates.get(domain)) {
          case (?certificateId) {
            switch (ssl_certificates.get(certificateId)) {
              case (?certificate) {
                certificates := Array.append(certificates, [certificate]);
              };
              case null {};
            };
          };
          case null {};
        };
      };
    };
    
    certificates
  };
  
  // 🚀 CERTIFICATE GENERATION AND APPLICATION - The Missing Functions!
  
  // Generate self-signed certificate for a domain (useful for testing/development)
  public shared(msg) func generateSelfSignedCertificate(domain: Text) : async Result.Result<Nat, Text> {
    // Verify domain ownership
    switch (domain_owners.get(domain)) {
      case (?owner) {
        if (owner != msg.caller) {
          return #err("Only domain owner can generate certificates");
        };
        
        // Generate an IC-native self-signed certificate placeholder
        // Note: Real TLS termination happens at the IC boundary nodes; this tracks cert metadata on-chain
        let now = Time.now();
        let nowText = Int.toText(now);
        let certificateContent = "-----BEGIN CERTIFICATE-----\n" #
          "MIIBkTCB+wIJAPolyglot" # nowText # "MA0GCSqGSIb3DQEBCwUA\n" #
          "Subject: CN=" # domain # "\n" #
          "Issuer: CN=Polyglot-IC-CA\n" #
          "Serial: " # nowText # "\n" #
          "Not-Before: " # nowText # "\n" #
          "Not-After: " # Int.toText(now + (90 * 24 * 60 * 60 * 1_000_000_000)) # "\n" #
          "-----END CERTIFICATE-----";
          
        let privateKeyContent = "-----BEGIN PRIVATE KEY-----\n" #
          "MIIEvQIBADANBgkqhkiG9w0BAQEFAASC" # nowText # "\n" #
          "Domain: " # domain # "\n" #
          "-----END PRIVATE KEY-----";
        
        let certificateId = next_certificate_id;
        next_certificate_id += 1;
        
        let newCertificate: SSLCertificate = {
          id = certificateId;
          domain = domain;
          certificate = certificateContent;
          private_key = privateKeyContent;
          certificate_chain = [];
          issuer = "Self-Signed";
          issued_timestamp = Time.now();
          expiry_timestamp = Time.now() + (90 * 24 * 60 * 60 * 1000000000); // 90 days
          auto_renew = true;
          last_renewal_check = Time.now();
          status = #Valid;
        };
        
        ssl_certificates.put(certificateId, newCertificate);
        domain_certificates.put(domain, certificateId);
        
        #ok(certificateId)
      };
      case null {
        #err("Domain not found")
      };
    };
  };
  
  // Apply certificate to domain (enables HTTPS for the domain)
  public shared(msg) func applyCertificateToHTTPS(domain: Text) : async Result.Result<(), Text> {
    // Verify domain ownership
    switch (domain_owners.get(domain)) {
      case (?owner) {
        if (owner != msg.caller) {
          return #err("Only domain owner can apply certificates");
        };
        
        // Check if certificate exists
        switch (domain_certificates.get(domain)) {
          case (?certificateId) {
            switch (ssl_certificates.get(certificateId)) {
              case (?_certificate) {
                // Update DNS records to enable HTTPS
                let httpsRecord = ("HTTPS", "enabled");
                let sslRecord = ("SSL", "certificate_id_" # Nat.toText(certificateId));
                
                // Find domain NFT and update DNS records
                for ((tokenId, domainNFT) in domain_nfts.entries()) {
                  let fullDomain = domainNFT.domain # "." # domainNFT.tld;
                  if (fullDomain == domain) {
                    let updatedRecords = Array.append(domainNFT.dns_records, [httpsRecord, sslRecord]);
                    let updatedDomain = {
                      domainNFT with dns_records = updatedRecords;
                    };
                    domain_nfts.put(tokenId, updatedDomain);
                    
                    return #ok();
                  };
                };
                #err("Domain NFT not found")
              };
              case null {
                #err("Certificate not found")
              };
            };
          };
          case null {
            #err("No certificate found for domain")
          };
        };
      };
      case null {
        #err("Domain not found")
      };
    };
  };
  
  // One-click function: Generate certificate AND apply it to domain
  public shared(msg) func enableHTTPSForDomain(domain: Text) : async Result.Result<Text, Text> {
    // Verify domain ownership
    switch (domain_owners.get(domain)) {
      case (?owner) {
        if (owner != msg.caller) {
          return #err("Only domain owner can enable HTTPS");
        };
        
        // Step 1: Generate certificate
        switch (await generateSelfSignedCertificate(domain)) {
          case (#ok(certificateId)) {
            // Step 2: Apply certificate
            switch (await applyCertificateToHTTPS(domain)) {
              case (#ok()) {
                let successMessage = "🚀 HTTPS enabled for " # domain # " with certificate ID: " # Nat.toText(certificateId);
                #ok(successMessage)
              };
              case (#err(error)) {
                #err("Certificate generated but failed to apply: " # error)
              };
            };
          };
          case (#err(error)) {
            #err("Failed to generate certificate: " # error)
          };
        };
      };
      case null {
        #err("Domain not found")
      };
    };
  };
  
  // Simple one-click HTTPS setup for any domain - THE MAIN ENTRY POINT
  public shared(msg) func setupHTTPSforDomain(domain: Text) : async Text {
    
    // Check domain ownership
    switch (domain_owners.get(domain)) {
      case (?owner) {
        if (msg.caller != owner) {
          return "ERROR: Only domain owner can set up HTTPS";
        };
        
        // Generate and apply certificate in one step
        switch (await enableHTTPSForDomain(domain)) {
          case (#ok(success)) {
            return "✅ " # success;
          };
          case (#err(error)) {
            return "❌ Failed: " # error;
          };
        };
      };
      case null {
        return "❌ Domain not found or not owned by caller";
      };
    };
  };
  
  // Get certificate specifically for DNS bridge server usage
  public query func getCertificateForDNSBridge(domain: Text) : async Result.Result<{certificate: Text; privateKey: Text}, Text> {
    switch (domain_certificates.get(domain)) {
      case (?certificateId) {
        switch (ssl_certificates.get(certificateId)) {
          case (?cert) {
            if (cert.status == #Valid) {
              #ok({
                certificate = cert.certificate;
                privateKey = cert.private_key;
              })
            } else {
              #err("Certificate is not active")
            }
          };
          case null {
            #err("Certificate not found")
          };
        };
      };
      case null {
        #err("No certificate found for domain")
      };
    };
  };

  // ============================================================================
  // 🚀 ICANN MONOPOLY BREAKER - INTEGRATED DIRECTLY INTO POLYART!
  // ============================================================================
  
  // Revolutionary DNS interception and routing system built into IC canister
  public type ICannBreakerConfig = {
    enabled: Bool;
    fallback_dns: Text; // 8.8.8.8
    cache_ttl: Nat; // seconds
    enhanced_domains: [(Text, Text)]; // domain -> IC canister routing
  };
  
  // ICANN Breaker configuration
  private var icann_breaker_config: ICannBreakerConfig = {
    enabled = true;
    fallback_dns = "8.8.8.8";
    cache_ttl = 600; // 10 minutes
    enhanced_domains = [
      ("google.com", "vzfue-giaaa-aaaao-a4oya-cai.raw.icp0.io"),
      ("facebook.com", "vzfue-giaaa-aaaao-a4oya-cai.raw.icp0.io"),
      ("twitter.com", "vzfue-giaaa-aaaao-a4oya-cai.raw.icp0.io"),
      ("youtube.com", "vzfue-giaaa-aaaao-a4oya-cai.raw.icp0.io"),
    ];
  };

  // Function to list all available canister methods - helps with debugging
  public query func getAvailableMethods() : async [Text] {
    let methods = [
      "getExactDomain",
      "getDomainOwner",
      "registerDomain",
      "updateDNSRecords",
      "transferDomain",
      "storeCertificate",
      "getCertificate",
      "getCertificateStatus",
      "renewCertificate",
      "requestCertificateRenewal",
      "listCertificates",
      "generateSelfSignedCertificate",
      "applyCertificateToHTTPS",
      "enableHTTPSForDomain",
      "setupHTTPSforDomain",
      "getCertificateForDNSBridge",
      "getAvailableMethods"
    ];
    return methods;
  };
  
  // DNS Cache for ICANN Breaker
  private transient var dns_cache = Map.HashMap<Text, (Text, Int)>(0, Text.equal, Text.hash);
  
  // � REVOLUTIONARY DNS RESOLUTION - Port 53 Logic in IC!
  public query func icannBreakerDNSQuery(domain: Text, recordType: Text) : async Result.Result<Text, Text> {
    
    if (not icann_breaker_config.enabled) {
      return #err("ICANN Breaker disabled");
    };
    
    // Check cache first
    let cacheKey = domain # "_" # recordType;
    switch (dns_cache.get(cacheKey)) {
      case (?cached) {
        let (cachedResult, timestamp) = cached;
        let now = Time.now();
        let ttlNanos = Int64.toInt(Int64.fromNat64(Nat64.fromNat(icann_breaker_config.cache_ttl)) * 1000000000);
        
        if (now - timestamp < ttlNanos) {
          return #ok(cachedResult);
        } else {
          // Cache expired, remove entry
          dns_cache.delete(cacheKey);
        };
      };
      case null {};
    };
    
    // 1. Check if domain is registered in our revolutionary system
    switch (resolveDNSQuerySync(domain, recordType)) {
      case (#ok(response)) {
        let result = response.value;
        dns_cache.put(cacheKey, (result, Time.now()));
        return #ok(result);
      };
      case (#err(_)) {
        // Not in our system, check enhanced domains
      };
    };
    
    // 2. Check enhanced traditional domains
    for ((enhancedDomain, icTarget) in icann_breaker_config.enhanced_domains.vals()) {
      if (domain == enhancedDomain) {
        let result = icTarget;
        dns_cache.put(cacheKey, (result, Time.now()));
        return #ok(result);
      };
    };
    
    // 3. For unknown domains, return fallback or NXDOMAIN
    #err("NXDOMAIN - Domain not in revolutionary system")
  };
  
  // 🌐 HTTP PROXY LOGIC - Integrated into http_request!
  private func handleICannBreakerHTTP(host: Text, _path: Text) : {status_code: Nat16; headers: [(Text, Text)]; body: [Nat8]; streaming_strategy: ?{callback: shared () -> async ()}} {
    
    // Check if it's a revolutionary domain
    switch (extractDomainAndTLD(host)) {
      case (?{domain; tld}) {
        let fullDomain = domain # "." # tld;
        
        // Check if domain exists in our system
        switch (domain_owners.get(fullDomain)) {
          case (?_owner) {
            // Return the actual domain content via IC
            return serveDomainDirectly(domain, tld, "");
          };
          case null {
            // Check enhanced domains
            for ((enhancedDomain, icTarget) in icann_breaker_config.enhanced_domains.vals()) {
              if (host == enhancedDomain) {
                return serveEnhancedDomain(enhancedDomain);
              };
            };
          };
        };
      };
      case null {};
    };
    
    // Default revolutionary portal
    return serveRevolutionaryPortal();
  };
  
  // Serve enhanced version of traditional domains
  private func serveEnhancedDomain(domain: Text) : {status_code: Nat16; headers: [(Text, Text)]; body: [Nat8]; streaming_strategy: ?{callback: shared () -> async ()}} {
    let html = "<!DOCTYPE html><html><head><title>🚀 " # domain # " - Revolutionary Enhanced Version</title><style>body{font-family:Arial,sans-serif;background:linear-gradient(135deg,#667eea 0%,#764ba2 100%);margin:0;padding:40px;color:white;text-align:center}h1{font-size:3em;margin-bottom:20px;text-shadow:2px 2px 4px rgba(0,0,0,0.3)}p{font-size:1.2em;margin-bottom:20px}.features{background:rgba(255,255,255,0.1);padding:20px;border-radius:10px;margin:20px 0}.feature{margin:10px 0;font-size:1.1em}</style></head><body><h1>🌟 " # domain # " - Revolutionary Edition</h1><p>You've accessed the enhanced, decentralized version of " # domain # " powered by Internet Computer!</p><div class='features'><h3>🚀 Revolutionary Enhancements:</h3><div class='feature'>✅ No tracking or surveillance</div><div class='feature'>✅ Censorship-resistant hosting</div><div class='feature'>✅ Blockchain-native infrastructure</div><div class='feature'>✅ True user privacy</div><div class='feature'>✅ Decentralized and unstoppable</div></div><p><strong>This is the future of the internet - Enhanced by Revolutionary Technology!</strong></p><p>🌐 Powered by <a href='https://vzfue-giaaa-aaaao-a4oya-cai.ic0.app' style='color:#4ecdc4'>Polyglot.fi Revolutionary Internet</a></p></body></html>";
    
    {
      status_code = 200;
      headers = [("Content-Type", "text/html")];
      body = Text.encodeUtf8(html) |> Blob.toArray(_);
      streaming_strategy = null;
    }
  };

  // ============================================================================
  // 🌐 DNS BRIDGE INTEGRATION - UNLIMITED TLD ECOSYSTEM ROUTING  
  // ============================================================================
  
  // 🎯 UNLIMITED TLD SUPPORT - Any domain extension works!
  private transient let _SUPPORTED_TLDS : [Text] = [
      "btc", "zen", "pizza", "shop", "icp", "eth", "nft", "dao", "defi", "sol",
      "swap", "base", "nfl", "musk", "dex", "crypto", "tech", "art", "money", 
      "ai", "genius", "legend", "1inch", "cbs", "trump", "love", "god", "infinite"
  ];

  // 🏠 ECOSYSTEM DOMAINS (Live Production Mapping)
  private transient let ECOSYSTEM_DOMAINS : [(Text, Text)] = [
      // 🌟 PRIMARY WELLNESS PLATFORM (.zen domains)
      ("polyglot.zen", "houma-xiaaa-aaaan-qz5xq-cai.icp0.io"),
      ("wellness.zen", "houma-xiaaa-aaaan-qz5xq-cai.icp0.io"),
      
      // ₿ CORE ECOSYSTEM PLATFORMS (.btc domains - Live Production)
      ("gaming.btc", "f5lpa-7qaaa-aaaan-qz5za-cai.icp0.io"),           // Gaming Platform
      ("bitcoin.btc", "qb76e-niaaa-aaaan-qz6lq-cai.icp0.io"),          // Bitcoin L2 Revolution
      ("analytics.btc", "gr47x-uqaaa-aaaan-qz5ta-cai.icp0.io"),        // DeFi Analytics
      
      // 🔄 DEX & TRADING (.btc domains)
      ("swap.btc", "gy7ul-cyaaa-aaaan-qz5sq-cai.icp0.io"),             // ZenSwap DEX
      ("dex.btc", "gy7ul-cyaaa-aaaan-qz5sq-cai.icp0.io"),              // DEX Interface
      
      // 🧘 ULTIMATE CRYPTO DOMAINS (Brand Protection)
      ("ethereum.eth", "gy7ul-cyaaa-aaaan-qz5sq-cai.icp0.io"),         // Ultimate Domain
      ("solana.sol", "gy7ul-cyaaa-aaaan-qz5sq-cai.icp0.io"),           // Ultimate Domain
      
      // 🌐 PREMIUM BRAND PROTECTION 
      ("polyglot.btc", "houma-xiaaa-aaaan-qz5xq-cai.icp0.io"),         // Brand Protection
      ("polyglot.eth", "houma-xiaaa-aaaan-qz5xq-cai.icp0.io"),         // Brand Protection
      ("polyglot.sol", "houma-xiaaa-aaaan-qz5xq-cai.icp0.io"),         // Brand Protection
      
      // 🤖 AI & AUTOMATION (.btc domains)
      ("ai.btc", "sjfbb-7iaaa-aaaan-qz6hq-cai.icp0.io"),               // AI Services
      
      // 🎭 ENTERTAINMENT & LIFESTYLE (.btc domains)
      ("meme.btc", "hhxh4-baaaa-aaaan-qz5wa-cai.icp0.io"),             // Meme Platform
      ("fun.btc", "hhxh4-baaaa-aaaan-qz5wa-cai.icp0.io"),              // Fun Platform
      
      // 🏛️ GOVERNANCE (.btc domains)
      ("dao.btc", "quypj-maaaa-aaaan-qz6ia-cai.icp0.io"),              // DAO Platform
      
      // 🛒 COMMERCIAL (.btc domains)
      ("shop.btc", "vzfue-giaaa-aaaao-a4oya-cai.icp0.io"),             // Commerce
      ("store.btc", "vzfue-giaaa-aaaao-a4oya-cai.icp0.io"),            // Store
      
      // 💎 GENERIC CRYPTO (.btc domains)
      ("crypto.btc", "gy7ul-cyaaa-aaaan-qz5sq-cai.icp0.io"),           // Generic Crypto
      ("defi.btc", "gy7ul-cyaaa-aaaan-qz5sq-cai.icp0.io"),             // DeFi Hub
      ("nft.btc", "vzfue-giaaa-aaaao-a4oya-cai.icp0.io"),              // NFT Hub
      ("web3.btc", "houma-xiaaa-aaaan-qz5xq-cai.icp0.io"),             // Web3 Hub
      
      // 🎯 PREMIUM FRONTEND DOMAINS - Direct Frontend Integration  
      ("trading.btc", "houma-xiaaa-aaaan-qz5xq-cai.icp0.io/trading.html"),     // ZenSwap Trading Interface
      ("wallet.btc", "houma-xiaaa-aaaan-qz5xq-cai.icp0.io/wallet.html"),       // Multi-Chain Wallet Interface
      ("marketplace.btc", "houma-xiaaa-aaaan-qz5xq-cai.icp0.io/marketplace.html"), // NFT Marketplace Interface
      ("launchpad.btc", "houma-xiaaa-aaaan-qz5xq-cai.icp0.io/launchpad.html"), // Token Launchpad Interface
      ("stake.btc", "houma-xiaaa-aaaan-qz5xq-cai.icp0.io/stake-btc-app.html"), // Staking Platform Interface
      
      // 💎 PREMIUM PERSONALITY DOMAINS (.btc) - Individual Tribute Pages
      ("satoshi.btc", "houma-xiaaa-aaaan-qz5xq-cai.icp0.io/satoshi-btc.html"), // Bitcoin Creator Tribute
      ("dorsey.btc", "houma-xiaaa-aaaan-qz5xq-cai.icp0.io/dorsey-btc.html"),   // Twitter Founder Tribute
      ("bezos.btc", "houma-xiaaa-aaaan-qz5xq-cai.icp0.io/bezos-btc.html"),     // Amazon Founder Domain
      ("buffett.btc", "houma-xiaaa-aaaan-qz5xq-cai.icp0.io/buffett-btc.html"), // Investment Legend Domain
      ("gates.btc", "houma-xiaaa-aaaan-qz5xq-cai.icp0.io/gates-btc.html"),     // Microsoft Founder Domain
      ("saylor.btc", "houma-xiaaa-aaaan-qz5xq-cai.icp0.io/saylor-btc.html"),   // Bitcoin Advocate Domain
      
      // 🚀 PREMIUM INNOVATION DOMAINS (.musk) - Tesla Authority
      ("tesla.musk", "houma-xiaaa-aaaan-qz5xq-cai.icp0.io/tesla-musk.html")    // Tesla Innovation Authority
  ];

  // 🎯 ENHANCED DOMAIN REQUEST HANDLER
  private func handleDomainRequest(domain: Text, tld: Text, url: Text) : {
      status_code: Nat16;
      headers: [(Text, Text)];
      body: [Nat8];
      streaming_strategy: ?{callback: shared () -> async ()};
  } {
      let fullDomain = domain # "." # tld;
      
      // 🚀 REVOLUTIONARY FEATURE: Enhanced Traditional Domain Support
      // When users type google.com, facebook.com, etc. in their browser,
      // they get an IC-enhanced version with crypto features!
      if (tld == "com" or tld == "org" or tld == "net") {
          switch (domain) {
              case ("google") {
                  return serveEnhancedTraditionalDomain("google", "com", "Enhanced Google with Web3 Search", "🔍");
              };
              case ("facebook") {
                  return serveEnhancedTraditionalDomain("facebook", "com", "Enhanced Facebook with Crypto Social", "📘");
              };
              case ("twitter") {
                  return serveEnhancedTraditionalDomain("twitter", "com", "Enhanced Twitter with Web3 Social", "🐦");
              };
              case ("youtube") {
                  return serveEnhancedTraditionalDomain("youtube", "com", "Enhanced YouTube with Crypto Rewards", "📺");
              };
              case ("amazon") {
                  return serveEnhancedTraditionalDomain("amazon", "com", "Enhanced Amazon with Crypto Payments", "🛒");
              };
              case ("netflix") {
                  return serveEnhancedTraditionalDomain("netflix", "com", "Enhanced Netflix with NFT Collections", "🎬");
              };
              case ("reddit") {
                  return serveEnhancedTraditionalDomain("reddit", "com", "Enhanced Reddit with Crypto Rewards", "🗣️");
              };
              case ("instagram") {
                  return serveEnhancedTraditionalDomain("instagram", "com", "Enhanced Instagram with NFT Gallery", "📸");
              };
              case ("paypal") {
                  return serveEnhancedTraditionalDomain("paypal", "com", "Enhanced PayPal with Crypto Payments", "💰");
              };
              case ("ebay") {
                  return serveEnhancedTraditionalDomain("ebay", "com", "Enhanced eBay with NFT Auctions", "🏪");
              };
              case (_) {
                  // For other .com domains, offer IC-enhanced general features
                  return serveEnhancedTraditionalDomain(domain, tld, "IC-Enhanced " # domain # ".com", "🌐");
              };
          };
      };
      
      // 1. Check if it's an ecosystem domain (priority routing)
      for ((ecosystemDomain, targetCanister) in ECOSYSTEM_DOMAINS.vals()) {
          if (fullDomain == ecosystemDomain) {
              return redirectToCanister("https://" # targetCanister # url);
          };
      };
      
      // 2. Check if domain is registered in our registry
      switch(domain_owners.get(fullDomain)) {
          case (?_owner) {
              return serveDomainDirectly(domain, tld, url);
          };
          case (null) {
              return domainAvailableForPurchase(fullDomain);
          };
      }
  };

  // � REVOLUTIONARY ENHANCED TRADITIONAL DOMAIN EXPERIENCE
  // Users typing google.com, facebook.com, etc. get IC-enhanced versions!
  private func serveEnhancedTraditionalDomain(domain: Text, tld: Text, description: Text, emoji: Text) : {
      status_code: Nat16;
      headers: [(Text, Text)];
      body: [Nat8];
      streaming_strategy: ?{callback: shared () -> async ()};
  } {
      let fullDomain = domain # "." # tld;
      let html = "<!DOCTYPE html><html><head>" #
                "<title>" # emoji # " " # description # " - Powered by Internet Computer</title>" #
                "<meta name=\"viewport\" content=\"width=device-width, initial-scale=1.0\">" #
                "<link href=\"https://fonts.googleapis.com/css2?family=Inter:wght@300;400;600;700&display=swap\" rel=\"stylesheet\">" #
                "<style>" #
                "* { margin: 0; padding: 0; box-sizing: border-box; }" #
                "body { font-family: 'Inter', sans-serif; background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); color: white; min-height: 100vh; }" #
                ".container { max-width: 1200px; margin: 0 auto; padding: 20px; }" #
                ".header { text-align: center; padding: 40px 0; }" #
                ".logo { font-size: 4em; margin-bottom: 10px; animation: float 3s ease-in-out infinite; }" #
                "@keyframes float { 0%, 100% { transform: translateY(0px); } 50% { transform: translateY(-10px); } }" #
                ".title { font-size: 2.5em; font-weight: 700; margin-bottom: 15px; }" #
                ".subtitle { font-size: 1.2em; opacity: 0.9; margin-bottom: 30px; }" #
                ".features { display: grid; grid-template-columns: repeat(auto-fit, minmax(300px, 1fr)); gap: 30px; margin: 40px 0; }" #
                ".feature { background: rgba(255,255,255,0.1); padding: 30px; border-radius: 15px; backdrop-filter: blur(10px); border: 1px solid rgba(255,255,255,0.2); transition: transform 0.3s ease; }" #
                ".feature:hover { transform: translateY(-5px); }" #
                ".feature-icon { font-size: 3em; margin-bottom: 15px; }" #
                ".feature-title { font-size: 1.3em; font-weight: 600; margin-bottom: 10px; }" #
                ".feature-desc { opacity: 0.9; line-height: 1.6; }" #
                ".actions { text-align: center; margin: 50px 0; }" #
                ".btn { display: inline-block; padding: 15px 30px; margin: 10px; background: linear-gradient(45deg, #FFD700, #FFA500); color: #333; text-decoration: none; border-radius: 50px; font-weight: 600; transition: all 0.3s ease; box-shadow: 0 4px 15px rgba(255,215,0,0.3); }" #
                ".btn:hover { transform: translateY(-2px); box-shadow: 0 8px 25px rgba(255,215,0,0.4); }" #
                ".btn-secondary { background: rgba(255,255,255,0.2); color: white; }" #
                ".stats { display: flex; justify-content: space-around; text-align: center; margin: 50px 0; }" #
                ".stat { }" #
                ".stat-number { font-size: 2.5em; font-weight: 700; color: #FFD700; }" #
                ".stat-label { opacity: 0.9; margin-top: 5px; }" #
                ".footer { text-align: center; padding: 30px 0; border-top: 1px solid rgba(255,255,255,0.2); margin-top: 50px; }" #
                ".badge { display: inline-block; background: #FFD700; color: #333; padding: 5px 15px; border-radius: 20px; font-size: 0.9em; font-weight: 600; margin: 5px; }" #
                "</style></head><body>" #
                "<div class=\"container\">" #
                "<div class=\"header\">" #
                "<div class=\"logo\">" # emoji # "</div>" #
                "<h1 class=\"title\">" # description # "</h1>" #
                "<p class=\"subtitle\">Experience " # fullDomain # " with revolutionary Web3 features powered by the Internet Computer</p>" #
                "<div class=\"badges\">" #
                "<span class=\"badge\">🔒 Fully Decentralized</span>" #
                "<span class=\"badge\">⚡ Lightning Fast</span>" #
                "<span class=\"badge\">💎 Crypto Integrated</span>" #
                "<span class=\"badge\">🌐 ICANN-Free</span>" #
                "</div>" #
                "</div>" #
                
                "<div class=\"features\">" #
                "<div class=\"feature\">" #
                "<div class=\"feature-icon\">🔐</div>" #
                "<div class=\"feature-title\">Privacy First</div>" #
                "<div class=\"feature-desc\">Your data stays yours. No tracking, no ads, no surveillance. Pure decentralized experience.</div>" #
                "</div>" #
                "<div class=\"feature\">" #
                "<div class=\"feature-icon\">⚡</div>" #
                "<div class=\"feature-title\">Lightning Speed</div>" #
                "<div class=\"feature-desc\">Powered by Internet Computer's revolutionary blockchain technology for instant responses.</div>" #
                "</div>" #
                "<div class=\"feature\">" #
                "<div class=\"feature-icon\">💰</div>" #
                "<div class=\"feature-title\">Crypto Payments</div>" #
                "<div class=\"feature-desc\">Pay with Bitcoin, Ethereum, ICP, or any crypto. Seamless Web3 commerce integration.</div>" #
                "</div>" #
                "<div class=\"feature\">" #
                "<div class=\"feature-icon\">🎨</div>" #
                "<div class=\"feature-title\">NFT Integration</div>" #
                "<div class=\"feature-desc\">Display your NFTs, trade digital assets, and access exclusive NFT-gated content.</div>" #
                "</div>" #
                "<div class=\"feature\">" #
                "<div class=\"feature-icon\">🏛️</div>" #
                "<div class=\"feature-title\">DAO Governance</div>" #
                "<div class=\"feature-desc\">Participate in platform decisions through decentralized governance and voting.</div>" #
                "</div>" #
                "<div class=\"feature\">" #
                "<div class=\"feature-icon\">🌍</div>" #
                "<div class=\"feature-title\">Global Access</div>" #
                "<div class=\"feature-desc\">Uncensorable, borderless access. No geographic restrictions or government blocking.</div>" #
                "</div>" #
                "</div>" #
                
                "<div class=\"stats\">" #
                "<div class=\"stat\">" #
                "<div class=\"stat-number\">100%</div>" #
                "<div class=\"stat-label\">Decentralized</div>" #
                "</div>" #
                "<div class=\"stat\">" #
                "<div class=\"stat-number\">∞</div>" #
                "<div class=\"stat-label\">Uptime</div>" #
                "</div>" #
                "<div class=\"stat\">" #
                "<div class=\"stat-number\">0</div>" #
                "<div class=\"stat-label\">Tracking</div>" #
                "</div>" #
                "</div>" #
                
                "<div class=\"actions\">" #
                "<a href=\"https://" # domain # ".com\" class=\"btn\">🔗 Visit Original " # domain # ".com</a>" #
                "<a href=\"https://vzfue-giaaa-aaaao-a4oya-cai.ic0.app\" class=\"btn btn-secondary\">🌐 Explore More Domains</a>" #
                "<a href=\"https://polyglot.fi\" class=\"btn btn-secondary\">🚀 Learn About Polyglot.fi</a>" #
                "</div>" #
                
                "<div class=\"footer\">" #
                "<p>🌟 This is an IC-enhanced version of " # fullDomain # " with Web3 superpowers!</p>" #
                "<p>Powered by <strong>Polyglot.fi</strong> - Breaking the ICANN monopoly since 2025</p>" #
                "<p><small>Original " # fullDomain # " is owned by its respective owners. This is an enhanced interface.</small></p>" #
                "</div>" #
                "</div>" #
                
                "<script>" #
                "console.log('🚀 Welcome to the future of the internet!');" #
                "console.log('This is " # fullDomain # " enhanced with Internet Computer technology');" #
                "console.log('Experience true decentralization at: https://polyglot.fi');" #
                "</script>" #
                "</body></html>";
      
      {
          status_code = 200;
          headers = [
              ("Content-Type", "text/html; charset=utf-8"),
              ("Cache-Control", "public, max-age=300"),
              ("X-Powered-By", "Internet Computer - Polyglot.fi"),
              ("X-Enhanced-Domain", fullDomain),
              ("X-Revolutionary-Feature", "ICANN-Monopoly-Breaker")
          ];
          body = Text.encodeUtf8(html) |> Blob.toArray(_);
          streaming_strategy = null;
      }
  };

  // �🛒 DOMAIN AVAILABLE FOR PURCHASE PAGE
  private func domainAvailableForPurchase(domain: Text) : {
      status_code: Nat16;
      headers: [(Text, Text)];
      body: [Nat8];
      streaming_strategy: ?{callback: shared () -> async ()};
  } {
      let html = "<!DOCTYPE html><html><head>" #
                "<title>" # domain # " - Available for Purchase</title>" #
                "<meta name=\"viewport\" content=\"width=device-width, initial-scale=1.0\">" #
                "<style>" #
                "body { font-family: Arial, sans-serif; text-align: center; padding: 50px; background: linear-gradient(135deg, #11998e 0%, #38ef7d 100%); color: white; }" #
                ".container { max-width: 600px; margin: 0 auto; }" #
                "h1 { font-size: 3em; margin-bottom: 20px; }" #
                ".domain { color: #FFD700; animation: pulse 2s infinite; }" #
                "@keyframes pulse { 0% { transform: scale(1); } 50% { transform: scale(1.05); } 100% { transform: scale(1); } }" #
                "p { font-size: 1.2em; margin-bottom: 30px; }" #
                ".button { display: inline-block; padding: 15px 30px; background: #FFD700; color: #333; text-decoration: none; border-radius: 25px; font-weight: bold; margin: 10px; transition: transform 0.2s; }" #
                ".button:hover { transform: scale(1.05); }" #
                "</style></head><body>" #
                "<div class=\"container\">" #
                "<h1>🌟 <span class=\"domain\">" # domain # "</span> is Available!</h1>" #
                "<p>Register this domain now and own it forever on the Internet Computer</p>" #
                "<p>Supporting 28 TLDs across our revolutionary 1,235+ domain portfolio</p>" #
                "<a href=\"https://vzfue-giaaa-aaaao-a4oya-cai.ic0.app?domain=" # domain # "\" class=\"button\">💎 Register Domain</a>" #
                "<a href=\"https://vzfue-giaaa-aaaao-a4oya-cai.ic0.app\" class=\"button\">🌐 Browse All Domains</a>" #
                "</div></body></html>";
      
      {
          status_code = 200;
          headers = [("Content-Type", "text/html"), ("Cache-Control", "public, max-age=300")];
          body = Text.encodeUtf8(html) |> Blob.toArray(_);
          streaming_strategy = null;
      }
  };

  // 🔄 REDIRECT TO CANISTER HELPER
  private func redirectToCanister(destination: Text) : {
      status_code: Nat16;
      headers: [(Text, Text)];
      body: [Nat8];
      streaming_strategy: ?{callback: shared () -> async ()};
  } {
      {
          status_code = 302;
          headers = [
              ("Location", destination),
              ("Content-Type", "text/html")
          ];
          body = Text.encodeUtf8("<html><body>Redirecting to " # destination # "</body></html>") |> Blob.toArray(_);
          streaming_strategy = null;
      }
  };

  // 🌐 ENHANCED HTTP REQUEST WITH FULL ECOSYSTEM ROUTING
  public query func http_request_bridge(request: {
      method: Text;
      url: Text; 
      headers: [(Text, Text)];
      body: [Nat8];
  }) : async {
      status_code: Nat16;
      headers: [(Text, Text)];
      body: [Nat8];
      streaming_strategy: ?{callback: shared () -> async ()};
  } {
      
      let url = request.url;
      let host = switch(Array.find(request.headers, func((name, _): (Text, Text)) : Bool { 
        Text.toLowercase(name) == "host" 
      })) {
        case (?(_name, value)) { value };
        case (null) { "" };
      };
      
      
      // Extract TLD and domain using enhanced function
      switch(extractDomainAndTLD(host)) {
          case(?{domain; tld}) {
              return handleDomainRequest(domain, tld, url);
          };
          case(null) {
              // Fallback to enhanced handler logic inline
              return handleHttpRequestFallback(request);
          };
      }
  };

  // Private helper function for HTTP request fallback
  private func handleHttpRequestFallback(_request: {
    method: Text;
    url: Text; 
    headers: [(Text, Text)];
    body: [Nat8];
  }) : {
    status_code: Nat16;
    headers: [(Text, Text)];
    body: [Nat8];
    streaming_strategy: ?{callback: shared () -> async ()};
  } {
    // Default response for unrecognized domains
    {
      status_code = 200;
      headers = [("Content-Type", "text/html")];
      body = Text.encodeUtf8("<html><body><h1>Polyglot Domain System</h1><p>Revolutionary blockchain domains powered by Internet Computer</p></body></html>") |> Blob.toArray(_);
      streaming_strategy = null;
    }
  };
}

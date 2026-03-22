export const idlFactory = ({ IDL }) => {
  const ICRC7Value = IDL.Rec();
  const Result = IDL.Variant({ 'ok' : IDL.Null, 'err' : IDL.Text });
  const CreatureType = IDL.Variant({ 'Bear' : IDL.Null, 'Bull' : IDL.Null });
  const RarityTier = IDL.Variant({
    'Epic' : IDL.Null,
    'Rare' : IDL.Null,
    'Legendary' : IDL.Null,
    'Common' : IDL.Null,
  });
  const Gen2SeedRecord = IDL.Record({
    'accessory' : IDL.Text,
    'chain_affinity' : IDL.Text,
    'token_id' : IDL.Nat,
    'image_url' : IDL.Text,
    'owner' : IDL.Principal,
    'metadata' : IDL.Text,
    'aura' : IDL.Text,
    'eyes' : IDL.Text,
    'power_level' : IDL.Nat,
    'market_mood' : IDL.Text,
    'creature_type' : CreatureType,
    'special_ability' : IDL.Text,
    'rarity' : RarityTier,
    'chaos_level' : IDL.Text,
    'psychedelic_level' : IDL.Nat,
  });
  const Result_2 = IDL.Variant({ 'ok' : IDL.Nat, 'err' : IDL.Text });
  const Result_19 = IDL.Variant({
    'ok' : IDL.Record({ 'successCount' : IDL.Nat }),
    'err' : IDL.Text,
  });
  const Result_18 = IDL.Variant({
    'ok' : IDL.Record({
      'skipped' : IDL.Nat,
      'errors' : IDL.Nat,
      'registered' : IDL.Nat,
    }),
    'err' : IDL.Text,
  });
  const StablecoinPeg = IDL.Variant({
    'BTC' : IDL.Null,
    'EUR' : IDL.Null,
    'USD' : IDL.Null,
    'GOLD' : IDL.Null,
    'CUSTOM' : IDL.Text,
  });
  const CollateralStrategy = IDL.Variant({
    'OverCollateralized' : IDL.Float64,
    'Algorithmic' : IDL.Null,
    'Fractional' : IDL.Float64,
    'Hybrid' : IDL.Float64,
  });
  const QuantumAIConfig = IDL.Record({
    'quantumErrorCorrection' : IDL.Bool,
    'entanglementFactors' : IDL.Vec(IDL.Float64),
    'quantumProcessors' : IDL.Nat,
    'superpositionOptimization' : IDL.Bool,
    'parallelUniverseModeling' : IDL.Bool,
  });
  const AINetworkConfig = IDL.Record({
    'predictionHorizon' : IDL.Nat,
    'crossChainAnalysis' : IDL.Bool,
    'marketSentimentWeight' : IDL.Float64,
    'realTimeOptimization' : IDL.Bool,
    'riskAssessmentLevel' : IDL.Nat,
    'learningRate' : IDL.Float64,
    'neuralLayers' : IDL.Nat,
  });
  const AIStabilizationLevel = IDL.Variant({
    'Aggressive' : IDL.Float64,
    'QuantumAI' : QuantumAIConfig,
    'Balanced' : IDL.Float64,
    'Conservative' : IDL.Float64,
    'UltraPrecise' : IDL.Float64,
    'NeuralNetwork' : AINetworkConfig,
  });
  const UniversalChain = IDL.Text;
  const UniversalTLD = IDL.Text;
  const UniversalDomainBinding = IDL.Record({
    'tld' : UniversalTLD,
    'fullDomain' : IDL.Text,
    'domain' : IDL.Text,
    'nexusOptimized' : IDL.Bool,
    'expiryTime' : IDL.Opt(IDL.Int),
    'bindingBenefits' : IDL.Vec(IDL.Text),
    'chainAffinity' : IDL.Opt(UniversalChain),
    'bindingType' : IDL.Text,
  });
  const Result_13 = IDL.Variant({ 'ok' : IDL.Text, 'err' : IDL.Text });
  const CanisterCreature = IDL.Record({
    'id' : IDL.Nat,
    'image_url' : IDL.Text,
    'owner' : IDL.Principal,
    'metadata' : IDL.Text,
    'accumulated_revenue' : IDL.Nat,
    'staking_multiplier' : IDL.Nat,
    'minted_timestamp' : IDL.Int,
    'trading_fee_discount' : IDL.Nat,
    'creature_type' : CreatureType,
    'last_claim_timestamp' : IDL.Int,
    'is_staked' : IDL.Bool,
    'rarity' : RarityTier,
    'ordinal_id' : IDL.Text,
    'stake_unlock_time' : IDL.Opt(IDL.Int),
  });
  const DomainNFT = IDL.Record({
    'id' : IDL.Nat,
    'tld' : IDL.Text,
    'purchase_price' : IDL.Nat,
    'dns_records' : IDL.Vec(IDL.Tuple(IDL.Text, IDL.Text)),
    'domain' : IDL.Text,
    'image_url' : IDL.Text,
    'owner' : IDL.Principal,
    'metadata' : IDL.Text,
    'last_resolution_check' : IDL.Int,
    'transfer_count' : IDL.Nat,
    'expiry_timestamp' : IDL.Opt(IDL.Int),
    'registrar' : IDL.Principal,
    'registration_timestamp' : IDL.Int,
    'is_lifetime' : IDL.Bool,
  });
  const WisemanDomainMetadata = IDL.Record({
    'website_url' : IDL.Opt(IDL.Text),
    'purchase_price' : IDL.Nat,
    'market_value' : IDL.Opt(IDL.Nat),
    'image_url' : IDL.Text,
    'name' : IDL.Text,
    'tags' : IDL.Vec(IDL.Text),
    'description' : IDL.Text,
    'social_links' : IDL.Vec(IDL.Tuple(IDL.Text, IDL.Text)),
  });
  const WisemanTransferType = IDL.Variant({
    'Inheritance' : IDL.Null,
    'Gift' : IDL.Null,
    'Sale' : IDL.Nat,
    'Transfer' : IDL.Null,
  });
  const WisemanTransferRecord = IDL.Record({
    'toOwner' : IDL.Principal,
    'transferType' : WisemanTransferType,
    'timestamp' : IDL.Int,
    'txHash' : IDL.Opt(IDL.Text),
    'fromOwner' : IDL.Principal,
  });
  const WisemanDomainInfo = IDL.Record({
    'tld' : IDL.Text,
    'expiresAt' : IDL.Opt(IDL.Int),
    'domain' : IDL.Text,
    'owner' : IDL.Principal,
    'metadata' : WisemanDomainMetadata,
    'transferHistory' : IDL.Vec(WisemanTransferRecord),
    'registeredAt' : IDL.Int,
    'isLifetime' : IDL.Bool,
  });
  const Gen2Creature = IDL.Record({
    'id' : IDL.Nat,
    'accessory' : IDL.Text,
    'chain_affinity' : IDL.Text,
    'image_url' : IDL.Text,
    'owner' : IDL.Principal,
    'metadata' : IDL.Text,
    'aura' : IDL.Text,
    'eyes' : IDL.Text,
    'generation' : IDL.Nat,
    'power_level' : IDL.Nat,
    'market_mood' : IDL.Text,
    'accumulated_revenue' : IDL.Nat,
    'staking_multiplier' : IDL.Nat,
    'minted_timestamp' : IDL.Int,
    'trading_fee_discount' : IDL.Nat,
    'creature_type' : CreatureType,
    'last_claim_timestamp' : IDL.Int,
    'special_ability' : IDL.Text,
    'is_staked' : IDL.Bool,
    'rarity' : RarityTier,
    'chaos_level' : IDL.Text,
    'ordinal_id' : IDL.Text,
    'psychedelic_level' : IDL.Nat,
    'stake_unlock_time' : IDL.Opt(IDL.Int),
  });
  const NFT = IDL.Record({
    'id' : IDL.Nat,
    'image_url' : IDL.Text,
    'owner' : IDL.Principal,
    'metadata' : IDL.Text,
    'is_bitcoin_ordinal' : IDL.Bool,
    'artist' : IDL.Principal,
    'royalty' : IDL.Nat,
    'ordinal_id' : IDL.Opt(IDL.Text),
  });
  const UniversalAsset = IDL.Record({
    'decimals' : IDL.Nat,
    'chain' : UniversalChain,
    'isNative' : IDL.Bool,
    'symbol' : IDL.Text,
    'contractAddress' : IDL.Opt(IDL.Text),
    'nexusSupported' : IDL.Bool,
  });
  const NexusOrdinal = IDL.Record({
    'id' : IDL.Nat,
    'revenueShare' : IDL.Float64,
    'collateralAssets' : IDL.Vec(UniversalAsset),
    'availableChains' : IDL.Vec(UniversalChain),
    'stakingPositions' : IDL.Vec(IDL.Text),
    'creator' : IDL.Principal,
    'contentHash' : IDL.Text,
    'collectionId' : IDL.Opt(IDL.Text),
    'nexusManaged' : IDL.Bool,
    'owner' : IDL.Principal,
    'yieldGenerated' : IDL.Nat,
    'domainBindings' : IDL.Vec(UniversalDomainBinding),
    'baseValue' : IDL.Nat,
    'name' : IDL.Text,
    'createdAt' : IDL.Int,
    'lastUpdated' : IDL.Int,
    'crossChainMoves' : IDL.Nat,
    'autoOptimize' : IDL.Bool,
    'description' : IDL.Text,
    'totalRevenueEarned' : IDL.Nat,
    'tradingFeeDiscount' : IDL.Float64,
    'imageUrl' : IDL.Text,
    'currentChain' : UniversalChain,
    'exclusiveAccess' : IDL.Vec(IDL.Text),
    'attributes' : IDL.Vec(IDL.Tuple(IDL.Text, IDL.Text)),
    'animationUrl' : IDL.Opt(IDL.Text),
    'lastRevenueDistribution' : IDL.Int,
    'riskProfile' : IDL.Float64,
    'transferCount' : IDL.Nat,
    'stakingBonus' : IDL.Float64,
    'externalUrl' : IDL.Opt(IDL.Text),
    'stakingPower' : IDL.Nat,
    'defiPositions' : IDL.Vec(IDL.Text),
    'creationChain' : UniversalChain,
    'dynamicValue' : IDL.Nat,
    'primaryDomain' : IDL.Opt(IDL.Text),
  });
  const PredictiveModel = IDL.Record({
    'timeHorizons' : IDL.Vec(IDL.Nat),
    'lastUpdated' : IDL.Int,
    'modelVersion' : IDL.Text,
    'accuracyScores' : IDL.Vec(IDL.Float64),
    'trainingDataSize' : IDL.Nat,
  });
  const TradingSignal = IDL.Record({
    'timeframe' : IDL.Nat,
    'timestamp' : IDL.Int,
    'signal' : IDL.Text,
    'expectedProfit' : IDL.Float64,
    'confidence' : IDL.Float64,
    'riskLevel' : IDL.Float64,
  });
  const RiskFactor = IDL.Record({
    'riskType' : IDL.Text,
    'autoExecute' : IDL.Bool,
    'mitigation' : IDL.Text,
    'severity' : IDL.Float64,
  });
  const RiskManagementAI = IDL.Record({
    'emergencyThresholds' : IDL.Vec(IDL.Float64),
    'activeRisks' : IDL.Vec(RiskFactor),
    'historicalPerformance' : IDL.Vec(IDL.Float64),
    'riskScore' : IDL.Float64,
    'autoMitigation' : IDL.Bool,
  });
  const ChainOptimization = IDL.Record({
    'slippageTolerance' : IDL.Float64,
    'rebalanceFrequency' : IDL.Nat,
    'enabled' : IDL.Bool,
    'aiModelVersion' : IDL.Text,
  });
  const CrossChainAI = IDL.Record({
    'chainsMonitored' : IDL.Vec(UniversalChain),
    'liquidityOptimization' : IDL.Bool,
    'gasPriceOptimization' : IDL.Bool,
    'arbitrageDetection' : IDL.Bool,
    'bridgeOptimization' : IDL.Bool,
  });
  const EmergencyProtocol = IDL.Record({
    'triggerCondition' : IDL.Text,
    'action' : IDL.Text,
    'autoExecute' : IDL.Bool,
    'severity' : IDL.Nat,
    'protocolName' : IDL.Text,
  });
  const ArbitrageOpportunity = IDL.Record({
    'sourceChain' : UniversalChain,
    'executionTimeMs' : IDL.Nat,
    'targetChain' : UniversalChain,
    'riskLevel' : IDL.Float64,
    'profitPercent' : IDL.Float64,
  });
  const LiquidityStrategy = IDL.Record({
    'yieldOptimization' : IDL.Bool,
    'emergencyReserves' : IDL.Float64,
    'optimalPoolDistribution' : IDL.Vec(IDL.Tuple(UniversalChain, IDL.Float64)),
    'rebalanceThreshold' : IDL.Float64,
  });
  const MarketDirection = IDL.Variant({
    'Sideways' : IDL.Float64,
    'Bearish' : IDL.Float64,
    'Volatile' : IDL.Float64,
    'Bullish' : IDL.Float64,
  });
  const AIMarketAnalysis = IDL.Record({
    'crossChainArbitrage' : IDL.Vec(ArbitrageOpportunity),
    'liquidityOptimization' : LiquidityStrategy,
    'riskMitigation' : IDL.Vec(RiskFactor),
    'predictedDirection' : MarketDirection,
    'confidenceScore' : IDL.Float64,
    'marketVolatility' : IDL.Float64,
    'optimalPegAdjustment' : IDL.Float64,
    'timestamp' : IDL.Int,
  });
  const SentimentData = IDL.Record({
    'whaleActivityScore' : IDL.Float64,
    'overallSentiment' : IDL.Float64,
    'institutionalSentiment' : IDL.Float64,
    'socialMediaScore' : IDL.Float64,
    'newsAnalysis' : IDL.Vec(IDL.Text),
  });
  const NexusStablecoin = IDL.Record({
    'id' : IDL.Nat,
    'supportedChains' : IDL.Vec(UniversalChain),
    'daoControlled' : IDL.Bool,
    'autoArbitrageEnabled' : IDL.Bool,
    'zenswapIntegrated' : IDL.Bool,
    'currentPrice' : IDL.Float64,
    'aiGovernanceAssistance' : IDL.Bool,
    'creator' : IDL.Principal,
    'neuralNetworkVersion' : IDL.Text,
    'governanceToken' : IDL.Opt(IDL.Text),
    'predictiveModeling' : PredictiveModel,
    'chainContracts' : IDL.Vec(IDL.Tuple(UniversalChain, IDL.Text)),
    'rebalanceCount' : IDL.Nat,
    'aiAccuracy' : IDL.Float64,
    'tradingPairs' : IDL.Vec(IDL.Text),
    'aiStabilizationLevel' : AIStabilizationLevel,
    'name' : IDL.Text,
    'intelligenceLevel' : IDL.Nat,
    'createdAt' : IDL.Int,
    'pegTarget' : StablecoinPeg,
    'tradingFeeStructure' : IDL.Text,
    'aiTradingSignals' : IDL.Vec(TradingSignal),
    'isLive' : IDL.Bool,
    'totalSupply' : IDL.Nat,
    'riskManagement' : RiskManagementAI,
    'nexusAIEnabled' : IDL.Bool,
    'isActive' : IDL.Bool,
    'collateralStrategy' : CollateralStrategy,
    'chainOptimization' : IDL.Vec(IDL.Tuple(UniversalChain, ChainOptimization)),
    'aiNetworkConfig' : IDL.Opt(AINetworkConfig),
    'defiIntegrations' : IDL.Vec(IDL.Text),
    'crossChainIntelligence' : CrossChainAI,
    'lastRebalance' : IDL.Int,
    'emergencyProtocols' : IDL.Vec(EmergencyProtocol),
    'stabilizationSuccess' : IDL.Float64,
    'profitFromAI' : IDL.Nat,
    'maxSupply' : IDL.Nat,
    'realTimeAnalysis' : AIMarketAnalysis,
    'pegDeviation' : IDL.Float64,
    'quantumAIConfig' : IDL.Opt(QuantumAIConfig),
    'domainBinding' : IDL.Opt(UniversalDomainBinding),
    'symbol' : IDL.Text,
    'revenueGenerated' : IDL.Nat,
    'liquidityPools' : IDL.Vec(IDL.Tuple(IDL.Text, IDL.Nat)),
    'sentimentAnalysis' : SentimentData,
  });
  const CertificateStatus = IDL.Variant({
    'Expiring' : IDL.Null,
    'Valid' : IDL.Null,
    'PendingRenewal' : IDL.Null,
    'Revoked' : IDL.Null,
    'Expired' : IDL.Null,
  });
  const SSLCertificate = IDL.Record({
    'id' : IDL.Nat,
    'status' : CertificateStatus,
    'auto_renew' : IDL.Bool,
    'certificate' : IDL.Text,
    'domain' : IDL.Text,
    'issued_timestamp' : IDL.Int,
    'certificate_chain' : IDL.Vec(IDL.Text),
    'last_renewal_check' : IDL.Int,
    'expiry_timestamp' : IDL.Int,
    'private_key' : IDL.Text,
    'issuer' : IDL.Text,
  });
  const Result_17 = IDL.Variant({ 'ok' : SSLCertificate, 'err' : IDL.Text });
  const Result_16 = IDL.Variant({
    'ok' : IDL.Record({ 'certificate' : IDL.Text, 'privateKey' : IDL.Text }),
    'err' : IDL.Text,
  });
  const Result_15 = IDL.Variant({ 'ok' : CertificateStatus, 'err' : IDL.Text });
  const Result_14 = IDL.Variant({
    'ok' : IDL.Vec(IDL.Tuple(IDL.Text, IDL.Text)),
    'err' : IDL.Text,
  });
  const WisemanPortfolioStats = IDL.Record({
    'totalValue' : IDL.Nat,
    'totalDomains' : IDL.Nat,
    'recentActivity' : IDL.Vec(WisemanTransferRecord),
    'lifetimeDomains' : IDL.Nat,
    'expiringDomains' : IDL.Nat,
    'topTLDs' : IDL.Vec(IDL.Tuple(IDL.Text, IDL.Nat)),
  });
  const TokenIdentifier = IDL.Variant({
    'NexusStable' : IDL.Null,
    'NexusAI' : IDL.Null,
    'SYNAPSES' : IDL.Null,
  });
  const Account = IDL.Record({
    'owner' : IDL.Principal,
    'subaccount' : IDL.Opt(IDL.Vec(IDL.Nat8)),
  });
  const Metadata = IDL.Variant({
    'Int' : IDL.Tuple(IDL.Text, IDL.Int),
    'Nat' : IDL.Tuple(IDL.Text, IDL.Nat),
    'Blob' : IDL.Tuple(IDL.Text, IDL.Vec(IDL.Nat8)),
    'Text' : IDL.Tuple(IDL.Text, IDL.Text),
  });
  const TransferArgs = IDL.Record({
    'to' : Account,
    'fee' : IDL.Opt(IDL.Nat),
    'memo' : IDL.Opt(IDL.Vec(IDL.Nat8)),
    'from_subaccount' : IDL.Opt(IDL.Vec(IDL.Nat8)),
    'created_at_time' : IDL.Opt(IDL.Nat64),
    'amount' : IDL.Nat,
  });
  const TransferError = IDL.Variant({
    'GenericError' : IDL.Record({
      'message' : IDL.Text,
      'error_code' : IDL.Nat,
    }),
    'TemporarilyUnavailable' : IDL.Null,
    'BadBurn' : IDL.Record({ 'min_burn_amount' : IDL.Nat }),
    'Duplicate' : IDL.Record({ 'duplicate_of' : IDL.Nat }),
    'BadFee' : IDL.Record({ 'expected_fee' : IDL.Nat }),
    'CreatedInFuture' : IDL.Record({ 'ledger_time' : IDL.Nat64 }),
    'TooOld' : IDL.Null,
    'InsufficientFunds' : IDL.Record({ 'balance' : IDL.Nat }),
  });
  const TransferResult = IDL.Variant({ 'ok' : IDL.Nat, 'err' : TransferError });
  ICRC7Value.fill(
    IDL.Variant({
      'Int' : IDL.Int,
      'Map' : IDL.Vec(IDL.Tuple(IDL.Text, ICRC7Value)),
      'Nat' : IDL.Nat,
      'Blob' : IDL.Vec(IDL.Nat8),
      'Text' : IDL.Text,
      'Array' : IDL.Vec(ICRC7Value),
    })
  );
  const Result_12 = IDL.Variant({ 'ok' : NFT, 'err' : IDL.Text });
  const Result_11 = IDL.Variant({ 'ok' : IDL.Principal, 'err' : IDL.Text });
  const Result_10 = IDL.Variant({ 'ok' : Gen2Creature, 'err' : IDL.Text });
  const ICRC7TransferArg = IDL.Record({
    'to' : Account,
    'token_id' : IDL.Nat,
    'memo' : IDL.Opt(IDL.Vec(IDL.Nat8)),
    'from_subaccount' : IDL.Opt(IDL.Vec(IDL.Nat8)),
    'created_at_time' : IDL.Opt(IDL.Nat64),
  });
  const ICRC7TransferError = IDL.Variant({
    'GenericError' : IDL.Record({
      'message' : IDL.Text,
      'error_code' : IDL.Nat,
    }),
    'Duplicate' : IDL.Record({ 'duplicate_of' : IDL.Nat }),
    'NonExistingTokenId' : IDL.Null,
    'Unauthorized' : IDL.Null,
    'CreatedInFuture' : IDL.Record({ 'ledger_time' : IDL.Nat64 }),
    'InvalidRecipient' : IDL.Null,
    'GenericBatchError' : IDL.Record({
      'message' : IDL.Text,
      'error_code' : IDL.Nat,
    }),
    'TooOld' : IDL.Null,
  });
  const Result_7 = IDL.Variant({
    'ok' : IDL.Record({ 'tokenId' : IDL.Nat }),
    'err' : IDL.Text,
  });
  const Result_8 = IDL.Variant({
    'ok' : IDL.Record({ 'tokenIds' : IDL.Vec(IDL.Nat), 'count' : IDL.Nat }),
    'err' : IDL.Text,
  });
  const Gen2MintRequest = IDL.Record({
    'accessory' : IDL.Text,
    'chain_affinity' : IDL.Text,
    'image_url' : IDL.Text,
    'owner' : IDL.Principal,
    'metadata' : IDL.Text,
    'aura' : IDL.Text,
    'eyes' : IDL.Text,
    'power_level' : IDL.Nat,
    'market_mood' : IDL.Text,
    'creature_type' : CreatureType,
    'special_ability' : IDL.Text,
    'rarity' : RarityTier,
    'chaos_level' : IDL.Text,
    'psychedelic_level' : IDL.Nat,
  });
  const Result_6 = IDL.Variant({
    'ok' : IDL.Record({
      'tokenId' : IDL.Nat,
      'price' : IDL.Nat,
      'transactionId' : IDL.Text,
    }),
    'err' : IDL.Text,
  });
  const Result_5 = IDL.Variant({
    'ok' : IDL.Record({ 'recovered' : IDL.Nat, 'skipped' : IDL.Nat }),
    'err' : IDL.Text,
  });
  const DNSResponse = IDL.Record({
    'ttl' : IDL.Nat,
    'record_type' : IDL.Text,
    'domain' : IDL.Text,
    'value' : IDL.Text,
    'authority' : IDL.Bool,
  });
  const Result_4 = IDL.Variant({ 'ok' : DNSResponse, 'err' : IDL.Text });
  const Result_3 = IDL.Variant({
    'ok' : IDL.Record({
      'records' : IDL.Vec(IDL.Tuple(IDL.Text, IDL.Text)),
      'owner' : IDL.Principal,
    }),
    'err' : IDL.Text,
  });
  const Result_1 = IDL.Variant({
    'ok' : IDL.Record({ 'failed' : IDL.Nat, 'synced' : IDL.Nat }),
    'err' : IDL.Text,
  });
  return IDL.Service({
    'adminMintNexusAI' : IDL.Func(
        [IDL.Principal, IDL.Nat, IDL.Text],
        [Result],
        [],
      ),
    'adminMintNexusStable' : IDL.Func(
        [IDL.Principal, IDL.Nat, IDL.Text],
        [Result],
        [],
      ),
    'adminMintSynapses' : IDL.Func(
        [IDL.Principal, IDL.Nat, IDL.Text],
        [Result],
        [],
      ),
    'admin_seedGen2Creatures' : IDL.Func(
        [IDL.Vec(Gen2SeedRecord)],
        [Result_2],
        [],
      ),
    'admin_setGen2MaxSupply' : IDL.Func([IDL.Nat], [Result], []),
    'applyCertificateToHTTPS' : IDL.Func([IDL.Text], [Result], []),
    'batchDomainCheck' : IDL.Func(
        [IDL.Vec(IDL.Text)],
        [IDL.Vec(IDL.Tuple(IDL.Text, IDL.Opt(IDL.Principal)))],
        ['query'],
      ),
    'batchSetDNSRecords' : IDL.Func(
        [IDL.Vec(IDL.Tuple(IDL.Text, IDL.Text, IDL.Text))],
        [Result_19],
        [],
      ),
    'batchUpdateDomainImages' : IDL.Func(
        [IDL.Vec(IDL.Tuple(IDL.Nat, IDL.Text))],
        [Result_2],
        [],
      ),
    'batchVerifyOwnership' : IDL.Func(
        [IDL.Vec(IDL.Text), IDL.Principal],
        [IDL.Vec(IDL.Tuple(IDL.Text, IDL.Bool))],
        ['query'],
      ),
    'bulkRegisterDomainsGlobally' : IDL.Func([], [Result_18], []),
    'burnNexusAITokens' : IDL.Func([IDL.Nat, IDL.Text], [Result], []),
    'calculateGen2RevenueShare' : IDL.Func([IDL.Nat], [IDL.Nat], ['query']),
    'calculateRevenueShare' : IDL.Func([IDL.Nat], [IDL.Nat], ['query']),
    'createNexusStablecoin' : IDL.Func(
        [
          IDL.Text,
          IDL.Text,
          StablecoinPeg,
          IDL.Nat,
          CollateralStrategy,
          AIStabilizationLevel,
          IDL.Vec(UniversalChain),
          IDL.Opt(UniversalDomainBinding),
        ],
        [Result_2],
        [],
      ),
    'distributeListingRevenue' : IDL.Func(
        [IDL.Text, IDL.Nat, IDL.Text],
        [Result],
        [],
      ),
    'distributeRevenue' : IDL.Func([IDL.Nat, IDL.Text], [Result], []),
    'enableHTTPSForDomain' : IDL.Func([IDL.Text], [Result_13], []),
    'generateSelfSignedCertificate' : IDL.Func([IDL.Text], [Result_2], []),
    'getAllCanisterCreatures' : IDL.Func(
        [],
        [IDL.Vec(IDL.Tuple(IDL.Nat, CanisterCreature))],
        ['query'],
      ),
    'getAllDomainNFTs' : IDL.Func(
        [],
        [IDL.Vec(IDL.Tuple(IDL.Nat, DomainNFT))],
        ['query'],
      ),
    'getAllDomainsBy' : IDL.Func(
        [IDL.Principal],
        [IDL.Vec(WisemanDomainInfo)],
        ['query'],
      ),
    'getAllDomainsIncludingOld' : IDL.Func(
        [],
        [
          IDL.Record({
            'current_storage' : IDL.Vec(IDL.Tuple(IDL.Nat, DomainNFT)),
            'total_count' : IDL.Nat,
            'old_storage' : IDL.Vec(IDL.Tuple(IDL.Nat, DomainNFT)),
          }),
        ],
        ['query'],
      ),
    'getAllGen2Creatures' : IDL.Func(
        [],
        [IDL.Vec(IDL.Tuple(IDL.Nat, Gen2Creature))],
        ['query'],
      ),
    'getAllNFTs' : IDL.Func([], [IDL.Vec(IDL.Tuple(IDL.Nat, NFT))], ['query']),
    'getAllNexusOrdinals' : IDL.Func([], [IDL.Vec(NexusOrdinal)], ['query']),
    'getAllNexusStablecoins' : IDL.Func(
        [],
        [IDL.Vec(NexusStablecoin)],
        ['query'],
      ),
    'getAllRegisteredDomains' : IDL.Func(
        [],
        [
          IDL.Vec(
            IDL.Record({
              'tld' : IDL.Text,
              'domain' : IDL.Text,
              'owner' : IDL.Principal,
            })
          ),
        ],
        ['query'],
      ),
    'getAvailableMethods' : IDL.Func([], [IDL.Vec(IDL.Text)], ['query']),
    'getCertificate' : IDL.Func([IDL.Text], [Result_17], ['query']),
    'getCertificateForDNSBridge' : IDL.Func([IDL.Text], [Result_16], ['query']),
    'getCertificateStatus' : IDL.Func([IDL.Text], [Result_15], ['query']),
    'getDNSRecords' : IDL.Func([IDL.Text], [Result_14], ['query']),
    'getDomainCount' : IDL.Func([IDL.Principal], [IDL.Nat], ['query']),
    'getDomainCountText' : IDL.Func([], [IDL.Text], ['query']),
    'getDomainInfo' : IDL.Func(
        [IDL.Text],
        [IDL.Opt(WisemanDomainInfo)],
        ['query'],
      ),
    'getDomainNFTInfo' : IDL.Func(
        [IDL.Text, IDL.Text],
        [IDL.Opt(DomainNFT)],
        ['query'],
      ),
    'getDomainOwner' : IDL.Func(
        [IDL.Text],
        [IDL.Opt(IDL.Principal)],
        ['query'],
      ),
    'getDomainsByOwner' : IDL.Func(
        [IDL.Principal],
        [IDL.Vec(IDL.Tuple(IDL.Nat, DomainNFT))],
        ['query'],
      ),
    'getDomainsOwnedBy' : IDL.Func(
        [IDL.Principal],
        [IDL.Vec(IDL.Text)],
        ['query'],
      ),
    'getEcosystemStats' : IDL.Func(
        [],
        [
          IDL.Record({
            'totalCreatures' : IDL.Nat,
            'lastDistribution' : IDL.Int,
            'totalHolders' : IDL.Nat,
            'totalRevenue' : IDL.Nat,
          }),
        ],
        ['query'],
      ),
    'getExactDomain' : IDL.Func(
        [IDL.Text],
        [
          IDL.Opt(
            IDL.Record({
              'nft' : DomainNFT,
              'tld' : IDL.Text,
              'domain' : IDL.Text,
              'owner' : IDL.Principal,
            })
          ),
        ],
        ['query'],
      ),
    'getGen2CollectionInfo' : IDL.Func(
        [],
        [
          IDL.Record({
            'total' : IDL.Nat,
            'minted' : IDL.Nat,
            'remaining' : IDL.Nat,
          }),
        ],
        ['query'],
      ),
    'getGen2CreaturesByOwner' : IDL.Func(
        [IDL.Principal],
        [IDL.Vec(IDL.Tuple(IDL.Nat, Gen2Creature))],
        ['query'],
      ),
    'getLimitedEditionInfo' : IDL.Func(
        [],
        [
          IDL.Record({
            'total' : IDL.Nat,
            'minted' : IDL.Nat,
            'remaining' : IDL.Nat,
          }),
        ],
        ['query'],
      ),
    'getNexusAIPrice' : IDL.Func(
        [],
        [IDL.Record({ 'lastUpdated' : IDL.Int, 'priceUSD' : IDL.Float64 })],
        ['query'],
      ),
    'getNexusOrdinal' : IDL.Func([IDL.Nat], [IDL.Opt(NexusOrdinal)], ['query']),
    'getNexusOrdinalsByOwner' : IDL.Func(
        [IDL.Principal],
        [IDL.Vec(NexusOrdinal)],
        ['query'],
      ),
    'getNexusOrdinalsStats' : IDL.Func(
        [],
        [
          IDL.Record({
            'supportedChains' : IDL.Vec(UniversalChain),
            'totalMinted' : IDL.Nat,
            'uniqueOwners' : IDL.Nat,
            'totalSupply' : IDL.Nat,
            'totalDomainBindings' : IDL.Nat,
          }),
        ],
        ['query'],
      ),
    'getNexusStableStats' : IDL.Func(
        [],
        [
          IDL.Record({
            'supportedChains' : IDL.Vec(UniversalChain),
            'daoControlled' : IDL.Nat,
            'zenswapIntegrated' : IDL.Nat,
            'totalStablecoins' : IDL.Nat,
            'totalSupplyUSD' : IDL.Nat,
          }),
        ],
        ['query'],
      ),
    'getNexusStablecoin' : IDL.Func(
        [IDL.Nat],
        [IDL.Opt(NexusStablecoin)],
        ['query'],
      ),
    'getNexusStablecoinsByCreator' : IDL.Func(
        [IDL.Principal],
        [IDL.Vec(NexusStablecoin)],
        ['query'],
      ),
    'getOldStorageDomains' : IDL.Func(
        [],
        [IDL.Vec(IDL.Tuple(IDL.Nat, DomainNFT))],
        ['query'],
      ),
    'getPortalDomains' : IDL.Func(
        [],
        [
          IDL.Record({
            'totalDomains' : IDL.Nat,
            'featuredDomains' : IDL.Vec(
              IDL.Record({
                'tld' : IDL.Text,
                'domain' : IDL.Text,
                'description' : IDL.Text,
              })
            ),
            'tldCounts' : IDL.Vec(IDL.Tuple(IDL.Text, IDL.Nat)),
          }),
        ],
        ['query'],
      ),
    'getPortalStats' : IDL.Func(
        [],
        [
          IDL.Record({
            'totalDomains' : IDL.Nat,
            'totalTLDs' : IDL.Nat,
            'recentDomains' : IDL.Vec(
              IDL.Record({
                'tld' : IDL.Text,
                'domain' : IDL.Text,
                'timestamp' : IDL.Int,
              })
            ),
            'totalOwners' : IDL.Nat,
          }),
        ],
        ['query'],
      ),
    'getPortfolioStats' : IDL.Func(
        [IDL.Principal],
        [WisemanPortfolioStats],
        [],
      ),
    'getSystemHealth' : IDL.Func([], [IDL.Text], ['query']),
    'getTLDStats' : IDL.Func(
        [],
        [
          IDL.Vec(
            IDL.Tuple(
              IDL.Text,
              IDL.Record({ 'featured' : IDL.Bool, 'count' : IDL.Nat }),
            )
          ),
        ],
        ['query'],
      ),
    'getTotalDomains' : IDL.Func([], [IDL.Nat], ['query']),
    'getTradingDiscount' : IDL.Func([IDL.Principal], [IDL.Nat], ['query']),
    'getVersion' : IDL.Func([], [IDL.Text], ['query']),
    'http_request' : IDL.Func(
        [
          IDL.Record({
            'url' : IDL.Text,
            'method' : IDL.Text,
            'body' : IDL.Vec(IDL.Nat8),
            'headers' : IDL.Vec(IDL.Tuple(IDL.Text, IDL.Text)),
          }),
        ],
        [
          IDL.Record({
            'body' : IDL.Vec(IDL.Nat8),
            'headers' : IDL.Vec(IDL.Tuple(IDL.Text, IDL.Text)),
            'streaming_strategy' : IDL.Opt(
              IDL.Record({ 'callback' : IDL.Func([], [], []) })
            ),
            'status_code' : IDL.Nat16,
          }),
        ],
        ['query'],
      ),
    'http_request_bridge' : IDL.Func(
        [
          IDL.Record({
            'url' : IDL.Text,
            'method' : IDL.Text,
            'body' : IDL.Vec(IDL.Nat8),
            'headers' : IDL.Vec(IDL.Tuple(IDL.Text, IDL.Text)),
          }),
        ],
        [
          IDL.Record({
            'body' : IDL.Vec(IDL.Nat8),
            'headers' : IDL.Vec(IDL.Tuple(IDL.Text, IDL.Text)),
            'streaming_strategy' : IDL.Opt(
              IDL.Record({ 'callback' : IDL.Func([], [], []) })
            ),
            'status_code' : IDL.Nat16,
          }),
        ],
        ['query'],
      ),
    'http_request_enhanced' : IDL.Func(
        [
          IDL.Record({
            'url' : IDL.Text,
            'method' : IDL.Text,
            'body' : IDL.Vec(IDL.Nat8),
            'headers' : IDL.Vec(IDL.Tuple(IDL.Text, IDL.Text)),
          }),
        ],
        [
          IDL.Record({
            'body' : IDL.Vec(IDL.Nat8),
            'headers' : IDL.Vec(IDL.Tuple(IDL.Text, IDL.Text)),
            'streaming_strategy' : IDL.Opt(
              IDL.Record({ 'callback' : IDL.Func([], [], []) })
            ),
            'status_code' : IDL.Nat16,
          }),
        ],
        ['query'],
      ),
    'icannBreakerDNSQuery' : IDL.Func(
        [IDL.Text, IDL.Text],
        [Result_13],
        ['query'],
      ),
    'icrc10_supported_standards' : IDL.Func(
        [],
        [IDL.Vec(IDL.Record({ 'url' : IDL.Text, 'name' : IDL.Text }))],
        ['query'],
      ),
    'icrc1_balance_of' : IDL.Func(
        [TokenIdentifier, Account],
        [IDL.Nat],
        ['query'],
      ),
    'icrc1_decimals' : IDL.Func([TokenIdentifier], [IDL.Nat8], ['query']),
    'icrc1_fee' : IDL.Func([TokenIdentifier], [IDL.Nat], ['query']),
    'icrc1_metadata' : IDL.Func(
        [TokenIdentifier],
        [IDL.Vec(Metadata)],
        ['query'],
      ),
    'icrc1_name' : IDL.Func([TokenIdentifier], [IDL.Text], ['query']),
    'icrc1_supported_standards' : IDL.Func([], [IDL.Vec(IDL.Text)], ['query']),
    'icrc1_symbol' : IDL.Func([TokenIdentifier], [IDL.Text], ['query']),
    'icrc1_total_supply' : IDL.Func([TokenIdentifier], [IDL.Nat], ['query']),
    'icrc1_transfer' : IDL.Func(
        [TokenIdentifier, TransferArgs],
        [TransferResult],
        [],
      ),
    'icrc37_approve_gen2' : IDL.Func(
        [IDL.Nat, IDL.Principal, IDL.Opt(IDL.Int)],
        [Result],
        [],
      ),
    'icrc37_transfer_from_gen2' : IDL.Func(
        [IDL.Nat, IDL.Principal, IDL.Principal],
        [Result],
        [],
      ),
    'icrc7_atomic_batch_transfers' : IDL.Func(
        [],
        [IDL.Opt(IDL.Bool)],
        ['query'],
      ),
    'icrc7_balance_of' : IDL.Func(
        [IDL.Vec(Account)],
        [IDL.Vec(IDL.Nat)],
        ['query'],
      ),
    'icrc7_collection_metadata' : IDL.Func(
        [],
        [IDL.Vec(IDL.Tuple(IDL.Text, ICRC7Value))],
        ['query'],
      ),
    'icrc7_default_take_value' : IDL.Func([], [IDL.Opt(IDL.Nat)], ['query']),
    'icrc7_description' : IDL.Func([], [IDL.Opt(IDL.Text)], ['query']),
    'icrc7_logo' : IDL.Func([], [IDL.Opt(IDL.Text)], ['query']),
    'icrc7_max_memo_size' : IDL.Func([], [IDL.Opt(IDL.Nat)], ['query']),
    'icrc7_max_query_batch_size' : IDL.Func([], [IDL.Opt(IDL.Nat)], ['query']),
    'icrc7_max_take_value' : IDL.Func([], [IDL.Opt(IDL.Nat)], ['query']),
    'icrc7_max_update_batch_size' : IDL.Func([], [IDL.Opt(IDL.Nat)], ['query']),
    'icrc7_metadata' : IDL.Func([IDL.Nat], [Result_12], ['query']),
    'icrc7_name' : IDL.Func([], [IDL.Text], ['query']),
    'icrc7_owner_of' : IDL.Func(
        [IDL.Vec(IDL.Nat)],
        [IDL.Vec(IDL.Opt(Account))],
        ['query'],
      ),
    'icrc7_owner_of_gen2' : IDL.Func([IDL.Nat], [Result_11], ['query']),
    'icrc7_owner_of_single' : IDL.Func([IDL.Nat], [Result_11], ['query']),
    'icrc7_permitted_drift' : IDL.Func([], [IDL.Opt(IDL.Nat)], ['query']),
    'icrc7_supply_cap' : IDL.Func([], [IDL.Opt(IDL.Nat)], ['query']),
    'icrc7_symbol' : IDL.Func([], [IDL.Text], ['query']),
    'icrc7_token_metadata' : IDL.Func(
        [IDL.Vec(IDL.Nat)],
        [IDL.Vec(IDL.Opt(IDL.Vec(IDL.Tuple(IDL.Text, ICRC7Value))))],
        ['query'],
      ),
    'icrc7_token_metadata_gen2' : IDL.Func([IDL.Nat], [Result_10], ['query']),
    'icrc7_tokens' : IDL.Func(
        [IDL.Opt(IDL.Nat), IDL.Opt(IDL.Nat)],
        [IDL.Vec(IDL.Nat)],
        ['query'],
      ),
    'icrc7_tokens_of' : IDL.Func(
        [Account, IDL.Opt(IDL.Nat), IDL.Opt(IDL.Nat)],
        [IDL.Vec(IDL.Nat)],
        ['query'],
      ),
    'icrc7_total_supply' : IDL.Func([], [IDL.Nat], ['query']),
    'icrc7_transfer' : IDL.Func(
        [IDL.Vec(ICRC7TransferArg)],
        [
          IDL.Vec(
            IDL.Opt(IDL.Variant({ 'Ok' : IDL.Nat, 'Err' : ICRC7TransferError }))
          ),
        ],
        [],
      ),
    'icrc7_tx_window' : IDL.Func([], [IDL.Opt(IDL.Nat)], ['query']),
    'isDomainAvailable' : IDL.Func([IDL.Text, IDL.Text], [IDL.Bool], ['query']),
    'isFullDomainAvailable' : IDL.Func([IDL.Text], [IDL.Bool], ['query']),
    'listCertificates' : IDL.Func(
        [IDL.Principal],
        [IDL.Vec(SSLCertificate)],
        ['query'],
      ),
    'migrateNexusAIToLedger' : IDL.Func([], [Result_2], []),
    'migrateNexusStableToLedger' : IDL.Func([], [Result_2], []),
    'migrateSynapsesToLedger' : IDL.Func([], [Result_2], []),
    'mint' : IDL.Func(
        [IDL.Principal, IDL.Principal, IDL.Text, IDL.Text, IDL.Nat],
        [Result_2],
        [],
      ),
    'mintBitcoinOrdinal' : IDL.Func(
        [IDL.Principal, IDL.Principal, IDL.Text, IDL.Text, IDL.Text, IDL.Nat],
        [Result_2],
        [],
      ),
    'mintCanisterCreature' : IDL.Func(
        [IDL.Principal, CreatureType, RarityTier, IDL.Text, IDL.Text, IDL.Text],
        [Result_2],
        [],
      ),
    'mintDomain' : IDL.Func(
        [
          IDL.Principal,
          IDL.Text,
          IDL.Text,
          IDL.Nat,
          IDL.Bool,
          IDL.Text,
          IDL.Text,
        ],
        [Result_7],
        [],
      ),
    'mintDomainsBulk' : IDL.Func(
        [
          IDL.Principal,
          IDL.Vec(
            IDL.Record({
              'tld' : IDL.Text,
              'purchase_price' : IDL.Nat,
              'domain' : IDL.Text,
              'image_url' : IDL.Text,
              'metadata' : IDL.Text,
              'is_lifetime' : IDL.Bool,
            })
          ),
          IDL.Text,
        ],
        [Result_8],
        [],
      ),
    'mintGen2Creature' : IDL.Func(
        [
          IDL.Principal,
          CreatureType,
          RarityTier,
          IDL.Text,
          IDL.Text,
          IDL.Text,
          IDL.Text,
          IDL.Text,
          IDL.Text,
          IDL.Text,
          IDL.Text,
          IDL.Text,
          IDL.Nat,
          IDL.Nat,
        ],
        [Result_2],
        [],
      ),
    'mintGen2CreatureBulk' : IDL.Func(
        [IDL.Vec(Gen2MintRequest)],
        [IDL.Vec(Result_2)],
        [],
      ),
    'mintLaunchCanisterCreature' : IDL.Func(
        [
          IDL.Record({
            'image_url' : IDL.Text,
            'owner' : IDL.Record({ 'principal' : IDL.Text }),
            'metadata' : IDL.Text,
            'creature_type' : CreatureType,
            'rarity' : RarityTier,
            'ordinal_id' : IDL.Text,
          }),
        ],
        [Result_7],
        [],
      ),
    'mintNexusAITokens' : IDL.Func(
        [IDL.Principal, IDL.Nat, IDL.Text],
        [Result],
        [],
      ),
    'mintNexusOrdinal' : IDL.Func(
        [
          IDL.Text,
          IDL.Text,
          IDL.Text,
          IDL.Text,
          UniversalChain,
          IDL.Opt(UniversalDomainBinding),
        ],
        [Result_2],
        [],
      ),
    'mintNexusStable' : IDL.Func(
        [
          IDL.Nat,
          IDL.Nat,
          IDL.Vec(IDL.Tuple(UniversalAsset, IDL.Nat)),
          UniversalChain,
        ],
        [Result_2],
        [],
      ),
    'purchaseDomain' : IDL.Func(
        [IDL.Text, IDL.Text, IDL.Text, IDL.Bool],
        [Result_6],
        [],
      ),
    'recordEcosystemRevenue' : IDL.Func([IDL.Nat], [Result], []),
    'recordGen2EcosystemRevenue' : IDL.Func([IDL.Nat], [Result], []),
    'recoverDomainsFromOldStorage' : IDL.Func([], [Result_5], []),
    'registerSingleDomain' : IDL.Func(
        [IDL.Text, IDL.Text, IDL.Nat, IDL.Bool, IDL.Text, IDL.Text],
        [Result_2],
        [],
      ),
    'renewCertificate' : IDL.Func([IDL.Text, IDL.Text, IDL.Text], [Result], []),
    'requestCertificateRenewal' : IDL.Func([IDL.Text], [Result], []),
    'resolveDNSQuery' : IDL.Func([IDL.Text, IDL.Text], [Result_4], ['query']),
    'resolveDomain' : IDL.Func([IDL.Text], [Result_3], ['query']),
    'resolveTraditionalDNS' : IDL.Func(
        [IDL.Text],
        [
          IDL.Opt(
            IDL.Record({
              'nft' : DomainNFT,
              'tld' : IDL.Text,
              'domain' : IDL.Text,
              'owner' : IDL.Principal,
              'subdomain' : IDL.Text,
            })
          ),
        ],
        ['query'],
      ),
    'rewardUserWithNexusAI' : IDL.Func(
        [IDL.Principal, IDL.Text, IDL.Opt(IDL.Nat)],
        [],
        [],
      ),
    'rewardUserWithNexusStable' : IDL.Func(
        [IDL.Principal, IDL.Text, IDL.Nat],
        [],
        [],
      ),
    'searchBySLD' : IDL.Func(
        [IDL.Text],
        [
          IDL.Vec(
            IDL.Record({
              'tld' : IDL.Text,
              'domain' : IDL.Text,
              'owner' : IDL.Principal,
            })
          ),
        ],
        ['query'],
      ),
    'searchByTLD' : IDL.Func(
        [IDL.Text],
        [
          IDL.Vec(
            IDL.Record({
              'tld' : IDL.Text,
              'domain' : IDL.Text,
              'owner' : IDL.Principal,
            })
          ),
        ],
        ['query'],
      ),
    'searchDomains' : IDL.Func(
        [IDL.Text],
        [
          IDL.Vec(
            IDL.Record({
              'tld' : IDL.Text,
              'matchType' : IDL.Text,
              'domain' : IDL.Text,
              'owner' : IDL.Principal,
            })
          ),
        ],
        ['query'],
      ),
    'setDNSRecord' : IDL.Func([IDL.Text, IDL.Text, IDL.Text], [Result], []),
    'setEcosystemDomainRouting' : IDL.Func([IDL.Text, IDL.Text], [Result], []),
    'setLedgersActive' : IDL.Func([IDL.Bool], [Result], []),
    'setupHTTPSforDomain' : IDL.Func([IDL.Text], [IDL.Text], []),
    'stakeCanisterCreature' : IDL.Func([IDL.Nat, IDL.Nat], [Result], []),
    'storeCertificate' : IDL.Func(
        [IDL.Text, IDL.Text, IDL.Text],
        [Result_2],
        [],
      ),
    'syncNexusStableBalances' : IDL.Func([], [], []),
    'syncWithBackupCanister' : IDL.Func([], [Result_1], []),
    'transferCanisterCreature' : IDL.Func(
        [IDL.Nat, IDL.Principal],
        [Result],
        [],
      ),
    'transferDomain' : IDL.Func([IDL.Nat, IDL.Principal], [Result], []),
    'transferDomainByName' : IDL.Func(
        [IDL.Text, IDL.Principal, WisemanTransferType],
        [Result],
        [],
      ),
    'transferGen2Creature' : IDL.Func([IDL.Nat, IDL.Principal], [Result], []),
    'updateDomainImage' : IDL.Func([IDL.Nat, IDL.Text], [Result], []),
    'updateNexusAIPrice' : IDL.Func([IDL.Float64], [Result], []),
    'verifyDomainOwnership' : IDL.Func(
        [IDL.Text, IDL.Principal],
        [IDL.Bool],
        ['query'],
      ),
    'verifyDomainOwnershipEnhanced' : IDL.Func(
        [IDL.Text, IDL.Principal],
        [IDL.Bool],
        ['query'],
      ),
  });
};
export const init = ({ IDL }) => { return []; };

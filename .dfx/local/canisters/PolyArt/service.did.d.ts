import type { Principal } from '@dfinity/principal';
import type { ActorMethod } from '@dfinity/agent';
import type { IDL } from '@dfinity/candid';

export interface AIMarketAnalysis {
  'crossChainArbitrage' : Array<ArbitrageOpportunity>,
  'liquidityOptimization' : LiquidityStrategy,
  'riskMitigation' : Array<RiskFactor>,
  'predictedDirection' : MarketDirection,
  'confidenceScore' : number,
  'marketVolatility' : number,
  'optimalPegAdjustment' : number,
  'timestamp' : bigint,
}
export interface AINetworkConfig {
  'predictionHorizon' : bigint,
  'crossChainAnalysis' : boolean,
  'marketSentimentWeight' : number,
  'realTimeOptimization' : boolean,
  'riskAssessmentLevel' : bigint,
  'learningRate' : number,
  'neuralLayers' : bigint,
}
export type AIStabilizationLevel = { 'Aggressive' : number } |
  { 'QuantumAI' : QuantumAIConfig } |
  { 'Balanced' : number } |
  { 'Conservative' : number } |
  { 'UltraPrecise' : number } |
  { 'NeuralNetwork' : AINetworkConfig };
export interface Account {
  'owner' : Principal,
  'subaccount' : [] | [Uint8Array | number[]],
}
export interface ArbitrageOpportunity {
  'sourceChain' : UniversalChain,
  'executionTimeMs' : bigint,
  'targetChain' : UniversalChain,
  'riskLevel' : number,
  'profitPercent' : number,
}
export interface CanisterCreature {
  'id' : bigint,
  'image_url' : string,
  'owner' : Principal,
  'metadata' : string,
  'accumulated_revenue' : bigint,
  'staking_multiplier' : bigint,
  'minted_timestamp' : bigint,
  'trading_fee_discount' : bigint,
  'creature_type' : CreatureType,
  'last_claim_timestamp' : bigint,
  'is_staked' : boolean,
  'rarity' : RarityTier,
  'ordinal_id' : string,
  'stake_unlock_time' : [] | [bigint],
}
export type CertificateStatus = { 'Expiring' : null } |
  { 'Valid' : null } |
  { 'PendingRenewal' : null } |
  { 'Revoked' : null } |
  { 'Expired' : null };
export interface ChainOptimization {
  'slippageTolerance' : number,
  'rebalanceFrequency' : bigint,
  'enabled' : boolean,
  'aiModelVersion' : string,
}
export type CollateralStrategy = { 'OverCollateralized' : number } |
  { 'Algorithmic' : null } |
  { 'Fractional' : number } |
  { 'Hybrid' : number };
export type CreatureType = { 'Bear' : null } |
  { 'Bull' : null };
export interface CrossChainAI {
  'chainsMonitored' : Array<UniversalChain>,
  'liquidityOptimization' : boolean,
  'gasPriceOptimization' : boolean,
  'arbitrageDetection' : boolean,
  'bridgeOptimization' : boolean,
}
export interface DNSResponse {
  'ttl' : bigint,
  'record_type' : string,
  'domain' : string,
  'value' : string,
  'authority' : boolean,
}
export interface DomainNFT {
  'id' : bigint,
  'tld' : string,
  'purchase_price' : bigint,
  'dns_records' : Array<[string, string]>,
  'domain' : string,
  'image_url' : string,
  'owner' : Principal,
  'metadata' : string,
  'last_resolution_check' : bigint,
  'transfer_count' : bigint,
  'expiry_timestamp' : [] | [bigint],
  'registrar' : Principal,
  'registration_timestamp' : bigint,
  'is_lifetime' : boolean,
}
export interface EmergencyProtocol {
  'triggerCondition' : string,
  'action' : string,
  'autoExecute' : boolean,
  'severity' : bigint,
  'protocolName' : string,
}
export interface LiquidityStrategy {
  'yieldOptimization' : boolean,
  'emergencyReserves' : number,
  'optimalPoolDistribution' : Array<[UniversalChain, number]>,
  'rebalanceThreshold' : number,
}
export type MarketDirection = { 'Sideways' : number } |
  { 'Bearish' : number } |
  { 'Volatile' : number } |
  { 'Bullish' : number };
export type Metadata = { 'Int' : [string, bigint] } |
  { 'Nat' : [string, bigint] } |
  { 'Blob' : [string, Uint8Array | number[]] } |
  { 'Text' : [string, string] };
export interface NFT {
  'id' : bigint,
  'image_url' : string,
  'owner' : Principal,
  'metadata' : string,
  'is_bitcoin_ordinal' : boolean,
  'artist' : Principal,
  'royalty' : bigint,
  'ordinal_id' : [] | [string],
}
export interface NexusOrdinal {
  'id' : bigint,
  'revenueShare' : number,
  'collateralAssets' : Array<UniversalAsset>,
  'availableChains' : Array<UniversalChain>,
  'stakingPositions' : Array<string>,
  'creator' : Principal,
  'contentHash' : string,
  'collectionId' : [] | [string],
  'nexusManaged' : boolean,
  'owner' : Principal,
  'yieldGenerated' : bigint,
  'domainBindings' : Array<UniversalDomainBinding>,
  'baseValue' : bigint,
  'name' : string,
  'createdAt' : bigint,
  'lastUpdated' : bigint,
  'crossChainMoves' : bigint,
  'autoOptimize' : boolean,
  'description' : string,
  'totalRevenueEarned' : bigint,
  'tradingFeeDiscount' : number,
  'imageUrl' : string,
  'currentChain' : UniversalChain,
  'exclusiveAccess' : Array<string>,
  'attributes' : Array<[string, string]>,
  'animationUrl' : [] | [string],
  'lastRevenueDistribution' : bigint,
  'riskProfile' : number,
  'transferCount' : bigint,
  'stakingBonus' : number,
  'externalUrl' : [] | [string],
  'stakingPower' : bigint,
  'defiPositions' : Array<string>,
  'creationChain' : UniversalChain,
  'dynamicValue' : bigint,
  'primaryDomain' : [] | [string],
}
export interface NexusStablecoin {
  'id' : bigint,
  'supportedChains' : Array<UniversalChain>,
  'daoControlled' : boolean,
  'autoArbitrageEnabled' : boolean,
  'zenswapIntegrated' : boolean,
  'currentPrice' : number,
  'aiGovernanceAssistance' : boolean,
  'creator' : Principal,
  'neuralNetworkVersion' : string,
  'governanceToken' : [] | [string],
  'predictiveModeling' : PredictiveModel,
  'chainContracts' : Array<[UniversalChain, string]>,
  'rebalanceCount' : bigint,
  'aiAccuracy' : number,
  'tradingPairs' : Array<string>,
  'aiStabilizationLevel' : AIStabilizationLevel,
  'name' : string,
  'intelligenceLevel' : bigint,
  'createdAt' : bigint,
  'pegTarget' : StablecoinPeg,
  'tradingFeeStructure' : string,
  'aiTradingSignals' : Array<TradingSignal>,
  'isLive' : boolean,
  'totalSupply' : bigint,
  'riskManagement' : RiskManagementAI,
  'nexusAIEnabled' : boolean,
  'isActive' : boolean,
  'collateralStrategy' : CollateralStrategy,
  'chainOptimization' : Array<[UniversalChain, ChainOptimization]>,
  'aiNetworkConfig' : [] | [AINetworkConfig],
  'defiIntegrations' : Array<string>,
  'crossChainIntelligence' : CrossChainAI,
  'lastRebalance' : bigint,
  'emergencyProtocols' : Array<EmergencyProtocol>,
  'stabilizationSuccess' : number,
  'profitFromAI' : bigint,
  'maxSupply' : bigint,
  'realTimeAnalysis' : AIMarketAnalysis,
  'pegDeviation' : number,
  'quantumAIConfig' : [] | [QuantumAIConfig],
  'domainBinding' : [] | [UniversalDomainBinding],
  'symbol' : string,
  'revenueGenerated' : bigint,
  'liquidityPools' : Array<[string, bigint]>,
  'sentimentAnalysis' : SentimentData,
}
export interface PredictiveModel {
  'timeHorizons' : Array<bigint>,
  'lastUpdated' : bigint,
  'modelVersion' : string,
  'accuracyScores' : Array<number>,
  'trainingDataSize' : bigint,
}
export interface QuantumAIConfig {
  'quantumErrorCorrection' : boolean,
  'entanglementFactors' : Array<number>,
  'quantumProcessors' : bigint,
  'superpositionOptimization' : boolean,
  'parallelUniverseModeling' : boolean,
}
export type RarityTier = { 'Epic' : null } |
  { 'Rare' : null } |
  { 'Legendary' : null } |
  { 'Common' : null };
export type Result = { 'ok' : null } |
  { 'err' : string };
export type Result_1 = { 'ok' : { 'failed' : bigint, 'synced' : bigint } } |
  { 'err' : string };
export type Result_10 = { 'ok' : Principal } |
  { 'err' : string };
export type Result_11 = { 'ok' : NFT } |
  { 'err' : string };
export type Result_12 = { 'ok' : string } |
  { 'err' : string };
export type Result_13 = { 'ok' : Array<[string, string]> } |
  { 'err' : string };
export type Result_14 = { 'ok' : CertificateStatus } |
  { 'err' : string };
export type Result_15 = {
    'ok' : { 'certificate' : string, 'privateKey' : string }
  } |
  { 'err' : string };
export type Result_16 = { 'ok' : SSLCertificate } |
  { 'err' : string };
export type Result_17 = {
    'ok' : { 'skipped' : bigint, 'errors' : bigint, 'registered' : bigint }
  } |
  { 'err' : string };
export type Result_18 = { 'ok' : { 'successCount' : bigint } } |
  { 'err' : string };
export type Result_2 = { 'ok' : bigint } |
  { 'err' : string };
export type Result_3 = {
    'ok' : { 'records' : Array<[string, string]>, 'owner' : Principal }
  } |
  { 'err' : string };
export type Result_4 = { 'ok' : DNSResponse } |
  { 'err' : string };
export type Result_5 = { 'ok' : { 'recovered' : bigint, 'skipped' : bigint } } |
  { 'err' : string };
export type Result_6 = {
    'ok' : { 'tokenId' : bigint, 'price' : bigint, 'transactionId' : string }
  } |
  { 'err' : string };
export type Result_7 = { 'ok' : { 'tokenId' : bigint } } |
  { 'err' : string };
export type Result_8 = {
    'ok' : { 'tokenIds' : Array<bigint>, 'count' : bigint }
  } |
  { 'err' : string };
export interface RiskFactor {
  'riskType' : string,
  'autoExecute' : boolean,
  'mitigation' : string,
  'severity' : number,
}
export interface RiskManagementAI {
  'emergencyThresholds' : Array<number>,
  'activeRisks' : Array<RiskFactor>,
  'historicalPerformance' : Array<number>,
  'riskScore' : number,
  'autoMitigation' : boolean,
}
export interface SSLCertificate {
  'id' : bigint,
  'status' : CertificateStatus,
  'auto_renew' : boolean,
  'certificate' : string,
  'domain' : string,
  'issued_timestamp' : bigint,
  'certificate_chain' : Array<string>,
  'last_renewal_check' : bigint,
  'expiry_timestamp' : bigint,
  'private_key' : string,
  'issuer' : string,
}
export interface SentimentData {
  'whaleActivityScore' : number,
  'overallSentiment' : number,
  'institutionalSentiment' : number,
  'socialMediaScore' : number,
  'newsAnalysis' : Array<string>,
}
export type StablecoinPeg = { 'BTC' : null } |
  { 'EUR' : null } |
  { 'USD' : null } |
  { 'GOLD' : null } |
  { 'CUSTOM' : string };
export type TokenIdentifier = { 'NexusStable' : null } |
  { 'NexusAI' : null } |
  { 'SYNAPSES' : null };
export interface TradingSignal {
  'timeframe' : bigint,
  'timestamp' : bigint,
  'signal' : string,
  'expectedProfit' : number,
  'confidence' : number,
  'riskLevel' : number,
}
export interface TransferArgs {
  'to' : Account,
  'fee' : [] | [bigint],
  'memo' : [] | [Uint8Array | number[]],
  'from_subaccount' : [] | [Uint8Array | number[]],
  'created_at_time' : [] | [bigint],
  'amount' : bigint,
}
export type TransferError = {
    'GenericError' : { 'message' : string, 'error_code' : bigint }
  } |
  { 'TemporarilyUnavailable' : null } |
  { 'BadBurn' : { 'min_burn_amount' : bigint } } |
  { 'Duplicate' : { 'duplicate_of' : bigint } } |
  { 'BadFee' : { 'expected_fee' : bigint } } |
  { 'CreatedInFuture' : { 'ledger_time' : bigint } } |
  { 'TooOld' : null } |
  { 'InsufficientFunds' : { 'balance' : bigint } };
export type TransferResult = { 'ok' : bigint } |
  { 'err' : TransferError };
export interface UniversalAsset {
  'decimals' : bigint,
  'chain' : UniversalChain,
  'isNative' : boolean,
  'symbol' : string,
  'contractAddress' : [] | [string],
  'nexusSupported' : boolean,
}
export type UniversalChain = string;
export interface UniversalDomainBinding {
  'tld' : UniversalTLD,
  'fullDomain' : string,
  'domain' : string,
  'nexusOptimized' : boolean,
  'expiryTime' : [] | [bigint],
  'bindingBenefits' : Array<string>,
  'chainAffinity' : [] | [UniversalChain],
  'bindingType' : string,
}
export type UniversalTLD = string;
export interface WisemanDomainInfo {
  'tld' : string,
  'expiresAt' : [] | [bigint],
  'domain' : string,
  'owner' : Principal,
  'metadata' : WisemanDomainMetadata,
  'transferHistory' : Array<WisemanTransferRecord>,
  'registeredAt' : bigint,
  'isLifetime' : boolean,
}
export interface WisemanDomainMetadata {
  'website_url' : [] | [string],
  'purchase_price' : bigint,
  'market_value' : [] | [bigint],
  'image_url' : string,
  'name' : string,
  'tags' : Array<string>,
  'description' : string,
  'social_links' : Array<[string, string]>,
}
export interface WisemanPortfolioStats {
  'totalValue' : bigint,
  'totalDomains' : bigint,
  'recentActivity' : Array<WisemanTransferRecord>,
  'lifetimeDomains' : bigint,
  'expiringDomains' : bigint,
  'topTLDs' : Array<[string, bigint]>,
}
export interface WisemanTransferRecord {
  'toOwner' : Principal,
  'transferType' : WisemanTransferType,
  'timestamp' : bigint,
  'txHash' : [] | [string],
  'fromOwner' : Principal,
}
export type WisemanTransferType = { 'Inheritance' : null } |
  { 'Gift' : null } |
  { 'Sale' : bigint } |
  { 'Transfer' : null };
export interface _SERVICE {
  'adminMintNexusAI' : ActorMethod<[Principal, bigint, string], Result>,
  'adminMintNexusStable' : ActorMethod<[Principal, bigint, string], Result>,
  'adminMintSynapses' : ActorMethod<[Principal, bigint, string], Result>,
  'applyCertificateToHTTPS' : ActorMethod<[string], Result>,
  'batchDomainCheck' : ActorMethod<
    [Array<string>],
    Array<[string, [] | [Principal]]>
  >,
  'batchSetDNSRecords' : ActorMethod<
    [Array<[string, string, string]>],
    Result_18
  >,
  'batchUpdateDomainImages' : ActorMethod<[Array<[bigint, string]>], Result_2>,
  'batchVerifyOwnership' : ActorMethod<
    [Array<string>, Principal],
    Array<[string, boolean]>
  >,
  'bulkRegisterDomainsGlobally' : ActorMethod<[], Result_17>,
  'burnNexusAITokens' : ActorMethod<[bigint, string], Result>,
  'calculateRevenueShare' : ActorMethod<[bigint], bigint>,
  'createNexusStablecoin' : ActorMethod<
    [
      string,
      string,
      StablecoinPeg,
      bigint,
      CollateralStrategy,
      AIStabilizationLevel,
      Array<UniversalChain>,
      [] | [UniversalDomainBinding],
    ],
    Result_2
  >,
  'distributeListingRevenue' : ActorMethod<[string, bigint, string], Result>,
  'distributeRevenue' : ActorMethod<[bigint, string], Result>,
  'enableHTTPSForDomain' : ActorMethod<[string], Result_12>,
  'generateSelfSignedCertificate' : ActorMethod<[string], Result_2>,
  'getAllCanisterCreatures' : ActorMethod<
    [],
    Array<[bigint, CanisterCreature]>
  >,
  'getAllDomainNFTs' : ActorMethod<[], Array<[bigint, DomainNFT]>>,
  'getAllDomainsBy' : ActorMethod<[Principal], Array<WisemanDomainInfo>>,
  'getAllDomainsIncludingOld' : ActorMethod<
    [],
    {
      'current_storage' : Array<[bigint, DomainNFT]>,
      'total_count' : bigint,
      'old_storage' : Array<[bigint, DomainNFT]>,
    }
  >,
  'getAllNFTs' : ActorMethod<[], Array<[bigint, NFT]>>,
  'getAllNexusOrdinals' : ActorMethod<[], Array<NexusOrdinal>>,
  'getAllNexusStablecoins' : ActorMethod<[], Array<NexusStablecoin>>,
  'getAllRegisteredDomains' : ActorMethod<
    [],
    Array<{ 'tld' : string, 'domain' : string, 'owner' : Principal }>
  >,
  'getAvailableMethods' : ActorMethod<[], Array<string>>,
  'getCertificate' : ActorMethod<[string], Result_16>,
  'getCertificateForDNSBridge' : ActorMethod<[string], Result_15>,
  'getCertificateStatus' : ActorMethod<[string], Result_14>,
  'getDNSRecords' : ActorMethod<[string], Result_13>,
  'getDomainCount' : ActorMethod<[Principal], bigint>,
  'getDomainCountText' : ActorMethod<[], string>,
  'getDomainInfo' : ActorMethod<[string], [] | [WisemanDomainInfo]>,
  'getDomainNFTInfo' : ActorMethod<[string, string], [] | [DomainNFT]>,
  'getDomainOwner' : ActorMethod<[string], [] | [Principal]>,
  'getDomainsByOwner' : ActorMethod<[Principal], Array<[bigint, DomainNFT]>>,
  'getDomainsOwnedBy' : ActorMethod<[Principal], Array<string>>,
  'getEcosystemStats' : ActorMethod<
    [],
    {
      'totalCreatures' : bigint,
      'lastDistribution' : bigint,
      'totalHolders' : bigint,
      'totalRevenue' : bigint,
    }
  >,
  'getExactDomain' : ActorMethod<
    [string],
    [] | [
      {
        'nft' : DomainNFT,
        'tld' : string,
        'domain' : string,
        'owner' : Principal,
      }
    ]
  >,
  'getLimitedEditionInfo' : ActorMethod<
    [],
    { 'total' : bigint, 'minted' : bigint, 'remaining' : bigint }
  >,
  'getNexusAIPrice' : ActorMethod<
    [],
    { 'lastUpdated' : bigint, 'priceUSD' : number }
  >,
  'getNexusOrdinal' : ActorMethod<[bigint], [] | [NexusOrdinal]>,
  'getNexusOrdinalsByOwner' : ActorMethod<[Principal], Array<NexusOrdinal>>,
  'getNexusOrdinalsStats' : ActorMethod<
    [],
    {
      'supportedChains' : Array<UniversalChain>,
      'totalMinted' : bigint,
      'uniqueOwners' : bigint,
      'totalSupply' : bigint,
      'totalDomainBindings' : bigint,
    }
  >,
  'getNexusStableStats' : ActorMethod<
    [],
    {
      'supportedChains' : Array<UniversalChain>,
      'daoControlled' : bigint,
      'zenswapIntegrated' : bigint,
      'totalStablecoins' : bigint,
      'totalSupplyUSD' : bigint,
    }
  >,
  'getNexusStablecoin' : ActorMethod<[bigint], [] | [NexusStablecoin]>,
  'getNexusStablecoinsByCreator' : ActorMethod<
    [Principal],
    Array<NexusStablecoin>
  >,
  'getOldStorageDomains' : ActorMethod<[], Array<[bigint, DomainNFT]>>,
  'getPortalDomains' : ActorMethod<
    [],
    {
      'totalDomains' : bigint,
      'featuredDomains' : Array<
        { 'tld' : string, 'domain' : string, 'description' : string }
      >,
      'tldCounts' : Array<[string, bigint]>,
    }
  >,
  'getPortalStats' : ActorMethod<
    [],
    {
      'totalDomains' : bigint,
      'totalTLDs' : bigint,
      'recentDomains' : Array<
        { 'tld' : string, 'domain' : string, 'timestamp' : bigint }
      >,
      'totalOwners' : bigint,
    }
  >,
  'getPortfolioStats' : ActorMethod<[Principal], WisemanPortfolioStats>,
  'getSystemHealth' : ActorMethod<[], string>,
  'getTLDStats' : ActorMethod<
    [],
    Array<[string, { 'featured' : boolean, 'count' : bigint }]>
  >,
  'getTotalDomains' : ActorMethod<[], bigint>,
  'getTradingDiscount' : ActorMethod<[Principal], bigint>,
  'getVersion' : ActorMethod<[], string>,
  'http_request' : ActorMethod<
    [
      {
        'url' : string,
        'method' : string,
        'body' : Uint8Array | number[],
        'headers' : Array<[string, string]>,
      },
    ],
    {
      'body' : Uint8Array | number[],
      'headers' : Array<[string, string]>,
      'streaming_strategy' : [] | [{ 'callback' : [Principal, string] }],
      'status_code' : number,
    }
  >,
  'http_request_bridge' : ActorMethod<
    [
      {
        'url' : string,
        'method' : string,
        'body' : Uint8Array | number[],
        'headers' : Array<[string, string]>,
      },
    ],
    {
      'body' : Uint8Array | number[],
      'headers' : Array<[string, string]>,
      'streaming_strategy' : [] | [{ 'callback' : [Principal, string] }],
      'status_code' : number,
    }
  >,
  'http_request_enhanced' : ActorMethod<
    [
      {
        'url' : string,
        'method' : string,
        'body' : Uint8Array | number[],
        'headers' : Array<[string, string]>,
      },
    ],
    {
      'body' : Uint8Array | number[],
      'headers' : Array<[string, string]>,
      'streaming_strategy' : [] | [{ 'callback' : [Principal, string] }],
      'status_code' : number,
    }
  >,
  'icannBreakerDNSQuery' : ActorMethod<[string, string], Result_12>,
  'icrc1_balance_of' : ActorMethod<[TokenIdentifier, Account], bigint>,
  'icrc1_decimals' : ActorMethod<[TokenIdentifier], number>,
  'icrc1_fee' : ActorMethod<[TokenIdentifier], bigint>,
  'icrc1_metadata' : ActorMethod<[TokenIdentifier], Array<Metadata>>,
  'icrc1_name' : ActorMethod<[TokenIdentifier], string>,
  'icrc1_supported_standards' : ActorMethod<[], Array<string>>,
  'icrc1_symbol' : ActorMethod<[TokenIdentifier], string>,
  'icrc1_total_supply' : ActorMethod<[TokenIdentifier], bigint>,
  'icrc1_transfer' : ActorMethod<
    [TokenIdentifier, TransferArgs],
    TransferResult
  >,
  'icrc7_metadata' : ActorMethod<[bigint], Result_11>,
  'icrc7_owner_of' : ActorMethod<[bigint], Result_10>,
  'isDomainAvailable' : ActorMethod<[string, string], boolean>,
  'isFullDomainAvailable' : ActorMethod<[string], boolean>,
  'listCertificates' : ActorMethod<[Principal], Array<SSLCertificate>>,
  'migrateNexusAIToLedger' : ActorMethod<[], Result_2>,
  'migrateNexusStableToLedger' : ActorMethod<[], Result_2>,
  'migrateSynapsesToLedger' : ActorMethod<[], Result_2>,
  'mint' : ActorMethod<
    [Principal, Principal, string, string, bigint],
    Result_2
  >,
  'mintBitcoinOrdinal' : ActorMethod<
    [Principal, Principal, string, string, string, bigint],
    Result_2
  >,
  'mintCanisterCreature' : ActorMethod<
    [Principal, CreatureType, RarityTier, string, string, string],
    Result_2
  >,
  'mintDomain' : ActorMethod<
    [Principal, string, string, bigint, boolean, string, string],
    Result_7
  >,
  'mintDomainsBulk' : ActorMethod<
    [
      Principal,
      Array<
        {
          'tld' : string,
          'purchase_price' : bigint,
          'domain' : string,
          'image_url' : string,
          'metadata' : string,
          'is_lifetime' : boolean,
        }
      >,
      string,
    ],
    Result_8
  >,
  'mintLaunchCanisterCreature' : ActorMethod<
    [
      {
        'image_url' : string,
        'owner' : { 'principal' : string },
        'metadata' : string,
        'creature_type' : CreatureType,
        'rarity' : RarityTier,
        'ordinal_id' : string,
      },
    ],
    Result_7
  >,
  'mintNexusAITokens' : ActorMethod<[Principal, bigint, string], Result>,
  'mintNexusOrdinal' : ActorMethod<
    [
      string,
      string,
      string,
      string,
      UniversalChain,
      [] | [UniversalDomainBinding],
    ],
    Result_2
  >,
  'mintNexusStable' : ActorMethod<
    [bigint, bigint, Array<[UniversalAsset, bigint]>, UniversalChain],
    Result_2
  >,
  'purchaseDomain' : ActorMethod<[string, string, string, boolean], Result_6>,
  'recordEcosystemRevenue' : ActorMethod<[bigint], Result>,
  'recoverDomainsFromOldStorage' : ActorMethod<[], Result_5>,
  'registerSingleDomain' : ActorMethod<
    [string, string, bigint, boolean, string, string],
    Result_2
  >,
  'renewCertificate' : ActorMethod<[string, string, string], Result>,
  'requestCertificateRenewal' : ActorMethod<[string], Result>,
  'resolveDNSQuery' : ActorMethod<[string, string], Result_4>,
  'resolveDomain' : ActorMethod<[string], Result_3>,
  'resolveTraditionalDNS' : ActorMethod<
    [string],
    [] | [
      {
        'nft' : DomainNFT,
        'tld' : string,
        'domain' : string,
        'owner' : Principal,
        'subdomain' : string,
      }
    ]
  >,
  'rewardUserWithNexusAI' : ActorMethod<
    [Principal, string, [] | [bigint]],
    undefined
  >,
  'rewardUserWithNexusStable' : ActorMethod<
    [Principal, string, bigint],
    undefined
  >,
  'searchBySLD' : ActorMethod<
    [string],
    Array<{ 'tld' : string, 'domain' : string, 'owner' : Principal }>
  >,
  'searchByTLD' : ActorMethod<
    [string],
    Array<{ 'tld' : string, 'domain' : string, 'owner' : Principal }>
  >,
  'searchDomains' : ActorMethod<
    [string],
    Array<
      {
        'tld' : string,
        'matchType' : string,
        'domain' : string,
        'owner' : Principal,
      }
    >
  >,
  'setDNSRecord' : ActorMethod<[string, string, string], Result>,
  'setEcosystemDomainRouting' : ActorMethod<[string, string], Result>,
  'setLedgersActive' : ActorMethod<[boolean], Result>,
  'setupHTTPSforDomain' : ActorMethod<[string], string>,
  'stakeCanisterCreature' : ActorMethod<[bigint, bigint], Result>,
  'storeCertificate' : ActorMethod<[string, string, string], Result_2>,
  'syncNexusStableBalances' : ActorMethod<[], undefined>,
  'syncWithBackupCanister' : ActorMethod<[], Result_1>,
  'transferCanisterCreature' : ActorMethod<[bigint, Principal], Result>,
  'transferDomain' : ActorMethod<[bigint, Principal], Result>,
  'transferDomainByName' : ActorMethod<
    [string, Principal, WisemanTransferType],
    Result
  >,
  'updateDomainImage' : ActorMethod<[bigint, string], Result>,
  'updateNexusAIPrice' : ActorMethod<[number], Result>,
  'verifyDomainOwnership' : ActorMethod<[string, Principal], boolean>,
  'verifyDomainOwnershipEnhanced' : ActorMethod<[string, Principal], boolean>,
}
export declare const idlFactory: IDL.InterfaceFactory;
export declare const init: (args: { IDL: typeof IDL }) => IDL.Type[];

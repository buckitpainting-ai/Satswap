import type { Principal } from '@dfinity/principal';
import type { ActorMethod } from '@dfinity/agent';
import type { IDL } from '@dfinity/candid';

export interface AIAnalysis {
  'gas_optimization_percent' : number,
  'mev_risk_score' : number,
  'network_congestion_factor' : number,
  'predicted_confirmation_time' : bigint,
  'optimal_execution_time' : bigint,
}
export interface AIEnhancement {
  'sentiment_analysis' : boolean,
  'auto_optimization' : boolean,
  'cross_chain_routing' : boolean,
  'predictive_analytics' : boolean,
  'chain_adaptation' : boolean,
  'intelligence_level' : bigint,
}
export type AIOptimizationLevel = { 'Quantum' : null } |
  { 'Advanced' : null } |
  { 'Basic' : null } |
  { 'Neural' : null };
export interface AnimationMetadata {
  'rotating_elements' : boolean,
  'breathing_animation' : boolean,
  'character_type' : CharacterType,
  'wing_flapping' : boolean,
  'animation_duration' : bigint,
  'energy_effects' : boolean,
  'color_changing_eyes' : boolean,
}
export interface ArchaeologyReport {
  'vintage_premium' : number,
  'dormancy_score' : bigint,
  'recovery_potential' : RecoveryPotential,
  'historical_value_multiplier' : number,
  'last_activity' : bigint,
  'address' : PBTCAddress,
}
export type BitcoinBlockHeight = bigint;
export type BlockchainVariant = {
    'BNB' : { 'effects' : Array<string>, 'canister_type' : string }
  } |
  { 'ICP' : { 'effects' : Array<string>, 'canister_type' : string } } |
  { 'Base' : { 'effects' : Array<string>, 'canister_type' : string } } |
  { 'Ethereum' : { 'effects' : Array<string>, 'canister_type' : string } } |
  { 'Solana' : { 'effects' : Array<string>, 'canister_type' : string } } |
  { 'Bitcoin' : { 'effects' : Array<string>, 'canister_type' : string } } |
  { 'Polygon' : { 'effects' : Array<string>, 'canister_type' : string } } |
  { 'Optimism' : { 'effects' : Array<string>, 'canister_type' : string } } |
  { 'Arbitrum' : { 'effects' : Array<string>, 'canister_type' : string } } |
  { 'Avalanche' : { 'effects' : Array<string>, 'canister_type' : string } };
export interface CarbonCredit {
  'renewable_energy_source' : string,
  'credit_id' : string,
  'bitcoin_mining_offset' : boolean,
  'verification_standard' : string,
  'timestamp' : bigint,
  'co2_offset' : number,
}
export type CharacterType = {
    'Confucius' : { 'wisdom_level' : string, 'philosophy' : string }
  } |
  { 'AIParrot' : { 'ai_level' : string, 'species' : string } };
export type ContractTrigger = { 'MultiCondition' : Array<ContractTrigger> } |
  { 'TimeDelay' : bigint } |
  {
    'PriceCondition' : {
      'operator' : string,
      'price' : bigint,
      'symbol' : string,
    }
  } |
  { 'BlockHeight' : BitcoinBlockHeight };
export interface NeuralConsensusState {
  'network_hash' : string,
  'optimal_ordering_applied' : boolean,
  'quantum_threats_detected' : Array<string>,
  'mev_prevention_active' : boolean,
  'confidence_score' : number,
}
export interface NexusAttribute {
  'trait_type' : string,
  'value' : string,
  'rarity_score' : number,
  'blockchain_specific' : boolean,
}
export interface NexusOrdinal {
  'id' : bigint,
  'mint_timestamp' : bigint,
  'owner' : Principal,
  'metadata' : NexusOrdinalMetadata,
  'staking_rewards' : StakingRewards,
  'animation_data' : AnimationMetadata,
  'ai_enhancement' : AIEnhancement,
  'last_activity' : bigint,
  'rarity' : RarityLevel,
  'blockchain_variant' : BlockchainVariant,
  'utility_access' : Array<UtilityAccess>,
}
export interface NexusOrdinalMetadata {
  'creator' : string,
  'collection' : string,
  'image_url' : string,
  'external_url' : string,
  'animation_url' : string,
  'name' : string,
  'description' : string,
  'attributes' : Array<NexusAttribute>,
}
export interface OrdinalData {
  'content' : Uint8Array | number[],
  'content_type' : string,
  'inscription_id' : string,
  'virtual_reality_metadata' : [] | [VRMetadata],
  'ai_generated' : boolean,
  'utility_functions' : Array<UtilityFunction>,
}
export type PBTCAddress = string;
export interface PBTCInput {
  'unlock_script' : string,
  'output_index' : bigint,
  'previous_tx' : string,
  'quantum_signature' : [] | [QuantumSignature],
  'sequence' : bigint,
}
export interface PBTCOutput {
  'ordinal_data' : [] | [OrdinalData],
  'rune_data' : [] | [RuneData],
  'is_smart_contract' : boolean,
  'address' : PBTCAddress,
  'amount' : bigint,
  'lock_script' : string,
}
export interface PBTCTransaction {
  'id' : string,
  'fee' : bigint,
  'ai_optimization' : AIOptimizationLevel,
  'smart_contract_data' : [] | [SmartContractExecution],
  'quantum_resistant' : boolean,
  'inputs' : Array<PBTCInput>,
  'timestamp' : bigint,
  'timelock_height' : [] | [BitcoinBlockHeight],
  'block_height' : [] | [BitcoinBlockHeight],
  'outputs' : Array<PBTCOutput>,
  'mev_protection' : boolean,
}
export interface PostQuantumKeyPair {
  'algorithm' : string,
  'public_key' : Uint8Array | number[],
  'security_level' : bigint,
  'private_key_hash' : string,
}
export type QuantumSignature = Uint8Array | number[];
export type RarityLevel = { 'Rare' : null } |
  { 'UltraRare' : null } |
  { 'Legendary' : null };
export type RecoveryPotential = { 'Low' : null } |
  { 'Impossible' : null } |
  { 'High' : null } |
  { 'Medium' : null } |
  { 'Recoverable' : null };
export type Result = { 'ok' : string } |
  { 'err' : string };
export type Result_1 = {
    'ok' : { 'fee' : bigint, 'txId' : bigint, 'amountOut' : bigint }
  } |
  { 'err' : string };
export type Result_10 = { 'ok' : OrdinalData } |
  { 'err' : string };
export type Result_11 = { 'ok' : PBTCTransaction } |
  { 'err' : string };
export type Result_12 = {
    'ok' : {
      'market_trend' : string,
      'estimated_value' : number,
      'confidence' : number,
    }
  } |
  { 'err' : string };
export type Result_2 = { 'ok' : { 'apy' : number, 'rewards' : string } } |
  { 'err' : string };
export type Result_3 = { 'ok' : QuantumSignature } |
  { 'err' : string };
export type Result_4 = {
    'ok' : {
      'optimal_timing' : bigint,
      'optimal_chain' : string,
      'estimated_fees' : number,
    }
  } |
  { 'err' : string };
export type Result_5 = { 'ok' : CarbonCredit } |
  { 'err' : string };
export type Result_6 = {
    'ok' : { 'id' : bigint, 'metadata' : NexusOrdinalMetadata }
  } |
  { 'err' : string };
export type Result_7 = {
    'ok' : { 'recommendations' : Array<string>, 'risk_profile' : string }
  } |
  { 'err' : string };
export type Result_8 = { 'ok' : PostQuantumKeyPair } |
  { 'err' : string };
export type Result_9 = {
    'ok' : { 'txId' : bigint, 'aiSavings' : number, 'mevPrevented' : boolean }
  } |
  { 'err' : string };
export type RiskLevel = { 'Low' : null } |
  { 'High' : null } |
  { 'Medium' : null } |
  { 'Quantum_Threat' : null };
export interface RuneData {
  'decimals' : bigint,
  'name' : string,
  'staking_rewards' : [] | [StakingInfo],
  'defi_enabled' : boolean,
  'yield_farming' : [] | [YieldFarmInfo],
  'amount' : bigint,
  'rune_id' : string,
  'symbol' : string,
}
export interface SmartContractExecution {
  'execution_trigger' : ContractTrigger,
  'risk_assessment' : RiskLevel,
  'contract_id' : string,
  'predicted_outcome' : string,
  'ai_analysis' : AIAnalysis,
}
export interface StakingInfo {
  'apy' : number,
  'auto_compound' : boolean,
  'lock_period' : bigint,
}
export interface StakingRewards {
  'premium_access' : boolean,
  'multiplier_bonus' : number,
  'governance_weight' : bigint,
  'nexus_stable_apy' : number,
}
export interface UtilityAccess {
  'access_level' : string,
  'enabled' : boolean,
  'feature_name' : string,
}
export interface UtilityFunction {
  'parameters' : string,
  'ai_optimized' : boolean,
  'function_type' : string,
}
export interface VRMetadata {
  'asset_type' : string,
  'interaction_capabilities' : Array<string>,
  'world_coordinates' : { 'x' : number, 'y' : number, 'z' : number },
  'cross_reality_bridge' : boolean,
}
export interface YieldFarmInfo {
  'pool_pair' : string,
  'liquidity_token' : string,
  'rewards_per_block' : bigint,
}
export interface _SERVICE {
  'analyzeBitcoinAddress' : ActorMethod<[PBTCAddress], ArchaeologyReport>,
  'analyzeNFTMarketValue' : ActorMethod<[string, Array<string>], Result_12>,
  'calculateCarbonNeutralBitcoin' : ActorMethod<[bigint], number>,
  'calculateVintagePremium' : ActorMethod<[PBTCAddress], number>,
  'createAIOptimizedTransaction' : ActorMethod<
    [Array<PBTCInput>, Array<PBTCOutput>, AIOptimizationLevel],
    Result_11
  >,
  'createCrossRealityOrdinal' : ActorMethod<
    [
      Uint8Array | number[],
      { 'x' : number, 'y' : number, 'z' : number },
      Array<string>,
    ],
    Result_10
  >,
  'createTimeLockedContract' : ActorMethod<
    [bigint, ContractTrigger, Principal],
    Result
  >,
  'executeAIOptimizedBitcoinTransfer' : ActorMethod<
    [Principal, bigint, AIOptimizationLevel],
    Result_9
  >,
  'generateQuantumResistantKeys' : ActorMethod<[Principal], Result_8>,
  'getCarbonOffset' : ActorMethod<[], number>,
  'getCollectionStats' : ActorMethod<
    [],
    {
      'unique_owners' : bigint,
      'rarity_distribution' : Array<[string, bigint]>,
      'total_minted' : bigint,
      'max_supply' : bigint,
    }
  >,
  'getCurrentBlockHeight' : ActorMethod<[], BitcoinBlockHeight>,
  'getMEVProtectionStatus' : ActorMethod<[], boolean>,
  'getNeuralConsensusState' : ActorMethod<[], NeuralConsensusState>,
  'getNexusOrdinal' : ActorMethod<[bigint], [] | [NexusOrdinal]>,
  'getOwnedNexusOrdinals' : ActorMethod<[Principal], Array<NexusOrdinal>>,
  'getPersonalizedBitcoinRecommendations' : ActorMethod<
    [Principal, Array<string>],
    Result_7
  >,
  'getSmartContract' : ActorMethod<[string], [] | [SmartContractExecution]>,
  'getTotalTransactions' : ActorMethod<[], bigint>,
  'getTransaction' : ActorMethod<[string], [] | [PBTCTransaction]>,
  'mintNexusOrdinal' : ActorMethod<
    [Principal, BlockchainVariant, CharacterType],
    Result_6
  >,
  'offsetBitcoinMining' : ActorMethod<[number, string], Result_5>,
  'optimizeCrossChainBitcoinTransfer' : ActorMethod<[string, bigint], Result_4>,
  'predictBitcoinPrice' : ActorMethod<
    [bigint],
    { 'predicted_price' : number, 'confidence' : number }
  >,
  'signWithQuantumResistance' : ActorMethod<[string, Principal], Result_3>,
  'stakeNexusOrdinal' : ActorMethod<[bigint], Result_2>,
  'streamMicropayment' : ActorMethod<[Principal, bigint, bigint], Result>,
  'swapWithZenSwap' : ActorMethod<[bigint, string, string], Result_1>,
  'transferNexusOrdinal' : ActorMethod<[Principal, Principal, bigint], Result>,
  'updateNeuralConsensus' : ActorMethod<[], NeuralConsensusState>,
  'upgradeToQuantumSupremacy' : ActorMethod<[], string>,
}
export declare const idlFactory: IDL.InterfaceFactory;
export declare const init: (args: { IDL: typeof IDL }) => IDL.Type[];

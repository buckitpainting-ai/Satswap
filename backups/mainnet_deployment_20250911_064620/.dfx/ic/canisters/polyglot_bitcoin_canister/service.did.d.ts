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
export type AIOptimizationLevel = { 'Quantum' : null } |
  { 'Advanced' : null } |
  { 'Basic' : null } |
  { 'Neural' : null };
export interface ArchaeologyReport {
  'vintage_premium' : number,
  'dormancy_score' : bigint,
  'recovery_potential' : RecoveryPotential,
  'historical_value_multiplier' : number,
  'last_activity' : bigint,
  'address' : PBTCAddress,
}
export type BitcoinBlockHeight = bigint;
export interface CarbonCredit {
  'renewable_energy_source' : string,
  'credit_id' : string,
  'bitcoin_mining_offset' : boolean,
  'verification_standard' : string,
  'timestamp' : bigint,
  'co2_offset' : number,
}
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
export type RecoveryPotential = { 'Low' : null } |
  { 'Impossible' : null } |
  { 'High' : null } |
  { 'Medium' : null } |
  { 'Recoverable' : null };
export type Result = {
    'ok' : { 'fee' : bigint, 'txId' : bigint, 'amountOut' : bigint }
  } |
  { 'err' : string };
export type Result_1 = { 'ok' : string } |
  { 'err' : string };
export type Result_2 = { 'ok' : QuantumSignature } |
  { 'err' : string };
export type Result_3 = { 'ok' : CarbonCredit } |
  { 'err' : string };
export type Result_4 = { 'ok' : PostQuantumKeyPair } |
  { 'err' : string };
export type Result_5 = {
    'ok' : { 'txId' : bigint, 'aiSavings' : number, 'mevPrevented' : boolean }
  } |
  { 'err' : string };
export type Result_6 = { 'ok' : OrdinalData } |
  { 'err' : string };
export type Result_7 = { 'ok' : PBTCTransaction } |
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
  'calculateCarbonNeutralBitcoin' : ActorMethod<[bigint], number>,
  'calculateVintagePremium' : ActorMethod<[PBTCAddress], number>,
  'createAIOptimizedTransaction' : ActorMethod<
    [Array<PBTCInput>, Array<PBTCOutput>, AIOptimizationLevel],
    Result_7
  >,
  'createCrossRealityOrdinal' : ActorMethod<
    [
      Uint8Array | number[],
      { 'x' : number, 'y' : number, 'z' : number },
      Array<string>,
    ],
    Result_6
  >,
  'createTimeLockedContract' : ActorMethod<
    [bigint, ContractTrigger, Principal],
    Result_1
  >,
  'executeAIOptimizedBitcoinTransfer' : ActorMethod<
    [Principal, bigint, AIOptimizationLevel],
    Result_5
  >,
  'generateQuantumResistantKeys' : ActorMethod<[Principal], Result_4>,
  'getCarbonOffset' : ActorMethod<[], number>,
  'getCurrentBlockHeight' : ActorMethod<[], BitcoinBlockHeight>,
  'getMEVProtectionStatus' : ActorMethod<[], boolean>,
  'getNeuralConsensusState' : ActorMethod<[], NeuralConsensusState>,
  'getSmartContract' : ActorMethod<[string], [] | [SmartContractExecution]>,
  'getTotalTransactions' : ActorMethod<[], bigint>,
  'getTransaction' : ActorMethod<[string], [] | [PBTCTransaction]>,
  'offsetBitcoinMining' : ActorMethod<[number, string], Result_3>,
  'predictBitcoinPrice' : ActorMethod<
    [bigint],
    { 'predicted_price' : number, 'confidence' : number }
  >,
  'signWithQuantumResistance' : ActorMethod<[string, Principal], Result_2>,
  'streamMicropayment' : ActorMethod<[Principal, bigint, bigint], Result_1>,
  'swapWithZenSwap' : ActorMethod<[bigint, string, string], Result>,
  'updateNeuralConsensus' : ActorMethod<[], NeuralConsensusState>,
  'upgradeToQuantumSupremacy' : ActorMethod<[], string>,
}
export declare const idlFactory: IDL.InterfaceFactory;
export declare const init: (args: { IDL: typeof IDL }) => IDL.Type[];

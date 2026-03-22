export const idlFactory = ({ IDL }) => {
  const ContractTrigger = IDL.Rec();
  const PBTCAddress = IDL.Text;
  const RecoveryPotential = IDL.Variant({
    'Low' : IDL.Null,
    'Impossible' : IDL.Null,
    'High' : IDL.Null,
    'Medium' : IDL.Null,
    'Recoverable' : IDL.Null,
  });
  const ArchaeologyReport = IDL.Record({
    'vintage_premium' : IDL.Float64,
    'dormancy_score' : IDL.Nat,
    'recovery_potential' : RecoveryPotential,
    'historical_value_multiplier' : IDL.Float64,
    'last_activity' : IDL.Int,
    'address' : PBTCAddress,
  });
  const Result_12 = IDL.Variant({
    'ok' : IDL.Record({
      'market_trend' : IDL.Text,
      'estimated_value' : IDL.Float64,
      'confidence' : IDL.Float64,
    }),
    'err' : IDL.Text,
  });
  const QuantumSignature = IDL.Vec(IDL.Nat8);
  const PBTCInput = IDL.Record({
    'unlock_script' : IDL.Text,
    'output_index' : IDL.Nat,
    'previous_tx' : IDL.Text,
    'quantum_signature' : IDL.Opt(QuantumSignature),
    'sequence' : IDL.Nat,
  });
  const VRMetadata = IDL.Record({
    'asset_type' : IDL.Text,
    'interaction_capabilities' : IDL.Vec(IDL.Text),
    'world_coordinates' : IDL.Record({
      'x' : IDL.Float64,
      'y' : IDL.Float64,
      'z' : IDL.Float64,
    }),
    'cross_reality_bridge' : IDL.Bool,
  });
  const UtilityFunction = IDL.Record({
    'parameters' : IDL.Text,
    'ai_optimized' : IDL.Bool,
    'function_type' : IDL.Text,
  });
  const OrdinalData = IDL.Record({
    'content' : IDL.Vec(IDL.Nat8),
    'content_type' : IDL.Text,
    'inscription_id' : IDL.Text,
    'virtual_reality_metadata' : IDL.Opt(VRMetadata),
    'ai_generated' : IDL.Bool,
    'utility_functions' : IDL.Vec(UtilityFunction),
  });
  const StakingInfo = IDL.Record({
    'apy' : IDL.Float64,
    'auto_compound' : IDL.Bool,
    'lock_period' : IDL.Nat,
  });
  const YieldFarmInfo = IDL.Record({
    'pool_pair' : IDL.Text,
    'liquidity_token' : IDL.Text,
    'rewards_per_block' : IDL.Nat,
  });
  const RuneData = IDL.Record({
    'decimals' : IDL.Nat,
    'name' : IDL.Text,
    'staking_rewards' : IDL.Opt(StakingInfo),
    'defi_enabled' : IDL.Bool,
    'yield_farming' : IDL.Opt(YieldFarmInfo),
    'amount' : IDL.Nat,
    'rune_id' : IDL.Text,
    'symbol' : IDL.Text,
  });
  const PBTCOutput = IDL.Record({
    'ordinal_data' : IDL.Opt(OrdinalData),
    'rune_data' : IDL.Opt(RuneData),
    'is_smart_contract' : IDL.Bool,
    'address' : PBTCAddress,
    'amount' : IDL.Nat,
    'lock_script' : IDL.Text,
  });
  const AIOptimizationLevel = IDL.Variant({
    'Quantum' : IDL.Null,
    'Advanced' : IDL.Null,
    'Basic' : IDL.Null,
    'Neural' : IDL.Null,
  });
  const BitcoinBlockHeight = IDL.Nat;
  ContractTrigger.fill(
    IDL.Variant({
      'MultiCondition' : IDL.Vec(ContractTrigger),
      'TimeDelay' : IDL.Int,
      'PriceCondition' : IDL.Record({
        'operator' : IDL.Text,
        'price' : IDL.Nat,
        'symbol' : IDL.Text,
      }),
      'BlockHeight' : BitcoinBlockHeight,
    })
  );
  const RiskLevel = IDL.Variant({
    'Low' : IDL.Null,
    'High' : IDL.Null,
    'Medium' : IDL.Null,
    'Quantum_Threat' : IDL.Null,
  });
  const AIAnalysis = IDL.Record({
    'gas_optimization_percent' : IDL.Float64,
    'mev_risk_score' : IDL.Float64,
    'network_congestion_factor' : IDL.Float64,
    'predicted_confirmation_time' : IDL.Nat,
    'optimal_execution_time' : IDL.Int,
  });
  const SmartContractExecution = IDL.Record({
    'execution_trigger' : ContractTrigger,
    'risk_assessment' : RiskLevel,
    'contract_id' : IDL.Text,
    'predicted_outcome' : IDL.Text,
    'ai_analysis' : AIAnalysis,
  });
  const PBTCTransaction = IDL.Record({
    'id' : IDL.Text,
    'fee' : IDL.Nat,
    'ai_optimization' : AIOptimizationLevel,
    'smart_contract_data' : IDL.Opt(SmartContractExecution),
    'quantum_resistant' : IDL.Bool,
    'inputs' : IDL.Vec(PBTCInput),
    'timestamp' : IDL.Int,
    'timelock_height' : IDL.Opt(BitcoinBlockHeight),
    'block_height' : IDL.Opt(BitcoinBlockHeight),
    'outputs' : IDL.Vec(PBTCOutput),
    'mev_protection' : IDL.Bool,
  });
  const Result_11 = IDL.Variant({ 'ok' : PBTCTransaction, 'err' : IDL.Text });
  const Result_10 = IDL.Variant({ 'ok' : OrdinalData, 'err' : IDL.Text });
  const Result = IDL.Variant({ 'ok' : IDL.Text, 'err' : IDL.Text });
  const Result_9 = IDL.Variant({
    'ok' : IDL.Record({
      'txId' : IDL.Nat,
      'aiSavings' : IDL.Float64,
      'mevPrevented' : IDL.Bool,
    }),
    'err' : IDL.Text,
  });
  const PostQuantumKeyPair = IDL.Record({
    'algorithm' : IDL.Text,
    'public_key' : IDL.Vec(IDL.Nat8),
    'security_level' : IDL.Nat,
    'private_key_hash' : IDL.Text,
  });
  const Result_8 = IDL.Variant({ 'ok' : PostQuantumKeyPair, 'err' : IDL.Text });
  const NeuralConsensusState = IDL.Record({
    'network_hash' : IDL.Text,
    'optimal_ordering_applied' : IDL.Bool,
    'quantum_threats_detected' : IDL.Vec(IDL.Text),
    'mev_prevention_active' : IDL.Bool,
    'confidence_score' : IDL.Float64,
  });
  const NexusAttribute = IDL.Record({
    'trait_type' : IDL.Text,
    'value' : IDL.Text,
    'rarity_score' : IDL.Float64,
    'blockchain_specific' : IDL.Bool,
  });
  const NexusOrdinalMetadata = IDL.Record({
    'creator' : IDL.Text,
    'collection' : IDL.Text,
    'image_url' : IDL.Text,
    'external_url' : IDL.Text,
    'animation_url' : IDL.Text,
    'name' : IDL.Text,
    'description' : IDL.Text,
    'attributes' : IDL.Vec(NexusAttribute),
  });
  const StakingRewards = IDL.Record({
    'premium_access' : IDL.Bool,
    'multiplier_bonus' : IDL.Float64,
    'governance_weight' : IDL.Nat,
    'nexus_stable_apy' : IDL.Float64,
  });
  const CharacterType = IDL.Variant({
    'Confucius' : IDL.Record({
      'wisdom_level' : IDL.Text,
      'philosophy' : IDL.Text,
    }),
    'AIParrot' : IDL.Record({ 'ai_level' : IDL.Text, 'species' : IDL.Text }),
  });
  const AnimationMetadata = IDL.Record({
    'rotating_elements' : IDL.Bool,
    'breathing_animation' : IDL.Bool,
    'character_type' : CharacterType,
    'wing_flapping' : IDL.Bool,
    'animation_duration' : IDL.Nat,
    'energy_effects' : IDL.Bool,
    'color_changing_eyes' : IDL.Bool,
  });
  const AIEnhancement = IDL.Record({
    'sentiment_analysis' : IDL.Bool,
    'auto_optimization' : IDL.Bool,
    'cross_chain_routing' : IDL.Bool,
    'predictive_analytics' : IDL.Bool,
    'chain_adaptation' : IDL.Bool,
    'intelligence_level' : IDL.Nat,
  });
  const RarityLevel = IDL.Variant({
    'Rare' : IDL.Null,
    'UltraRare' : IDL.Null,
    'Legendary' : IDL.Null,
  });
  const BlockchainVariant = IDL.Variant({
    'BNB' : IDL.Record({
      'effects' : IDL.Vec(IDL.Text),
      'canister_type' : IDL.Text,
    }),
    'ICP' : IDL.Record({
      'effects' : IDL.Vec(IDL.Text),
      'canister_type' : IDL.Text,
    }),
    'Base' : IDL.Record({
      'effects' : IDL.Vec(IDL.Text),
      'canister_type' : IDL.Text,
    }),
    'Ethereum' : IDL.Record({
      'effects' : IDL.Vec(IDL.Text),
      'canister_type' : IDL.Text,
    }),
    'Solana' : IDL.Record({
      'effects' : IDL.Vec(IDL.Text),
      'canister_type' : IDL.Text,
    }),
    'Bitcoin' : IDL.Record({
      'effects' : IDL.Vec(IDL.Text),
      'canister_type' : IDL.Text,
    }),
    'Polygon' : IDL.Record({
      'effects' : IDL.Vec(IDL.Text),
      'canister_type' : IDL.Text,
    }),
    'Optimism' : IDL.Record({
      'effects' : IDL.Vec(IDL.Text),
      'canister_type' : IDL.Text,
    }),
    'Arbitrum' : IDL.Record({
      'effects' : IDL.Vec(IDL.Text),
      'canister_type' : IDL.Text,
    }),
    'Avalanche' : IDL.Record({
      'effects' : IDL.Vec(IDL.Text),
      'canister_type' : IDL.Text,
    }),
  });
  const UtilityAccess = IDL.Record({
    'access_level' : IDL.Text,
    'enabled' : IDL.Bool,
    'feature_name' : IDL.Text,
  });
  const NexusOrdinal = IDL.Record({
    'id' : IDL.Nat,
    'mint_timestamp' : IDL.Int,
    'owner' : IDL.Principal,
    'metadata' : NexusOrdinalMetadata,
    'staking_rewards' : StakingRewards,
    'animation_data' : AnimationMetadata,
    'ai_enhancement' : AIEnhancement,
    'last_activity' : IDL.Int,
    'rarity' : RarityLevel,
    'blockchain_variant' : BlockchainVariant,
    'utility_access' : IDL.Vec(UtilityAccess),
  });
  const Result_7 = IDL.Variant({
    'ok' : IDL.Record({
      'recommendations' : IDL.Vec(IDL.Text),
      'risk_profile' : IDL.Text,
    }),
    'err' : IDL.Text,
  });
  const Result_6 = IDL.Variant({
    'ok' : IDL.Record({ 'id' : IDL.Nat, 'metadata' : NexusOrdinalMetadata }),
    'err' : IDL.Text,
  });
  const CarbonCredit = IDL.Record({
    'renewable_energy_source' : IDL.Text,
    'credit_id' : IDL.Text,
    'bitcoin_mining_offset' : IDL.Bool,
    'verification_standard' : IDL.Text,
    'timestamp' : IDL.Int,
    'co2_offset' : IDL.Float64,
  });
  const Result_5 = IDL.Variant({ 'ok' : CarbonCredit, 'err' : IDL.Text });
  const Result_4 = IDL.Variant({
    'ok' : IDL.Record({
      'optimal_timing' : IDL.Int,
      'optimal_chain' : IDL.Text,
      'estimated_fees' : IDL.Float64,
    }),
    'err' : IDL.Text,
  });
  const Result_3 = IDL.Variant({ 'ok' : QuantumSignature, 'err' : IDL.Text });
  const Result_2 = IDL.Variant({
    'ok' : IDL.Record({ 'apy' : IDL.Float64, 'rewards' : IDL.Text }),
    'err' : IDL.Text,
  });
  const Result_1 = IDL.Variant({
    'ok' : IDL.Record({
      'fee' : IDL.Nat,
      'txId' : IDL.Nat,
      'amountOut' : IDL.Nat,
    }),
    'err' : IDL.Text,
  });
  return IDL.Service({
    'analyzeBitcoinAddress' : IDL.Func([PBTCAddress], [ArchaeologyReport], []),
    'analyzeNFTMarketValue' : IDL.Func(
        [IDL.Text, IDL.Vec(IDL.Text)],
        [Result_12],
        [],
      ),
    'calculateCarbonNeutralBitcoin' : IDL.Func(
        [IDL.Nat],
        [IDL.Float64],
        ['query'],
      ),
    'calculateVintagePremium' : IDL.Func([PBTCAddress], [IDL.Float64], []),
    'createAIOptimizedTransaction' : IDL.Func(
        [IDL.Vec(PBTCInput), IDL.Vec(PBTCOutput), AIOptimizationLevel],
        [Result_11],
        [],
      ),
    'createCrossRealityOrdinal' : IDL.Func(
        [
          IDL.Vec(IDL.Nat8),
          IDL.Record({
            'x' : IDL.Float64,
            'y' : IDL.Float64,
            'z' : IDL.Float64,
          }),
          IDL.Vec(IDL.Text),
        ],
        [Result_10],
        [],
      ),
    'createTimeLockedContract' : IDL.Func(
        [IDL.Nat, ContractTrigger, IDL.Principal],
        [Result],
        [],
      ),
    'executeAIOptimizedBitcoinTransfer' : IDL.Func(
        [IDL.Principal, IDL.Nat, AIOptimizationLevel],
        [Result_9],
        [],
      ),
    'generateQuantumResistantKeys' : IDL.Func([IDL.Principal], [Result_8], []),
    'getCarbonOffset' : IDL.Func([], [IDL.Float64], ['query']),
    'getCollectionStats' : IDL.Func(
        [],
        [
          IDL.Record({
            'unique_owners' : IDL.Nat,
            'rarity_distribution' : IDL.Vec(IDL.Tuple(IDL.Text, IDL.Nat)),
            'total_minted' : IDL.Nat,
            'max_supply' : IDL.Nat,
          }),
        ],
        ['query'],
      ),
    'getCurrentBlockHeight' : IDL.Func([], [BitcoinBlockHeight], ['query']),
    'getMEVProtectionStatus' : IDL.Func([], [IDL.Bool], ['query']),
    'getNeuralConsensusState' : IDL.Func([], [NeuralConsensusState], ['query']),
    'getNexusOrdinal' : IDL.Func([IDL.Nat], [IDL.Opt(NexusOrdinal)], ['query']),
    'getOwnedNexusOrdinals' : IDL.Func(
        [IDL.Principal],
        [IDL.Vec(NexusOrdinal)],
        ['query'],
      ),
    'getPersonalizedBitcoinRecommendations' : IDL.Func(
        [IDL.Principal, IDL.Vec(IDL.Text)],
        [Result_7],
        [],
      ),
    'getSmartContract' : IDL.Func(
        [IDL.Text],
        [IDL.Opt(SmartContractExecution)],
        ['query'],
      ),
    'getTotalTransactions' : IDL.Func([], [IDL.Nat], ['query']),
    'getTransaction' : IDL.Func(
        [IDL.Text],
        [IDL.Opt(PBTCTransaction)],
        ['query'],
      ),
    'mintNexusOrdinal' : IDL.Func(
        [IDL.Principal, BlockchainVariant, CharacterType],
        [Result_6],
        [],
      ),
    'offsetBitcoinMining' : IDL.Func([IDL.Float64, IDL.Text], [Result_5], []),
    'optimizeCrossChainBitcoinTransfer' : IDL.Func(
        [IDL.Text, IDL.Nat],
        [Result_4],
        [],
      ),
    'predictBitcoinPrice' : IDL.Func(
        [IDL.Nat],
        [
          IDL.Record({
            'predicted_price' : IDL.Float64,
            'confidence' : IDL.Float64,
          }),
        ],
        ['query'],
      ),
    'signWithQuantumResistance' : IDL.Func(
        [IDL.Text, IDL.Principal],
        [Result_3],
        [],
      ),
    'stakeNexusOrdinal' : IDL.Func([IDL.Nat], [Result_2], ['query']),
    'streamMicropayment' : IDL.Func(
        [IDL.Principal, IDL.Nat, IDL.Nat],
        [Result],
        [],
      ),
    'swapWithZenSwap' : IDL.Func([IDL.Nat, IDL.Text, IDL.Text], [Result_1], []),
    'transferNexusOrdinal' : IDL.Func(
        [IDL.Principal, IDL.Principal, IDL.Nat],
        [Result],
        [],
      ),
    'updateNeuralConsensus' : IDL.Func([], [NeuralConsensusState], []),
    'upgradeToQuantumSupremacy' : IDL.Func([], [IDL.Text], []),
  });
};
export const init = ({ IDL }) => { return []; };

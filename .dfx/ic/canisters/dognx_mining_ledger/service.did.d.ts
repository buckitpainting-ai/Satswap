import type { Principal } from '@dfinity/principal';
import type { ActorMethod } from '@dfinity/agent';
import type { IDL } from '@dfinity/candid';

export interface Account {
  'owner' : Principal,
  'subaccount' : [] | [Uint8Array | number[]],
}
export type Achievement = { 'CrossChainPioneer' : null } |
  { 'TeslaEnthusiast' : null } |
  { 'GenesisMinor' : null } |
  { 'WhaleInvestor' : null } |
  { 'MarathonMiner' : null } |
  { 'ThousandBlocks' : null } |
  { 'ReferralMaster' : null } |
  { 'PoolFounder' : null } |
  { 'GenesisElite' : null } |
  { 'HundredBlocks' : null } |
  { 'EnergyEfficient' : null } |
  { 'TeslaPowerhouse' : null } |
  { 'FirstBlock' : null };
export type ChainType = { 'BSC' : null } |
  { 'ICP' : null } |
  { 'Base' : null } |
  { 'Ethereum' : null } |
  { 'Solana' : null } |
  { 'Bitcoin' : null } |
  { 'Dogecoin' : null } |
  { 'Polygon' : null } |
  { 'Arbitrum' : null };
export interface EnergySystem {
  'lastRegenTime' : bigint,
  'regenRate' : bigint,
  'maxEnergy' : bigint,
  'currentEnergy' : bigint,
  'lastMiningTime' : bigint,
}
export interface GenesisLicense {
  'referralUsed' : [] | [string],
  'licensee' : Principal,
  'walletType' : WalletType,
  'isActive' : boolean,
  'teslaBoosts' : bigint,
  'achievements' : Array<Achievement>,
  'expirationTime' : [] | [bigint],
  'licenseNumber' : bigint,
  'paymentTxHash' : string,
  'activationTime' : bigint,
}
export interface MiningPower {
  'teslaMultiplier' : number,
  'activityBonus' : number,
  'equipmentBonus' : number,
  'poolBonus' : number,
  'totalPower' : number,
  'basePower' : number,
  'achievementBonus' : number,
}
export interface MiningStat {
  'bestDifficulty' : bigint,
  'totalHashSubmitted' : bigint,
  'totalRewards' : bigint,
  'lifetimeEarnings' : bigint,
  'averageHashrate' : number,
  'referralRewards' : bigint,
  'activeMiningTime' : bigint,
  'achievementBonus' : number,
  'blocksFound' : bigint,
}
export type Result = { 'ok' : { 'reward' : bigint, 'blockFound' : boolean } } |
  { 'err' : string };
export type Result_1 = { 'ok' : GenesisLicense } |
  { 'err' : string };
export type Result_2 = { 'ok' : bigint } |
  { 'err' : string };
export type Result_3 = { 'ok' : null } |
  { 'err' : string };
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
export type Value = { 'Int' : bigint } |
  { 'Nat' : bigint } |
  { 'Blob' : Uint8Array | number[] } |
  { 'Text' : string };
export type WalletType = { 'WalletConnect' : null } |
  { 'InternetIdentity' : null } |
  { 'UniversalWallet' : null } |
  { 'BitfinityWallet' : null } |
  { 'StoicWallet' : null } |
  { 'MetaMaskBridge' : null } |
  { 'PlugWallet' : null };
export interface _SERVICE {
  'adminMintDOGNX' : ActorMethod<[Account, bigint, string], Result_3>,
  'getCurrentGenesisFee' : ActorMethod<[], bigint>,
  'getEnergySystem' : ActorMethod<[[] | [Principal]], [] | [EnergySystem]>,
  'getGenesisLicense' : ActorMethod<[[] | [Principal]], [] | [GenesisLicense]>,
  'getGlobalMiningInfo' : ActorMethod<
    [],
    {
      'genesisMinerCount' : bigint,
      'currentDifficulty' : bigint,
      'totalBlocksMined' : bigint,
      'totalSupply' : bigint,
      'blockReward' : bigint,
    }
  >,
  'getMinerStats' : ActorMethod<[[] | [Principal]], [] | [MiningStat]>,
  'getMiningPower' : ActorMethod<[[] | [Principal]], [] | [MiningPower]>,
  'getTeslaBoostCost' : ActorMethod<[Principal], bigint>,
  'icrc1_balance_of' : ActorMethod<[Account], bigint>,
  'icrc1_decimals' : ActorMethod<[], number>,
  'icrc1_fee' : ActorMethod<[], bigint>,
  'icrc1_metadata' : ActorMethod<[], Array<[string, Value]>>,
  'icrc1_name' : ActorMethod<[], string>,
  'icrc1_symbol' : ActorMethod<[], string>,
  'icrc1_total_supply' : ActorMethod<[], bigint>,
  'icrc1_transfer' : ActorMethod<[TransferArgs], TransferResult>,
  'purchaseTeslaBoost' : ActorMethod<[ChainType], Result_2>,
  'registerGenesisMiner' : ActorMethod<[WalletType, [] | [string]], Result_1>,
  'submitMiningWork' : ActorMethod<[bigint, string, bigint], Result>,
}
export declare const idlFactory: IDL.InterfaceFactory;
export declare const init: (args: { IDL: typeof IDL }) => IDL.Type[];

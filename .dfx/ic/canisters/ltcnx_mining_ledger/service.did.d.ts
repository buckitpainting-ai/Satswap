import type { Principal } from '@dfinity/principal';
import type { ActorMethod } from '@dfinity/agent';
import type { IDL } from '@dfinity/candid';

export interface Account {
  'owner' : Principal,
  'subaccount' : [] | [Uint8Array | number[]],
}
export type Achievement = { 'CrossChainPioneer' : null } |
  { 'LightningEnthusiast' : null } |
  { 'GenesisMinor' : null } |
  { 'WhaleInvestor' : null } |
  { 'MarathonMiner' : null } |
  { 'ThousandBlocks' : null } |
  { 'ReferralMaster' : null } |
  { 'LightningMaster' : null } |
  { 'PoolFounder' : null } |
  { 'GenesisElite' : null } |
  { 'HundredBlocks' : null } |
  { 'LightningPioneer' : null } |
  { 'EnergyEfficient' : null } |
  { 'LightningPowerhouse' : null } |
  { 'FirstBlock' : null } |
  { 'SegWitAdopter' : null };
export type ChainType = { 'BSC' : null } |
  { 'ICP' : null } |
  { 'Base' : null } |
  { 'Ethereum' : null } |
  { 'Solana' : null } |
  { 'Lightning' : null } |
  { 'Bitcoin' : null } |
  { 'Dogecoin' : null } |
  { 'Litecoin' : null } |
  { 'Polygon' : null } |
  { 'Arbitrum' : null };
export interface EnergySystem {
  'lightningBonus' : number,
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
  'lightningChannels' : Array<string>,
  'achievements' : Array<Achievement>,
  'expirationTime' : [] | [bigint],
  'licenseNumber' : bigint,
  'paymentTxHash' : string,
  'activationTime' : bigint,
  'lightningBoosts' : bigint,
}
export interface LightningChannel {
  'channel_id' : string,
  'node_id' : string,
  'mining_multiplier' : number,
  'is_active' : boolean,
  'capacity_sat' : bigint,
  'remote_balance' : bigint,
  'local_balance' : bigint,
}
export interface LightningInvoice {
  'mining_bonus' : number,
  'payment_hash' : Uint8Array | number[],
  'description' : [] | [string],
  'payment_request' : string,
  'amount_msat' : bigint,
  'expiry' : bigint,
}
export interface MiningPower {
  'lightningMultiplier' : number,
  'activityBonus' : number,
  'equipmentBonus' : number,
  'poolBonus' : number,
  'totalPower' : number,
  'basePower' : number,
  'achievementBonus' : number,
  'segwitBonus' : number,
}
export interface MiningStat {
  'bestDifficulty' : bigint,
  'lightningPayments' : bigint,
  'totalHashSubmitted' : bigint,
  'totalRewards' : bigint,
  'lifetimeEarnings' : bigint,
  'segwitTransactions' : bigint,
  'averageHashrate' : number,
  'referralRewards' : bigint,
  'activeMiningTime' : bigint,
  'achievementBonus' : number,
  'blocksFound' : bigint,
}
export type Result = {
    'ok' : {
      'reward' : bigint,
      'lightningBonus' : number,
      'blockFound' : boolean,
    }
  } |
  { 'err' : string };
export type Result_1 = { 'ok' : GenesisLicense } |
  { 'err' : string };
export type Result_2 = { 'ok' : bigint } |
  { 'err' : string };
export type Result_3 = { 'ok' : LightningChannel } |
  { 'err' : string };
export type Result_4 = { 'ok' : LightningInvoice } |
  { 'err' : string };
export type Result_5 = { 'ok' : null } |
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
  { 'LightningWallet' : null } |
  { 'StoicWallet' : null } |
  { 'MetaMaskBridge' : null } |
  { 'PlugWallet' : null };
export interface _SERVICE {
  'adminMintLTCNX' : ActorMethod<[Account, bigint, string], Result_5>,
  'createLightningMiningInvoice' : ActorMethod<
    [bigint, [] | [string]],
    Result_4
  >,
  'getCurrentGenesisLightningFee' : ActorMethod<[], bigint>,
  'getGenesisLightningLicense' : ActorMethod<
    [[] | [Principal]],
    [] | [GenesisLicense]
  >,
  'getGlobalLightningMiningInfo' : ActorMethod<
    [],
    {
      'genesisMinerCount' : bigint,
      'currentDifficulty' : bigint,
      'totalBlocksMined' : bigint,
      'totalSupply' : bigint,
      'maxGenesisMiners' : bigint,
      'lightningChannelsActive' : bigint,
      'blockReward' : bigint,
      'genesisLicenseFee' : bigint,
    }
  >,
  'getLightningEnergySystem' : ActorMethod<
    [[] | [Principal]],
    [] | [EnergySystem]
  >,
  'getLightningMinerStats' : ActorMethod<[[] | [Principal]], [] | [MiningStat]>,
  'getLightningMiningPower' : ActorMethod<
    [[] | [Principal]],
    [] | [MiningPower]
  >,
  'getLightningTeslaBoostCost' : ActorMethod<[Principal], bigint>,
  'icrc1_balance_of' : ActorMethod<[Account], bigint>,
  'icrc1_decimals' : ActorMethod<[], number>,
  'icrc1_fee' : ActorMethod<[], bigint>,
  'icrc1_metadata' : ActorMethod<[], Array<[string, Value]>>,
  'icrc1_name' : ActorMethod<[], string>,
  'icrc1_symbol' : ActorMethod<[], string>,
  'icrc1_total_supply' : ActorMethod<[], bigint>,
  'icrc1_transfer' : ActorMethod<[TransferArgs], TransferResult>,
  'openLightningMiningChannel' : ActorMethod<[string, bigint], Result_3>,
  'purchaseLightningTeslaBoost' : ActorMethod<[ChainType], Result_2>,
  'registerGenesisLightningMiner' : ActorMethod<
    [WalletType, [] | [string]],
    Result_1
  >,
  'submitLightningMiningWork' : ActorMethod<
    [bigint, string, bigint, [] | [string]],
    Result
  >,
}
export declare const idlFactory: IDL.InterfaceFactory;
export declare const init: (args: { IDL: typeof IDL }) => IDL.Type[];

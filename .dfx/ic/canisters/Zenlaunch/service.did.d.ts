import type { Principal } from '@dfinity/principal';
import type { ActorMethod } from '@dfinity/agent';
import type { IDL } from '@dfinity/candid';

export interface BitcoinRuneParams {
  'presaleDuration' : [] | [bigint],
  'premine' : bigint,
  'owner' : Principal,
  'name' : string,
  'whitelistAddresses' : Array<Principal>,
  'divisibility' : bigint,
  'totalSupply' : bigint,
  'premineAddress' : [] | [string],
  'publicLaunchDelay' : [] | [bigint],
  'hasWhitelist' : boolean,
  'paymentToken' : PaymentToken,
  'symbol' : string,
}
export interface BuyerPosition {
  'tokensHeld' : bigint,
  'totalCostE8s' : bigint,
}
export interface CrossChainLaunchParams {
  'presaleDuration' : [] | [bigint],
  'owner' : Principal,
  'name' : string,
  'whitelistAddresses' : Array<Principal>,
  'totalSupply' : bigint,
  'hasWhitelist' : boolean,
  'chains' : Array<string>,
  'paymentToken' : PaymentToken,
  'symbol' : string,
}
export interface FairLaunchParams {
  'targetAmountE8s' : bigint,
  'basePriceE8s' : bigint,
  'name' : string,
  'btcDivisibility' : [] | [bigint],
  'description' : string,
  'payCurrency' : FairLaunchPayCurrency,
  'tokenDecimals' : number,
  'totalSupply' : bigint,
  'imageUrl' : string,
  'premineAddress' : [] | [string],
  'tokenType' : FairLaunchTokenType,
  'symbol' : string,
  'solMintAuthority' : [] | [string],
}
export type FairLaunchPayCurrency = { 'ICP' : null } |
  { 'ckBTC' : null } |
  { 'ckETH' : null } |
  { 'ckSOL' : null };
export interface FairLaunchPool {
  'id' : bigint,
  'creator' : Principal,
  'targetAmountE8s' : bigint,
  'basePriceE8s' : bigint,
  'name' : string,
  'createdAt' : bigint,
  'tokensSold' : bigint,
  'graduatedInfo' : [] | [string],
  'btcDivisibility' : [] | [bigint],
  'description' : string,
  'payCurrency' : [] | [FairLaunchPayCurrency],
  'tokenDecimals' : [] | [number],
  'totalSupply' : bigint,
  'isActive' : boolean,
  'imageUrl' : string,
  'premineAddress' : [] | [string],
  'isGraduated' : boolean,
  'raisedAmountE8s' : bigint,
  'tokenType' : [] | [FairLaunchTokenType],
  'symbol' : string,
  'solMintAuthority' : [] | [string],
}
export type FairLaunchTokenType = { 'SolanaSPL' : null } |
  { 'ICRC' : null } |
  { 'BRC20' : null } |
  { 'BitcoinRune' : null } |
  { 'Alkane' : null } |
  { 'ERC20' : null };
export interface InscriptionContent {
  'content' : Uint8Array | number[],
  'contentType' : string,
}
export type InscriptionPhase = { 'awaitingFunding' : {} } |
  { 'awaitingReveal' : { 'commitTxid' : Uint8Array | number[] } } |
  { 'awaitingEtch' : { 'revealTxid' : Uint8Array | number[] } };
export type LaunchType = { 'ICToken' : null } |
  { 'BitcoinRune' : null } |
  { 'NFTCollection' : null } |
  { 'CrossChainToken' : null };
export interface LaunchedProject {
  'id' : bigint,
  'feeAmount' : bigint,
  'owner' : Principal,
  'name' : string,
  'canisterIds' : Array<Principal>,
  'whitelistAddresses' : Array<Principal>,
  'totalSupply' : [] | [bigint],
  'isActive' : boolean,
  'presaleEndTime' : [] | [bigint],
  'targetAmount' : bigint,
  'raisedAmount' : bigint,
  'isInstantLaunch' : boolean,
  'marketplaceListingId' : [] | [string],
  'liquidityAmount' : bigint,
  'publicLaunchTime' : [] | [bigint],
  'hasWhitelist' : boolean,
  'launchType' : LaunchType,
  'paymentToken' : PaymentToken,
  'presaleActive' : boolean,
  'symbol' : string,
  'zenswapPairId' : [] | [string],
  'launchTimestamp' : bigint,
}
export interface NFTLaunchParams {
  'files' : Array<string>,
  'presaleDuration' : [] | [bigint],
  'owner' : Principal,
  'name' : string,
  'maxWhitelistMint' : [] | [bigint],
  'whitelistAddresses' : Array<Principal>,
  'hasWhitelist' : boolean,
  'paymentToken' : PaymentToken,
  'maxSupply' : bigint,
  'symbol' : string,
  'royaltyRate' : bigint,
}
export type PaymentToken = { 'POLY' : null } |
  { 'ckBTC' : null } |
  { 'ckETH' : null } |
  { 'ckSOL' : null } |
  { 'ckUSDC' : null };
export interface PendingEtching {
  'xOnlyKey' : Uint8Array | number[],
  'p2trScript' : Uint8Array | number[],
  'createdAt' : bigint,
  'p2trAddress' : string,
  'pendingId' : bigint,
  'btcNetwork' : string,
  'premineScript' : [] | [Uint8Array | number[]],
  'runeCanisterId' : Principal,
  'keyName' : string,
  'params' : BitcoinRuneParams,
}
export interface PendingInscription {
  'etchKeyX' : Uint8Array | number[],
  'commitAddress' : string,
  'inscriptionContent' : InscriptionContent,
  'etchAddress' : string,
  'createdAt' : bigint,
  'etchP2trScript' : Uint8Array | number[],
  'btcNetwork' : string,
  'controlBlock' : Uint8Array | number[],
  'runeCanisterId' : Principal,
  'keyName' : string,
  'inscriptionScript' : Uint8Array | number[],
  'phase' : InscriptionPhase,
  'commitP2trScript' : Uint8Array | number[],
  'inscriptionId' : bigint,
  'params' : BitcoinRuneParams,
  'inscriptionKeyX' : Uint8Array | number[],
}
export type Result = { 'ok' : null } |
  { 'err' : string };
export type Result_1 = { 'ok' : string } |
  { 'err' : string };
export type Result_2 = { 'ok' : bigint } |
  { 'err' : string };
export type Result_3 = { 'ok' : LaunchedProject } |
  { 'err' : string };
export type Result_4 = { 'ok' : Array<Principal> } |
  { 'err' : string };
export type Result_5 = { 'ok' : [string, string] } |
  { 'err' : string };
export type Result_6 = { 'ok' : [string, string, string, string] } |
  { 'err' : string };
export interface TokenLaunchParams {
  'presaleDuration' : [] | [bigint],
  'decimals' : bigint,
  'owner' : Principal,
  'name' : string,
  'whitelistAddresses' : Array<Principal>,
  'totalSupply' : bigint,
  'publicLaunchDelay' : [] | [bigint],
  'hasWhitelist' : boolean,
  'paymentToken' : PaymentToken,
  'symbol' : string,
}
export interface _SERVICE {
  'addToWhitelist' : ActorMethod<[Principal, Array<Principal>], Result_1>,
  'adminBuildEtchForConfirmedReveal' : ActorMethod<
    [Uint8Array | number[], bigint, bigint, bigint],
    Result_5
  >,
  'adminCancelAllPendingInscriptions' : ActorMethod<[], string>,
  'adminCancelPendingInscription' : ActorMethod<[bigint], Result_1>,
  'adminFindBtcAddressOwner' : ActorMethod<[string], string>,
  'adminFindBtcAddressOwnerFast' : ActorMethod<[string], string>,
  'adminForceEtch' : ActorMethod<
    [bigint, Uint8Array | number[], number, bigint],
    Result_1
  >,
  'adminForceReveal' : ActorMethod<
    [bigint, Uint8Array | number[], number, bigint],
    Result_1
  >,
  'adminGetEtchAddressForKey' : ActorMethod<[string], Result_1>,
  'adminGetRevealAndEtchHex' : ActorMethod<
    [Uint8Array | number[], Uint8Array | number[], number, bigint],
    Result_6
  >,
  'adminGetRevealAndEtchHexWithFee' : ActorMethod<
    [
      Uint8Array | number[],
      Uint8Array | number[],
      number,
      bigint,
      Uint8Array | number[],
      number,
      bigint,
      bigint,
    ],
    Result_6
  >,
  'adminInscribeAndEtch' : ActorMethod<
    [BitcoinRuneParams, InscriptionContent],
    Result_1
  >,
  'adminInscribeAndEtchWithUtxo' : ActorMethod<
    [
      BitcoinRuneParams,
      InscriptionContent,
      Uint8Array | number[],
      number,
      bigint,
    ],
    Result_1
  >,
  'adminLaunchBitcoinRune' : ActorMethod<[BitcoinRuneParams], Result_3>,
  'adminProbeKey' : ActorMethod<[string, string, string], Result_1>,
  'adminSendInscriptionToWallet' : ActorMethod<
    [Uint8Array | number[], number, bigint, string, bigint],
    Result_5
  >,
  'adminSetBuyerPosition' : ActorMethod<
    [bigint, Principal, bigint, bigint],
    Result
  >,
  'adminSweepBtcFromKey' : ActorMethod<[string, string], Result_1>,
  'adminTransferCkBtc' : ActorMethod<[string, bigint], Result_1>,
  'adminWithdrawCkBtcToEtchAddress' : ActorMethod<[bigint], Result_1>,
  'buyFairLaunch' : ActorMethod<[bigint, bigint], Result_2>,
  'calculateLaunchCost' : ActorMethod<
    [LaunchType, PaymentToken, Array<string>],
    { 'feeUSD' : bigint, 'feeInTokens' : bigint, 'savings' : bigint }
  >,
  'createFairLaunch' : ActorMethod<[FairLaunchParams], Result_2>,
  'debugRawKeys' : ActorMethod<
    [],
    {
      'etchLen' : bigint,
      'etchRaw' : string,
      'inscLen' : bigint,
      'inscRaw' : string,
    }
  >,
  'distributeProfits' : ActorMethod<[], Result_2>,
  'getAllProjects' : ActorMethod<[], Array<LaunchedProject>>,
  'getBitcoinEtchTxid' : ActorMethod<[Principal], [] | [string]>,
  'getBtcGasSat' : ActorMethod<[], bigint>,
  'getBullsBearsRevenueShare' : ActorMethod<
    [],
    {
      'revenueShareRate' : bigint,
      'totalDistributed' : bigint,
      'estimatedPerNFT' : number,
      'accumulatedProfits' : bigint,
    }
  >,
  'getBuyerPosition' : ActorMethod<[bigint], [] | [BuyerPosition]>,
  'getBuyerPositionFor' : ActorMethod<
    [bigint, Principal],
    [] | [BuyerPosition]
  >,
  'getCkBtcGasPoolBalance' : ActorMethod<[], bigint>,
  'getEstimatedLaunchCost' : ActorMethod<[LaunchType, PaymentToken], bigint>,
  'getFairLaunchPool' : ActorMethod<[bigint], [] | [FairLaunchPool]>,
  'getFairLaunchPools' : ActorMethod<[], Array<FairLaunchPool>>,
  'getLaunchStats' : ActorMethod<
    [],
    {
      'activeProjects' : bigint,
      'profitsReserve' : bigint,
      'totalProjects' : bigint,
      'totalRevenue' : bigint,
      'totalProfitsDistributed' : bigint,
    }
  >,
  'getLaunchedProjects' : ActorMethod<[], Array<LaunchedProject>>,
  'getPendingEtchings' : ActorMethod<[], Array<PendingEtching>>,
  'getPendingEtchingsByOwner' : ActorMethod<[Principal], Array<PendingEtching>>,
  'getPendingInscriptions' : ActorMethod<[], Array<PendingInscription>>,
  'getProjectById' : ActorMethod<[Principal], [] | [LaunchedProject]>,
  'getProjectByNumericId' : ActorMethod<[bigint], [] | [LaunchedProject]>,
  'getProjectsByOwner' : ActorMethod<[Principal], Array<LaunchedProject>>,
  'getProjectsByType' : ActorMethod<[LaunchType], Array<LaunchedProject>>,
  'getRevenueStats' : ActorMethod<
    [],
    {
      'revenueShareRate' : bigint,
      'profitsReserve' : bigint,
      'totalRevenue' : bigint,
      'totalProfitsDistributed' : bigint,
    }
  >,
  'getRuneEtchAddress' : ActorMethod<[], string>,
  'getStats' : ActorMethod<
    [],
    {
      'activeProjects' : bigint,
      'averageRaise' : bigint,
      'totalProjects' : bigint,
      'totalRaised' : bigint,
      'monthlyGrowth' : number,
      'successfulProjects' : bigint,
      'zenswapIntegrations' : bigint,
    }
  >,
  'getTreasuryPrincipal' : ActorMethod<[], Principal>,
  'getTrendingProjects' : ActorMethod<[bigint], Array<LaunchedProject>>,
  'getWhitelist' : ActorMethod<[Principal], Result_4>,
  'graduateFairLaunch' : ActorMethod<[bigint], Result_1>,
  'hasIcrcTemplateWasm' : ActorMethod<[], boolean>,
  'isWhitelisted' : ActorMethod<[Principal, Principal], boolean>,
  'launchBitcoinRune' : ActorMethod<[BitcoinRuneParams], Result_3>,
  'launchCrossChainToken' : ActorMethod<[CrossChainLaunchParams], Result_3>,
  'launchICToken' : ActorMethod<[TokenLaunchParams], Result_3>,
  'launchNFTCollection' : ActorMethod<[NFTLaunchParams], Result_3>,
  'pollPendingEtchings' : ActorMethod<[], bigint>,
  'pollPendingInscriptions' : ActorMethod<[], string>,
  'registerZenSwapIntegration' : ActorMethod<[bigint, string], Result>,
  'removeFromWhitelist' : ActorMethod<[Principal, Array<Principal>], Result_1>,
  'searchProjects' : ActorMethod<[string, bigint], Array<LaunchedProject>>,
  'sellFairLaunch' : ActorMethod<[bigint, bigint], Result_2>,
  'setBtcGasSat' : ActorMethod<[bigint], Result>,
  'setCustomPricing' : ActorMethod<[LaunchType, bigint], Result>,
  'setRuneBtcConfig' : ActorMethod<[string, string], Result>,
  'setTreasuryPrincipal' : ActorMethod<[Principal], Result>,
  'togglePresale' : ActorMethod<[Principal, boolean], Result_1>,
  'updateDemandMetrics' : ActorMethod<[], number>,
  'updateProjectStatus' : ActorMethod<[bigint, boolean, [] | [bigint]], Result>,
  'uploadIcrcTemplateWasm' : ActorMethod<[Uint8Array | number[]], Result>,
}
export declare const idlFactory: IDL.InterfaceFactory;
export declare const init: (args: { IDL: typeof IDL }) => IDL.Type[];

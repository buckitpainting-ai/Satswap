import type { Principal } from '@dfinity/principal';
import type { ActorMethod } from '@dfinity/agent';
import type { IDL } from '@dfinity/candid';

export interface Location {
  'region' : string,
  'latitude' : [] | [number],
  'country' : string,
  'city' : string,
  'longitude' : [] | [number],
}
export interface PaymentRequest {
  'id' : string,
  'status' : RequestStatus,
  'completedAt' : [] | [bigint],
  'tokenPrincipal' : Principal,
  'metadata' : Array<[string, string]>,
  'createdAt' : bigint,
  'timeoutMinutes' : bigint,
  'currency' : string,
  'maxFeePercent' : bigint,
  'fiatAmount' : bigint,
  'buyer' : Principal,
  'acceptedBy' : [] | [Principal],
  'amount' : bigint,
  'location' : Location,
  'paymentMethods' : Array<string>,
}
export type RequestStatus = { 'Disputed' : null } |
  { 'Open' : null } |
  { 'Accepted' : null } |
  { 'Cancelled' : null } |
  { 'Completed' : null };
export type Result = { 'ok' : string } |
  { 'err' : string };
export interface SwapQuote {
  'priceImpact' : number,
  'outputToken' : Principal,
  'inputToken' : Principal,
  'inputAmount' : bigint,
  'outputAmount' : bigint,
  'route' : Array<Principal>,
}
export interface _SERVICE {
  'acceptRequest' : ActorMethod<[string], Result>,
  'acceptRequestWithSwap' : ActorMethod<[string, Principal], Result>,
  'confirmPaymentReceived' : ActorMethod<[string], Result>,
  'discoverUserTokens' : ActorMethod<
    [Principal],
    Array<[string, string, bigint]>
  >,
  'getBalance' : ActorMethod<[Principal, string], bigint>,
  'getOpenRequests' : ActorMethod<[], Array<PaymentRequest>>,
  'getPlatformStats' : ActorMethod<
    [],
    {
      'totalVolume' : bigint,
      'completedRequests' : bigint,
      'validatorCount' : bigint,
      'totalFees' : bigint,
      'activeRequests' : bigint,
    }
  >,
  'getPrice' : ActorMethod<[Principal], bigint>,
  'getSupportedTokens' : ActorMethod<[], Array<Principal>>,
  'getSwapQuote' : ActorMethod<[Principal, Principal, bigint], SwapQuote>,
  'getUniversalPortfolio' : ActorMethod<
    [Principal],
    Array<[string, bigint, bigint]>
  >,
  'getUserRequests' : ActorMethod<[Principal], Array<PaymentRequest>>,
  'postBuyRequest' : ActorMethod<
    [
      Principal,
      bigint,
      bigint,
      string,
      Array<string>,
      Location,
      bigint,
      bigint,
      Array<[string, string]>,
    ],
    Result
  >,
}
export declare const idlFactory: IDL.InterfaceFactory;
export declare const init: (args: { IDL: typeof IDL }) => IDL.Type[];

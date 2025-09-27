import type { Principal } from '@dfinity/principal';
import type { ActorMethod } from '@dfinity/agent';
import type { IDL } from '@dfinity/candid';

export interface DeploymentPlan {
  'securityAnalysis' : SecurityAnalysis,
  'voiceCommandId' : string,
  'planId' : string,
  'userId' : string,
  'generatedAt' : bigint,
  'contractCode' : string,
  'estimatedGas' : bigint,
  'deploymentSteps' : Array<DeploymentStep>,
  'estimatedCost' : number,
  'targetChain' : string,
  'timeEstimate' : number,
}
export interface DeploymentStep {
  'action' : string,
  'description' : string,
  'stepNumber' : bigint,
  'automatable' : boolean,
  'dependencies' : Array<bigint>,
  'requiresApproval' : boolean,
  'estimatedTime' : number,
}
export interface ParsedVoiceIntent {
  'intentId' : string,
  'requiresConfirmation' : boolean,
  'parameters' : Array<[string, string]>,
  'complexityScore' : number,
  'contractType' : string,
  'language' : string,
  'confidence' : number,
  'primaryAction' : string,
}
export type Result = { 'ok' : DeploymentPlan } |
  { 'err' : string };
export type Result_1 = { 'ok' : Array<ParsedVoiceIntent> } |
  { 'err' : string };
export type Result_2 = { 'ok' : string } |
  { 'err' : string };
export type Result_3 = { 'ok' : VoiceDeploymentResult } |
  { 'err' : string };
export interface SecurityAnalysis {
  'overallScore' : number,
  'recommendations' : Array<string>,
  'vulnerabilities' : Array<string>,
  'auditRequired' : boolean,
  'riskLevel' : string,
}
export interface VoiceDeploymentResult {
  'transactionHash' : [] | [string],
  'deploymentId' : string,
  'deployedAt' : bigint,
  'errorMessage' : [] | [string],
  'deploymentPlan' : DeploymentPlan,
  'success' : boolean,
  'executionTime' : number,
  'actualGasUsed' : [] | [bigint],
  'contractAddress' : [] | [string],
}
export interface _SERVICE {
  'executeVoiceDeployment' : ActorMethod<[string, boolean], Result_3>,
  'getSupportedVoiceCapabilities' : ActorMethod<[], Result_2>,
  'getVoiceDeploymentAnalytics' : ActorMethod<[string], Result_2>,
  'modifyContractViaVoice' : ActorMethod<
    [string, string, string, string],
    Result
  >,
  'processMultiLanguageVoiceCommand' : ActorMethod<
    [string, string, Array<string>],
    Result_1
  >,
  'processVoiceDeploymentCommand' : ActorMethod<
    [string, string, string, [] | [string]],
    Result
  >,
}
export declare const idlFactory: IDL.InterfaceFactory;
export declare const init: (args: { IDL: typeof IDL }) => IDL.Type[];

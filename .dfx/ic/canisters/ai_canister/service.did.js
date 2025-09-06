export const idlFactory = ({ IDL }) => {
  const SecurityAnalysis = IDL.Record({
    'overallScore' : IDL.Float64,
    'recommendations' : IDL.Vec(IDL.Text),
    'vulnerabilities' : IDL.Vec(IDL.Text),
    'auditRequired' : IDL.Bool,
    'riskLevel' : IDL.Text,
  });
  const DeploymentStep = IDL.Record({
    'action' : IDL.Text,
    'description' : IDL.Text,
    'stepNumber' : IDL.Nat,
    'automatable' : IDL.Bool,
    'dependencies' : IDL.Vec(IDL.Nat),
    'requiresApproval' : IDL.Bool,
    'estimatedTime' : IDL.Float64,
  });
  const DeploymentPlan = IDL.Record({
    'securityAnalysis' : SecurityAnalysis,
    'voiceCommandId' : IDL.Text,
    'planId' : IDL.Text,
    'userId' : IDL.Text,
    'generatedAt' : IDL.Int,
    'contractCode' : IDL.Text,
    'estimatedGas' : IDL.Nat,
    'deploymentSteps' : IDL.Vec(DeploymentStep),
    'estimatedCost' : IDL.Float64,
    'targetChain' : IDL.Text,
    'timeEstimate' : IDL.Float64,
  });
  const VoiceDeploymentResult = IDL.Record({
    'transactionHash' : IDL.Opt(IDL.Text),
    'deploymentId' : IDL.Text,
    'deployedAt' : IDL.Int,
    'errorMessage' : IDL.Opt(IDL.Text),
    'deploymentPlan' : DeploymentPlan,
    'success' : IDL.Bool,
    'executionTime' : IDL.Float64,
    'actualGasUsed' : IDL.Opt(IDL.Nat),
    'contractAddress' : IDL.Opt(IDL.Text),
  });
  const Result_3 = IDL.Variant({
    'ok' : VoiceDeploymentResult,
    'err' : IDL.Text,
  });
  const Result_2 = IDL.Variant({ 'ok' : IDL.Text, 'err' : IDL.Text });
  const Result = IDL.Variant({ 'ok' : DeploymentPlan, 'err' : IDL.Text });
  const ParsedVoiceIntent = IDL.Record({
    'intentId' : IDL.Text,
    'requiresConfirmation' : IDL.Bool,
    'parameters' : IDL.Vec(IDL.Tuple(IDL.Text, IDL.Text)),
    'complexityScore' : IDL.Float64,
    'contractType' : IDL.Text,
    'language' : IDL.Text,
    'confidence' : IDL.Float64,
    'primaryAction' : IDL.Text,
  });
  const Result_1 = IDL.Variant({
    'ok' : IDL.Vec(ParsedVoiceIntent),
    'err' : IDL.Text,
  });
  return IDL.Service({
    'executeVoiceDeployment' : IDL.Func([IDL.Text, IDL.Bool], [Result_3], []),
    'getSupportedVoiceCapabilities' : IDL.Func([], [Result_2], []),
    'getVoiceDeploymentAnalytics' : IDL.Func([IDL.Text], [Result_2], []),
    'modifyContractViaVoice' : IDL.Func(
        [IDL.Text, IDL.Text, IDL.Text, IDL.Text],
        [Result],
        [],
      ),
    'processMultiLanguageVoiceCommand' : IDL.Func(
        [IDL.Text, IDL.Text, IDL.Vec(IDL.Text)],
        [Result_1],
        [],
      ),
    'processVoiceDeploymentCommand' : IDL.Func(
        [IDL.Text, IDL.Text, IDL.Text, IDL.Opt(IDL.Text)],
        [Result],
        [],
      ),
  });
};
export const init = ({ IDL }) => { return []; };

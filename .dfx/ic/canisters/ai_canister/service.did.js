export const idlFactory = ({ IDL }) => {
  const Vector = IDL.Vec(IDL.Float64);
  const Embedding = IDL.Record({
    'id' : IDL.Text,
    'metadata' : IDL.Text,
    'vector' : Vector,
    'timestamp' : IDL.Int,
    'category' : IDL.Text,
  });
  const Result = IDL.Variant({ 'ok' : IDL.Text, 'err' : IDL.Text });
  const AIRequestType = IDL.Variant({
    'WebsiteGeneration' : IDL.Record({
      'domain' : IDL.Text,
      'style' : IDL.Text,
      'prompt' : IDL.Text,
    }),
    'GeneralQuery' : IDL.Record({ 'query' : IDL.Text }),
    'ProjectEvaluation' : IDL.Record({
      'projectData' : IDL.Text,
      'contractCode' : IDL.Text,
    }),
    'NFTRecommendation' : IDL.Record({
      'preferences' : IDL.Vec(IDL.Text),
      'userWallet' : IDL.Principal,
    }),
    'TradingAnalysis' : IDL.Record({
      'query' : IDL.Text,
      'tokens' : IDL.Vec(IDL.Text),
      'amount' : IDL.Nat,
    }),
    'GameOptimization' : IDL.Record({
      'playerData' : IDL.Text,
      'gameType' : IDL.Text,
    }),
  });
  const AIRequest = IDL.Record({
    'requester' : IDL.Principal,
    'context' : IDL.Opt(IDL.Text),
    'data' : IDL.Text,
    'requestType' : AIRequestType,
  });
  const AIResponse = IDL.Record({
    'data' : IDL.Text,
    'recommendations' : IDL.Vec(IDL.Text),
    'processingTime' : IDL.Int,
    'success' : IDL.Bool,
    'confidence' : IDL.Float64,
  });
  const Result_1 = IDL.Variant({ 'ok' : AIResponse, 'err' : IDL.Text });
  return IDL.Service({
    'findSimilarEmbeddings' : IDL.Func(
        [Vector, IDL.Text, IDL.Nat],
        [IDL.Vec(Embedding)],
        [],
      ),
    'getAISystemStatus' : IDL.Func(
        [],
        [
          IDL.Record({
            'isActive' : IDL.Bool,
            'uptime' : IDL.Int,
            'totalModules' : IDL.Nat,
            'modulesOnline' : IDL.Nat,
            'systemHealth' : IDL.Text,
          }),
        ],
        ['query'],
      ),
    'getStats' : IDL.Func(
        [],
        [
          IDL.Record({
            'modelCount' : IDL.Nat,
            'vectorCount' : IDL.Nat,
            'uptime' : IDL.Int,
            'requestCount' : IDL.Nat,
          }),
        ],
        ['query'],
      ),
    'healthCheck' : IDL.Func([], [IDL.Bool], ['query']),
    'initializeAISystem' : IDL.Func([], [Result], []),
    'isAISystemActive' : IDL.Func([], [IDL.Bool], ['query']),
    'processAIRequest' : IDL.Func([AIRequest], [Result_1], []),
    'storeEmbedding' : IDL.Func([Embedding], [Result], []),
  });
};
export const init = ({ IDL }) => { return []; };

export const idlFactory = ({ IDL }) => {
  const JobStatus = IDL.Variant({
    'Queued' : IDL.Null,
    'GeneratingAudio' : IDL.Null,
    'Failed' : IDL.Null,
    'Refunded' : IDL.Null,
    'Posted' : IDL.Null,
    'SubmittedToDID' : IDL.Null,
    'PostingToTwitter' : IDL.Null,
    'ModerationFailed' : IDL.Null,
    'VideoReady' : IDL.Null,
    'Moderating' : IDL.Null,
  });
  const JobSummary = IDL.Record({
    'id' : IDL.Text,
    'status' : JobStatus,
    'tweetUrl' : IDL.Opt(IDL.Text),
    'createdAt' : IDL.Int,
    'languageCode' : IDL.Text,
    'messageText' : IDL.Text,
    'updatedAt' : IDL.Int,
    'characterId' : IDL.Text,
  });
  const Result_3 = IDL.Variant({
    'ok' : IDL.Vec(JobSummary),
    'err' : IDL.Text,
  });
  const Result = IDL.Variant({ 'ok' : IDL.Null, 'err' : IDL.Text });
  const Result_1 = IDL.Variant({ 'ok' : IDL.Text, 'err' : IDL.Text });
  const Result_2 = IDL.Variant({ 'ok' : IDL.Nat, 'err' : IDL.Text });
  const SupportedToken = IDL.Variant({
    'ICP' : IDL.Null,
    'ckBTC' : IDL.Null,
    'ckETH' : IDL.Null,
    'ckSOL' : IDL.Null,
    'ckUSDC' : IDL.Null,
  });
  const PostingMode = IDL.Variant({
    'UserAccount' : IDL.Text,
    'ServiceAccount' : IDL.Null,
  });
  const PricingTier = IDL.Variant({
    'Premium' : IDL.Null,
    'Basic' : IDL.Null,
    'Standard' : IDL.Null,
  });
  const CharacterType = IDL.Variant({
    'HistoricalStyle' : IDL.Null,
    'UserUploaded' : IDL.Null,
    'Animal' : IDL.Null,
    'Cartoon' : IDL.Null,
    'Fantasy' : IDL.Null,
  });
  const VoiceMap = IDL.Vec(IDL.Tuple(IDL.Text, IDL.Text));
  const Character = IDL.Record({
    'id' : IDL.Text,
    'thumbnailUrl' : IDL.Text,
    'previewVideoUrl' : IDL.Text,
    'pricingTier' : PricingTier,
    'isUserUploaded' : IDL.Bool,
    'ownerPrincipal' : IDL.Opt(IDL.Text),
    'characterType' : CharacterType,
    'name' : IDL.Text,
    'createdAt' : IDL.Int,
    'description' : IDL.Text,
    'avatarImageUrl' : IDL.Text,
    'isActive' : IDL.Bool,
    'defaultVoiceId' : IDL.Text,
    'voiceMap' : VoiceMap,
  });
  const Job = IDL.Record({
    'id' : IDL.Text,
    'status' : JobStatus,
    'tweetUrl' : IDL.Opt(IDL.Text),
    'postedAt' : IDL.Opt(IDL.Int),
    'userAvatarUrl' : IDL.Opt(IDL.Text),
    'failureReason' : IDL.Opt(IDL.Text),
    'createdAt' : IDL.Int,
    'userTwitterToken' : IDL.Opt(IDL.Text),
    'audioUrl' : IDL.Opt(IDL.Text),
    'languageCode' : IDL.Text,
    'messageText' : IDL.Text,
    'updatedAt' : IDL.Int,
    'userPrincipal' : IDL.Text,
    'characterId' : IDL.Text,
    'paymentToken' : SupportedToken,
    'didTaskId' : IDL.Opt(IDL.Text),
    'tweetId' : IDL.Opt(IDL.Text),
    'videoUrl' : IDL.Opt(IDL.Text),
    'mediaId' : IDL.Opt(IDL.Text),
    'feeAmountBase' : IDL.Nat,
    'postingMode' : PostingMode,
  });
  const HttpHeader = IDL.Record({ 'value' : IDL.Text, 'name' : IDL.Text });
  const TransformRawResponse = IDL.Record({
    'status' : IDL.Nat,
    'context' : IDL.Vec(IDL.Nat8),
    'body' : IDL.Vec(IDL.Nat8),
    'headers' : IDL.Vec(HttpHeader),
  });
  const HttpResponsePayload = IDL.Record({
    'status' : IDL.Nat,
    'body' : IDL.Vec(IDL.Nat8),
    'headers' : IDL.Vec(HttpHeader),
  });
  return IDL.Service({
    'adminGetAllJobs' : IDL.Func([], [Result_3], ['query']),
    'adminGrantCredits' : IDL.Func([IDL.Text, IDL.Nat], [Result], []),
    'adminPollJob' : IDL.Func([IDL.Text], [Result_1], []),
    'adminProcessJob' : IDL.Func([IDL.Text], [Result_1], []),
    'adminRefundJob' : IDL.Func([IDL.Text], [Result], []),
    'adminReloadCharacters' : IDL.Func([], [Result_2], []),
    'buyCredits' : IDL.Func([IDL.Text, SupportedToken], [Result_2], []),
    'buyCreditsFromWallet' : IDL.Func(
        [IDL.Text, SupportedToken],
        [Result_2],
        [],
      ),
    'createJob' : IDL.Func(
        [
          IDL.Text,
          IDL.Text,
          IDL.Text,
          PostingMode,
          SupportedToken,
          IDL.Opt(IDL.Text),
        ],
        [Result_1],
        [],
      ),
    'disconnectTwitter' : IDL.Func([], [], []),
    'getCharacter' : IDL.Func([IDL.Text], [IDL.Opt(Character)], ['query']),
    'getCharacters' : IDL.Func([], [IDL.Vec(Character)], ['query']),
    'getCreditPacks' : IDL.Func(
        [],
        [IDL.Vec(IDL.Tuple(IDL.Text, IDL.Nat, IDL.Nat))],
        ['query'],
      ),
    'getFeeEstimate' : IDL.Func(
        [IDL.Text, SupportedToken, IDL.Bool],
        [
          IDL.Opt(
            IDL.Record({
              'feeAmount' : IDL.Nat,
              'usdEquivalent' : IDL.Text,
              'tokenSymbol' : IDL.Text,
            })
          ),
        ],
        ['query'],
      ),
    'getInfo' : IDL.Func(
        [],
        [
          IDL.Record({
            'serviceHandle' : IDL.Text,
            'totalChars' : IDL.Nat,
            'totalJobs' : IDL.Nat,
            'version' : IDL.Text,
          }),
        ],
        ['query'],
      ),
    'getJob' : IDL.Func([IDL.Text], [IDL.Opt(JobSummary)], ['query']),
    'getJobFull' : IDL.Func([IDL.Text], [IDL.Opt(Job)], ['query']),
    'getMyCredits' : IDL.Func([], [IDL.Nat], ['query']),
    'getMyDepositAccount' : IDL.Func(
        [],
        [IDL.Record({ 'owner' : IDL.Text, 'subaccount' : IDL.Vec(IDL.Nat8) })],
        ['query'],
      ),
    'getMyJobs' : IDL.Func([], [IDL.Vec(JobSummary)], ['query']),
    'getPackTokenCost' : IDL.Func(
        [IDL.Text, SupportedToken],
        [Result_2],
        ['query'],
      ),
    'getSupportedLanguages' : IDL.Func(
        [],
        [IDL.Vec(IDL.Tuple(IDL.Text, IDL.Text))],
        ['query'],
      ),
    'getTwitterAuthUrl' : IDL.Func([], [IDL.Text], ['query']),
    'hasTwitterConnected' : IDL.Func([], [IDL.Bool], ['query']),
    'http_request' : IDL.Func(
        [
          IDL.Record({
            'url' : IDL.Text,
            'method' : IDL.Text,
            'body' : IDL.Vec(IDL.Nat8),
            'headers' : IDL.Vec(IDL.Tuple(IDL.Text, IDL.Text)),
          }),
        ],
        [
          IDL.Record({
            'body' : IDL.Vec(IDL.Nat8),
            'headers' : IDL.Vec(IDL.Tuple(IDL.Text, IDL.Text)),
            'upgrade' : IDL.Opt(IDL.Bool),
            'streaming_strategy' : IDL.Opt(IDL.Null),
            'status_code' : IDL.Nat16,
          }),
        ],
        ['query'],
      ),
    'pollJobVideo' : IDL.Func([IDL.Text], [Result_1], []),
    'processJob' : IDL.Func([IDL.Text], [Result_1], []),
    'registerUserCharacter' : IDL.Func(
        [IDL.Text, IDL.Text, IDL.Text, IDL.Text],
        [Result_1],
        [],
      ),
    'setAdmin' : IDL.Func([IDL.Text], [Result], []),
    'setApiKeys' : IDL.Func(
        [
          IDL.Text,
          IDL.Text,
          IDL.Text,
          IDL.Text,
          IDL.Text,
          IDL.Text,
          IDL.Text,
          IDL.Text,
        ],
        [Result],
        [],
      ),
    'setBlockedTerms' : IDL.Func([IDL.Vec(IDL.Text)], [Result], []),
    'setCharacterActive' : IDL.Func([IDL.Text, IDL.Bool], [Result], []),
    'setCreditPacks' : IDL.Func(
        [IDL.Vec(IDL.Tuple(IDL.Text, IDL.Nat, IDL.Nat))],
        [Result],
        [],
      ),
    'storeUserAvatarBlob' : IDL.Func(
        [IDL.Vec(IDL.Nat8), IDL.Text],
        [Result_1],
        [],
      ),
    'storeUserTwitterToken' : IDL.Func([IDL.Text], [Result], []),
    'transform_response' : IDL.Func(
        [TransformRawResponse],
        [HttpResponsePayload],
        ['query'],
      ),
    'updateRates' : IDL.Func(
        [IDL.Vec(IDL.Tuple(IDL.Text, IDL.Nat))],
        [Result],
        [],
      ),
    'upsertCharacter' : IDL.Func([Character], [Result], []),
  });
};
export const init = ({ IDL }) => { return []; };

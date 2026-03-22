export const idlFactory = ({ IDL }) => {
  const Result = IDL.Variant({ 'ok' : IDL.Null, 'err' : IDL.Text });
  const AssetId = IDL.Text;
  const AssetMetadata = IDL.Record({
    'sha256' : IDL.Vec(IDL.Nat8),
    'contentType' : IDL.Text,
    'assetId' : AssetId,
    'finalized' : IDL.Bool,
    'chunkCount' : IDL.Nat,
    'totalBytes' : IDL.Nat,
    'uploadedAt' : IDL.Int,
    'uploadedBy' : IDL.Principal,
  });
  const HttpRequest = IDL.Record({
    'url' : IDL.Text,
    'method' : IDL.Text,
    'body' : IDL.Vec(IDL.Nat8),
    'headers' : IDL.Vec(IDL.Tuple(IDL.Text, IDL.Text)),
  });
  const StreamingToken = IDL.Record({
    'assetId' : AssetId,
    'nextChunkIndex' : IDL.Nat,
  });
  const StreamingCallbackResponse = IDL.Record({
    'token' : IDL.Opt(StreamingToken),
    'body' : IDL.Vec(IDL.Nat8),
  });
  const StreamingStrategy = IDL.Variant({
    'Callback' : IDL.Record({
      'token' : StreamingToken,
      'callback' : IDL.Func(
          [StreamingToken],
          [StreamingCallbackResponse],
          ['query'],
        ),
    }),
  });
  const HttpResponse = IDL.Record({
    'body' : IDL.Vec(IDL.Nat8),
    'headers' : IDL.Vec(IDL.Tuple(IDL.Text, IDL.Text)),
    'streaming_strategy' : IDL.Opt(StreamingStrategy),
    'status_code' : IDL.Nat16,
  });
  return IDL.Service({
    'acceptCycles' : IDL.Func([], [], []),
    'addUploader' : IDL.Func([IDL.Principal], [Result], []),
    'cyclesBalance' : IDL.Func([], [IDL.Nat], ['query']),
    'finalizeUpload' : IDL.Func([AssetId], [Result], []),
    'getAssetMetadata' : IDL.Func(
        [AssetId],
        [IDL.Opt(AssetMetadata)],
        ['query'],
      ),
    'http_request' : IDL.Func([HttpRequest], [HttpResponse], ['query']),
    'http_streaming_callback' : IDL.Func(
        [StreamingToken],
        [StreamingCallbackResponse],
        ['query'],
      ),
    'initUpload' : IDL.Func(
        [AssetId, IDL.Text, IDL.Nat, IDL.Nat, IDL.Vec(IDL.Nat8)],
        [Result],
        [],
      ),
    'removeAsset' : IDL.Func([AssetId], [Result], []),
    'storageStats' : IDL.Func(
        [],
        [
          IDL.Record({
            'chunkCount' : IDL.Nat,
            'cyclesBalance' : IDL.Nat,
            'assetCount' : IDL.Nat,
          }),
        ],
        ['query'],
      ),
    'uploadChunk' : IDL.Func(
        [AssetId, IDL.Nat, IDL.Vec(IDL.Nat8)],
        [Result],
        [],
      ),
  });
};
export const init = ({ IDL }) => { return []; };

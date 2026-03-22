export const idlFactory = ({ IDL }) => {
  const Result_2 = IDL.Variant({ 'ok' : IDL.Text, 'err' : IDL.Text });
  const ChainAddresses = IDL.Record({
    'solana' : IDL.Opt(IDL.Vec(IDL.Nat8)),
    'ethereum' : IDL.Opt(IDL.Vec(IDL.Nat8)),
    'bitcoinTaproot' : IDL.Opt(IDL.Vec(IDL.Nat8)),
    'bitcoinEcdsa' : IDL.Opt(IDL.Vec(IDL.Nat8)),
  });
  const Result_5 = IDL.Variant({ 'ok' : IDL.Nat64, 'err' : IDL.Text });
  const Result = IDL.Variant({ 'ok' : IDL.Vec(IDL.Nat8), 'err' : IDL.Text });
  const Result_4 = IDL.Variant({ 'ok' : IDL.Vec(IDL.Nat64), 'err' : IDL.Text });
  const Utxo = IDL.Record({
    'height' : IDL.Nat32,
    'value' : IDL.Nat64,
    'outpoint' : IDL.Record({ 'txid' : IDL.Vec(IDL.Nat8), 'vout' : IDL.Nat32 }),
  });
  const GetUtxosResponse = IDL.Record({
    'next_page' : IDL.Opt(IDL.Vec(IDL.Nat8)),
    'tip_height' : IDL.Nat32,
    'tip_block_hash' : IDL.Vec(IDL.Nat8),
    'utxos' : IDL.Vec(Utxo),
  });
  const Result_3 = IDL.Variant({ 'ok' : GetUtxosResponse, 'err' : IDL.Text });
  const BitcoinNetwork = IDL.Variant({
    'mainnet' : IDL.Null,
    'regtest' : IDL.Null,
    'testnet' : IDL.Null,
  });
  const SupportedChain = IDL.Record({
    'chainType' : IDL.Text,
    'name' : IDL.Text,
    'rpcUrl' : IDL.Text,
    'explorerUrl' : IDL.Text,
    'nativeSymbol' : IDL.Text,
    'chainId' : IDL.Opt(IDL.Nat),
    'signatureScheme' : IDL.Text,
  });
  const Result_1 = IDL.Variant({ 'ok' : IDL.Null, 'err' : IDL.Text });
  const HttpHeader = IDL.Record({ 'value' : IDL.Text, 'name' : IDL.Text });
  const HttpResponse = IDL.Record({
    'status' : IDL.Nat,
    'body' : IDL.Vec(IDL.Nat8),
    'headers' : IDL.Vec(HttpHeader),
  });
  const TransformArgs = IDL.Record({
    'context' : IDL.Vec(IDL.Nat8),
    'response' : HttpResponse,
  });
  return IDL.Service({
    'evmJsonRpc' : IDL.Func([IDL.Text, IDL.Text, IDL.Text], [Result_2], []),
    'getAllPublicKeys' : IDL.Func([], [ChainAddresses], []),
    'getBitcoinBalance' : IDL.Func([IDL.Text], [Result_5], []),
    'getBitcoinEcdsaPublicKey' : IDL.Func([], [Result], []),
    'getBitcoinFeePercentiles' : IDL.Func([], [Result_4], []),
    'getBitcoinSchnorrPublicKey' : IDL.Func([], [Result], []),
    'getBitcoinUtxos' : IDL.Func([IDL.Text], [Result_3], []),
    'getEvmBalance' : IDL.Func([IDL.Text, IDL.Text], [Result_2], []),
    'getEvmGasPrice' : IDL.Func([IDL.Text], [Result_2], []),
    'getEvmNonce' : IDL.Func([IDL.Text, IDL.Text], [Result_2], []),
    'getEvmPublicKey' : IDL.Func([], [Result], []),
    'getSolanaAccountInfo' : IDL.Func([IDL.Text], [Result_2], []),
    'getSolanaBalance' : IDL.Func([IDL.Text], [Result_2], []),
    'getSolanaPublicKey' : IDL.Func([], [Result], []),
    'getSolanaRecentBlockhash' : IDL.Func([], [Result_2], []),
    'getSolanaTokenAccounts' : IDL.Func([IDL.Text, IDL.Text], [Result_2], []),
    'getStatus' : IDL.Func(
        [],
        [
          IDL.Record({
            'ethRpc' : IDL.Text,
            'btcNetwork' : BitcoinNetwork,
            'solanaRpc' : IDL.Text,
            'schnorrKeyName' : IDL.Text,
            'ecdsaKeyName' : IDL.Text,
            'supportedChainCount' : IDL.Nat,
          }),
        ],
        ['query'],
      ),
    'getSupportedChains' : IDL.Func([], [IDL.Vec(SupportedChain)], ['query']),
    'sendBitcoinTransaction' : IDL.Func([IDL.Vec(IDL.Nat8)], [Result_1], []),
    'sendEvmTransaction' : IDL.Func([IDL.Text, IDL.Text], [Result_2], []),
    'sendSolanaTransaction' : IDL.Func([IDL.Text], [Result_2], []),
    'setEvmRpc' : IDL.Func([IDL.Text, IDL.Text], [Result_1], []),
    'setKeyConfig' : IDL.Func(
        [IDL.Text, IDL.Text, BitcoinNetwork],
        [Result_1],
        [],
      ),
    'setSolanaRpc' : IDL.Func([IDL.Text], [Result_1], []),
    'signBitcoinEcdsa' : IDL.Func([IDL.Vec(IDL.Nat8)], [Result], []),
    'signBitcoinSchnorr' : IDL.Func([IDL.Vec(IDL.Nat8)], [Result], []),
    'signEvmTransaction' : IDL.Func([IDL.Vec(IDL.Nat8)], [Result], []),
    'signSolanaTransaction' : IDL.Func([IDL.Vec(IDL.Nat8)], [Result], []),
    'transformResponse' : IDL.Func([TransformArgs], [HttpResponse], ['query']),
  });
};
export const init = ({ IDL }) => { return []; };

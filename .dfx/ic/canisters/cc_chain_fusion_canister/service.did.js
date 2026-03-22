export const idlFactory = ({ IDL }) => {
  const FusionError = IDL.Variant({
    'RpcError' : IDL.Text,
    'InvalidInput' : IDL.Text,
    'CryptoError' : IDL.Text,
    'Unauthorized' : IDL.Null,
    'InternalError' : IDL.Text,
  });
  const TextResult = IDL.Variant({ 'Ok' : IDL.Text, 'Err' : FusionError });
  const NullResult = IDL.Variant({ 'Ok' : IDL.Null, 'Err' : FusionError });
  const InscribeResult = IDL.Record({
    'inscription_id' : IDL.Text,
    'commit_txid' : IDL.Text,
    'reveal_txid' : IDL.Text,
  });
  const InscribeResultVariant = IDL.Variant({
    'Ok' : InscribeResult,
    'Err' : FusionError,
  });
  const TokenMeta = IDL.Record({
    'decimals' : IDL.Nat8,
    'name' : IDL.Text,
    'logo_url' : IDL.Opt(IDL.Text),
    'symbol' : IDL.Text,
  });
  const TokenMetaResult = IDL.Variant({
    'Ok' : TokenMeta,
    'Err' : FusionError,
  });
  const InscriptionRecord = IDL.Record({
    'id' : IDL.Nat64,
    'status' : IDL.Text,
    'updated_at' : IDL.Nat64,
    'sweep_txid' : IDL.Text,
    'content_type' : IDL.Text,
    'created_at' : IDL.Nat64,
    'label' : IDL.Text,
    'amount_sats' : IDL.Nat64,
    'funding_addr' : IDL.Text,
    'reveal_txid' : IDL.Text,
  });
  const InscriptionRecordsResult = IDL.Variant({
    'Ok' : IDL.Vec(InscriptionRecord),
    'Err' : FusionError,
  });
  const Erc721Token = IDL.Record({
    'token_id' : IDL.Text,
    'contract' : IDL.Text,
    'token_uri' : IDL.Text,
  });
  const Erc721TokensResult = IDL.Variant({
    'Ok' : IDL.Vec(Erc721Token),
    'Err' : FusionError,
  });
  const BytesResult = IDL.Variant({
    'Ok' : IDL.Vec(IDL.Nat8),
    'Err' : FusionError,
  });
  const BoolResult = IDL.Variant({ 'Ok' : IDL.Bool, 'Err' : FusionError });
  return IDL.Service({
    'admin_set_erc721_collection' : IDL.Func([IDL.Text], [TextResult], []),
    'cancel_inscription' : IDL.Func([IDL.Text], [NullResult], []),
    'claim_btc_utxos' : IDL.Func([IDL.Text, IDL.Text], [TextResult], []),
    'claim_seller_btc' : IDL.Func([IDL.Text, IDL.Text], [TextResult], []),
    'claim_seller_eth_nft' : IDL.Func(
        [IDL.Text, IDL.Text, IDL.Text],
        [TextResult],
        [],
      ),
    'claim_seller_sol_nft' : IDL.Func([IDL.Text, IDL.Text], [TextResult], []),
    'deploy_alkane' : IDL.Func(
        [IDL.Text, IDL.Text, IDL.Vec(IDL.Nat8), IDL.Text, IDL.Nat64],
        [InscribeResultVariant],
        [],
      ),
    'deploy_brc20' : IDL.Func(
        [IDL.Text, IDL.Nat64, IDL.Nat64, IDL.Text, IDL.Nat64],
        [InscribeResultVariant],
        [],
      ),
    'deploy_erc20' : IDL.Func(
        [IDL.Text, IDL.Text, IDL.Nat8, IDL.Nat, IDL.Text],
        [TextResult],
        [],
      ),
    'deploy_erc721_collection' : IDL.Func(
        [IDL.Text, IDL.Text],
        [TextResult],
        [],
      ),
    'estimate_inscription_cost' : IDL.Func(
        [IDL.Nat64, IDL.Nat64, IDL.Nat64],
        [IDL.Nat64],
        ['query'],
      ),
    'etch_rune' : IDL.Func(
        [
          IDL.Text,
          IDL.Text,
          IDL.Nat8,
          IDL.Nat64,
          IDL.Nat64,
          IDL.Nat64,
          IDL.Text,
          IDL.Vec(IDL.Nat8),
          IDL.Text,
          IDL.Nat64,
        ],
        [InscribeResultVariant],
        [],
      ),
    'execute_alkane' : IDL.Func(
        [IDL.Text, IDL.Text, IDL.Vec(IDL.Nat8), IDL.Text, IDL.Nat64],
        [InscribeResultVariant],
        [],
      ),
    'execute_evm_contract_call' : IDL.Func(
        [IDL.Text, IDL.Text, IDL.Text, IDL.Nat64, IDL.Nat64],
        [TextResult],
        [],
      ),
    'execute_jupiter_swap' : IDL.Func([IDL.Text], [TextResult], []),
    'fund_inscription_address' : IDL.Func(
        [IDL.Text, IDL.Nat64, IDL.Text, IDL.Text, IDL.Text],
        [TextResult],
        [],
      ),
    'get_admin' : IDL.Func([], [IDL.Text], ['query']),
    'get_deploy_brc20_address' : IDL.Func(
        [IDL.Text, IDL.Nat64, IDL.Nat64],
        [TextResult],
        [],
      ),
    'get_erc20_metadata' : IDL.Func([IDL.Text], [TokenMetaResult], []),
    'get_erc721_collection' : IDL.Func([], [IDL.Text], ['query']),
    'get_etch_rune_address' : IDL.Func(
        [
          IDL.Text,
          IDL.Text,
          IDL.Nat8,
          IDL.Nat64,
          IDL.Nat64,
          IDL.Nat64,
          IDL.Text,
          IDL.Vec(IDL.Nat8),
        ],
        [TextResult],
        [],
      ),
    'get_eth_address' : IDL.Func([], [TextResult], []),
    'get_eth_deposit_address' : IDL.Func([IDL.Nat64], [TextResult], []),
    'get_eth_nfts_for_user' : IDL.Func([IDL.Text, IDL.Text], [TextResult], []),
    'get_inscription_address' : IDL.Func(
        [IDL.Text, IDL.Vec(IDL.Nat8)],
        [TextResult],
        [],
      ),
    'get_marketplace_principal' : IDL.Func([], [IDL.Text], ['query']),
    'get_mint_brc20_address' : IDL.Func(
        [IDL.Text, IDL.Nat64],
        [TextResult],
        [],
      ),
    'get_my_inscriptions' : IDL.Func([], [InscriptionRecordsResult], ['query']),
    'get_platform_fee' : IDL.Func(
        [],
        [IDL.Nat64, IDL.Nat64, IDL.Nat64, IDL.Nat64, IDL.Nat64, IDL.Nat64],
        ['query'],
      ),
    'get_rune_metadata' : IDL.Func([IDL.Text], [TokenMetaResult], []),
    'get_seller_btc_address' : IDL.Func([], [TextResult], []),
    'get_seller_eth_address' : IDL.Func([], [TextResult], []),
    'get_seller_sol_address' : IDL.Func([], [TextResult], []),
    'get_sol_address' : IDL.Func([], [TextResult], []),
    'get_sol_deposit_address' : IDL.Func([IDL.Nat64], [TextResult], []),
    'get_spl_metadata' : IDL.Func([IDL.Text], [TokenMetaResult], []),
    'get_transfer_brc20_address' : IDL.Func(
        [IDL.Text, IDL.Nat64],
        [TextResult],
        [],
      ),
    'get_user_btc_address' : IDL.Func([IDL.Text], [TextResult], []),
    'get_user_erc721_tokens' : IDL.Func([IDL.Text], [Erc721TokensResult], []),
    'get_user_eth_address' : IDL.Func([IDL.Text], [TextResult], []),
    'get_user_ordinals' : IDL.Func(
        [IDL.Text],
        [
          IDL.Variant({
            'Ok' : IDL.Record({
              'tokens' : IDL.Vec(
                IDL.Record({
                  'content_url' : IDL.Text,
                  'content_type' : IDL.Text,
                  'inscription_id' : IDL.Text,
                  'number' : IDL.Nat64,
                })
              ),
              'address' : IDL.Text,
            }),
            'Err' : FusionError,
          }),
        ],
        [],
      ),
    'get_user_sol_address' : IDL.Func([IDL.Text], [TextResult], []),
    'inscribe_ordinal' : IDL.Func(
        [IDL.Text, IDL.Vec(IDL.Nat8), IDL.Text, IDL.Nat64],
        [InscribeResultVariant],
        [],
      ),
    'mint_brc20' : IDL.Func(
        [IDL.Text, IDL.Nat64, IDL.Text, IDL.Nat64],
        [InscribeResultVariant],
        [],
      ),
    'mint_erc20' : IDL.Func([IDL.Text, IDL.Text, IDL.Nat], [TextResult], []),
    'mint_erc721' : IDL.Func([IDL.Text, IDL.Text], [TextResult], []),
    'mint_erc721_for_user' : IDL.Func([IDL.Text, IDL.Text], [TextResult], []),
    'mint_rune' : IDL.Func(
        [IDL.Nat64, IDL.Nat32, IDL.Text, IDL.Nat64],
        [TextResult],
        [],
      ),
    'mint_sol_nft' : IDL.Func([IDL.Text, IDL.Text], [TextResult], []),
    'send_eth_native' : IDL.Func(
        [IDL.Text, IDL.Text, IDL.Nat64],
        [TextResult],
        [],
      ),
    'send_sol_native' : IDL.Func([IDL.Text, IDL.Nat64], [TextResult], []),
    'set_marketplace' : IDL.Func([IDL.Text], [NullResult], []),
    'set_platform_fee' : IDL.Func(
        [IDL.Nat64, IDL.Nat64, IDL.Nat64, IDL.Nat64, IDL.Nat64, IDL.Nat64],
        [NullResult],
        [],
      ),
    'set_treasury' : IDL.Func([IDL.Text], [NullResult], []),
    'sign_eth_transaction' : IDL.Func(
        [IDL.Nat64, IDL.Vec(IDL.Nat8)],
        [BytesResult],
        [],
      ),
    'sign_sol_transaction' : IDL.Func(
        [IDL.Nat64, IDL.Vec(IDL.Nat8)],
        [BytesResult],
        [],
      ),
    'sweep_inscription_address' : IDL.Func(
        [IDL.Text, IDL.Vec(IDL.Nat8), IDL.Nat64],
        [InscribeResultVariant],
        [],
      ),
    'transfer_brc20_inscribe' : IDL.Func(
        [IDL.Text, IDL.Nat64, IDL.Text, IDL.Nat64],
        [InscribeResultVariant],
        [],
      ),
    'transfer_erc721_for_seller' : IDL.Func(
        [IDL.Text, IDL.Text, IDL.Text, IDL.Text],
        [TextResult],
        [],
      ),
    'transfer_ordinal_for_seller' : IDL.Func(
        [IDL.Text, IDL.Text, IDL.Text, IDL.Text],
        [TextResult],
        [],
      ),
    'transfer_sol_nft_direct' : IDL.Func(
        [IDL.Text, IDL.Text, IDL.Text],
        [TextResult],
        [],
      ),
    'transfer_token_utxos_for_seller' : IDL.Func(
        [IDL.Text, IDL.Text, IDL.Text],
        [TextResult],
        [],
      ),
    'transform_chain_fusion' : IDL.Func(
        [
          IDL.Record({
            'context' : IDL.Vec(IDL.Nat8),
            'response' : IDL.Record({
              'status' : IDL.Nat,
              'body' : IDL.Vec(IDL.Nat8),
              'headers' : IDL.Vec(
                IDL.Record({ 'value' : IDL.Text, 'name' : IDL.Text })
              ),
            }),
          }),
        ],
        [
          IDL.Record({
            'status' : IDL.Nat,
            'body' : IDL.Vec(IDL.Nat8),
            'headers' : IDL.Vec(
              IDL.Record({ 'value' : IDL.Text, 'name' : IDL.Text })
            ),
          }),
        ],
        ['query'],
      ),
    'verify_erc1155_balance' : IDL.Func(
        [IDL.Text, IDL.Text, IDL.Text, IDL.Nat64],
        [BoolResult],
        [],
      ),
    'verify_erc721_deposited' : IDL.Func(
        [IDL.Nat64, IDL.Text, IDL.Text],
        [BoolResult],
        [],
      ),
    'verify_erc721_owner' : IDL.Func(
        [IDL.Text, IDL.Text, IDL.Text],
        [BoolResult],
        [],
      ),
    'verify_sol_nft_deposited' : IDL.Func(
        [IDL.Nat64, IDL.Text],
        [BoolResult],
        [],
      ),
    'verify_sol_nft_owner' : IDL.Func([IDL.Text, IDL.Text], [BoolResult], []),
  });
};
export const init = ({ IDL }) => { return [IDL.Text, IDL.Text]; };

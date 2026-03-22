export const idlFactory = ({ IDL }) => {
  const EscrowId = IDL.Nat;
  const Result_1 = IDL.Variant({ 'ok' : EscrowId, 'err' : IDL.Text });
  const AuditEntry = IDL.Record({
    'action' : IDL.Text,
    'participant' : IDL.Principal,
    'currency' : IDL.Text,
    'timestamp' : IDL.Int,
    'escrowId' : EscrowId,
    'amount' : IDL.Nat,
  });
  const EscrowStatus = IDL.Variant({
    'Disputed' : IDL.Null,
    'Refunded' : IDL.Null,
    'Released' : IDL.Null,
    'Pending' : IDL.Null,
  });
  const Escrow = IDL.Record({
    'id' : EscrowId,
    'status' : EscrowStatus,
    'creator' : IDL.Principal,
    'royaltyBps' : IDL.Nat,
    'listingId' : IDL.Nat,
    'createdAt' : IDL.Int,
    'seller' : IDL.Principal,
    'refundedAt' : IDL.Opt(IDL.Int),
    'currency' : IDL.Text,
    'releasedAt' : IDL.Opt(IDL.Int),
    'buyer' : IDL.Principal,
    'amount' : IDL.Nat,
  });
  const Result = IDL.Variant({ 'ok' : IDL.Null, 'err' : IDL.Text });
  return IDL.Service({
    'createEscrow' : IDL.Func(
        [
          IDL.Principal,
          IDL.Principal,
          IDL.Principal,
          IDL.Nat,
          IDL.Text,
          IDL.Nat,
          IDL.Nat,
        ],
        [Result_1],
        [],
      ),
    'getAuditLog' : IDL.Func(
        [IDL.Nat, IDL.Nat],
        [IDL.Vec(AuditEntry)],
        ['query'],
      ),
    'getEscrow' : IDL.Func([EscrowId], [IDL.Opt(Escrow)], ['query']),
    'getStats' : IDL.Func(
        [],
        [
          IDL.Record({
            'pendingCount' : IDL.Nat,
            'totalVolume' : IDL.Nat,
            'escrowCount' : IDL.Nat,
          }),
        ],
        ['query'],
      ),
    'refundEscrow' : IDL.Func([EscrowId], [Result], []),
    'releaseEscrow' : IDL.Func([EscrowId], [Result], []),
    'setMarketplaceCanister' : IDL.Func([IDL.Text], [Result], []),
  });
};
export const init = ({ IDL }) => { return []; };

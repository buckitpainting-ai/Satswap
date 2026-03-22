import { useState, useEffect, useCallback } from 'react';
import { HttpAgent, Actor } from '@dfinity/agent';
import { idlFactory as wlfiIdl } from '../declarations/wlfi_ledger/index.js';

const WLFI_CANISTER_ID = 'eqvoo-rqaaa-aaaan-q44qq-cai'; // replaced post-deploy
const IC_HOST = 'https://ic0.app';

export function useWLFIToken(identity) {
  const [stats, setStats] = useState(null);
  const [loading, setLoading] = useState(true);

  const getActor = useCallback((authenticated = false) => {
    const agent = HttpAgent.createSync({
      host: IC_HOST,
      identity: authenticated && identity ? identity : undefined,
    });
    return Actor.createActor(wlfiIdl, { agent, canisterId: WLFI_CANISTER_ID });
  }, [identity]);

  const fetchStats = useCallback(async () => {
    try {
      const actor = getActor(false);
      const [totalSupply, metadata] = await Promise.all([
        actor.icrc1_total_supply(),
        actor.icrc1_metadata(),
      ]);

      // Derive burned from metadata burn_fee_rate + tx log would be ideal,
      // but for now we approximate from the missing supply vs minted
      const maxSupply = 100_000_000_000_000_000n;
      // totalSupply is current; burned = maxSupply - totalSupply (if fully minted)
      const burned = maxSupply > totalSupply ? maxSupply - totalSupply : 0n;

      setStats({ totalSupply, burned, metadata });
    } catch (e) {
      console.warn('WLFI stats fetch failed:', e.message);
      // Use placeholder if canister not yet deployed
      setStats({
        totalSupply: 100_000_000_000_000_000n,
        burned: 0n,
        metadata: [],
      });
    } finally {
      setLoading(false);
    }
  }, [getActor]);

  useEffect(() => {
    fetchStats();
    // Refresh every 30s
    const id = setInterval(fetchStats, 30_000);
    return () => clearInterval(id);
  }, [fetchStats]);

  const getBalance = useCallback(async (principal) => {
    if (!principal) return 0n;
    const { Principal } = await import('@dfinity/principal');
    const actor = getActor(false);
    return actor.icrc1_balance_of({ owner: Principal.fromText(principal), subaccount: [] });
  }, [getActor]);

  const transfer = useCallback(async (to, amount) => {
    if (!identity) throw new Error('Not connected');
    const { Principal } = await import('@dfinity/principal');
    const actor = getActor(true);
    const result = await actor.icrc1_transfer({
      to: { owner: Principal.fromText(to), subaccount: [] },
      amount: BigInt(Math.round(amount * 1e8)),
      fee: [0n],
      from_subaccount: [],
      memo: [],
      created_at_time: [],
    });
    if ('Err' in result) throw new Error(JSON.stringify(result.Err));
    return result.Ok;
  }, [identity, getActor]);

  const approve = useCallback(async (spenderPrincipal, amount) => {
    if (!identity) throw new Error('Not connected');
    const { Principal } = await import('@dfinity/principal');
    const actor = getActor(true);
    const result = await actor.icrc2_approve({
      spender: { owner: Principal.fromText(spenderPrincipal), subaccount: [] },
      amount: BigInt(Math.round(amount * 1e8)),
      expected_allowance: [],
      expires_at: [],
      fee: [0n],
      from_subaccount: [],
      memo: [],
      created_at_time: [],
    });
    if ('Err' in result) throw new Error(JSON.stringify(result.Err));
    return result.Ok;
  }, [identity, getActor]);

  return { stats, loading, fetchStats, getBalance, transfer, approve };
}

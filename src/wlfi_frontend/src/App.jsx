import React, { useState, useEffect, useCallback } from 'react';
import Header from './components/Header.jsx';
import Hero from './components/Hero.jsx';
import TokenStats from './components/TokenStats.jsx';
import SwapInterface from './components/SwapInterface.jsx';
import UserWallet from './components/UserWallet.jsx';
import Tokenomics from './components/Tokenomics.jsx';
import About from './components/About.jsx';
import Footer from './components/Footer.jsx';
import { useWLFIToken } from './hooks/useWLFIToken.js';
import { useIcpBalance } from './hooks/useIcpBalance.js';
import { AuthClient } from '@dfinity/auth-client';

export default function App() {
  const [authClient, setAuthClient] = useState(null);
  const [identity, setIdentity] = useState(null);
  const [principal, setPrincipal] = useState(null);
  const [connecting, setConnecting] = useState(false);
  const [sessionFlushed, setSessionFlushed] = useState(false);

  const [fundToken, setFundToken] = useState(null);
  const [fundAmount, setFundAmount] = useState('');
  const [wlfiBalance, setWlfiBalance] = useState(0n);
  const [wlfiBalLoading, setWlfiBalLoading] = useState(false);

  const { stats, loading: statsLoading, getBalance, transfer: sendWlfi } = useWLFIToken(identity);
  const { icpBalance, accountId, loading: icpLoading, refetch: refetchIcp, sendIcp } = useIcpBalance(principal, identity);

  useEffect(() => {
    const SESSION_VER = 'agent-3.4.3';
    AuthClient.create().then(async client => {
      if (localStorage.getItem('dfx_session_ver') !== SESSION_VER) {
        await client.logout();
        localStorage.setItem('dfx_session_ver', SESSION_VER);
        setSessionFlushed(true);
      }
      setAuthClient(client);
      if (client.isAuthenticated()) {
        const id = client.getIdentity();
        setIdentity(id);
        setPrincipal(id.getPrincipal().toText());
      }
    });
  }, []);

  const refreshWlfiBalance = useCallback(async (p) => {
    if (!p) return;
    setWlfiBalLoading(true);
    try {
      const bal = await getBalance(p);
      setWlfiBalance(bal);
    } catch (_) {}
    finally { setWlfiBalLoading(false); }
  }, [getBalance]);

  const refreshAll = useCallback(() => {
    refetchIcp();
    if (principal) refreshWlfiBalance(principal);
  }, [refetchIcp, principal, refreshWlfiBalance]);

  // Refresh WLFI balance when principal changes
  useEffect(() => {
    if (principal) refreshWlfiBalance(principal);
  }, [principal, refreshWlfiBalance]);

  const connectWallet = async () => {
    if (!authClient) return;
    setConnecting(true);
    try {
      await authClient.login({
        identityProvider: 'https://identity.ic0.app',
        onSuccess: () => {
          const id = authClient.getIdentity();
          setIdentity(id);
          setPrincipal(id.getPrincipal().toText());
          setSessionFlushed(false);
        },
        onError: (err) => console.error('Login error:', err),
      });
    } finally {
      setConnecting(false);
    }
  };

  const disconnectWallet = async () => {
    if (!authClient) return;
    await authClient.logout();
    setIdentity(null);
    setPrincipal(null);
  };

  return (
    <>
      <Header
        principal={principal}
        connecting={connecting}
        onConnect={connectWallet}
        onDisconnect={disconnectWallet}
      />

      <main>
        <Hero stats={stats} statsLoading={statsLoading} />

        <section id="stats" className="section">
          <div className="container">
            <TokenStats stats={stats} loading={statsLoading} />
          </div>
        </section>

        <section id="wallet" className="section">
          <div className="container">
            <UserWallet
              principal={principal}
              sessionFlushed={sessionFlushed}
              icpBalance={icpBalance}
              icpLoading={icpLoading}
              wlfiBalance={wlfiBalance}
              wlfiLoading={wlfiBalLoading}
              accountId={accountId}
              onRefresh={refreshAll}
              onConnect={connectWallet}
              onSendIcp={sendIcp}
              onSendWlfi={sendWlfi}
              onFundZenswap={(token) => {
                setFundToken(token);
                setFundAmount('');
                document.getElementById('swap')?.scrollIntoView({ behavior: 'smooth' });
              }}
            />
          </div>
        </section>

        <section id="swap" className="section" style={{ background: 'var(--bg2)' }}>
          <div className="container">
            <SwapInterface
              identity={identity}
              principal={principal}
              onConnect={connectWallet}
              fundToken={fundToken}
              fundAmount={fundAmount}
              onFundConsumed={() => { setFundToken(null); setFundAmount(''); }}
              onZenswapBalanceChange={refreshAll}
            />
          </div>
        </section>

        <section id="tokenomics" className="section">
          <div className="container">
            <Tokenomics stats={stats} />
          </div>
        </section>

        <section id="about" className="section" style={{ background: 'var(--bg2)' }}>
          <div className="container">
            <About />
          </div>
        </section>
      </main>

      <Footer />
    </>
  );
}

import React from 'react';
import { BrowserRouter, Routes, Route, Navigate } from 'react-router-dom';
import { AuthProvider, useAuth } from './context/AuthContext.jsx';
import Navbar from './components/Navbar';
import WalletModal from './components/WalletModal.jsx';
import Home from './pages/Home';
import CreateVideo from './pages/CreateVideo';
import JobStatus from './pages/JobStatus';
import WalletPage from './pages/WalletPage';

function AppInner() {
  const { showModal } = useAuth();
  return (
    <BrowserRouter>
      <Navbar />
      <main style={{ flex: 1 }}>
        <Routes>
          <Route path="/"            element={<Home />} />
          <Route path="/create"      element={<CreateVideo />} />
          <Route path="/job/:jobId"  element={<JobStatus />} />
          <Route path="/wallet"      element={<WalletPage />} />
          <Route path="*"            element={<Navigate to="/" replace />} />
        </Routes>
      </main>
      <footer style={{
        textAlign: 'center',
        padding: '24px 20px',
        color: 'var(--text-muted)',
        fontSize: '13px',
        borderTop: '1px solid var(--border)',
      }}>
        Polyglot AI Tweeting · Powered by{' '}
        <a href="https://polyglot.fi" target="_blank" rel="noopener noreferrer">
          Polyglot.fi
        </a>{' '}
        on the Internet Computer ·{' '}
        <a href="https://twitter.com/PolyglotAITweet" target="_blank" rel="noopener noreferrer">
          @PolyglotAITweet
        </a>
      </footer>
      {showModal && <WalletModal />}
    </BrowserRouter>
  );
}

export default function App() {
  return (
    <AuthProvider>
      <AppInner />
    </AuthProvider>
  );
}

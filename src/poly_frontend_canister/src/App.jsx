import React from 'react';
import { Routes, Route } from 'react-router-dom';
import { Box, Container } from '@mui/material';
import Navbar from './components/Navbar';
import Dashboard from './pages/Dashboard';
import CrossChainLiquidityDashboard from './components/CrossChainLiquidityDashboard';
import AnomalyVisualization from './pages/AnomalyVisualization';
import CCDashboard from './pages/CCDashboard';
import MarketplacePage from './pages/Marketplace';
import MyNFTsPage from './pages/MyNFTs';

function App() {
  return (
    <Box sx={{ display: 'flex', flexDirection: 'column', minHeight: '100vh' }}>
      <Navbar />
      <Container component="main" sx={{ flexGrow: 1, py: 3 }}>
        <Routes>
          <Route path="/" element={<Dashboard />} />
          <Route path="/liquidity" element={<CrossChainLiquidityDashboard />} />
          <Route path="/anomalies" element={<AnomalyVisualization />} />
          <Route path="/cc" element={<CCDashboard />} />
          <Route path="/cc/marketplace" element={<MarketplacePage />} />
          <Route path="/cc/my-nfts" element={<MyNFTsPage />} />
        </Routes>
      </Container>
    </Box>
  );
}

export default App;

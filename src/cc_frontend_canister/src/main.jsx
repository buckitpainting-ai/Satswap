import React from 'react';
import ReactDOM from 'react-dom/client';
import { BrowserRouter, Routes, Route } from 'react-router-dom';
import { ThemeProvider, CssBaseline } from '@mui/material';
import theme from './theme';
import { WalletProvider } from './hooks/useWallet';
import AppShell from './layout/AppShell';
import Landing from './pages/Landing';
import Explore from './pages/Explore';
import Drops from './pages/Drops';
import CollectionDetail from './pages/CollectionDetail';
import MyNFTs from './pages/MyNFTs';
import Create from './pages/Create';
import Fractionalize from './pages/Fractionalize';
import Wallet from './pages/Wallet';
import Collections from './pages/Collections';
import FairLaunch from './pages/FairLaunch';
import Inscribe     from './pages/Inscribe';
import Archaeology  from './pages/Archaeology';
import ListingDetail from './pages/ListingDetail';
import NotFound from './pages/NotFound';

ReactDOM.createRoot(document.getElementById('root')).render(
  <React.StrictMode>
    <ThemeProvider theme={theme}>
      <CssBaseline />
      <WalletProvider>
        <BrowserRouter>
          <AppShell>
            <Routes>
              <Route path="/"                  element={<Landing />} />
              <Route path="/explore"           element={<Explore />} />
              <Route path="/drops"             element={<Drops />} />
              <Route path="/collections/:id"   element={<CollectionDetail />} />
              <Route path="/my-nfts"           element={<MyNFTs />} />
              <Route path="/create"            element={<Create />} />
              <Route path="/fractionalize"     element={<Fractionalize />} />
              <Route path="/wallet"            element={<Wallet />} />
              <Route path="/collections"       element={<Collections />} />
              <Route path="/fairlaunch"         element={<FairLaunch />} />
              <Route path="/inscribe"           element={<Inscribe />} />
              <Route path="/archaeology"        element={<Archaeology />} />
              <Route path="/listing/:id"        element={<ListingDetail />} />
              <Route path="*"                  element={<NotFound />} />
            </Routes>
          </AppShell>
        </BrowserRouter>
      </WalletProvider>
    </ThemeProvider>
  </React.StrictMode>
);

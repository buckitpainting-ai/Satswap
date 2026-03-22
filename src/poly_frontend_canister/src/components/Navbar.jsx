import React from 'react';
import { Link as RouterLink } from 'react-router-dom';
import {
  AppBar,
  Toolbar,
  Typography,
  Button,
  Box,
  Container,
  useTheme,
  useMediaQuery
} from '@mui/material';
import {
  Dashboard as DashboardIcon,
  AccountBalance as TokenIcon,
  BarChart as AnalyticsIcon,
  Settings as SettingsIcon,
  Security as SecurityIcon,
  Storefront as MarketplaceIcon,
  AccountBox as MyNFTsIcon,
  AutoAwesome as CCIcon,
} from '@mui/icons-material';

/**
 * Navigation bar component for the application
 */
const Navbar = () => {
  const theme = useTheme();
  const isMobile = useMediaQuery(theme.breakpoints.down('md'));

  const navItems = [
    { name: 'Dashboard', path: '/', icon: <DashboardIcon /> },
    { name: 'Liquidity', path: '/liquidity', icon: <TokenIcon /> },
    { name: 'Anomalies', path: '/anomalies', icon: <SecurityIcon /> },
    { name: 'CC Overview', path: '/cc', icon: <CCIcon /> },
    { name: 'Marketplace', path: '/cc/marketplace', icon: <MarketplaceIcon /> },
    { name: 'My NFTs', path: '/cc/my-nfts', icon: <MyNFTsIcon /> },
  ];

  return (
    <AppBar position="static" elevation={1} color="default">
      <Container maxWidth="xl">
        <Toolbar disableGutters>
          {/* Logo */}
          <Typography
            variant="h6"
            component={RouterLink}
            to="/"
            sx={{
              mr: 2,
              fontWeight: 700,
              color: 'primary.main',
              textDecoration: 'none',
              display: 'flex',
              alignItems: 'center'
            }}
          >
            Polyglot.fi
          </Typography>

          {/* Navigation Items */}
          <Box sx={{ flexGrow: 1, display: 'flex', justifyContent: isMobile ? 'flex-end' : 'center' }}>
            {!isMobile && navItems.map((item) => (
              <Button
                key={item.name}
                component={RouterLink}
                to={item.path}
                sx={{
                  mx: 1,
                  color: 'text.primary',
                  display: 'flex',
                  alignItems: 'center',
                  textTransform: 'none'
                }}
                startIcon={item.icon}
              >
                {item.name}
              </Button>
            ))}
          </Box>

          {/* Right-side items */}
          <Box sx={{ flexGrow: 0 }}>
            <Button 
              variant="contained" 
              color="primary"
              size="small"
              sx={{ ml: 1 }}
            >
              Connect
            </Button>
          </Box>
        </Toolbar>
      </Container>
    </AppBar>
  );
};

export default Navbar;

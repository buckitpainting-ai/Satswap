import React from 'react';
import { Link as RouterLink } from 'react-router-dom';
import {
  Box,
  Typography,
  Grid,
  Card,
  CardContent,
  CardActions,
  Button,
  Paper
} from '@mui/material';
import {
  AccountBalance as TokenIcon,
  BarChart as AnalyticsIcon,
  Security as SecurityIcon,
  SwapHoriz as BridgeIcon,
  TrendingUp as TrendingIcon
} from '@mui/icons-material';

/**
 * Main dashboard page component
 */
const Dashboard = () => {
  // Sample feature cards
  const features = [
    {
      title: 'Cross-Chain Liquidity Monitoring',
      description: 'Monitor and analyze liquidity across multiple blockchains and bridges',
      icon: <TokenIcon fontSize="large" color="primary" />,
      path: '/liquidity',
      buttonText: 'View Dashboard'
    },
    {
      title: 'Bridge Performance Analytics',
      description: 'Track and optimize cross-chain bridge performance metrics',
      icon: <BridgeIcon fontSize="large" color="secondary" />,
      path: '/bridges',
      buttonText: 'Analyze Bridges'
    },
    {
      title: 'Fee Optimization',
      description: 'AI-powered optimization of cross-chain transaction fees',
      icon: <TrendingIcon fontSize="large" color="success" />,
      path: '/fees',
      buttonText: 'Optimize Fees'
    },
    {
      title: 'Security Monitoring',
      description: 'Real-time monitoring of security threats across chains',
      icon: <SecurityIcon fontSize="large" color="error" />,
      path: '/security',
      buttonText: 'View Security'
    },
    {
      title: 'Advanced Analytics',
      description: 'Deep insights into cross-chain market activity and trends',
      icon: <AnalyticsIcon fontSize="large" color="info" />,
      path: '/analytics',
      buttonText: 'View Analytics'
    }
  ];

  return (
    <Box>
      {/* Hero Section */}
      <Paper 
        elevation={2}
        sx={{ 
          p: 4, 
          mb: 4, 
          borderRadius: 2,
          background: 'linear-gradient(to right, #3f51b5, #2196f3)',
          color: 'white'
        }}
      >
        <Typography variant="h3" component="h1" gutterBottom>
          Polyglot.fi AI Dashboard
        </Typography>
        <Typography variant="h6" paragraph>
          Advanced AI-powered monitoring and optimization for cross-chain applications
        </Typography>
        <Button 
          variant="contained" 
          component={RouterLink}
          to="/liquidity"
          sx={{ 
            backgroundColor: 'white', 
            color: 'primary.main',
            '&:hover': {
              backgroundColor: '#f5f5f5',
            }
          }}
        >
          Explore Cross-Chain Liquidity
        </Button>
      </Paper>
      
      {/* Features Grid */}
      <Grid container spacing={3}>
        {features.map((feature, index) => (
          <Grid item xs={12} md={6} lg={4} key={index}>
            <Card sx={{ height: '100%', display: 'flex', flexDirection: 'column' }}>
              <CardContent sx={{ flexGrow: 1 }}>
                <Box sx={{ display: 'flex', justifyContent: 'center', mb: 2 }}>
                  {feature.icon}
                </Box>
                <Typography variant="h5" component="h2" align="center" gutterBottom>
                  {feature.title}
                </Typography>
                <Typography variant="body1" color="text.secondary" align="center">
                  {feature.description}
                </Typography>
              </CardContent>
              <CardActions sx={{ justifyContent: 'center', pb: 2 }}>
                <Button 
                  variant="outlined" 
                  color="primary"
                  component={RouterLink}
                  to={feature.path}
                >
                  {feature.buttonText}
                </Button>
              </CardActions>
            </Card>
          </Grid>
        ))}
      </Grid>
    </Box>
  );
};

export default Dashboard;

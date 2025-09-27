import React, { useState, useEffect } from 'react';
import {
  Box,
  Container,
  Grid,
  Typography,
  Card,
  CardContent,
  Tabs,
  Tab,
  Table,
  TableBody,
  TableCell,
  TableContainer,
  TableHead,
  TableRow,
  Paper,
  Chip,
  CircularProgress,
  Alert,
  AlertTitle,
  Divider,
  List,
  ListItem,
  ListItemIcon,
  ListItemText
} from '@mui/material';
import {
  BarChart,
  Bar,
  XAxis,
  YAxis,
  Tooltip,
  Legend,
  ResponsiveContainer,
  PieChart,
  Pie,
  Cell,
  Treemap
} from 'recharts';
import { 
  Dashboard as DashboardIcon,
  AttachMoney,
  TrendingUp,
  Warning,
  SwapHoriz,
  BubbleChart,
  Link as LinkIcon,
  LocalFireDepartment
} from '@mui/icons-material';

import { formatAmount, formatPercentage } from '../utils/formatters';
import NetworkGraph from '../components/NetworkGraph';
import { useDashboardData, useTokenLiquidity, useBridgeLiquidity } from '../hooks/liquidityHooks';
import LoadingSpinner from '../components/LoadingSpinner';
import ErrorMessage from '../components/ErrorMessage';

const COLORS = ['#0088FE', '#00C49F', '#FFBB28', '#FF8042', '#8884d8', '#82ca9d', '#ffc658', '#FF6B6B', '#4ECDC4', '#556270'];

function CrossChainLiquidityDashboard() {
  const [tabValue, setTabValue] = useState(0);
  const [selectedToken, setSelectedToken] = useState('USDC');
  const [selectedSourceChain, setSelectedSourceChain] = useState('ETH');
  const [selectedDestChain, setSelectedDestChain] = useState('SOL');
  
  // Fetch dashboard data
  const { data: dashboardData, isLoading: isDashboardLoading, error: dashboardError } = useDashboardData();
  
  // Fetch selected token data
  const { data: tokenData, isLoading: isTokenLoading, error: tokenError } = useTokenLiquidity(selectedToken);
  
  // Fetch selected bridge data
  const { data: bridgeData, isLoading: isBridgeLoading, error: bridgeError } = 
    useBridgeLiquidity(selectedSourceChain, selectedDestChain);

  const handleTabChange = (event, newValue) => {
    setTabValue(newValue);
  };

  if (isDashboardLoading) {
    return <LoadingSpinner message="Loading liquidity dashboard..." />;
  }

  if (dashboardError) {
    return <ErrorMessage error={dashboardError} />;
  }

  return (
    <Container maxWidth="xl">
      <Box mb={4}>
        <Typography variant="h4" gutterBottom>
          Cross-Chain Liquidity Monitoring
        </Typography>
        <Typography variant="body1" color="textSecondary">
          Monitor liquidity across multiple blockchains, bridges, and pools in real-time
        </Typography>
      </Box>

      <Tabs
        value={tabValue}
        onChange={handleTabChange}
        indicatorColor="primary"
        textColor="primary"
        variant="scrollable"
        scrollButtons="auto"
      >
        <Tab icon={<DashboardIcon />} label="Overview" />
        <Tab icon={<AttachMoney />} label="Tokens" />
        <Tab icon={<SwapHoriz />} label="Bridges" />
        <Tab icon={<BubbleChart />} label="Liquidity Pools" />
        <Tab icon={<Warning />} label="Alerts" />
      </Tabs>
      
      <Box mt={3}>
        {/* Overview Tab */}
        {tabValue === 0 && (
          <Grid container spacing={3}>
            {/* Total TVL Card */}
            <Grid item xs={12} md={4}>
              <Card>
                <CardContent>
                  <Typography variant="h6" component="h2" gutterBottom>
                    Total Value Locked
                  </Typography>
                  <Typography variant="h3">
                    ${formatAmount(dashboardData.totalTvl)}
                  </Typography>
                  <Typography variant="body2" color="textSecondary">
                    Across {dashboardData.chainTvl.length} blockchains
                  </Typography>
                </CardContent>
              </Card>
            </Grid>

            {/* Top Token Card */}
            <Grid item xs={12} md={4}>
              <Card>
                <CardContent>
                  <Typography variant="h6" component="h2" gutterBottom>
                    Top Token by Liquidity
                  </Typography>
                  <Typography variant="h3">
                    {dashboardData.topTokens[0].tokenSymbol}
                  </Typography>
                  <Typography variant="body2" color="textSecondary">
                    ${formatAmount(dashboardData.topTokens[0].totalValueLocked)} TVL
                  </Typography>
                </CardContent>
              </Card>
            </Grid>

            {/* Alert Summary Card */}
            <Grid item xs={12} md={4}>
              <Card>
                <CardContent>
                  <Typography variant="h6" component="h2" gutterBottom>
                    Active Alerts
                  </Typography>
                  <Typography variant="h3">
                    {dashboardData.alerts.length}
                  </Typography>
                  <Typography variant="body2" color="textSecondary">
                    {dashboardData.alerts.filter(alert => alert.severity === "High").length} high severity
                  </Typography>
                </CardContent>
              </Card>
            </Grid>

            {/* TVL by Chain Chart */}
            <Grid item xs={12} md={6}>
              <Card>
                <CardContent>
                  <Typography variant="h6" component="h2" gutterBottom>
                    TVL by Chain
                  </Typography>
                  <Box height={300}>
                    <ResponsiveContainer width="100%" height="100%">
                      <BarChart
                        data={dashboardData.chainTvl.map(item => ({
                          chain: item.chainId,
                          tvl: item.tvl / 1000000 // Convert to millions for better display
                        }))}
                        margin={{ top: 20, right: 30, left: 20, bottom: 50 }}
                      >
                        <XAxis dataKey="chain" angle={-45} textAnchor="end" />
                        <YAxis label={{ value: 'TVL (millions $)', angle: -90, position: 'insideLeft' }} />
                        <Tooltip formatter={(value) => ['$' + formatAmount(value * 1000000), 'TVL']} />
                        <Bar dataKey="tvl" fill="#8884d8" name="TVL (millions $)" />
                      </BarChart>
                    </ResponsiveContainer>
                  </Box>
                </CardContent>
              </Card>
            </Grid>

            {/* Liquidity Distribution Pie Chart */}
            <Grid item xs={12} md={6}>
              <Card>
                <CardContent>
                  <Typography variant="h6" component="h2" gutterBottom>
                    Cross-Chain Token Distribution
                  </Typography>
                  <Box height={300} display="flex" justifyContent="center" alignItems="center">
                    <ResponsiveContainer width="100%" height="100%">
                      <PieChart>
                        <Pie
                          data={dashboardData.topTokens.map((token, index) => ({
                            name: token.tokenSymbol,
                            value: token.totalValueLocked
                          }))}
                          cx="50%"
                          cy="50%"
                          labelLine={false}
                          outerRadius={100}
                          fill="#8884d8"
                          dataKey="value"
                          nameKey="name"
                          label={({ name, percent }) => `${name} ${(percent * 100).toFixed(0)}%`}
                        >
                          {dashboardData.topTokens.map((entry, index) => (
                            <Cell key={`cell-${index}`} fill={COLORS[index % COLORS.length]} />
                          ))}
                        </Pie>
                        <Tooltip formatter={(value) => ['$' + formatAmount(value), 'TVL']} />
                        <Legend />
                      </PieChart>
                    </ResponsiveContainer>
                  </Box>
                </CardContent>
              </Card>
            </Grid>

            {/* Recent Alerts */}
            <Grid item xs={12}>
              <Card>
                <CardContent>
                  <Typography variant="h6" component="h2" gutterBottom>
                    Recent Alerts
                  </Typography>
                  {dashboardData.alerts.length > 0 ? (
                    <Box>
                      {dashboardData.alerts.map((alert, index) => (
                        <Alert 
                          key={index}
                          severity={alert.severity.toLowerCase() === 'high' ? 'error' : 
                                  alert.severity.toLowerCase() === 'medium' ? 'warning' :
                                  alert.severity.toLowerCase() === 'low' ? 'info' : 'info'}
                          sx={{ mb: 2 }}
                        >
                          <AlertTitle>{alert.alertType}</AlertTitle>
                          {alert.description}
                          {alert.chainId && <div><strong>Chain:</strong> {alert.chainId}</div>}
                          {alert.tokenId && <div><strong>Token:</strong> {alert.tokenId}</div>}
                        </Alert>
                      ))}
                    </Box>
                  ) : (
                    <Typography variant="body1">No alerts at this time.</Typography>
                  )}
                </CardContent>
              </Card>
            </Grid>
          </Grid>
        )}

        {/* Tokens Tab */}
        {tabValue === 1 && (
          <Grid container spacing={3}>
            {/* Token Selection */}
            <Grid item xs={12}>
              <Card>
                <CardContent>
                  <Typography variant="h6" component="h2" gutterBottom>
                    Select Token
                  </Typography>
                  <Box display="flex" gap={1}>
                    {dashboardData.topTokens.map(token => (
                      <Chip
                        key={token.tokenSymbol}
                        label={token.tokenSymbol}
                        clickable
                        color={selectedToken === token.tokenSymbol ? "primary" : "default"}
                        onClick={() => setSelectedToken(token.tokenSymbol)}
                      />
                    ))}
                  </Box>
                </CardContent>
              </Card>
            </Grid>

            {/* Token Details */}
            {isTokenLoading ? (
              <Grid item xs={12}>
                <CircularProgress />
              </Grid>
            ) : tokenError ? (
              <Grid item xs={12}>
                <Alert severity="error">{tokenError.message}</Alert>
              </Grid>
            ) : (
              <>
                <Grid item xs={12} md={6}>
                  <Card>
                    <CardContent>
                      <Typography variant="h6" component="h2" gutterBottom>
                        {selectedToken} Overview
                      </Typography>
                      <List>
                        <ListItem>
                          <ListItemIcon>
                            <AttachMoney />
                          </ListItemIcon>
                          <ListItemText 
                            primary="Total Value Locked" 
                            secondary={`$${formatAmount(tokenData.totalValueLocked)}`} 
                          />
                        </ListItem>
                        <ListItem>
                          <ListItemIcon>
                            <BubbleChart />
                          </ListItemIcon>
                          <ListItemText 
                            primary="Chain Distribution" 
                            secondary={`${tokenData.chainLiquidity.length} chains`} 
                          />
                        </ListItem>
                        <ListItem>
                          <ListItemIcon>
                            <SwapHoriz />
                          </ListItemIcon>
                          <ListItemText 
                            primary="Bridge Connections" 
                            secondary={`${tokenData.bridgeConnections.length} bridges`} 
                          />
                        </ListItem>
                      </List>
                    </CardContent>
                  </Card>
                </Grid>

                <Grid item xs={12} md={6}>
                  <Card>
                    <CardContent>
                      <Typography variant="h6" component="h2" gutterBottom>
                        Chain Distribution
                      </Typography>
                      <Box height={300}>
                        <ResponsiveContainer width="100%" height="100%">
                          <PieChart>
                            <Pie
                              data={tokenData.chainLiquidity.map((chain, index) => ({
                                name: chain.chainId,
                                value: chain.liquidityUsd
                              }))}
                              cx="50%"
                              cy="50%"
                              labelLine={false}
                              outerRadius={100}
                              fill="#8884d8"
                              dataKey="value"
                              nameKey="name"
                              label={({ name, percent }) => `${name} ${(percent * 100).toFixed(0)}%`}
                            >
                              {tokenData.chainLiquidity.map((entry, index) => (
                                <Cell key={`cell-${index}`} fill={COLORS[index % COLORS.length]} />
                              ))}
                            </Pie>
                            <Tooltip formatter={(value) => ['$' + formatAmount(value), 'TVL']} />
                            <Legend />
                          </PieChart>
                        </ResponsiveContainer>
                      </Box>
                    </CardContent>
                  </Card>
                </Grid>

                <Grid item xs={12}>
                  <Card>
                    <CardContent>
                      <Typography variant="h6" component="h2" gutterBottom>
                        {selectedToken} Liquidity by Chain
                      </Typography>
                      <TableContainer component={Paper}>
                        <Table>
                          <TableHead>
                            <TableRow>
                              <TableCell>Chain</TableCell>
                              <TableCell>Token Address</TableCell>
                              <TableCell align="right">Liquidity (USD)</TableCell>
                              <TableCell align="right">24h Volume</TableCell>
                              <TableCell align="right">Price (USD)</TableCell>
                              <TableCell align="right">Market Share</TableCell>
                            </TableRow>
                          </TableHead>
                          <TableBody>
                            {tokenData.chainLiquidity.map((chain) => (
                              <TableRow key={chain.chainId}>
                                <TableCell>{chain.chainId}</TableCell>
                                <TableCell>
                                  <Box sx={{ 
                                    maxWidth: 150, 
                                    overflow: 'hidden', 
                                    textOverflow: 'ellipsis' 
                                  }}>
                                    {chain.tokenAddress}
                                  </Box>
                                </TableCell>
                                <TableCell align="right">${formatAmount(chain.liquidityUsd)}</TableCell>
                                <TableCell align="right">${formatAmount(chain.volume24h)}</TableCell>
                                <TableCell align="right">${formatAmount(chain.priceUsd)}</TableCell>
                                <TableCell align="right">{formatPercentage(chain.marketShare * 100)}%</TableCell>
                              </TableRow>
                            ))}
                          </TableBody>
                        </Table>
                      </TableContainer>
                    </CardContent>
                  </Card>
                </Grid>

                <Grid item xs={12}>
                  <Card>
                    <CardContent>
                      <Typography variant="h6" component="h2" gutterBottom>
                        {selectedToken} Bridge Connections
                      </Typography>
                      <TableContainer component={Paper}>
                        <Table>
                          <TableHead>
                            <TableRow>
                              <TableCell>Source Chain</TableCell>
                              <TableCell>Destination Chain</TableCell>
                              <TableCell>Bridge Protocol</TableCell>
                              <TableCell align="right">Daily Volume</TableCell>
                              <TableCell align="right">Utilization Rate</TableCell>
                            </TableRow>
                          </TableHead>
                          <TableBody>
                            {tokenData.bridgeConnections.map((bridge, index) => (
                              <TableRow key={index}>
                                <TableCell>{bridge.sourceChain}</TableCell>
                                <TableCell>{bridge.destChain}</TableCell>
                                <TableCell>{bridge.bridgeProtocol}</TableCell>
                                <TableCell align="right">${formatAmount(bridge.volumeDaily)}</TableCell>
                                <TableCell align="right">{formatPercentage(bridge.utilizationRate * 100)}%</TableCell>
                              </TableRow>
                            ))}
                          </TableBody>
                        </Table>
                      </TableContainer>
                    </CardContent>
                  </Card>
                </Grid>
              </>
            )}
          </Grid>
        )}

        {/* Bridges Tab */}
        {tabValue === 2 && (
          <Grid container spacing={3}>
            {/* Bridge Selection */}
            <Grid item xs={12}>
              <Card>
                <CardContent>
                  <Typography variant="h6" component="h2" gutterBottom>
                    Select Bridge Route
                  </Typography>
                  <Box display="flex" flexDirection="column" gap={2}>
                    <Box display="flex" gap={1} alignItems="center">
                      <Typography variant="body1">Source Chain:</Typography>
                      {['ETH', 'BSC', 'AVAX', 'MATIC', 'SOL', 'ICP', 'BTC'].map(chain => (
                        <Chip
                          key={chain}
                          label={chain}
                          clickable
                          color={selectedSourceChain === chain ? "primary" : "default"}
                          onClick={() => setSelectedSourceChain(chain)}
                        />
                      ))}
                    </Box>
                    <Box display="flex" gap={1} alignItems="center">
                      <Typography variant="body1">Destination Chain:</Typography>
                      {['ETH', 'BSC', 'AVAX', 'MATIC', 'SOL', 'ICP', 'BTC'].map(chain => (
                        <Chip
                          key={chain}
                          label={chain}
                          clickable
                          color={selectedDestChain === chain ? "primary" : "default"}
                          onClick={() => setSelectedDestChain(chain)}
                        />
                      ))}
                    </Box>
                  </Box>
                </CardContent>
              </Card>
            </Grid>

            {/* Bridge Details */}
            {isBridgeLoading ? (
              <Grid item xs={12}>
                <CircularProgress />
              </Grid>
            ) : bridgeError ? (
              <Grid item xs={12}>
                <Alert severity="error">{bridgeError.message}</Alert>
              </Grid>
            ) : bridgeData.bridges.length === 0 ? (
              <Grid item xs={12}>
                <Alert severity="info">No bridges found for this route.</Alert>
              </Grid>
            ) : (
              <>
                {bridgeData.bridges.map((bridge, index) => (
                  <Grid item xs={12} key={index}>
                    <Card>
                      <CardContent>
                        <Typography variant="h6" component="h2" gutterBottom>
                          {bridge.bridgeName}: {bridge.sourceChain} → {bridge.destinationChain}
                        </Typography>
                        
                        <Grid container spacing={2}>
                          <Grid item xs={12} md={6}>
                            <List>
                              <ListItem>
                                <ListItemIcon>
                                  <AttachMoney />
                                </ListItemIcon>
                                <ListItemText 
                                  primary="Total Value Locked" 
                                  secondary={`$${formatAmount(bridge.totalValueLocked)}`} 
                                />
                              </ListItem>
                              <ListItem>
                                <ListItemIcon>
                                  <SwapHoriz />
                                </ListItemIcon>
                                <ListItemText 
                                  primary="Token" 
                                  secondary={bridge.tokenSymbol} 
                                />
                              </ListItem>
                              <ListItem>
                                <ListItemIcon>
                                  <LocalFireDepartment />
                                </ListItemIcon>
                                <ListItemText 
                                  primary="Health Score" 
                                  secondary={`${formatPercentage(bridge.healthScore * 100)}%`} 
                                />
                              </ListItem>
                              <ListItem>
                                <ListItemIcon>
                                  <TrendingUp />
                                </ListItemIcon>
                                <ListItemText 
                                  primary="Status" 
                                  secondary={bridge.status} 
                                />
                              </ListItem>
                            </List>
                          </Grid>
                          
                          <Grid item xs={12} md={6}>
                            <List>
                              <ListItem>
                                <ListItemIcon>
                                  <AttachMoney />
                                </ListItemIcon>
                                <ListItemText 
                                  primary="Source Chain Locked" 
                                  secondary={`$${formatAmount(bridge.sourceChainLocked)}`} 
                                />
                              </ListItem>
                              <ListItem>
                                <ListItemIcon>
                                  <AttachMoney />
                                </ListItemIcon>
                                <ListItemText 
                                  primary="Destination Chain Locked" 
                                  secondary={`$${formatAmount(bridge.destChainLocked)}`} 
                                />
                              </ListItem>
                              <ListItem>
                                <ListItemIcon>
                                  <TrendingUp />
                                </ListItemIcon>
                                <ListItemText 
                                  primary="24h Utilization" 
                                  secondary={`${formatPercentage(bridge.utilization24h * 100)}%`} 
                                />
                              </ListItem>
                              <ListItem>
                                <ListItemIcon>
                                  <AttachMoney />
                                </ListItemIcon>
                                <ListItemText 
                                  primary="Average Fee" 
                                  secondary={`$${formatAmount(bridge.averageFee)}`} 
                                />
                              </ListItem>
                            </List>
                          </Grid>
                        </Grid>
                        
                        <Divider sx={{ my: 2 }} />
                        
                        <Grid container spacing={2}>
                          <Grid item xs={12} md={6}>
                            <Typography variant="subtitle1">Performance Metrics</Typography>
                            <List dense>
                              <ListItem>
                                <ListItemText 
                                  primary="Average Transfer Time" 
                                  secondary={`${bridge.averageTransferTime} seconds`} 
                                />
                              </ListItem>
                              <ListItem>
                                <ListItemText 
                                  primary="Success Rate" 
                                  secondary={`${formatPercentage(bridge.successRate * 100)}%`} 
                                />
                              </ListItem>
                              <ListItem>
                                <ListItemText 
                                  primary="24h Volume" 
                                  secondary={`$${formatAmount(bridge.volumeBridged24h)}`} 
                                />
                              </ListItem>
                            </List>
                          </Grid>
                        </Grid>
                      </CardContent>
                    </Card>
                  </Grid>
                ))}
              </>
            )}
          </Grid>
        )}

        {/* Liquidity Pools Tab */}
        {tabValue === 3 && (
          <Grid container spacing={3}>
            <Grid item xs={12}>
              <Alert severity="info">
                Select a token in the Tokens tab to view related liquidity pools.
              </Alert>
            </Grid>
          </Grid>
        )}

        {/* Alerts Tab */}
        {tabValue === 4 && (
          <Grid container spacing={3}>
            <Grid item xs={12}>
              <Card>
                <CardContent>
                  <Typography variant="h6" component="h2" gutterBottom>
                    Liquidity Monitoring Alerts
                  </Typography>
                  {dashboardData.alerts.length > 0 ? (
                    dashboardData.alerts.map((alert, index) => (
                      <Alert 
                        key={index}
                        severity={alert.severity.toLowerCase() === 'high' ? 'error' : 
                                alert.severity.toLowerCase() === 'medium' ? 'warning' :
                                alert.severity.toLowerCase() === 'low' ? 'info' : 'info'}
                        sx={{ mb: 2 }}
                      >
                        <AlertTitle>
                          {alert.alertType} 
                          <Chip 
                            size="small" 
                            label={alert.severity} 
                            color={alert.severity.toLowerCase() === 'high' ? 'error' : 
                                  alert.severity.toLowerCase() === 'medium' ? 'warning' : 'default'}
                            sx={{ ml: 1 }}
                          />
                        </AlertTitle>
                        <Typography variant="body2" gutterBottom>
                          {alert.description}
                        </Typography>
                        <Box mt={1}>
                          {alert.chainId && (
                            <Chip size="small" icon={<LinkIcon />} label={`Chain: ${alert.chainId}`} sx={{ mr: 1 }} />
                          )}
                          {alert.bridgeId && (
                            <Chip size="small" icon={<SwapHoriz />} label={`Bridge: ${alert.bridgeId}`} sx={{ mr: 1 }} />
                          )}
                          {alert.tokenId && (
                            <Chip size="small" icon={<AttachMoney />} label={`Token: ${alert.tokenId}`} sx={{ mr: 1 }} />
                          )}
                          <Chip 
                            size="small" 
                            label={`${new Date(alert.timestamp / 1000000).toLocaleString()}`}
                          />
                        </Box>
                      </Alert>
                    ))
                  ) : (
                    <Typography variant="body1">No alerts at this time.</Typography>
                  )}
                </CardContent>
              </Card>
            </Grid>
          </Grid>
        )}
      </Box>
    </Container>
  );
}

export default CrossChainLiquidityDashboard;

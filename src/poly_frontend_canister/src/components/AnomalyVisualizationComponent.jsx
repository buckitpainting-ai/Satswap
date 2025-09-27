/**
 * Anomaly Visualization Frontend Component
 * 
 * This module provides the frontend visualization capabilities for anomalies.
 * It implements the UI components for displaying anomaly timelines, heatmaps, 
 * network graphs, and comprehensive risk dashboards.
 * 
 * Part of Phase 5: Vector-Based Token Systems - Step 26
 */

import React, { useState, useEffect, useRef } from 'react';
import { 
  Container, 
  Card, 
  CardContent, 
  Typography, 
  Grid,
  Button,
  Box,
  Chip,
  Paper,
  Select,
  MenuItem,
  FormControl,
  InputLabel,
  Divider,
  Alert
} from '@mui/material';
import { red, orange, yellow, green, blue, grey } from '@mui/material/colors';

// Import visualization libraries
import {
  ResponsiveContainer,
  LineChart,
  Line,
  AreaChart, 
  Area,
  XAxis,
  YAxis,
  CartesianGrid,
  Tooltip,
  Legend,
  Scatter,
  ScatterChart,
  HeatMapGrid
} from 'recharts';
import ForceGraph2D from 'react-force-graph-2d';

// Import visualization data types
import { 
  TimelineVisualization,
  HeatmapVisualization,
  NetworkGraphVisualization,
  RiskDashboardVisualization
} from '../ai_canister/anomaly_visualization.types';

// Timeline Chart Component
const AnomalyTimeline = ({ data }) => {
  const [hoveredPoint, setHoveredPoint] = useState(null);
  
  // Custom tooltip component
  const CustomTooltip = ({ active, payload, label }) => {
    if (active && payload && payload.length) {
      const point = payload[0].payload;
      return (
        <Paper className="custom-tooltip" style={{ padding: 10, background: 'rgba(255, 255, 255, 0.9)' }}>
          <Typography variant="subtitle2">{point.label}</Typography>
          <Typography variant="body2">Time: {new Date(point.timestamp / 1000000).toLocaleString()}</Typography>
          <Typography variant="body2">Value: {point.value.toFixed(2)}</Typography>
          {point.anomalyId && (
            <Typography variant="body2">ID: {point.anomalyId}</Typography>
          )}
        </Paper>
      );
    }
    return null;
  };

  return (
    <Card variant="outlined" style={{ marginBottom: 20 }}>
      <CardContent>
        <Typography variant="h6" gutterBottom>{data.title}</Typography>
        <Typography variant="body2" color="textSecondary" gutterBottom>
          {data.subtitle}
        </Typography>
        
        <ResponsiveContainer width="100%" height={400}>
          <LineChart margin={{ top: 20, right: 30, left: 20, bottom: 30 }}>
            <CartesianGrid strokeDasharray="3 3" />
            <XAxis 
              dataKey="timestamp" 
              type="number"
              scale="time"
              domain={['auto', 'auto']}
              tickFormatter={(timestamp) => new Date(timestamp / 1000000).toLocaleDateString()}
              label={{ value: data.xAxisLabel, position: 'insideBottom', offset: -10 }}
            />
            <YAxis
              label={{ value: data.yAxisLabel, angle: -90, position: 'insideLeft' }}
            />
            <Tooltip content={<CustomTooltip />} />
            <Legend />
            
            {data.series.map((series, index) => (
              <Line
                key={`line-${index}`}
                name={series.name}
                data={series.data}
                type="monotone"
                dataKey="value"
                stroke={series.color || `#${Math.floor(Math.random()*16777215).toString(16)}`}
                dot={(props) => {
                  const { cx, cy, payload } = props;
                  return (
                    <circle
                      cx={cx}
                      cy={cy}
                      r={payload.size || 4}
                      fill={payload.color || series.color}
                      stroke="none"
                      style={{ cursor: 'pointer' }}
                      onClick={() => {
                        if (payload.anomalyId) {
                          // Handle click event, e.g., showing detail view
                          console.log("Clicked anomaly:", payload.anomalyId);
                        }
                      }}
                    />
                  );
                }}
                activeDot={{ r: 8, onClick: (event, payload) => setHoveredPoint(payload) }}
              />
            ))}
          </LineChart>
        </ResponsiveContainer>
      </CardContent>
    </Card>
  );
};

// Heatmap Component
const AnomalyHeatmap = ({ data }) => {
  // Transform data for heatmap visualization
  const transformedData = [];
  
  // Group cells by Y category
  data.yCategories.forEach((yCategory, yIndex) => {
    const row = { name: yCategory };
    
    // Add values for each X category
    data.xCategories.forEach((xCategory, xIndex) => {
      const cell = data.cells.find(
        cell => cell.x === xCategory && cell.y === yCategory
      );
      row[xCategory] = cell ? cell.value : 0;
    });
    
    transformedData.push(row);
  });

  // Generate colors for the heatmap
  const getColor = (value) => {
    if (value >= 0.8) return red[900];
    if (value >= 0.6) return red[500];
    if (value >= 0.4) return orange[500];
    if (value >= 0.2) return yellow[500];
    return grey[300];
  };

  // Custom tooltip
  const CustomTooltip = ({ active, payload, label }) => {
    if (active && payload && payload.length) {
      const value = payload[0].value;
      const xCategory = payload[0].name;
      const yCategory = label;
      
      const cell = data.cells.find(
        cell => cell.x === xCategory && cell.y === yCategory
      );
      
      return (
        <Paper style={{ padding: 10, backgroundColor: 'white' }}>
          <Typography variant="subtitle2">{cell ? cell.label : 'No data'}</Typography>
          <Typography variant="body2">Value: {value.toFixed(2)}</Typography>
        </Paper>
      );
    }
    return null;
  };

  return (
    <Card variant="outlined" style={{ marginBottom: 20 }}>
      <CardContent>
        <Typography variant="h6" gutterBottom>{data.title}</Typography>
        <Typography variant="body2" color="textSecondary" gutterBottom>
          {data.subtitle}
        </Typography>
        
        <ResponsiveContainer width="100%" height={400}>
          <AreaChart
            data={transformedData}
            margin={{ top: 20, right: 30, left: 20, bottom: 30 }}
          >
            <CartesianGrid strokeDasharray="3 3" />
            <XAxis 
              dataKey="name" 
              label={{ value: data.xAxisLabel, position: 'insideBottom', offset: -10 }}
            />
            <YAxis 
              label={{ value: data.yAxisLabel, angle: -90, position: 'insideLeft' }}
            />
            <Tooltip content={<CustomTooltip />} />
            
            {data.xCategories.map((category, index) => (
              <Area
                key={`area-${index}`}
                type="monotone"
                dataKey={category}
                stackId="1"
                stroke={data.colorScale[index % data.colorScale.length]}
                fill={data.colorScale[index % data.colorScale.length]}
              />
            ))}
          </AreaChart>
        </ResponsiveContainer>
        
        {/* Alternative visualization as a color-coded grid */}
        <Box mt={4}>
          <div style={{ display: 'flex', justifyContent: 'center' }}>
            <div style={{ display: 'flex', flexDirection: 'column' }}>
              {data.yCategories.map((yCategory, yIndex) => (
                <div key={`row-${yIndex}`} style={{ display: 'flex' }}>
                  <div style={{ 
                    width: 150, 
                    padding: '8px', 
                    textAlign: 'right',
                    borderBottom: '1px solid #eee'
                  }}>
                    <Typography variant="body2" noWrap>{yCategory}</Typography>
                  </div>
                  {data.xCategories.map((xCategory, xIndex) => {
                    const cell = data.cells.find(
                      cell => cell.x === xCategory && cell.y === yCategory
                    );
                    const value = cell ? cell.value : 0;
                    
                    return (
                      <div
                        key={`cell-${yIndex}-${xIndex}`}
                        style={{
                          width: 50,
                          height: 50,
                          backgroundColor: getColor(value),
                          margin: 1,
                          display: 'flex',
                          alignItems: 'center',
                          justifyContent: 'center',
                          cursor: 'pointer',
                          color: value > 0.5 ? 'white' : 'black'
                        }}
                        title={cell ? cell.label : 'No data'}
                        onClick={() => {
                          if (cell && cell.anomalyId) {
                            console.log("Clicked anomaly:", cell.anomalyId);
                          }
                        }}
                      >
                        {value.toFixed(1)}
                      </div>
                    );
                  })}
                </div>
              ))}
              {/* X-axis labels */}
              <div style={{ display: 'flex', marginLeft: 150 }}>
                {data.xCategories.map((xCategory, xIndex) => (
                  <div
                    key={`xlabel-${xIndex}`}
                    style={{
                      width: 50,
                      padding: '4px',
                      textAlign: 'center',
                      transform: 'rotate(-45deg)',
                      transformOrigin: 'top left',
                      whiteSpace: 'nowrap',
                      overflow: 'hidden',
                      textOverflow: 'ellipsis',
                      marginTop: 10,
                      marginRight: 10
                    }}
                  >
                    <Typography variant="caption">{xCategory}</Typography>
                  </div>
                ))}
              </div>
            </div>
          </div>
        </Box>
      </CardContent>
    </Card>
  );
};

// Network Graph Component
const AnomalyNetwork = ({ data }) => {
  const forceGraphRef = useRef(null);
  const [selectedNode, setSelectedNode] = useState(null);

  // Transform data for force graph
  const graphData = {
    nodes: data.nodes.map(node => ({
      id: node.id,
      label: node.label,
      type: node.type,
      val: node.size * 10, // Size multiplier
      color: node.color,
      attributes: node.attributes
    })),
    links: data.edges.map(edge => ({
      source: edge.source,
      target: edge.target,
      value: edge.weight,
      label: edge.label || '',
      color: edge.color,
      type: edge.type
    }))
  };

  // Handle node click
  const handleNodeClick = (node) => {
    setSelectedNode(node);
    
    // Optional: Zoom in on the selected node
    if (forceGraphRef.current) {
      forceGraphRef.current.centerAt(node.x, node.y, 1000);
      forceGraphRef.current.zoom(2.5, 1000);
    }
  };

  return (
    <Card variant="outlined" style={{ marginBottom: 20 }}>
      <CardContent>
        <Typography variant="h6" gutterBottom>{data.title}</Typography>
        <Typography variant="body2" color="textSecondary" gutterBottom>
          {data.subtitle}
        </Typography>
        
        <Grid container spacing={2}>
          <Grid item xs={12} md={selectedNode ? 8 : 12}>
            <div style={{ height: 600, border: '1px solid #eee' }}>
              <ForceGraph2D
                ref={forceGraphRef}
                graphData={graphData}
                nodeLabel="label"
                nodeColor={(node) => node.color}
                nodeVal={(node) => node.val}
                linkColor={(link) => link.color}
                linkWidth={(link) => link.value * 2}
                linkLabel={(link) => link.label || ''}
                onNodeClick={handleNodeClick}
                linkDirectionalArrowLength={3.5}
                linkDirectionalArrowRelPos={1}
                linkCurvature={0.25}
                cooldownTicks={100}
              />
            </div>
          </Grid>
          
          {selectedNode && (
            <Grid item xs={12} md={4}>
              <Paper elevation={3} style={{ padding: 16, height: '100%' }}>
                <Typography variant="h6" gutterBottom>
                  {selectedNode.label}
                </Typography>
                <Typography variant="body2" color="textSecondary" gutterBottom>
                  Type: {selectedNode.type}
                </Typography>
                <Divider style={{ margin: '8px 0' }} />
                
                <Typography variant="subtitle2" gutterBottom>
                  Attributes
                </Typography>
                {selectedNode.attributes && selectedNode.attributes.map((attr, i) => (
                  <Box key={`attr-${i}`} style={{ marginBottom: 8 }}>
                    <Typography variant="caption" display="block" color="textSecondary">
                      {attr[0]}:
                    </Typography>
                    <Typography variant="body2">
                      {attr[1]}
                    </Typography>
                  </Box>
                ))}
                
                <Box mt={2}>
                  <Button 
                    variant="outlined" 
                    size="small" 
                    onClick={() => setSelectedNode(null)}
                  >
                    Close
                  </Button>
                </Box>
              </Paper>
            </Grid>
          )}
        </Grid>
        
        <Box mt={2}>
          <Typography variant="subtitle2">Legend:</Typography>
          <Box display="flex" flexWrap="wrap" gap={1} mt={1}>
            <Chip label="Token" style={{ backgroundColor: "#0099FF", color: 'white' }} />
            <Chip label="Anomaly (Critical)" style={{ backgroundColor: "#FF0000", color: 'white' }} />
            <Chip label="Anomaly (High)" style={{ backgroundColor: "#FF6600", color: 'white' }} />
            <Chip label="Anomaly (Medium)" style={{ backgroundColor: "#FFCC00" }} />
            <Chip label="Anomaly (Low)" style={{ backgroundColor: "#66CC00" }} />
            <Chip label="Security Incident" style={{ backgroundColor: "#FF0000", color: 'white' }} />
          </Box>
        </Box>
      </CardContent>
    </Card>
  );
};

// Risk Dashboard Component
const RiskDashboard = ({ data }) => {
  // Risk gauge - create semi-circle gauge for risk score
  const RiskGauge = ({ score }) => {
    // Calculate color based on score
    const getColor = (score) => {
      if (score >= 80) return red[700];
      if (score >= 60) return red[500];
      if (score >= 40) return orange[500];
      if (score >= 20) return yellow[700];
      return green[500];
    };

    // Calculate rotation based on score (0-100 maps to 0-180 degrees)
    const rotation = (score / 100) * 180;
    
    return (
      <Box
        sx={{
          position: 'relative',
          width: '200px',
          height: '120px',
          margin: '0 auto',
        }}
      >
        {/* Semi-circle background */}
        <Box
          sx={{
            position: 'absolute',
            width: '200px',
            height: '100px',
            borderRadius: '100px 100px 0 0',
            background: grey[200],
            overflow: 'hidden',
          }}
        />
        
        {/* Gauge indicator */}
        <Box
          sx={{
            position: 'absolute',
            bottom: '0',
            left: '100px',
            width: '6px',
            height: '90px',
            backgroundColor: 'black',
            transformOrigin: 'bottom center',
            transform: `rotate(${rotation - 90}deg)`,
            transition: 'transform 1s ease-out',
          }}
        />
        
        {/* Gauge center point */}
        <Box
          sx={{
            position: 'absolute',
            bottom: '0',
            left: '97px',
            width: '12px',
            height: '12px',
            backgroundColor: 'black',
            borderRadius: '50%',
          }}
        />
        
        {/* Score display */}
        <Box
          sx={{
            position: 'absolute',
            bottom: '30px',
            left: '0',
            width: '100%',
            textAlign: 'center',
          }}
        >
          <Typography
            variant="h3"
            sx={{
              color: getColor(score),
              fontWeight: 'bold',
            }}
          >
            {Math.round(score)}
          </Typography>
        </Box>
      </Box>
    );
  };

  // Severity distribution chart
  const SeverityChart = ({ data }) => {
    const chartData = [
      { name: 'Critical', value: data.criticalCount, color: red[700] },
      { name: 'High', value: data.highCount, color: red[500] },
      { name: 'Medium', value: data.mediumCount, color: orange[500] },
      { name: 'Low', value: data.lowCount, color: green[500] },
    ];

    return (
      <ResponsiveContainer width="100%" height={200}>
        <AreaChart data={chartData}>
          <CartesianGrid strokeDasharray="3 3" />
          <XAxis dataKey="name" />
          <YAxis />
          <Tooltip />
          <Legend />
          {chartData.map((entry, index) => (
            <Area
              key={`area-${index}`}
              type="monotone"
              dataKey="value"
              name={entry.name}
              stroke={entry.color}
              fill={entry.color}
              stackId="1"
            />
          ))}
        </AreaChart>
      </ResponsiveContainer>
    );
  };

  // Risk level color
  const getRiskLevelColor = (level) => {
    switch(level) {
      case 'critical': return red[700];
      case 'high': return red[500];
      case 'medium': return orange[500];
      case 'low': return green[700];
      case 'minimal': return green[300];
      default: return grey[500];
    }
  };

  return (
    <Container>
      <Card variant="outlined" style={{ marginBottom: 20 }}>
        <CardContent>
          <Grid container spacing={2}>
            <Grid item xs={12}>
              <Typography variant="h5" gutterBottom>{data.title}</Typography>
              <Typography variant="body2" color="textSecondary">
                Last updated: {new Date(data.timestamp / 1000000).toLocaleString()}
              </Typography>
              <Divider style={{ margin: '16px 0' }} />
            </Grid>
            
            {/* Risk Score */}
            <Grid item xs={12} md={4}>
              <Paper elevation={2} style={{ padding: 16, textAlign: 'center' }}>
                <Typography variant="h6" gutterBottom>Overall Risk Score</Typography>
                <RiskGauge score={data.summary.riskScore} />
              </Paper>
            </Grid>
            
            {/* Summary Stats */}
            <Grid item xs={12} md={8}>
              <Paper elevation={2} style={{ padding: 16 }}>
                <Typography variant="h6" gutterBottom>Anomaly Summary</Typography>
                <Grid container spacing={2}>
                  <Grid item xs={6}>
                    <Typography variant="body2" color="textSecondary">Total Anomalies</Typography>
                    <Typography variant="h4">{data.summary.totalAnomalies}</Typography>
                  </Grid>
                  <Grid item xs={6}>
                    <Typography variant="body2" color="textSecondary">By Severity</Typography>
                    <SeverityChart data={data.summary} />
                  </Grid>
                </Grid>
              </Paper>
            </Grid>
            
            {/* Recent Anomalies */}
            <Grid item xs={12} md={6}>
              <Paper elevation={2} style={{ padding: 16, maxHeight: 400, overflow: 'auto' }}>
                <Typography variant="h6" gutterBottom>Recent Anomalies</Typography>
                {data.recentAnomalies.map((anomaly, index) => (
                  <Paper 
                    key={`anomaly-${index}`}
                    variant="outlined" 
                    style={{ 
                      padding: 10, 
                      marginBottom: 10,
                      borderLeft: `4px solid ${
                        anomaly.severity === 'critical' ? red[700] :
                        anomaly.severity === 'high' ? red[500] :
                        anomaly.severity === 'medium' ? orange[500] :
                        anomaly.severity === 'low' ? yellow[700] : blue[500]
                      }`
                    }}
                  >
                    <Typography variant="subtitle2">
                      {anomaly.tokenId} - {anomaly.anomalyType.replace('#', '')}
                    </Typography>
                    <Typography variant="body2" color="textSecondary">
                      {new Date(anomaly.detectionTime / 1000000).toLocaleString()}
                    </Typography>
                    <Box display="flex" mt={1}>
                      <Chip 
                        size="small" 
                        label={anomaly.severity.replace('#', '')}
                        style={{ 
                          backgroundColor: 
                            anomaly.severity === 'critical' ? red[700] :
                            anomaly.severity === 'high' ? red[500] :
                            anomaly.severity === 'medium' ? orange[500] :
                            anomaly.severity === 'low' ? yellow[700] : blue[500],
                          color: 'white',
                          marginRight: 8
                        }}
                      />
                      <Chip 
                        size="small"
                        label={anomaly.status.replace('#', '')}
                        variant="outlined"
                      />
                    </Box>
                  </Paper>
                ))}
              </Paper>
            </Grid>
            
            {/* Top Risks */}
            <Grid item xs={12} md={6}>
              <Paper elevation={2} style={{ padding: 16, maxHeight: 400, overflow: 'auto' }}>
                <Typography variant="h6" gutterBottom>Token Risk Assessment</Typography>
                {data.topRisks.map((risk, index) => (
                  <Paper 
                    key={`risk-${index}`}
                    variant="outlined" 
                    style={{ 
                      padding: 10, 
                      marginBottom: 10,
                      borderLeft: `4px solid ${getRiskLevelColor(risk.riskLevel.replace('#', ''))}`
                    }}
                  >
                    <Box display="flex" justifyContent="space-between" alignItems="center">
                      <Typography variant="subtitle2">
                        {risk.tokenId}
                      </Typography>
                      <Chip 
                        size="small"
                        label={`${Math.round(risk.riskScore)}/100`}
                        style={{ 
                          backgroundColor: getRiskLevelColor(risk.riskLevel.replace('#', '')),
                          color: 'white'
                        }}
                      />
                    </Box>
                    <Box mt={1}>
                      {risk.riskFactors.length > 0 ? (
                        <Box display="flex" flexWrap="wrap" gap={0.5}>
                          {risk.riskFactors.slice(0, 3).map((factor, i) => (
                            <Chip 
                              key={`factor-${i}`}
                              size="small"
                              label={factor}
                              variant="outlined"
                            />
                          ))}
                          {risk.riskFactors.length > 3 && (
                            <Chip 
                              size="small"
                              label={`+${risk.riskFactors.length - 3} more`}
                              variant="outlined"
                            />
                          )}
                        </Box>
                      ) : (
                        <Typography variant="body2" color="textSecondary">
                          No specific risk factors identified
                        </Typography>
                      )}
                    </Box>
                  </Paper>
                ))}
              </Paper>
            </Grid>
          </Grid>
        </CardContent>
      </Card>
      
      {/* Include the timeline, heatmap and network visualizations */}
      <AnomalyTimeline data={data.timeline} />
      <AnomalyHeatmap data={data.riskByType} />
      <AnomalyNetwork data={data.riskNetwork} />
    </Container>
  );
};

// Main Anomaly Visualization Component
const AnomalyVisualizationComponent = ({ 
  timelineData, 
  heatmapData, 
  networkData,
  dashboardData,
  onRefresh,
  onFilterChange 
}) => {
  const [activeView, setActiveView] = useState('dashboard');
  const [isLoading, setIsLoading] = useState(false);
  const [error, setError] = useState(null);
  
  // Sample tokens for filtering
  const [selectedTokens, setSelectedTokens] = useState([]);
  const [availableTokens, setAvailableTokens] = useState([
    { id: 'token1', name: 'Token 1' },
    { id: 'token2', name: 'Token 2' },
    { id: 'token3', name: 'Token 3' },
  ]);
  
  // Time range for filtering
  const [timeRange, setTimeRange] = useState('day'); // 'hour', 'day', 'week', 'month'
  
  // Handle refresh
  const handleRefresh = () => {
    setIsLoading(true);
    setError(null);
    
    if (onRefresh) {
      onRefresh({
        tokens: selectedTokens,
        timeRange: timeRange,
        view: activeView
      })
      .then(() => setIsLoading(false))
      .catch(err => {
        setError(err.message || 'Failed to refresh data');
        setIsLoading(false);
      });
    } else {
      // Simulate loading if no refresh handler
      setTimeout(() => setIsLoading(false), 1000);
    }
  };
  
  // Handle filter change
  useEffect(() => {
    if (onFilterChange) {
      onFilterChange({
        tokens: selectedTokens,
        timeRange: timeRange,
        view: activeView
      });
    }
  }, [selectedTokens, timeRange, activeView, onFilterChange]);

  return (
    <Container maxWidth="xl">
      <Box mb={3}>
        <Typography variant="h4" gutterBottom>Anomaly Visualization</Typography>
        
        {/* Filter controls */}
        <Paper elevation={1} style={{ padding: 16, marginBottom: 16 }}>
          <Grid container spacing={2} alignItems="center">
            <Grid item xs={12} md={4}>
              <FormControl fullWidth size="small">
                <InputLabel>Tokens</InputLabel>
                <Select
                  multiple
                  value={selectedTokens}
                  onChange={(e) => setSelectedTokens(e.target.value)}
                  renderValue={(selected) => (
                    <Box sx={{ display: 'flex', flexWrap: 'wrap', gap: 0.5 }}>
                      {selected.map((value) => (
                        <Chip 
                          key={value} 
                          label={availableTokens.find(t => t.id === value)?.name || value} 
                          size="small"
                        />
                      ))}
                    </Box>
                  )}
                >
                  {availableTokens.map((token) => (
                    <MenuItem key={token.id} value={token.id}>
                      {token.name}
                    </MenuItem>
                  ))}
                </Select>
              </FormControl>
            </Grid>
            
            <Grid item xs={12} md={3}>
              <FormControl fullWidth size="small">
                <InputLabel>Time Range</InputLabel>
                <Select
                  value={timeRange}
                  onChange={(e) => setTimeRange(e.target.value)}
                >
                  <MenuItem value="hour">Last Hour</MenuItem>
                  <MenuItem value="day">Last 24 Hours</MenuItem>
                  <MenuItem value="week">Last Week</MenuItem>
                  <MenuItem value="month">Last Month</MenuItem>
                </Select>
              </FormControl>
            </Grid>
            
            <Grid item xs={12} md={3}>
              <FormControl fullWidth size="small">
                <InputLabel>View</InputLabel>
                <Select
                  value={activeView}
                  onChange={(e) => setActiveView(e.target.value)}
                >
                  <MenuItem value="dashboard">Risk Dashboard</MenuItem>
                  <MenuItem value="timeline">Timeline</MenuItem>
                  <MenuItem value="heatmap">Heatmap</MenuItem>
                  <MenuItem value="network">Network Graph</MenuItem>
                </Select>
              </FormControl>
            </Grid>
            
            <Grid item xs={12} md={2}>
              <Button 
                variant="contained" 
                color="primary" 
                fullWidth
                onClick={handleRefresh}
                disabled={isLoading}
              >
                {isLoading ? 'Loading...' : 'Refresh'}
              </Button>
            </Grid>
          </Grid>
        </Paper>
        
        {/* Error alert */}
        {error && (
          <Alert severity="error" style={{ marginBottom: 16 }}>
            {error}
          </Alert>
        )}
      </Box>
      
      {/* Display the selected view */}
      {activeView === 'dashboard' && dashboardData && (
        <RiskDashboard data={dashboardData} />
      )}
      
      {activeView === 'timeline' && timelineData && (
        <AnomalyTimeline data={timelineData} />
      )}
      
      {activeView === 'heatmap' && heatmapData && (
        <AnomalyHeatmap data={heatmapData} />
      )}
      
      {activeView === 'network' && networkData && (
        <AnomalyNetwork data={networkData} />
      )}
      
      {/* Placeholder if no data available */}
      {!((activeView === 'dashboard' && dashboardData) || 
         (activeView === 'timeline' && timelineData) || 
         (activeView === 'heatmap' && heatmapData) || 
         (activeView === 'network' && networkData)) && (
        <Paper elevation={1} style={{ padding: 32, textAlign: 'center' }}>
          <Typography variant="h6" color="textSecondary">
            No data available for the selected view
          </Typography>
          <Typography variant="body2" color="textSecondary">
            Try changing your filters or refreshing the data
          </Typography>
          <Button 
            variant="outlined" 
            color="primary" 
            style={{ marginTop: 16 }}
            onClick={handleRefresh}
            disabled={isLoading}
          >
            Refresh Data
          </Button>
        </Paper>
      )}
    </Container>
  );
};

export default AnomalyVisualizationComponent;

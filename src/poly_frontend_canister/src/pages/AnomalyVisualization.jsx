import React, { useState, useEffect } from 'react';
import { 
  Container, 
  Typography, 
  Paper, 
  CircularProgress,
  Alert
} from '@mui/material';
import AnomalyVisualizationComponent from '../components/AnomalyVisualizationComponent';

// Import actor creation from declarations
import { createAnomalyVisualizationActor } from '../declarations/ai_canister/anomaly_visualization.did';

// Default canister ID - would normally come from environment
const AI_CANISTER_ID = process.env.CANISTER_ID_AI_CANISTER || 'rrkah-fqaaa-aaaaa-aaaaq-cai';

/**
 * AnomalyVisualization page component
 * Provides a full page interface for the anomaly visualization tools
 */
const AnomalyVisualization = () => {
  // States for visualization data
  const [timelineData, setTimelineData] = useState(null);
  const [heatmapData, setHeatmapData] = useState(null);
  const [networkData, setNetworkData] = useState(null);
  const [dashboardData, setDashboardData] = useState(null);
  
  // Loading and error states
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(null);
  
  // Default filters
  const [filters, setFilters] = useState({
    tokens: ['token1', 'token2', 'token3'], // Example token IDs
    timeRange: 'day',
    view: 'dashboard',
    anomalyTypes: [],
    includeSecurityIncidents: true
  });

  // Create actor for AI canister interaction
  const actor = createAnomalyVisualizationActor(AI_CANISTER_ID, {
    agentOptions: {
      host: process.env.DFX_NETWORK === 'ic' 
        ? 'https://ic0.app' 
        : 'http://localhost:8000'
    }
  });
  
  // Fetch data based on filters
  const fetchVisualizationData = async (updatedFilters) => {
    try {
      setLoading(true);
      setError(null);
      
      // Get time range in nanoseconds for the backend
      const now = BigInt(Date.now()) * BigInt(1_000_000); // Convert to nanoseconds
      let startTime;
      
      switch (updatedFilters.timeRange) {
        case 'hour':
          startTime = now - BigInt(3600) * BigInt(1_000_000_000);
          break;
        case 'week':
          startTime = now - BigInt(7) * BigInt(24) * BigInt(3600) * BigInt(1_000_000_000);
          break;
        case 'month':
          startTime = now - BigInt(30) * BigInt(24) * BigInt(3600) * BigInt(1_000_000_000);
          break;
        case 'day':
        default:
          startTime = now - BigInt(24) * BigInt(3600) * BigInt(1_000_000_000);
          break;
      }
      
      const timeRange = [startTime, now];
      
      // Convert anomaly types to the format expected by the backend
      const anomalyTypesForBackend = updatedFilters.anomalyTypes.length > 0
        ? updatedFilters.anomalyTypes.map(type => ({ [type]: null }))
        : [
            { priceSpike: null },
            { volumeSpike: null },
            { liquidityChange: null },
            { tradingPattern: null },
            { smartContract: null }
          ];
      
      // Fetch data based on the selected view to optimize network usage
      if (updatedFilters.view === 'dashboard' || updatedFilters.view === 'all') {
        const dashboard = await actor.generateRiskDashboard(
          updatedFilters.tokens,
          timeRange
        );
        setDashboardData(dashboard);
        
        // If we're fetching the dashboard, we already have timeline, heatmap, and network
        setTimelineData(dashboard.timeline);
        setHeatmapData(dashboard.riskByType);
        setNetworkData(dashboard.riskNetwork);
      } else {
        // Otherwise, fetch only what we need
        if (updatedFilters.view === 'timeline') {
          const timeline = await actor.generateAnomalyTimeline(
            updatedFilters.tokens,
            timeRange,
            updatedFilters.anomalyTypes.length > 0 ? [anomalyTypesForBackend] : [] // Convert to option
          );
          setTimelineData(timeline);
        }
        
        if (updatedFilters.view === 'heatmap') {
          const heatmap = await actor.generateAnomalyHeatmap(
            updatedFilters.tokens,
            anomalyTypesForBackend,
            timeRange
          );
          setHeatmapData(heatmap);
        }
        
        if (updatedFilters.view === 'network') {
          const network = await actor.generateAnomalyNetwork(
            updatedFilters.tokens,
            10, // Max anomalies per token
            updatedFilters.includeSecurityIncidents
          );
          setNetworkData(network);
        }
      }
      
      setLoading(false);
    } catch (err) {
      console.error("Error fetching visualization data:", err);
      setError("Failed to load anomaly visualization data: " + (err.message || String(err)));
      setLoading(false);
    }
  };

  // Initial data fetch
  useEffect(() => {
    fetchVisualizationData(filters);
  }, []);
  
  // Handle filter changes
  const handleFilterChange = (newFilters) => {
    setFilters(newFilters);
  };
  
  // Handle refresh button click
  const handleRefresh = async (newFilters) => {
    await fetchVisualizationData(newFilters);
    return Promise.resolve(); // Promise for the component to know when refresh is complete
  };

  return (
    <Container maxWidth="xl">
      <Typography variant="h4" component="h1" gutterBottom sx={{ mt: 2 }}>
        Anomaly Visualization Dashboard
      </Typography>
      <Typography variant="body1" color="text.secondary" paragraph>
        Monitor anomalies across tokens with comprehensive visualizations. Identify risks, track patterns, and respond quickly to security concerns.
      </Typography>
      
      {/* Display error if any */}
      {error && (
        <Alert severity="error" sx={{ mb: 2 }}>
          {error}
        </Alert>
      )}
      
      {/* Show loading spinner or visualization component */}
      {loading ? (
        <Paper sx={{ p: 4, display: 'flex', justifyContent: 'center', alignItems: 'center', height: '70vh' }}>
          <CircularProgress />
        </Paper>
      ) : (
        <AnomalyVisualizationComponent
          timelineData={timelineData}
          heatmapData={heatmapData}
          networkData={networkData}
          dashboardData={dashboardData}
          onRefresh={handleRefresh}
          onFilterChange={handleFilterChange}
        />
      )}
    </Container>
  );
};

export default AnomalyVisualization;

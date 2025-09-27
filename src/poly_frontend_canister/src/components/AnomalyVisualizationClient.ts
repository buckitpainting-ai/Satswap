/**
 * Anomaly Visualization API Client
 * 
 * This module handles communication with the backend AI canister
 * to retrieve anomaly visualization data and transform it into the
 * format expected by frontend components.
 * 
 * Part of Phase 5: Vector-Based Token Systems - Step 26
 */

import { Actor, HttpAgent } from '@dfinity/agent';
import {
  TimelineVisualization,
  HeatmapVisualization,
  NetworkGraphVisualization,
  RiskDashboardVisualization,
  VisualizationFilter
} from './AnomalyVisualization.types';

// Import IDL interfaces
import { idlFactory } from '../../declarations/ai_canister/ai_canister.did.js';

/**
 * AnomalyVisualizationClient class - Manages communication with AI canister
 * for anomaly visualization data
 */
export class AnomalyVisualizationClient {
  private actor;
  private agent;
  
  /**
   * Constructor - Creates a new anomaly visualization client
   * @param {string} canisterId - The canister ID for the AI canister
   * @param {string} host - The host to connect to (default: http://localhost:8000)
   */
  constructor(canisterId: string, host: string = 'http://localhost:8000') {
    // Create an agent to talk to the IC
    this.agent = new HttpAgent({ host });
    
    // Only in development, we need to fetch the root key
    if (host.includes('localhost')) {
      this.agent.fetchRootKey().catch(err => {
        console.warn('Unable to fetch root key. Check if your local replica is running');
        console.error(err);
      });
    }
    
    // Create an actor to interact with the AI canister
    this.actor = Actor.createActor(idlFactory, {
      agent: this.agent,
      canisterId,
    });
  }
  
  /**
   * Get timeline visualization data
   * @param {VisualizationFilter} filter - Filter options for the visualization
   * @returns {Promise<TimelineVisualization>} - Timeline visualization data
   */
  async getTimelineVisualization(filter: VisualizationFilter): Promise<TimelineVisualization> {
    try {
      // Get time range in nanoseconds
      const timeRange = this.getTimeRangeForFilter(filter.timeRange);
      
      // Call the AI canister
      const result = await this.actor.generateAnomalyTimeline(
        filter.tokens,
        timeRange,
        filter.anomalyTypes ? [filter.anomalyTypes] : [] // Convert to option
      );
      
      // Transform to frontend format if needed
      return this.transformTimelineData(result);
      
    } catch (error) {
      console.error('Error fetching timeline data:', error);
      throw new Error('Failed to fetch timeline visualization data');
    }
  }
  
  /**
   * Get heatmap visualization data
   * @param {VisualizationFilter} filter - Filter options for the visualization
   * @returns {Promise<HeatmapVisualization>} - Heatmap visualization data
   */
  async getHeatmapVisualization(filter: VisualizationFilter): Promise<HeatmapVisualization> {
    try {
      // Get time range in nanoseconds
      const timeRange = this.getTimeRangeForFilter(filter.timeRange);
      
      // Default anomaly types if not provided
      const anomalyTypes = filter.anomalyTypes ? 
        filter.anomalyTypes.map(type => ({ [type]: null })) : 
        [
          { priceSpike: null },
          { volumeSpike: null },
          { liquidityChange: null },
          { tradingPattern: null },
          { smartContract: null }
        ];
      
      // Call the AI canister
      const result = await this.actor.generateAnomalyHeatmap(
        filter.tokens,
        anomalyTypes,
        timeRange
      );
      
      // Transform to frontend format if needed
      return this.transformHeatmapData(result);
      
    } catch (error) {
      console.error('Error fetching heatmap data:', error);
      throw new Error('Failed to fetch heatmap visualization data');
    }
  }
  
  /**
   * Get network graph visualization data
   * @param {VisualizationFilter} filter - Filter options for the visualization
   * @returns {Promise<NetworkGraphVisualization>} - Network visualization data
   */
  async getNetworkVisualization(filter: VisualizationFilter): Promise<NetworkGraphVisualization> {
    try {
      // Call the AI canister
      const result = await this.actor.generateAnomalyNetwork(
        filter.tokens,
        10, // Max anomalies per token
        filter.includeSecurityIncidents || true
      );
      
      // Transform to frontend format if needed
      return this.transformNetworkData(result);
      
    } catch (error) {
      console.error('Error fetching network data:', error);
      throw new Error('Failed to fetch network visualization data');
    }
  }
  
  /**
   * Get comprehensive risk dashboard data
   * @param {VisualizationFilter} filter - Filter options for the visualization
   * @returns {Promise<RiskDashboardVisualization>} - Dashboard visualization data
   */
  async getRiskDashboard(filter: VisualizationFilter): Promise<RiskDashboardVisualization> {
    try {
      // Get time range in nanoseconds
      const timeRange = this.getTimeRangeForFilter(filter.timeRange);
      
      // Call the AI canister
      const result = await this.actor.generateRiskDashboard(
        filter.tokens,
        timeRange
      );
      
      // Transform to frontend format if needed
      return this.transformDashboardData(result);
      
    } catch (error) {
      console.error('Error fetching dashboard data:', error);
      throw new Error('Failed to fetch risk dashboard data');
    }
  }
  
  /**
   * Get all visualizations in one call
   * @param {VisualizationFilter} filter - Filter options for the visualizations
   * @returns {Promise<{
   *   timeline: TimelineVisualization,
   *   heatmap: HeatmapVisualization,
   *   network: NetworkGraphVisualization,
   *   dashboard: RiskDashboardVisualization
   * }>} - All visualization data
   */
  async getAllVisualizations(filter: VisualizationFilter): Promise<{
    timeline: TimelineVisualization,
    heatmap: HeatmapVisualization,
    network: NetworkGraphVisualization,
    dashboard: RiskDashboardVisualization
  }> {
    try {
      // Make requests in parallel
      const [timeline, heatmap, network, dashboard] = await Promise.all([
        this.getTimelineVisualization(filter),
        this.getHeatmapVisualization(filter),
        this.getNetworkVisualization(filter),
        this.getRiskDashboard(filter)
      ]);
      
      return {
        timeline,
        heatmap,
        network,
        dashboard
      };
    } catch (error) {
      console.error('Error fetching visualizations:', error);
      throw new Error('Failed to fetch visualization data');
    }
  }
  
  /**
   * Helper: Get time range in nanoseconds based on filter
   * @param {string} timeRangeFilter - Time range filter (hour, day, week, month)
   * @returns {[bigint, bigint]} - Tuple of [startTime, endTime] in nanoseconds
   */
  private getTimeRangeForFilter(timeRangeFilter: string): [bigint, bigint] {
    const now = BigInt(Date.now()) * BigInt(1_000_000); // Convert to nanoseconds
    let startTime: bigint;
    
    switch (timeRangeFilter) {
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
    
    return [startTime, now];
  }
  
  /**
   * Transform timeline data from canister to frontend format if needed
   * @param {any} data - Raw data from canister
   * @returns {TimelineVisualization} - Formatted data for frontend
   */
  private transformTimelineData(data: any): TimelineVisualization {
    // In a real implementation, you might need to transform the data
    // Here we assume the format matches what frontend expects
    return data as TimelineVisualization;
  }
  
  /**
   * Transform heatmap data from canister to frontend format if needed
   * @param {any} data - Raw data from canister
   * @returns {HeatmapVisualization} - Formatted data for frontend
   */
  private transformHeatmapData(data: any): HeatmapVisualization {
    // In a real implementation, you might need to transform the data
    // Here we assume the format matches what frontend expects
    return data as HeatmapVisualization;
  }
  
  /**
   * Transform network data from canister to frontend format if needed
   * @param {any} data - Raw data from canister
   * @returns {NetworkGraphVisualization} - Formatted data for frontend
   */
  private transformNetworkData(data: any): NetworkGraphVisualization {
    // In a real implementation, you might need to transform the data
    // Here we assume the format matches what frontend expects
    return data as NetworkGraphVisualization;
  }
  
  /**
   * Transform dashboard data from canister to frontend format if needed
   * @param {any} data - Raw data from canister
   * @returns {RiskDashboardVisualization} - Formatted data for frontend
   */
  private transformDashboardData(data: any): RiskDashboardVisualization {
    // In a real implementation, you might need to transform the data
    // Here we assume the format matches what frontend expects
    return data as RiskDashboardVisualization;
  }
}

// Export default instance
export default AnomalyVisualizationClient;

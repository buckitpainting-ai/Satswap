/**
 * Anomaly Visualization Module
 * 
 * This module provides visualization capabilities for anomalies, including
 * timeline views, heatmaps, and network graphs showing relationships between
 * anomalies and tokens.
 * 
 * Part of Phase 5: Vector-Based Token Systems - Step 26
 */

import AnomalyVisualization "anomaly_visualization/lib";

// Re-export the module
module {
    public let generateTimelineVisualization = AnomalyVisualization.generateTimelineVisualization;
    public let generateHeatmapVisualization = AnomalyVisualization.generateHeatmapVisualization;
    public let generateNetworkVisualization = AnomalyVisualization.generateNetworkVisualization;
    public let visualizeTimeSeries = AnomalyVisualization.visualizeTimeSeries;
    public let visualizeAnomalyDistribution = AnomalyVisualization.visualizeAnomalyDistribution;
    public let exportVisualizationAsSVG = AnomalyVisualization.exportVisualizationAsSVG;
    public let getRecommendedVisualizationType = AnomalyVisualization.getRecommendedVisualizationType;
    public let getAnomalyTypeColor = AnomalyVisualization.getAnomalyTypeColor;
}

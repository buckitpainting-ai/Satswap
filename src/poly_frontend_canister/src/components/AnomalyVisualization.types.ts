/**
 * Anomaly Visualization TypeScript Definitions
 * 
 * This file defines TypeScript interfaces for the anomaly visualization data structures.
 * These definitions help maintain type safety when working with visualization data
 * in the frontend components.
 * 
 * Part of Phase 5: Vector-Based Token Systems - Step 26
 */

// Time.Time is represented as a bigint in the frontend
export type Timestamp = bigint;

// Timeline visualization types
export interface TimelinePoint {
  timestamp: Timestamp;
  value: number;
  label: string;
  anomalyId?: string;
  color: string;
  size: number;
}

export interface TimelineSeries {
  name: string;
  data: TimelinePoint[];
  color: string;
}

export interface TimelineVisualization {
  title: string;
  subtitle: string;
  xAxisLabel: string;
  yAxisLabel: string;
  series: TimelineSeries[];
}

// Heatmap visualization types
export interface HeatmapCell {
  x: string;
  y: string;
  value: number;
  label: string;
  anomalyId?: string;
}

export interface HeatmapVisualization {
  title: string;
  subtitle: string;
  xAxisLabel: string;
  yAxisLabel: string;
  xCategories: string[];
  yCategories: string[];
  cells: HeatmapCell[];
  colorScale: string[];
}

// Network graph visualization types
export type NodeType = 'token' | 'anomaly' | 'incident' | 'chain';

export interface NetworkNode {
  id: string;
  label: string;
  type: NodeType;
  size: number;
  color: string;
  attributes: [string, string][];
}

export interface NetworkEdge {
  source: string;
  target: string;
  weight: number;
  label?: string;
  color: string;
  type: string;
}

export type LayoutType = 'force' | 'circular' | 'hierarchical' | 'radial';

export interface NetworkGraphVisualization {
  title: string;
  subtitle: string;
  nodes: NetworkNode[];
  edges: NetworkEdge[];
  layout: LayoutType;
  clusterBy?: string;
}

// Risk dashboard visualization types
export type RiskLevel = 'critical' | 'high' | 'medium' | 'low' | 'minimal';

export interface RiskItem {
  tokenId: string;
  riskScore: number;
  riskLevel: RiskLevel;
  riskFactors: string[];
}

export interface AnomalyType {
  priceSpike?: null;
  volumeSpike?: null;
  liquidityChange?: null;
  walletActivity?: null;
  tradingPattern?: null;
  smartContract?: null;
  networkActivity?: null;
  correlationBreak?: null;
  fundamentalShift?: null;
  sentimentShift?: null;
}

export interface SeverityLevel {
  critical?: null;
  high?: null;
  medium?: null;
  low?: null;
  info?: null;
}

export interface AnomalyConfidence {
  veryHigh?: null;
  high?: null;
  medium?: null;
  low?: null;
  veryLow?: null;
}

export interface AnomalyStatus {
  active?: null;
  resolved?: null;
  monitoring?: null;
  verified?: null;
  falseAlarm?: null;
}

export interface AnomalyRecord {
  id: string;
  tokenId: string;
  anomalyType: AnomalyType;
  severity: SeverityLevel;
  confidence: AnomalyConfidence;
  detectionTime: Timestamp;
  status: AnomalyStatus;
  metrics: Record<string, number>;
  relatedEvents: string[];
  description?: string;
}

export interface RiskSummary {
  totalAnomalies: number;
  criticalCount: number;
  highCount: number;
  mediumCount: number;
  lowCount: number;
  riskScore: number;
}

export interface RiskDashboardVisualization {
  title: string;
  timestamp: Timestamp;
  summary: RiskSummary;
  topRisks: RiskItem[];
  recentAnomalies: AnomalyRecord[];
  timeline: TimelineVisualization;
  riskByType: HeatmapVisualization;
  riskNetwork: NetworkGraphVisualization;
}

// Filter options for visualizations
export interface VisualizationFilter {
  tokens: string[];
  timeRange: 'hour' | 'day' | 'week' | 'month';
  view: 'dashboard' | 'timeline' | 'heatmap' | 'network';
  anomalyTypes?: string[];
  severityLevels?: string[];
  includeSecurityIncidents?: boolean;
}

// Props for visualization components
export interface AnomalyVisualizationProps {
  timelineData?: TimelineVisualization;
  heatmapData?: HeatmapVisualization;
  networkData?: NetworkGraphVisualization;
  dashboardData?: RiskDashboardVisualization;
  onRefresh?: (filters: VisualizationFilter) => Promise<void>;
  onFilterChange?: (filters: VisualizationFilter) => void;
}

/**
 * Token Correlation Visualization Module
 * 
 * This module provides visualization helpers for token correlation and relationship
 * data. It generates JSON representations that can be consumed by frontend
 * visualization libraries like D3.js, ECharts, or Plotly.
 * 
 * Part of Phase 5: Vector-Based Token Systems - Step 24
 */

import Array "mo:base/Array";
import Buffer "mo:base/Buffer";
import Bool "mo:base/Bool";
import Debug "mo:base/Debug";
import Float "mo:base/Float";
import HashMap "mo:base/HashMap";
import Int "mo:base/Int";
import Iter "mo:base/Iter";
import Nat "mo:base/Nat";
import Text "mo:base/Text";
import Time "mo:base/Time";

import TokenCorr "token_correlation_analysis";
import TokenCluster "token_cluster_analysis";
import MarketRegime "market_regime_detection";
import HashMap "mo:base/HashMap";

module {
    // Type definitions for visualization data

    /// Data for network graph visualization
    public type NetworkGraphData = {
        nodes: [GraphNode];
        edges: [GraphEdge];
        metadata: GraphMetadata;
    };

    /// Node in network graph visualization
    public type GraphNode = {
        id: Text;
        label: Text;
        size: Float;
        group: Nat;
        attributes: [(Text, Text)];
    };

    /// Edge in network graph visualization
    public type GraphEdge = {
        source: Text;
        target: Text;
        weight: Float;
        type: Text;
        attributes: [(Text, Text)];
    };

    /// Metadata for graph visualization
    public type GraphMetadata = {
        title: Text;
        description: Text;
        timestamp: Time.Time;
        nodeCount: Nat;
        edgeCount: Nat;
        groups: [Text];
    };

    /// Data for correlation heatmap visualization
    public type CorrelationHeatmapData = {
        tokens: [Text];
        correlationMatrix: [[Float]];
        metadata: HeatmapMetadata;
    };

    /// Metadata for heatmap visualization
    public type HeatmapMetadata = {
        title: Text;
        description: Text;
        timestamp: Time.Time;
        minCorrelation: Float;
        maxCorrelation: Float;
        correlationType: Text;
    };

    /// Time series data for line chart visualization
    public type TimeSeriesChartData = {
        timestamps: [Time.Time];
        series: [TimeSeries];
        metadata: TimeSeriesMetadata;
    };

    /// Single time series for chart
    public type TimeSeries = {
        name: Text;
        values: [Float];
        color: ?Text;
        visible: Bool;
    };

    /// Metadata for time series chart
    public type TimeSeriesMetadata = {
        title: Text;
        description: Text;
        xAxisLabel: Text;
        yAxisLabel: Text;
        timeFormat: Text;
    };

    /// Data for regime timeline visualization
    public type RegimeTimelineData = {
        regimes: [RegimeTimelineEntry];
        transitions: [TransitionTimelineEntry];
        metadata: TimelineMetadata;
    };

    /// Regime entry in timeline
    public type RegimeTimelineEntry = {
        id: Text;
        label: Text;
        startTime: Time.Time;
        endTime: ?Time.Time;
        color: Text;
        characteristics: [(Text, Float)];
    };

    /// Transition entry in timeline
    public type TransitionTimelineEntry = {
        fromRegimeId: Text;
        toRegimeId: Text;
        time: Time.Time;
        duration: Time.Time;
        description: Text;
    };

    /// Metadata for timeline visualization
    public type TimelineMetadata = {
        title: Text;
        description: Text;
        startTime: Time.Time;
        endTime: Time.Time;
        timeFormat: Text;
    };

    // Main class for visualization generation
    public class CorrelationVisualizer(
        correlationAnalysis: TokenCorr.TokenCorrelationAnalysis,
        clusterAnalysis: ?TokenCluster.TokenClusterAnalysis,
        regimeDetection: ?MarketRegime.MarketRegimeDetection
    ) {
        // Generate network graph data for token relationships
        public func generateNetworkGraphData(
            graph: TokenCorr.TokenRelationshipGraph,
            minEdgeWeight: Float,
            groupByCluster: Bool
        ) : NetworkGraphData {
            var nodes = Buffer.Buffer<GraphNode>(graph.nodes.size());
            var edges = Buffer.Buffer<GraphEdge>(graph.edges.size());
            
            // Assign groups to nodes
            var nodeGroups = HashMap.HashMap<Text, Nat>(
                graph.nodes.size(), Text.equal, Text.hash
            );
            
            if (groupByCluster and clusterAnalysis != null) {
                // Group by cluster membership
                for (node in graph.nodes.vals()) {
                    let cluster = switch (clusterAnalysis) {
                        case (null) { null };
                        case (?ca) { ca.findTokenCluster(node.tokenId) };
                    };
                    
                    let groupId = switch (cluster) {
                        case (null) { 0 };
                        case (?c) {
                            // Extract numeric part from cluster ID
                            let idParts = Text.split(c.id, #char('-'));
                            let idArray = Iter.toArray(idParts);
                            
                            if (idArray.size() > 1) {
                                switch (Nat.fromText(idArray[1])) {
                                    case (?n) { n };
                                    case (null) { 0 };
                                };
                            } else {
                                0
                            };
                        };
                    };
                    
                    nodeGroups.put(node.tokenId, groupId);
                };
            } else {
                // Default grouping: by chain
                var chainGroups = HashMap.HashMap<Text, Nat>(
                    10, Text.equal, Text.hash
                );
                var nextGroupId: Nat = 1;
                
                for (node in graph.nodes.vals()) {
                    switch (chainGroups.get(node.chain)) {
                        case (?groupId) {
                            nodeGroups.put(node.tokenId, groupId);
                        };
                        case (null) {
                            chainGroups.put(node.chain, nextGroupId);
                            nodeGroups.put(node.tokenId, nextGroupId);
                            nextGroupId += 1;
                        };
                    };
                };
            };
            
            // Create nodes
            for (node in graph.nodes.vals()) {
                let group = switch (nodeGroups.get(node.tokenId)) {
                    case (?g) { g };
                    case (null) { 0 };
                };
                
                // Size node by centrality
                let size = 1.0 + node.centralityScore * 4.0;
                
                let graphNode: GraphNode = {
                    id = node.tokenId;
                    label = if (node.symbol != "UNKNOWN") { node.symbol } else { node.tokenId };
                    size = size;
                    group = group;
                    attributes = [
                        ("chain", node.chain),
                        ("name", node.name),
                        ("centrality", Float.toText(node.centralityScore)),
                        ("cluster", Float.toText(node.clusterCoefficient))
                    ];
                };
                
                nodes.add(graphNode);
            };
            
            // Create edges
            for (edge in graph.edges.vals()) {
                if (edge.strength >= minEdgeWeight) {
                    let graphEdge: GraphEdge = {
                        source = edge.sourceTokenId;
                        target = edge.targetTokenId;
                        weight = edge.strength;
                        type = edge.relationshipType;
                        attributes = [
                            ("correlation", Float.toText(edge.metrics.pearsonCoefficient)),
                            ("significance", Float.toText(edge.metrics.confidence)),
                            ("stability", Float.toText(edge.metrics.stability)),
                            ("timestamp", Int.toText(edge.timestamp))
                        ];
                    };
                    
                    edges.add(graphEdge);
                };
            };
            
            // Create group labels
            var groupLabels = Buffer.Buffer<Text>(0);
            var maxGroupId: Nat = 0;
            
            for ((_, groupId) in nodeGroups.entries()) {
                if (groupId > maxGroupId) {
                    maxGroupId := groupId;
                };
            };
            
            for (i in Iter.range(0, maxGroupId)) {
                groupLabels.add("Group " # Nat.toText(i));
            };
            
            // Create metadata
            let metadata: GraphMetadata = {
                title = graph.description;
                description = "Token relationship network with " # 
                              Nat.toText(nodes.size()) # " nodes and " # 
                              Nat.toText(edges.size()) # " edges";
                timestamp = graph.creationTime;
                nodeCount = nodes.size();
                edgeCount = edges.size();
                groups = Buffer.toArray(groupLabels);
            };
            
            return {
                nodes = Buffer.toArray(nodes);
                edges = Buffer.toArray(edges);
                metadata = metadata;
            };
        };
        
        // Generate correlation heatmap data
        public func generateCorrelationHeatmap(
            tokens: [Text],
            correlationType: Text
        ) : CorrelationHeatmapData {
            let n = tokens.size();
            var matrix = Array.tabulate<[Float]>(n, func(_) {
                Array.tabulate<Float>(n, func(_) { 0.0 })
            });
            
            var minCorr: Float = 1.0;
            var maxCorr: Float = -1.0;
            
            // Fill diagonal with 1.0 (self-correlation)
            for (i in Iter.range(0, n - 1)) {
                matrix[i][i] := 1.0;
            };
            
            // For each pair of tokens, get correlation from the correlation analysis module
            for (i in Iter.range(0, n - 2)) {
                for (j in Iter.range(i + 1, n - 1)) {
                    // Generate correlation key
                    let key = if (Text.compare(tokens[i], tokens[j]) == #less) {
                        tokens[i] # ":" # tokens[j];
                    } else {
                        tokens[j] # ":" # tokens[i];
                    };
                    
                    // In a real implementation, we would get this from correlationStore
                    // For now, just use a placeholder value
                    let correlation = 0.5 - Float.fromInt(j - i) * 0.1;
                    
                    matrix[i][j] := correlation;
                    matrix[j][i] := correlation;
                    
                    // Update min/max
                    if (correlation < minCorr) {
                        minCorr := correlation;
                    };
                    if (correlation > maxCorr) {
                        maxCorr := correlation;
                    };
                };
            };
            
            // Create metadata
            let metadata: HeatmapMetadata = {
                title = "Token Correlation Heatmap";
                description = "Correlation matrix for " # Nat.toText(tokens.size()) # " tokens";
                timestamp = Time.now();
                minCorrelation = minCorr;
                maxCorrelation = maxCorr;
                correlationType = correlationType;
            };
            
            return {
                tokens = tokens;
                correlationMatrix = matrix;
                metadata = metadata;
            };
        };
        
        // Generate time series chart data for correlation over time
        public func generateCorrelationTimeSeriesChart(
            token1: Text,
            token2: Text,
            timeSeries1: TokenCorr.TokenTimeSeries,
            timeSeries2: TokenCorr.TokenTimeSeries,
            windowSize: Nat
        ) : TimeSeriesChartData {
            // Ensure time series are aligned
            let minSize = Nat.min(timeSeries1.timestamps.size(), timeSeries2.timestamps.size());
            
            if (minSize < windowSize) {
                return {
                    timestamps = [];
                    series = [];
                    metadata = {
                        title = "";
                        description = "";
                        xAxisLabel = "";
                        yAxisLabel = "";
                        timeFormat = "";
                    };
                };
            };
            
            // Calculate rolling correlation
            var timestamps = Buffer.Buffer<Time.Time>(minSize - windowSize + 1);
            var correlations = Buffer.Buffer<Float>(minSize - windowSize + 1);
            var prices1 = Buffer.Buffer<Float>(minSize);
            var prices2 = Buffer.Buffer<Float>(minSize);
            
            // Copy aligned time series
            for (i in Iter.range(0, minSize - 1)) {
                timestamps.add(timeSeries1.timestamps[i]);
                prices1.add(timeSeries1.prices[i]);
                prices2.add(timeSeries2.prices[i]);
            };
            
            // Calculate rolling correlations
            for (i in Iter.range(0, minSize - windowSize)) {
                let window1 = Array.tabulate<Float>(
                    windowSize,
                    func(j) { prices1.get(i + j) }
                );
                
                let window2 = Array.tabulate<Float>(
                    windowSize,
                    func(j) { prices2.get(i + j) }
                );
                
                // Use correlation analysis function from the module
                let correlation = correlationAnalysis.calculatePearsonCorrelation(window1, window2);
                correlations.add(correlation);
            };
            
            // Create series
            let corrSeries: TimeSeries = {
                name = token1 # " - " # token2 # " Correlation";
                values = Buffer.toArray(correlations);
                color = ?"#1f77b4";
                visible = true;
            };
            
            // Create metadata
            let metadata: TimeSeriesMetadata = {
                title = "Rolling Correlation Between " # token1 # " and " # token2;
                description = "Rolling " # Nat.toText(windowSize) # "-period correlation";
                xAxisLabel = "Date";
                yAxisLabel = "Correlation Coefficient";
                timeFormat = "MMM DD YYYY";
            };
            
            return {
                timestamps = Buffer.toArray(timestamps);
                series = [corrSeries];
                metadata = metadata;
            };
        };
        
        // Generate regime timeline visualization data
        public func generateRegimeTimeline() : ?RegimeTimelineData {
            switch (regimeDetection) {
                case (null) { return null; };
                case (?detector) {
                    let regimes = detector.getAllRegimes();
                    let transitions = detector.getAllTransitions();
                    
                    if (regimes.size() == 0) {
                        return null;
                    };
                    
                    // Convert regimes to timeline entries
                    var regimeEntries = Buffer.Buffer<RegimeTimelineEntry>(regimes.size());
                    
                    // Color palette for regimes
                    let colors = [
                        "#1f77b4", "#ff7f0e", "#2ca02c", "#d62728", "#9467bd",
                        "#8c564b", "#e377c2", "#7f7f7f", "#bcbd22", "#17becf"
                    ];
                    
                    for (i in Iter.range(0, regimes.size() - 1)) {
                        let regime = regimes[i];
                        
                        // Extract characteristics
                        var chars = Buffer.Buffer<(Text, Float)>(regime.characteristics.size());
                        
                        for (char in regime.characteristics.vals()) {
                            chars.add((char.name, char.value));
                        };
                        
                        let entry: RegimeTimelineEntry = {
                            id = regime.id;
                            label = regime.label;
                            startTime = regime.startTime;
                            endTime = regime.endTime;
                            color = colors[i % colors.size()];
                            characteristics = Buffer.toArray(chars);
                        };
                        
                        regimeEntries.add(entry);
                    };
                    
                    // Convert transitions to timeline entries
                    var transitionEntries = Buffer.Buffer<TransitionTimelineEntry>(transitions.size());
                    
                    for (transition in transitions.vals()) {
                        let entry: TransitionTimelineEntry = {
                            fromRegimeId = transition.fromRegimeId;
                            toRegimeId = transition.toRegimeId;
                            time = transition.transitionTime;
                            duration = transition.transitionDuration;
                            description = transition.description;
                        };
                        
                        transitionEntries.add(entry);
                    };
                    
                    // Find overall time range
                    var minTime = regimes[0].startTime;
                    var maxTime = Time.now();
                    
                    for (regime in regimes.vals()) {
                        if (regime.startTime < minTime) {
                            minTime := regime.startTime;
                        };
                        
                        switch (regime.endTime) {
                            case (?time) {
                                if (time > maxTime) {
                                    maxTime := time;
                                };
                            };
                            case (null) { /* Use current time */ };
                        };
                    };
                    
                    // Create metadata
                    let metadata: TimelineMetadata = {
                        title = "Market Regime Timeline";
                        description = "Timeline of market regimes and transitions";
                        startTime = minTime;
                        endTime = maxTime;
                        timeFormat = "MMM DD YYYY";
                    };
                    
                    return ?{
                        regimes = Buffer.toArray(regimeEntries);
                        transitions = Buffer.toArray(transitionEntries);
                        metadata = metadata;
                    };
                };
            };
        };
        
        // Convert visualization data to JSON
        public func networkGraphToJson(data: NetworkGraphData) : Text {
            var json = "{";
            
            // Add metadata
            json #= "\"metadata\":{";
            json #= "\"title\":\"" # data.metadata.title # "\",";
            json #= "\"description\":\"" # data.metadata.description # "\",";
            json #= "\"timestamp\":" # Int.toText(data.metadata.timestamp) # ",";
            json #= "\"nodeCount\":" # Nat.toText(data.metadata.nodeCount) # ",";
            json #= "\"edgeCount\":" # Nat.toText(data.metadata.edgeCount) # ",";
            
            // Add groups
            json #= "\"groups\":[";
            for (i in Iter.range(0, data.metadata.groups.size() - 1)) {
                if (i > 0) { json #= ","; };
                json #= "\"" # data.metadata.groups[i] # "\"";
            };
            json #= "]";
            
            json #= "},";
            
            // Add nodes
            json #= "\"nodes\":[";
            for (i in Iter.range(0, data.nodes.size() - 1)) {
                let node = data.nodes[i];
                
                if (i > 0) { json #= ","; };
                
                json #= "{";
                json #= "\"id\":\"" # node.id # "\",";
                json #= "\"label\":\"" # node.label # "\",";
                json #= "\"size\":" # Float.toText(node.size) # ",";
                json #= "\"group\":" # Nat.toText(node.group) # ",";
                
                // Add attributes
                json #= "\"attributes\":{";
                for (j in Iter.range(0, node.attributes.size() - 1)) {
                    let (key, value) = node.attributes[j];
                    
                    if (j > 0) { json #= ","; };
                    json #= "\"" # key # "\":\"" # value # "\"";
                };
                json #= "}";
                
                json #= "}";
            };
            json #= "],";
            
            // Add edges
            json #= "\"edges\":[";
            for (i in Iter.range(0, data.edges.size() - 1)) {
                let edge = data.edges[i];
                
                if (i > 0) { json #= ","; };
                
                json #= "{";
                json #= "\"source\":\"" # edge.source # "\",";
                json #= "\"target\":\"" # edge.target # "\",";
                json #= "\"weight\":" # Float.toText(edge.weight) # ",";
                json #= "\"type\":\"" # edge.type # "\",";
                
                // Add attributes
                json #= "\"attributes\":{";
                for (j in Iter.range(0, edge.attributes.size() - 1)) {
                    let (key, value) = edge.attributes[j];
                    
                    if (j > 0) { json #= ","; };
                    json #= "\"" # key # "\":\"" # value # "\"";
                };
                json #= "}";
                
                json #= "}";
            };
            json #= "]";
            
            json #= "}";
            return json;
        };
        
        // Convert heatmap data to JSON
        public func heatmapToJson(data: CorrelationHeatmapData) : Text {
            var json = "{";
            
            // Add metadata
            json #= "\"metadata\":{";
            json #= "\"title\":\"" # data.metadata.title # "\",";
            json #= "\"description\":\"" # data.metadata.description # "\",";
            json #= "\"timestamp\":" # Int.toText(data.metadata.timestamp) # ",";
            json #= "\"minCorrelation\":" # Float.toText(data.metadata.minCorrelation) # ",";
            json #= "\"maxCorrelation\":" # Float.toText(data.metadata.maxCorrelation) # ",";
            json #= "\"correlationType\":\"" # data.metadata.correlationType # "\"";
            json #= "},";
            
            // Add tokens
            json #= "\"tokens\":[";
            for (i in Iter.range(0, data.tokens.size() - 1)) {
                if (i > 0) { json #= ","; };
                json #= "\"" # data.tokens[i] # "\"";
            };
            json #= "],";
            
            // Add correlation matrix
            json #= "\"matrix\":[";
            for (i in Iter.range(0, data.correlationMatrix.size() - 1)) {
                if (i > 0) { json #= ","; };
                
                json #= "[";
                for (j in Iter.range(0, data.correlationMatrix[i].size() - 1)) {
                    if (j > 0) { json #= ","; };
                    json #= Float.toText(data.correlationMatrix[i][j]);
                };
                json #= "]";
            };
            json #= "]";
            
            json #= "}";
            return json;
        };
        
        // Convert time series chart data to JSON
        public func timeSeriesChartToJson(data: TimeSeriesChartData) : Text {
            var json = "{";
            
            // Add metadata
            json #= "\"metadata\":{";
            json #= "\"title\":\"" # data.metadata.title # "\",";
            json #= "\"description\":\"" # data.metadata.description # "\",";
            json #= "\"xAxisLabel\":\"" # data.metadata.xAxisLabel # "\",";
            json #= "\"yAxisLabel\":\"" # data.metadata.yAxisLabel # "\",";
            json #= "\"timeFormat\":\"" # data.metadata.timeFormat # "\"";
            json #= "},";
            
            // Add timestamps
            json #= "\"timestamps\":[";
            for (i in Iter.range(0, data.timestamps.size() - 1)) {
                if (i > 0) { json #= ","; };
                json #= Int.toText(data.timestamps[i]);
            };
            json #= "],";
            
            // Add series
            json #= "\"series\":[";
            for (i in Iter.range(0, data.series.size() - 1)) {
                let series = data.series[i];
                
                if (i > 0) { json #= ","; };
                
                json #= "{";
                json #= "\"name\":\"" # series.name # "\",";
                
                // Add values
                json #= "\"values\":[";
                for (j in Iter.range(0, series.values.size() - 1)) {
                    if (j > 0) { json #= ","; };
                    json #= Float.toText(series.values[j]);
                };
                json #= "],";
                
                // Add color if present
                switch (series.color) {
                    case (?color) {
                        json #= "\"color\":\"" # color # "\",";
                    };
                    case (null) {
                        json #= "\"color\":null,";
                    };
                };
                
                json #= "\"visible\":" # Bool.toText(series.visible);
                json #= "}";
            };
            json #= "]";
            
            json #= "}";
            return json;
        };
        
        // Convert regime timeline data to JSON
        public func regimeTimelineToJson(data: RegimeTimelineData) : Text {
            var json = "{";
            
            // Add metadata
            json #= "\"metadata\":{";
            json #= "\"title\":\"" # data.metadata.title # "\",";
            json #= "\"description\":\"" # data.metadata.description # "\",";
            json #= "\"startTime\":" # Int.toText(data.metadata.startTime) # ",";
            json #= "\"endTime\":" # Int.toText(data.metadata.endTime) # ",";
            json #= "\"timeFormat\":\"" # data.metadata.timeFormat # "\"";
            json #= "},";
            
            // Add regimes
            json #= "\"regimes\":[";
            for (i in Iter.range(0, data.regimes.size() - 1)) {
                let regime = data.regimes[i];
                
                if (i > 0) { json #= ","; };
                
                json #= "{";
                json #= "\"id\":\"" # regime.id # "\",";
                json #= "\"label\":\"" # regime.label # "\",";
                json #= "\"startTime\":" # Int.toText(regime.startTime) # ",";
                
                // Add end time if present
                switch (regime.endTime) {
                    case (?time) {
                        json #= "\"endTime\":" # Int.toText(time) # ",";
                    };
                    case (null) {
                        json #= "\"endTime\":null,";
                    };
                };
                
                json #= "\"color\":\"" # regime.color # "\",";
                
                // Add characteristics
                json #= "\"characteristics\":{";
                for (j in Iter.range(0, regime.characteristics.size() - 1)) {
                    let (name, value) = regime.characteristics[j];
                    
                    if (j > 0) { json #= ","; };
                    json #= "\"" # name # "\":" # Float.toText(value);
                };
                json #= "}";
                
                json #= "}";
            };
            json #= "],";
            
            // Add transitions
            json #= "\"transitions\":[";
            for (i in Iter.range(0, data.transitions.size() - 1)) {
                let transition = data.transitions[i];
                
                if (i > 0) { json #= ","; };
                
                json #= "{";
                json #= "\"fromRegimeId\":\"" # transition.fromRegimeId # "\",";
                json #= "\"toRegimeId\":\"" # transition.toRegimeId # "\",";
                json #= "\"time\":" # Int.toText(transition.time) # ",";
                json #= "\"duration\":" # Int.toText(transition.duration) # ",";
                json #= "\"description\":\"" # transition.description # "\"";
                json #= "}";
            };
            json #= "]";
            
            json #= "}";
            return json;
        };
    };
    
    // Utility function to create CorrelationVisualizer
    public func createVisualizer(
        correlationAnalysis: TokenCorr.TokenCorrelationAnalysis,
        clusterAnalysis: ?TokenCluster.TokenClusterAnalysis,
        regimeDetection: ?MarketRegime.MarketRegimeDetection
    ) : CorrelationVisualizer {
        return CorrelationVisualizer(correlationAnalysis, clusterAnalysis, regimeDetection);
    };
};

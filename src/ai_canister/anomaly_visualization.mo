/**
 * Anomaly Visualization Module
 * 
 * This module provides visualization capabilities for anomalies, including
 * timeline views, heatmaps, and network graphs showing relationships between
 * anomalies and tokens.
 * 
 * Part of Phase 5: Vector-Based Token Systems - Step 26
 */

import Array "mo:base/Array";
import Buffer "mo:base/Buffer";
import Debug "mo:base/Debug";
import Float "mo:base/Float";
import HashMap "mo:base/HashMap";
import Hash "mo:base/Hash";
import Iter "mo:base/Iter";
import List "mo:base/List";
import Nat "mo:base/Nat";
import Option "mo:base/Option";
import Order "mo:base/Order";
import Text "mo:base/Text";
import Time "mo:base/Time";
import Int "mo:base/Int";

import AnomalyDetection "advanced_anomaly_detection";
import TokenSecurity "token_security_monitoring";

module {
    /// Visualization types for anomaly data
    public type VisualizationType = {
        #timeline;      // Timeline of anomalies over time
        #heatmap;       // Heatmap showing intensity of anomalies
        #networkGraph;  // Network graph showing relationships
        #scatterPlot;   // Scatter plot of anomaly metrics
        #riskDashboard; // Risk dashboard with multiple views
    };

    /// Timeline point for visualization
    public type TimelinePoint = {
        timestamp: Time.Time;
        value: Float;
        label: Text;
        anomalyId: ?Text;
        color: Text; // CSS color
        size: Nat;  // Size of point
    };

    /// Timeline visualization data
    public type TimelineVisualization = {
        title: Text;
        subtitle: Text;
        xAxisLabel: Text;
        yAxisLabel: Text;
        series: [TimelineSeries];
    };

    /// Timeline series data
    public type TimelineSeries = {
        name: Text;
        data: [TimelinePoint];
        color: Text;
    };

    /// Heatmap cell for visualization
    public type HeatmapCell = {
        x: Text; // X-axis label
        y: Text; // Y-axis label
        value: Float; // Intensity (0-1)
        label: Text; // Tooltip label
        anomalyId: ?Text; // Associated anomaly
    };

    /// Heatmap visualization data
    public type HeatmapVisualization = {
        title: Text;
        subtitle: Text;
        xAxisLabel: Text;
        yAxisLabel: Text;
        xCategories: [Text];
        yCategories: [Text];
        cells: [HeatmapCell];
        colorScale: [Text]; // CSS colors for gradient
    };

    /// Network graph node
    public type NetworkNode = {
        id: Text;
        label: Text;
        type: {#token; #anomaly; #incident; #chain};
        size: Float;
        color: Text;
        attributes: [(Text, Text)]; // Key-value pairs
    };

    /// Network graph edge
    public type NetworkEdge = {
        source: Text; // Source node ID
        target: Text; // Target node ID
        weight: Float; // Edge weight/thickness
        label: ?Text; // Edge label
        color: Text; // Edge color
        type: Text; // Relationship type
    };

    /// Network graph visualization
    public type NetworkGraphVisualization = {
        title: Text;
        subtitle: Text;
        nodes: [NetworkNode];
        edges: [NetworkEdge];
        layout: {#force; #circular; #hierarchical; #radial};
        clusterBy: ?Text; // Field to cluster by
    };

    /// Risk dashboard visualization
    public type RiskDashboardVisualization = {
        title: Text;
        timestamp: Time.Time;
        summary: {
            totalAnomalies: Nat;
            criticalCount: Nat;
            highCount: Nat;
            mediumCount: Nat;
            lowCount: Nat;
            riskScore: Float; // 0-100
        };
        topRisks: [RiskItem];
        recentAnomalies: [AnomalyDetection.AnomalyRecord];
        timeline: TimelineVisualization;
        riskByType: HeatmapVisualization;
        riskNetwork: NetworkGraphVisualization;
    };

    /// Risk item for dashboard
    public type RiskItem = {
        tokenId: Text;
        riskScore: Float;
        riskLevel: {#critical; #high; #medium; #low; #minimal};
        riskFactors: [Text];
    };

    /// Main class for anomaly visualization
    public class AnomalyVisualization(
        anomalyDetection: AnomalyDetection.AnomalyDetection,
        securityMonitoring: TokenSecurity.TokenSecurityMonitoring
    ) {
        
        // Generate a timeline visualization of anomalies
        public func generateAnomalyTimeline(
            tokenIds: [Text],
            timeRange: (Time.Time, Time.Time),
            anomalyTypes: ?[AnomalyDetection.AnomalyType]
        ) : TimelineVisualization {
            let series = Buffer.Buffer<TimelineSeries>(tokenIds.size());
            
            for (tokenId in tokenIds.vals()) {
                // Get anomalies for this token
                let tokenAnomalies = anomalyDetection.getAnomaliesForToken(tokenId);
                
                // Filter by time range and types
                let filteredAnomalies = Array.filter<AnomalyDetection.AnomalyRecord>(
                    tokenAnomalies,
                    func(anomaly) {
                        let inTimeRange = anomaly.detectionTime >= timeRange.0 and 
                                        anomaly.detectionTime <= timeRange.1;
                        
                        let matchesType = switch (anomalyTypes) {
                            case (null) { true };
                            case (?types) {
                                Array.find<AnomalyDetection.AnomalyType>(
                                    types,
                                    func(t) { 
                                        // Compare types (simplified comparison)
                                        switch (t, anomaly.anomalyType) {
                                            case (#priceSpike, #priceSpike) { true };
                                            case (#volumeSpike, #volumeSpike) { true };
                                            case (#liquidityChange, #liquidityChange) { true };
                                            case (#walletActivity, #walletActivity) { true };
                                            case (#tradingPattern, #tradingPattern) { true };
                                            case (#smartContract, #smartContract) { true };
                                            case (#networkActivity, #networkActivity) { true };
                                            case (#correlationBreak, #correlationBreak) { true };
                                            case (#fundamentalShift, #fundamentalShift) { true };
                                            case (#sentimentShift, #sentimentShift) { true };
                                            case (_, _) { false };
                                        }
                                    }
                                ) != null
                            };
                        };
                        
                        inTimeRange and matchesType
                    }
                );
                
                // Generate points for this token
                let points = Buffer.Buffer<TimelinePoint>(filteredAnomalies.size());
                
                for (anomaly in filteredAnomalies.vals()) {
                    // Determine color based on severity
                    let color = switch (anomaly.severity) {
                        case (#critical) { "#FF0000" }; // Red
                        case (#high) { "#FF6600" };     // Orange
                        case (#medium) { "#FFCC00" };   // Yellow
                        case (#low) { "#66CC00" };      // Green
                        case (#info) { "#0099FF" };     // Blue
                    };
                    
                    // Determine size based on confidence
                    let size = switch (anomaly.confidence) {
                        case (#veryHigh) { 10 };
                        case (#high) { 8 };
                        case (#medium) { 6 };
                        case (#low) { 4 };
                        case (#veryLow) { 2 };
                    };
                    
                    // Create point
                    points.add({
                        timestamp = anomaly.detectionTime;
                        value = switch (anomaly.anomalyType) {
                            case (#priceSpike) { 1.0 };
                            case (#volumeSpike) { 0.8 };
                            case (#liquidityChange) { 0.6 };
                            case (#walletActivity) { 0.4 };
                            case (#tradingPattern) { 0.5 };
                            case (#smartContract) { 0.7 };
                            case (#networkActivity) { 0.3 };
                            case (#correlationBreak) { 0.6 };
                            case (#fundamentalShift) { 0.9 };
                            case (#sentimentShift) { 0.5 };
                        };
                        label = anomalyTypeToText(anomaly.anomalyType) # " - " # 
                                severityToText(anomaly.severity);
                        anomalyId = ?anomaly.id;
                        color = color;
                        size = size;
                    });
                };
                
                // Add series for this token
                series.add({
                    name = tokenId;
                    data = Buffer.toArray(points);
                    color = "#" # Text.substring(tokenId, 0, 6); // Use part of tokenId as color
                });
            };
            
            // Create timeline visualization
            return {
                title = "Anomaly Timeline for " # Int.toText(tokenIds.size()) # " Token(s)";
                subtitle = "From " # timeToText(timeRange.0) # " to " # timeToText(timeRange.1);
                xAxisLabel = "Time";
                yAxisLabel = "Anomaly Significance";
                series = Buffer.toArray(series);
            };
        };
        
        // Generate a heatmap visualization of anomalies
        public func generateAnomalyHeatmap(
            tokenIds: [Text],
            anomalyTypes: [AnomalyDetection.AnomalyType],
            timeRange: (Time.Time, Time.Time)
        ) : HeatmapVisualization {
            // Define x-axis as tokens
            let xCategories = tokenIds;
            
            // Define y-axis as anomaly types
            let yCategories = Array.map<AnomalyDetection.AnomalyType, Text>(
                anomalyTypes,
                anomalyTypeToText
            );
            
            // Prepare cells
            let cells = Buffer.Buffer<HeatmapCell>(xCategories.size() * yCategories.size());
            
            // For each token and anomaly type, calculate intensity
            for (tokenIndex in Iter.range(0, xCategories.size() - 1)) {
                let tokenId = xCategories[tokenIndex];
                let tokenAnomalies = anomalyDetection.getAnomaliesForToken(tokenId);
                
                // Filter by time range
                let filteredAnomalies = Array.filter<AnomalyDetection.AnomalyRecord>(
                    tokenAnomalies,
                    func(anomaly) {
                        anomaly.detectionTime >= timeRange.0 and 
                        anomaly.detectionTime <= timeRange.1
                    }
                );
                
                // Calculate intensity for each type
                for (typeIndex in Iter.range(0, anomalyTypes.size() - 1)) {
                    let anomalyType = anomalyTypes[typeIndex];
                    
                    // Count anomalies of this type
                    let matchingAnomalies = Array.filter<AnomalyDetection.AnomalyRecord>(
                        filteredAnomalies,
                        func(anomaly) {
                            // Compare types (simplified comparison)
                            switch (anomaly.anomalyType, anomalyType) {
                                case (#priceSpike, #priceSpike) { true };
                                case (#volumeSpike, #volumeSpike) { true };
                                case (#liquidityChange, #liquidityChange) { true };
                                case (#walletActivity, #walletActivity) { true };
                                case (#tradingPattern, #tradingPattern) { true };
                                case (#smartContract, #smartContract) { true };
                                case (#networkActivity, #networkActivity) { true };
                                case (#correlationBreak, #correlationBreak) { true };
                                case (#fundamentalShift, #fundamentalShift) { true };
                                case (#sentimentShift, #sentimentShift) { true };
                                case (_, _) { false };
                            }
                        }
                    );
                    
                    // Calculate intensity (0-1)
                    let intensity: Float = if (matchingAnomalies.size() == 0) {
                        0.0
                    } else {
                        // Weight by severity
                        var sevValue: Float = 0.0;
                        for (anomaly in matchingAnomalies.vals()) {
                            sevValue += switch (anomaly.severity) {
                                case (#critical) { 1.0 };
                                case (#high) { 0.8 };
                                case (#medium) { 0.5 };
                                case (#low) { 0.3 };
                                case (#info) { 0.1 };
                            };
                        };
                        
                        // Cap at 1.0
                        Float.min(1.0, sevValue / 3.0)
                    };
                    
                    // Create cell
                    cells.add({
                        x = tokenId;
                        y = yCategories[typeIndex];
                        value = intensity;
                        label = if (matchingAnomalies.size() == 0) {
                            "No anomalies"
                        } else {
                            Int.toText(matchingAnomalies.size()) # " " # 
                            yCategories[typeIndex] # " anomalies"
                        };
                        anomalyId = switch (Array.sort<AnomalyDetection.AnomalyRecord>(
                            matchingAnomalies,
                            func(a, b) {
                                if (a.detectionTime > b.detectionTime) { #less }
                                else if (a.detectionTime < b.detectionTime) { #greater }
                                else { #equal }
                            }
                        )[0]?) {
                            case (?mostRecent) { ?mostRecent.id };
                            case (null) { null };
                        };
                    });
                };
            };
            
            // Create heatmap visualization
            return {
                title = "Anomaly Heatmap by Token and Type";
                subtitle = "From " # timeToText(timeRange.0) # " to " # timeToText(timeRange.1);
                xAxisLabel = "Token";
                yAxisLabel = "Anomaly Type";
                xCategories = xCategories;
                yCategories = yCategories;
                cells = Buffer.toArray(cells);
                colorScale = ["#FFFFFF", "#FFFFCC", "#FFEDA0", "#FED976", "#FEB24C", 
                               "#FD8D3C", "#FC4E2A", "#E31A1C", "#BD0026", "#800026"];
            };
        };
        
        // Generate a network graph of anomalies and tokens
        public func generateAnomalyNetwork(
            tokenIds: [Text],
            maxAnomalies: Nat,
            includeSecurityIncidents: Bool
        ) : NetworkGraphVisualization {
            // Prepare nodes and edges
            let nodes = Buffer.Buffer<NetworkNode>(tokenIds.size() + maxAnomalies);
            let edges = Buffer.Buffer<NetworkEdge>(tokenIds.size() * 2);
            
            // Add token nodes
            for (tokenId in tokenIds.vals()) {
                nodes.add({
                    id = tokenId;
                    label = tokenId;
                    type = #token;
                    size = 1.0;
                    color = "#0099FF"; // Blue
                    attributes = [];
                });
                
                // Get anomalies for this token
                let tokenAnomalies = anomalyDetection.getAnomaliesForToken(tokenId);
                
                // Sort by severity and recency
                let sortedAnomalies = Array.sort<AnomalyDetection.AnomalyRecord>(
                    tokenAnomalies,
                    func(a, b) {
                        let aSevValue = switch (a.severity) {
                            case (#critical) { 4 };
                            case (#high) { 3 };
                            case (#medium) { 2 };
                            case (#low) { 1 };
                            case (#info) { 0 };
                        };
                        
                        let bSevValue = switch (b.severity) {
                            case (#critical) { 4 };
                            case (#high) { 3 };
                            case (#medium) { 2 };
                            case (#low) { 1 };
                            case (#info) { 0 };
                        };
                        
                        if (aSevValue > bSevValue) { #less }
                        else if (aSevValue < bSevValue) { #greater }
                        else {
                            if (a.detectionTime > b.detectionTime) { #less }
                            else if (a.detectionTime < b.detectionTime) { #greater }
                            else { #equal }
                        }
                    }
                );
                
                // Take top anomalies
                let limit = Nat.min(sortedAnomalies.size(), maxAnomalies);
                let topAnomalies = Array.tabulate<AnomalyDetection.AnomalyRecord>(
                    limit,
                    func(i) { sortedAnomalies[i] }
                );
                
                // Add anomaly nodes and edges
                for (anomaly in topAnomalies.vals()) {
                    // Determine color based on severity
                    let color = switch (anomaly.severity) {
                        case (#critical) { "#FF0000" }; // Red
                        case (#high) { "#FF6600" };     // Orange
                        case (#medium) { "#FFCC00" };   // Yellow
                        case (#low) { "#66CC00" };      // Green
                        case (#info) { "#0099FF" };     // Blue
                    };
                    
                    // Determine size based on confidence
                    let size = switch (anomaly.confidence) {
                        case (#veryHigh) { 1.0 };
                        case (#high) { 0.8 };
                        case (#medium) { 0.6 };
                        case (#low) { 0.4 };
                        case (#veryLow) { 0.2 };
                    };
                    
                    // Add anomaly node
                    nodes.add({
                        id = anomaly.id;
                        label = anomalyTypeToText(anomaly.anomalyType) # " " # 
                                severityToText(anomaly.severity);
                        type = #anomaly;
                        size = size;
                        color = color;
                        attributes = [
                            ("detectionTime", Int.toText(anomaly.detectionTime)),
                            ("status", anomalyStatusToText(anomaly.status))
                        ];
                    });
                    
                    // Add edge from token to anomaly
                    edges.add({
                        source = tokenId;
                        target = anomaly.id;
                        weight = 1.0;
                        label = null;
                        color = color;
                        type = "has_anomaly";
                    });
                    
                    // Add edges between related anomalies
                    let relatedAnomalies = anomalyDetection.findCorrelatedAnomalies(anomaly.id);
                    for (related in relatedAnomalies.vals()) {
                        edges.add({
                            source = anomaly.id;
                            target = related.id;
                            weight = 0.5;
                            label = ?("Correlated");
                            color = "#999999"; // Gray
                            type = "correlated";
                        });
                    };
                };
                
                // Add security incidents if requested
                if (includeSecurityIncidents) {
                    let incidents = securityMonitoring.getIncidentsForToken(tokenId);
                    
                    for (incident in incidents.vals()) {
                        // Add incident node
                        nodes.add({
                            id = incident.id;
                            label = "Security Incident: " # incidentTypeToText(incident.incidentType);
                            type = #incident;
                            size = 1.2;
                            color = "#FF0000"; // Red
                            attributes = [
                                ("timestamp", Int.toText(incident.timestamp)),
                                ("status", incidentStatusToText(incident.status)),
                                ("financialLoss", Float.toText(incident.impact.financialLoss))
                            ];
                        });
                        
                        // Add edge from token to incident
                        edges.add({
                            source = tokenId;
                            target = incident.id;
                            weight = 1.5;
                            label = ?("Security Incident");
                            color = "#FF0000"; // Red
                            type = "security_incident";
                        });
                        
                        // Add edges to related anomalies
                        for (anomalyId in incident.relatedAnomalies.vals()) {
                            edges.add({
                                source = incident.id;
                                target = anomalyId;
                                weight = 1.0;
                                label = ?("Related");
                                color = "#990000"; // Dark red
                                type = "related_anomaly";
                            });
                        };
                    };
                };
            };
            
            // Create network visualization
            return {
                title = "Anomaly Network for " # Int.toText(tokenIds.size()) # " Token(s)";
                subtitle = "Showing top " # Int.toText(maxAnomalies) # " anomalies per token";
                nodes = Buffer.toArray(nodes);
                edges = Buffer.toArray(edges);
                layout = #force;
                clusterBy = ?"type";
            };
        };
        
        // Generate a comprehensive risk dashboard
        public func generateRiskDashboard(
            tokenIds: [Text],
            timeRange: (Time.Time, Time.Time)
        ) : RiskDashboardVisualization {
            // Get all anomalies for these tokens
            var totalAnomalies: Nat = 0;
            var criticalCount: Nat = 0;
            var highCount: Nat = 0;
            var mediumCount: Nat = 0;
            var lowCount: Nat = 0;
            
            let recentAnomalies = Buffer.Buffer<AnomalyDetection.AnomalyRecord>(50);
            
            for (tokenId in tokenIds.vals()) {
                let anomalies = anomalyDetection.getAnomaliesForToken(tokenId);
                
                // Filter by time range
                let filteredAnomalies = Array.filter<AnomalyDetection.AnomalyRecord>(
                    anomalies,
                    func(anomaly) {
                        anomaly.detectionTime >= timeRange.0 and 
                        anomaly.detectionTime <= timeRange.1
                    }
                );
                
                totalAnomalies += filteredAnomalies.size();
                
                // Count by severity
                for (anomaly in filteredAnomalies.vals()) {
                    switch (anomaly.severity) {
                        case (#critical) { criticalCount += 1 };
                        case (#high) { highCount += 1 };
                        case (#medium) { mediumCount += 1 };
                        case (#low) { lowCount += 1 };
                        case (#info) {};
                    };
                    
                    // Add to recent anomalies
                    recentAnomalies.add(anomaly);
                };
            };
            
            // Sort recent anomalies by time (newest first)
            let sortedAnomalies = Array.sort<AnomalyDetection.AnomalyRecord>(
                Buffer.toArray(recentAnomalies),
                func(a, b) {
                    if (a.detectionTime > b.detectionTime) { #less }
                    else if (a.detectionTime < b.detectionTime) { #greater }
                    else { #equal }
                }
            );
            
            // Get top 10 most recent
            let topRecent = Array.tabulate<AnomalyDetection.AnomalyRecord>(
                Nat.min(sortedAnomalies.size(), 10),
                func(i) { sortedAnomalies[i] }
            );
            
            // Calculate risk score based on anomaly counts
            let riskScore: Float = 
                (Float.fromInt(criticalCount) * 25.0 + 
                Float.fromInt(highCount) * 10.0 + 
                Float.fromInt(mediumCount) * 3.0 + 
                Float.fromInt(lowCount) * 1.0) / 
                Float.fromInt(1 + Nat.max(1, tokenIds.size()));
            
            let cappedRiskScore = Float.min(100.0, riskScore);
            
            // Generate top risks
            let topRisks = Buffer.Buffer<RiskItem>(tokenIds.size());
            
            for (tokenId in tokenIds.vals()) {
                // Get security assessment
                let assessment = switch (securityMonitoring.getSecurityAssessment(tokenId)) {
                    case (null) { 
                        // Create default if not available
                        {
                            tokenId = tokenId;
                            riskScore = 10.0;
                            riskFactors = [];
                            riskLevel = #low;
                        }
                    };
                    case (?assessment) {
                        // Convert to risk item
                        {
                            tokenId = tokenId;
                            riskScore = assessment.overallRiskScore;
                            riskFactors = Array.map<TokenSecurity.SecurityRisk, Text>(
                                assessment.contractRisks,
                                func(risk) { securityRiskToText(risk.riskType) }
                            );
                            riskLevel = if (assessment.overallRiskScore > 75.0) { #critical }
                                      else if (assessment.overallRiskScore > 50.0) { #high }
                                      else if (assessment.overallRiskScore > 25.0) { #medium }
                                      else if (assessment.overallRiskScore > 10.0) { #low }
                                      else { #minimal };
                        }
                    };
                };
                
                topRisks.add(assessment);
            };
            
            // Sort risks by score (highest first)
            let sortedRisks = Array.sort<RiskItem>(
                Buffer.toArray(topRisks),
                func(a, b) {
                    if (a.riskScore > b.riskScore) { #less }
                    else if (a.riskScore < b.riskScore) { #greater }
                    else { #equal }
                }
            );
            
            // Generate timeline
            let timeline = generateAnomalyTimeline(
                tokenIds,
                timeRange,
                null
            );
            
            // Generate heatmap
            let heatmap = generateAnomalyHeatmap(
                tokenIds,
                [#priceSpike, #volumeSpike, #liquidityChange, 
                 #tradingPattern, #smartContract],
                timeRange
            );
            
            // Generate network
            let network = generateAnomalyNetwork(
                tokenIds,
                5,
                true
            );
            
            // Create dashboard
            return {
                title = "Risk Dashboard for " # Int.toText(tokenIds.size()) # " Token(s)";
                timestamp = Time.now();
                summary = {
                    totalAnomalies = totalAnomalies;
                    criticalCount = criticalCount;
                    highCount = highCount;
                    mediumCount = mediumCount;
                    lowCount = lowCount;
                    riskScore = cappedRiskScore;
                };
                topRisks = sortedRisks;
                recentAnomalies = topRecent;
                timeline = timeline;
                riskByType = heatmap;
                riskNetwork = network;
            };
        };
        
        // Helper: Convert time to text format
        private func timeToText(timestamp: Time.Time) : Text {
            // Simple conversion for demo purposes
            // Would implement proper formatting in production
            Int.toText(timestamp / 1_000_000_000) # "s"
        };
        
        // Helper: Convert anomaly type to text
        private func anomalyTypeToText(anomalyType: AnomalyDetection.AnomalyType) : Text {
            switch (anomalyType) {
                case (#priceSpike) { "Price Spike" };
                case (#volumeSpike) { "Volume Spike" };
                case (#liquidityChange) { "Liquidity Change" };
                case (#walletActivity) { "Wallet Activity" };
                case (#tradingPattern) { "Trading Pattern" };
                case (#smartContract) { "Smart Contract" };
                case (#networkActivity) { "Network Activity" };
                case (#correlationBreak) { "Correlation Break" };
                case (#fundamentalShift) { "Fundamental Shift" };
                case (#sentimentShift) { "Sentiment Shift" };
            }
        };
        
        // Helper: Convert severity to text
        private func severityToText(severity: AnomalyDetection.SeverityLevel) : Text {
            switch (severity) {
                case (#critical) { "Critical" };
                case (#high) { "High" };
                case (#medium) { "Medium" };
                case (#low) { "Low" };
                case (#info) { "Info" };
            }
        };
        
        // Helper: Convert anomaly status to text
        private func anomalyStatusToText(status: AnomalyDetection.AnomalyStatus) : Text {
            switch (status) {
                case (#active) { "Active" };
                case (#resolved) { "Resolved" };
                case (#monitoring) { "Monitoring" };
                case (#verified) { "Verified" };
                case (#falseAlarm) { "False Alarm" };
            }
        };
        
        // Helper: Convert incident type to text
        private func incidentTypeToText(incidentType: {
            #exploit; #scam; #rugPull; #phishing;
            #accountHack; #flashLoan; #frontRunning; #other;
        }) : Text {
            switch (incidentType) {
                case (#exploit) { "Exploit" };
                case (#scam) { "Scam" };
                case (#rugPull) { "Rug Pull" };
                case (#phishing) { "Phishing" };
                case (#accountHack) { "Account Hack" };
                case (#flashLoan) { "Flash Loan Attack" };
                case (#frontRunning) { "Front Running" };
                case (#other) { "Other" };
            }
        };
        
        // Helper: Convert incident status to text
        private func incidentStatusToText(status: {
            #ongoing; #resolved; #mitigated; #unresolved;
        }) : Text {
            switch (status) {
                case (#ongoing) { "Ongoing" };
                case (#resolved) { "Resolved" };
                case (#mitigated) { "Mitigated" };
                case (#unresolved) { "Unresolved" };
            }
        };
        
        // Helper: Convert security risk type to text
        private func securityRiskToText(riskType: {
            #rugPull; #honeyPot; #flashLoanAttack; #oracleManipulation;
            #frontRunning; #accessControl; #reentrancy; #overflowUnderflow;
            #timelockBypass; #backdoor; #maliciousMinting;
        }) : Text {
            switch (riskType) {
                case (#rugPull) { "Rug Pull Risk" };
                case (#honeyPot) { "Honeypot Risk" };
                case (#flashLoanAttack) { "Flash Loan Attack Risk" };
                case (#oracleManipulation) { "Oracle Manipulation Risk" };
                case (#frontRunning) { "Front-Running Risk" };
                case (#accessControl) { "Access Control Issues" };
                case (#reentrancy) { "Reentrancy Vulnerability" };
                case (#overflowUnderflow) { "Overflow/Underflow Risk" };
                case (#timelockBypass) { "Timelock Bypass Risk" };
                case (#backdoor) { "Backdoor Risk" };
                case (#maliciousMinting) { "Malicious Minting Risk" };
            }
        };
    };
};

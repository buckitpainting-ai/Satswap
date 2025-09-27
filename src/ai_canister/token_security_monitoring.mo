/**
 * Token Security Monitoring Module
 * 
 * This module provides security monitoring for tokens, including smart contract
 * risk assessment, suspicious activity detection, and security incident tracking.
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

module {
    /// Smart contract security risk assessment
    public type SecurityRisk = {
        riskType: {
            #rugPull;            // Risk of rug pull (dev exits with funds)
            #honeyPot;           // Honeypot token (cannot sell)
            #flashLoanAttack;    // Vulnerability to flash loan attacks
            #oracleManipulation; // Oracle price manipulation risk
            #frontRunning;       // Front-running vulnerability
            #accessControl;      // Poor access control
            #reentrancy;         // Reentrancy vulnerability
            #overflowUnderflow;  // Integer overflow/underflow risk
            #timelockBypass;     // Timelock bypass vulnerability
            #backdoor;           // Backdoor in contract
            #maliciousMinting;   // Uncontrolled minting ability
        };
        severity: AnomalyDetection.SeverityLevel;
        confidence: AnomalyDetection.ConfidenceLevel;
        details: Text;
        detectionMethod: Text;
        detectionTime: Time.Time;
    };

    /// Contract audit information
    public type AuditInfo = {
        auditor: Text;
        auditDate: Time.Time;
        auditReport: Text;
        score: Float; // 0-100 audit score
        issues: [AuditIssue];
        verified: Bool;
    };

    /// Audit issue
    public type AuditIssue = {
        severity: AnomalyDetection.SeverityLevel;
        category: Text;
        description: Text;
        fixed: Bool;
        fixDetails: ?Text;
    };

    /// Security incident
    public type SecurityIncident = {
        id: Text;
        tokenId: Text;
        chainId: Text;
        incidentType: {
            #exploit;       // Contract exploit
            #scam;          // Scam/fraud
            #rugPull;       // Rug pull
            #phishing;      // Phishing attack
            #accountHack;   // Account compromise
            #flashLoan;     // Flash loan attack
            #frontRunning;  // Front-running attack
            #other;         // Other incident
        };
        severity: AnomalyDetection.SeverityLevel;
        timestamp: Time.Time;
        description: Text;
        impact: {
            financialLoss: Float;   // USD value lost
            usersAffected: ?Nat;    // Number of users affected
            marketsAffected: [Text]; // Affected markets
        };
        status: {
            #ongoing;    // Still in progress
            #resolved;   // Resolved
            #mitigated;  // Partially mitigated
            #unresolved; // No resolution
        };
        relatedAnomalies: [Text]; // IDs of related anomalies
    };

    /// Token security assessment
    public type TokenSecurityAssessment = {
        tokenId: Text;
        chainId: Text;
        overallRiskScore: Float; // 0-100, higher is riskier
        contractRisks: [SecurityRisk];
        auditInformation: ?AuditInfo;
        securityIncidents: [SecurityIncident];
        lastUpdated: Time.Time;
        recommendations: [Text];
        trustScore: Float; // 0-100, higher is more trustworthy
    };

    /// Main class for token security monitoring
    public class TokenSecurityMonitoring(anomalyDetection: AnomalyDetection.AnomalyDetection) {
        
        // Store security assessments by token ID
        private let securityAssessments = HashMap.HashMap<Text, TokenSecurityAssessment>(50, Text.equal, Text.hash);
        
        // Store incidents by ID
        private let incidents = HashMap.HashMap<Text, SecurityIncident>(100, Text.equal, Text.hash);
        
        // Store incidents by token ID
        private let incidentsByToken = HashMap.HashMap<Text, [SecurityIncident]>(50, Text.equal, Text.hash);
        
        // Initialize smart contract risk patterns
        private let riskPatterns = HashMap.HashMap<Text, Text>(20, Text.equal, Text.hash);
        
        // Initialize security monitoring
        public func initialize() {
            // Define common risk patterns (these would be more sophisticated in production)
            riskPatterns.put("rugPull", "ownerWithdraw|emergencyWithdraw|selfDestruct");
            riskPatterns.put("honeyPot", "cannotSell|blockSell|sellingDisabled");
            riskPatterns.put("flashLoan", "flashLoan|instantBorrow|noCollateral");
            riskPatterns.put("oracleManipulation", "singleOracle|manipulablePrice|noValidation");
            riskPatterns.put("frontRunning", "noSlippage|noDeadline|noMinReceived");
            riskPatterns.put("accessControl", "noOwnership|unsafeAdmin|missingModifiers");
            riskPatterns.put("reentrancy", "callBeforeState|externalCall|recursiveCall");
            riskPatterns.put("overflowUnderflow", "unsafeMath|noSafetyChecks|directCalculation");
            riskPatterns.put("timelockBypass", "noTimelock|bypassable|shortDelay");
            riskPatterns.put("backdoor", "hiddenFunction|obscuredCode|undocumentedFeature");
            riskPatterns.put("maliciousMinting", "unlimitedMint|noMintCap|bypassMintCheck");
        };
        
        // Assess token security based on contract code and behavior
        public func assessTokenSecurity(
            tokenId: Text,
            chainId: Text,
            contractCode: ?Text,
            tokenBehavior: [(Text, Float)]
        ) : TokenSecurityAssessment {
            // Check if we already have an assessment
            switch (securityAssessments.get(tokenId)) {
                case (?existing) {
                    // Update existing assessment
                    return updateSecurityAssessment(
                        existing,
                        contractCode,
                        tokenBehavior
                    );
                };
                case (null) {
                    // Create new assessment
                    return createSecurityAssessment(
                        tokenId,
                        chainId,
                        contractCode,
                        tokenBehavior
                    );
                };
            };
        };
        
        // Create a new security assessment
        private func createSecurityAssessment(
            tokenId: Text,
            chainId: Text,
            contractCode: ?Text,
            tokenBehavior: [(Text, Float)]
        ) : TokenSecurityAssessment {
            // Detect contract risks
            let risks = detectContractRisks(contractCode, tokenBehavior);
            
            // Calculate overall risk score
            let riskScore = calculateRiskScore(risks, tokenBehavior);
            
            // Calculate trust score (inverse of risk)
            let trustScore = 100.0 - riskScore;
            
            // Generate recommendations based on risks
            let recommendations = generateRecommendations(risks, tokenBehavior);
            
            // Get security incidents for this token
            let tokenIncidents = switch (incidentsByToken.get(tokenId)) {
                case (null) { [] };
                case (?incidents) { incidents };
            };
            
            // Create assessment
            let assessment: TokenSecurityAssessment = {
                tokenId = tokenId;
                chainId = chainId;
                overallRiskScore = riskScore;
                contractRisks = risks;
                auditInformation = null; // No audit yet
                securityIncidents = tokenIncidents;
                lastUpdated = Time.now();
                recommendations = recommendations;
                trustScore = trustScore;
            };
            
            // Store assessment
            securityAssessments.put(tokenId, assessment);
            
            return assessment;
        };
        
        // Update an existing security assessment
        private func updateSecurityAssessment(
            existing: TokenSecurityAssessment,
            contractCode: ?Text,
            tokenBehavior: [(Text, Float)]
        ) : TokenSecurityAssessment {
            // Detect contract risks
            let risks = detectContractRisks(contractCode, tokenBehavior);
            
            // Calculate overall risk score
            let riskScore = calculateRiskScore(risks, tokenBehavior);
            
            // Calculate trust score (inverse of risk)
            let trustScore = 100.0 - riskScore;
            
            // Generate recommendations based on risks
            let recommendations = generateRecommendations(risks, tokenBehavior);
            
            // Get security incidents for this token
            let tokenIncidents = switch (incidentsByToken.get(existing.tokenId)) {
                case (null) { [] };
                case (?incidents) { incidents };
            };
            
            // Create updated assessment
            let assessment: TokenSecurityAssessment = {
                tokenId = existing.tokenId;
                chainId = existing.chainId;
                overallRiskScore = riskScore;
                contractRisks = risks;
                auditInformation = existing.auditInformation;
                securityIncidents = tokenIncidents;
                lastUpdated = Time.now();
                recommendations = recommendations;
                trustScore = trustScore;
            };
            
            // Store assessment
            securityAssessments.put(existing.tokenId, assessment);
            
            return assessment;
        };
        
        // Detect contract risks from code and behavior
        private func detectContractRisks(
            contractCode: ?Text,
            tokenBehavior: [(Text, Float)]
        ) : [SecurityRisk] {
            let risks = Buffer.Buffer<SecurityRisk>(5);
            
            // Check for code-based risks if code is available
            switch (contractCode) {
                case (null) {};
                case (?code) {
                    // Check for each risk pattern
                    for ((riskName, pattern) in riskPatterns.entries()) {
                        if (Text.contains(code, #text pattern)) {
                            let riskType = textToRiskType(riskName);
                            
                            risks.add({
                                riskType = riskType;
                                severity = #medium;
                                confidence = #medium;
                                details = "Found pattern '" # pattern # "' in contract code";
                                detectionMethod = "Pattern matching";
                                detectionTime = Time.now();
                            });
                        };
                    };
                };
            };
            
            // Check for behavior-based risks
            for ((behaviorType, value) in tokenBehavior.vals()) {
                switch (behaviorType) {
                    case "priceVolatility" {
                        if (value > 0.3) { // 30% volatility
                            risks.add({
                                riskType = #rugPull;
                                severity = if (value > 0.5) { #high } else { #medium };
                                confidence = #medium;
                                details = "High price volatility (" # Float.toText(value * 100.0) # "%)";
                                detectionMethod = "Behavior analysis";
                                detectionTime = Time.now();
                            });
                        };
                    };
                    case "sellFee" {
                        if (value > 0.1) { // 10% sell fee
                            risks.add({
                                riskType = #honeyPot;
                                severity = if (value > 0.2) { #high } else { #medium };
                                confidence = #high;
                                details = "High sell fee (" # Float.toText(value * 100.0) # "%)";
                                detectionMethod = "Behavior analysis";
                                detectionTime = Time.now();
                            });
                        };
                    };
                    case "ownerConcentration" {
                        if (value > 0.5) { // 50% held by owner
                            risks.add({
                                riskType = #rugPull;
                                severity = if (value > 0.7) { #critical } else { #high };
                                confidence = #high;
                                details = "High owner concentration (" # Float.toText(value * 100.0) # "%)";
                                detectionMethod = "Behavior analysis";
                                detectionTime = Time.now();
                            });
                        };
                    };
                    case "liquidityLock" {
                        if (value < 0.5) { // Less than 50% locked
                            risks.add({
                                riskType = #rugPull;
                                severity = if (value < 0.2) { #high } else { #medium };
                                confidence = #medium;
                                details = "Low liquidity lock (" # Float.toText(value * 100.0) # "%)";
                                detectionMethod = "Behavior analysis";
                                detectionTime = Time.now();
                            });
                        };
                    };
                    case "slippageImpact" {
                        if (value > 0.1) { // 10% slippage impact
                            risks.add({
                                riskType = #frontRunning;
                                severity = if (value > 0.2) { #high } else { #medium };
                                confidence = #medium;
                                details = "High slippage impact (" # Float.toText(value * 100.0) # "%)";
                                detectionMethod = "Behavior analysis";
                                detectionTime = Time.now();
                            });
                        };
                    };
                    case _ {};
                };
            };
            
            return Buffer.toArray(risks);
        };
        
        // Calculate overall risk score
        private func calculateRiskScore(
            risks: [SecurityRisk],
            tokenBehavior: [(Text, Float)]
        ) : Float {
            if (risks.size() == 0) {
                return 10.0; // Base risk score even without detected risks
            };
            
            // Weight by severity
            var riskScore: Float = 0.0;
            
            for (risk in risks.vals()) {
                let severityScore = switch (risk.severity) {
                    case (#critical) { 40.0 };
                    case (#high) { 25.0 };
                    case (#medium) { 15.0 };
                    case (#low) { 5.0 };
                    case (#info) { 1.0 };
                };
                
                let confidenceMultiplier = switch (risk.confidence) {
                    case (#veryHigh) { 1.0 };
                    case (#high) { 0.8 };
                    case (#medium) { 0.6 };
                    case (#low) { 0.4 };
                    case (#veryLow) { 0.2 };
                };
                
                riskScore += severityScore * confidenceMultiplier;
            };
            
            // Add behavior factors
            for ((behaviorType, value) in tokenBehavior.vals()) {
                switch (behaviorType) {
                    case "priceVolatility" {
                        riskScore += value * 30.0;
                    };
                    case "ownerConcentration" {
                        riskScore += value * 40.0;
                    };
                    case "sellFee" {
                        riskScore += value * 50.0;
                    };
                    case "liquidityLock" {
                        riskScore += (1.0 - value) * 20.0;
                    };
                    case _ {};
                };
            };
            
            // Cap at 100
            return Float.min(100.0, riskScore);
        };
        
        // Generate recommendations based on risks
        private func generateRecommendations(
            risks: [SecurityRisk],
            tokenBehavior: [(Text, Float)]
        ) : [Text] {
            let recommendations = Buffer.Buffer<Text>(risks.size() + 3);
            
            // General recommendation
            if (risks.size() == 0) {
                recommendations.add("No significant security risks detected. Continue monitoring for changes.");
            } else {
                recommendations.add("Token has " # Int.toText(risks.size()) # " detected security risks. Exercise caution.");
            };
            
            // Risk-specific recommendations
            for (risk in risks.vals()) {
                switch (risk.riskType) {
                    case (#rugPull) {
                        recommendations.add("High rug pull risk: Limit position size and set tight stop losses.");
                    };
                    case (#honeyPot) {
                        recommendations.add("Potential honeypot: Test selling small amounts before larger investments.");
                    };
                    case (#flashLoanAttack) {
                        recommendations.add("Flash loan vulnerability: Monitor for large liquidity movements.");
                    };
                    case (#oracleManipulation) {
                        recommendations.add("Oracle manipulation risk: Check if price feeds are diversified and secure.");
                    };
                    case (#frontRunning) {
                        recommendations.add("Front-running vulnerability: Use limit orders and appropriate slippage protection.");
                    };
                    case (#accessControl) {
                        recommendations.add("Access control issues: Verify contract ownership and privilege limitations.");
                    };
                    case (#reentrancy) {
                        recommendations.add("Reentrancy vulnerability: Exercise caution with contract interactions.");
                    };
                    case (#overflowUnderflow) {
                        recommendations.add("Arithmetic vulnerability: Monitor for unusual token balance changes.");
                    };
                    case (#timelockBypass) {
                        recommendations.add("Timelock bypass risk: Check if governance changes require proper timelock.");
                    };
                    case (#backdoor) {
                        recommendations.add("Potential backdoor: Wait for thorough security audit before investing.");
                    };
                    case (#maliciousMinting) {
                        recommendations.add("Minting risk: Monitor total supply changes and dilution events.");
                    };
                };
            };
            
            // Behavior-specific recommendations
            for ((behaviorType, value) in tokenBehavior.vals()) {
                switch (behaviorType) {
                    case "ownerConcentration" {
                        if (value > 0.3) {
                            recommendations.add("High ownership concentration (" # 
                                Float.toText(value * 100.0) # 
                                "%): Watch for large sell events from team/founder wallets.");
                        };
                    };
                    case "liquidityLock" {
                        if (value < 0.8) {
                            recommendations.add("Inadequate liquidity locking (" # 
                                Float.toText(value * 100.0) # 
                                "%): Check if team plans to increase locked liquidity.");
                        };
                    };
                    case _ {};
                };
            };
            
            return Buffer.toArray(recommendations);
        };
        
        // Helper function to convert text to risk type
        private func textToRiskType(text: Text) : {
            #rugPull; #honeyPot; #flashLoanAttack; #oracleManipulation;
            #frontRunning; #accessControl; #reentrancy; #overflowUnderflow;
            #timelockBypass; #backdoor; #maliciousMinting;
        } {
            switch (text) {
                case "rugPull" { #rugPull };
                case "honeyPot" { #honeyPot };
                case "flashLoan" { #flashLoanAttack };
                case "oracleManipulation" { #oracleManipulation };
                case "frontRunning" { #frontRunning };
                case "accessControl" { #accessControl };
                case "reentrancy" { #reentrancy };
                case "overflowUnderflow" { #overflowUnderflow };
                case "timelockBypass" { #timelockBypass };
                case "backdoor" { #backdoor };
                case "maliciousMinting" { #maliciousMinting };
                case _ { #rugPull }; // Default
            }
        };
        
        // Record a security incident
        public func recordSecurityIncident(
            tokenId: Text,
            chainId: Text,
            incidentType: {
                #exploit; #scam; #rugPull; #phishing;
                #accountHack; #flashLoan; #frontRunning; #other;
            },
            severity: AnomalyDetection.SeverityLevel,
            description: Text,
            financialLoss: Float,
            usersAffected: ?Nat,
            marketsAffected: [Text]
        ) : SecurityIncident {
            let id = tokenId # "-" # chainId # "-" # Int.toText(Time.now());
            
            let incident: SecurityIncident = {
                id = id;
                tokenId = tokenId;
                chainId = chainId;
                incidentType = incidentType;
                severity = severity;
                timestamp = Time.now();
                description = description;
                impact = {
                    financialLoss = financialLoss;
                    usersAffected = usersAffected;
                    marketsAffected = marketsAffected;
                };
                status = #ongoing;
                relatedAnomalies = [];
            };
            
            // Store incident
            incidents.put(id, incident);
            
            // Add to token incidents
            switch (incidentsByToken.get(tokenId)) {
                case (null) {
                    incidentsByToken.put(tokenId, [incident]);
                };
                case (?existing) {
                    incidentsByToken.put(tokenId, Array.append(existing, [incident]));
                };
            };
            
            // Update token security assessment if exists
            switch (securityAssessments.get(tokenId)) {
                case (null) {};
                case (?assessment) {
                    let updatedAssessment: TokenSecurityAssessment = {
                        tokenId = assessment.tokenId;
                        chainId = assessment.chainId;
                        overallRiskScore = Float.min(100.0, assessment.overallRiskScore + 20.0);
                        contractRisks = assessment.contractRisks;
                        auditInformation = assessment.auditInformation;
                        securityIncidents = switch (incidentsByToken.get(tokenId)) {
                            case (null) { [incident] };
                            case (?incidents) { incidents };
                        };
                        lastUpdated = Time.now();
                        recommendations = Array.append(assessment.recommendations, [
                            "Security incident detected: " # description
                        ]);
                        trustScore = Float.max(0.0, assessment.trustScore - 20.0);
                    };
                    
                    securityAssessments.put(tokenId, updatedAssessment);
                };
            };
            
            // Look for anomalies that might be related
            let anomalies = anomalyDetection.getAnomaliesForToken(tokenId);
            let recentAnomalies = Array.filter<AnomalyDetection.AnomalyRecord>(
                anomalies,
                func(a) {
                    // Consider anomalies within 12 hours
                    let timeDiff = Int.abs(a.detectionTime - Time.now());
                    let twelveHours = 12 * 3600 * 1_000_000_000;
                    timeDiff < twelveHours
                }
            );
            
            // Link anomalies to incident
            if (recentAnomalies.size() > 0) {
                let anomalyIds = Array.map<AnomalyDetection.AnomalyRecord, Text>(
                    recentAnomalies,
                    func(a) { a.id }
                );
                
                let updatedIncident: SecurityIncident = {
                    id = incident.id;
                    tokenId = incident.tokenId;
                    chainId = incident.chainId;
                    incidentType = incident.incidentType;
                    severity = incident.severity;
                    timestamp = incident.timestamp;
                    description = incident.description;
                    impact = incident.impact;
                    status = incident.status;
                    relatedAnomalies = anomalyIds;
                };
                
                incidents.put(id, updatedIncident);
            };
            
            return incident;
        };
        
        // Update incident status
        public func updateIncidentStatus(
            incidentId: Text,
            newStatus: {#ongoing; #resolved; #mitigated; #unresolved}
        ) : Bool {
            switch (incidents.get(incidentId)) {
                case (null) {
                    return false;
                };
                case (?incident) {
                    let updatedIncident: SecurityIncident = {
                        id = incident.id;
                        tokenId = incident.tokenId;
                        chainId = incident.chainId;
                        incidentType = incident.incidentType;
                        severity = incident.severity;
                        timestamp = incident.timestamp;
                        description = incident.description;
                        impact = incident.impact;
                        status = newStatus;
                        relatedAnomalies = incident.relatedAnomalies;
                    };
                    
                    incidents.put(incidentId, updatedIncident);
                    
                    // Update in token map
                    switch (incidentsByToken.get(incident.tokenId)) {
                        case (null) {};
                        case (?tokenIncidents) {
                            let updatedIncidents = Array.map<SecurityIncident, SecurityIncident>(
                                tokenIncidents,
                                func(i) {
                                    if (i.id == incidentId) {
                                        updatedIncident
                                    } else {
                                        i
                                    }
                                }
                            );
                            
                            incidentsByToken.put(incident.tokenId, updatedIncidents);
                        };
                    };
                    
                    return true;
                };
            };
        };
        
        // Add audit information
        public func addAuditInformation(
            tokenId: Text,
            auditor: Text,
            auditDate: Time.Time,
            auditReport: Text,
            score: Float,
            issues: [AuditIssue],
            verified: Bool
        ) : Bool {
            switch (securityAssessments.get(tokenId)) {
                case (null) {
                    return false;
                };
                case (?assessment) {
                    let auditInfo: AuditInfo = {
                        auditor = auditor;
                        auditDate = auditDate;
                        auditReport = auditReport;
                        score = score;
                        issues = issues;
                        verified = verified;
                    };
                    
                    let updatedAssessment: TokenSecurityAssessment = {
                        tokenId = assessment.tokenId;
                        chainId = assessment.chainId;
                        overallRiskScore = assessment.overallRiskScore;
                        contractRisks = assessment.contractRisks;
                        auditInformation = ?auditInfo;
                        securityIncidents = assessment.securityIncidents;
                        lastUpdated = Time.now();
                        recommendations = assessment.recommendations;
                        trustScore = if (verified and score > 80.0) {
                            // Increase trust score for well-audited tokens
                            Float.min(100.0, assessment.trustScore + 10.0)
                        } else {
                            assessment.trustScore
                        };
                    };
                    
                    securityAssessments.put(tokenId, updatedAssessment);
                    return true;
                };
            };
        };
        
        // Get security assessment for a token
        public func getSecurityAssessment(tokenId: Text) : ?TokenSecurityAssessment {
            securityAssessments.get(tokenId);
        };
        
        // Get high risk tokens
        public func getHighRiskTokens(threshold: Float) : [TokenSecurityAssessment] {
            let highRisk = Buffer.Buffer<TokenSecurityAssessment>(10);
            
            for ((_, assessment) in securityAssessments.entries()) {
                if (assessment.overallRiskScore >= threshold) {
                    highRisk.add(assessment);
                };
            };
            
            return Buffer.toArray(highRisk);
        };
        
        // Get security incidents for a token
        public func getIncidentsForToken(tokenId: Text) : [SecurityIncident] {
            switch (incidentsByToken.get(tokenId)) {
                case (null) { [] };
                case (?incidents) { incidents };
            };
        };
        
        // Get all security incidents in a period
        public func getRecentIncidents(days: Nat) : [SecurityIncident] {
            let period = Int.fromNat(days) * 24 * 3600 * 1_000_000_000;
            let cutoff = Time.now() - period;
            
            let recent = Buffer.Buffer<SecurityIncident>(20);
            
            for ((_, incident) in incidents.entries()) {
                if (incident.timestamp >= cutoff) {
                    recent.add(incident);
                };
            };
            
            return Buffer.toArray(recent);
        };
    };
};

// Multi-Signature Governance System for Polyglot.fi
// Implements multi-sig controls and governance features

class GovernanceSecurityController {
    constructor() {
        this.adminCouncil = [
            'rdmx6-jaaaa-aaaah-qcaiq-cai', // Admin 1
            'rrkah-fqaaa-aaaah-qcaiq-cai', // Admin 2  
            'rbyiq-fqaaa-aaaah-qcaiq-cai'  // Admin 3
        ];
        this.requiredSignatures = 2; // 2 of 3 multisig
        this.pendingOperations = new Map();
        this.timelockDuration = 48 * 60 * 60 * 1000; // 48 hours
        this.governanceConfig = {
            multiSigEnabled: true,
            timelockEnabled: true,
            communityVotingEnabled: false, // Will be enabled in phase 2
            emergencyPauseEnabled: true
        };
        this.init();
    }

    async init() {
        console.log('🏛️ Governance Security Controller initializing...');
        await this.loadPendingOperations();
        this.startTimelockProcessor();
        console.log('✅ Multi-signature governance active');
    }

    // Multi-signature operation proposal
    async proposeOperation(operation, requester) {
        if (!this.isAuthorizedAdmin(requester)) {
            throw new Error('Unauthorized: Only admin council members can propose operations');
        }

        const proposalId = `prop_${Date.now()}_${Math.random().toString(36).substr(2, 9)}`;
        const proposal = {
            id: proposalId,
            operation,
            requester,
            signatures: [requester], // Proposer automatically signs
            required: this.requiredSignatures,
            status: 'pending',
            createdAt: Date.now(),
            executeAt: Date.now() + this.timelockDuration,
            description: this.getOperationDescription(operation)
        };

        this.pendingOperations.set(proposalId, proposal);
        await this.storePendingOperation(proposal);

        console.log(`📋 Governance proposal created: ${proposalId}`, proposal);
        
        // Notify other admins
        this.notifyAdminCouncil(proposal);
        
        return proposalId;
    }

    // Multi-signature approval
    async signOperation(proposalId, signer) {
        if (!this.isAuthorizedAdmin(signer)) {
            throw new Error('Unauthorized: Only admin council members can sign operations');
        }

        const proposal = this.pendingOperations.get(proposalId);
        if (!proposal) {
            throw new Error('Proposal not found');
        }

        if (proposal.signatures.includes(signer)) {
            throw new Error('Admin has already signed this proposal');
        }

        proposal.signatures.push(signer);
        proposal.lastUpdated = Date.now();

        // Check if enough signatures collected
        if (proposal.signatures.length >= this.requiredSignatures) {
            proposal.status = 'approved';
            console.log(`✅ Proposal approved: ${proposalId} (${proposal.signatures.length}/${this.requiredSignatures})`);
            
            // Still need to wait for timelock
            if (Date.now() >= proposal.executeAt) {
                await this.executeApprovedOperation(proposal);
            }
        }

        await this.storePendingOperation(proposal);
        this.notifyAdminCouncil(proposal, 'signature_added');
        
        return proposal;
    }

    // Timelock execution processor
    startTimelockProcessor() {
        setInterval(async () => {
            const currentTime = Date.now();
            
            for (const [id, proposal] of this.pendingOperations) {
                if (proposal.status === 'approved' && currentTime >= proposal.executeAt) {
                    try {
                        await this.executeApprovedOperation(proposal);
                        this.pendingOperations.delete(id);
                    } catch (error) {
                        console.error(`Failed to execute proposal ${id}:`, error);
                        proposal.status = 'failed';
                        proposal.error = error.message;
                    }
                }
            }
        }, 60000); // Check every minute
    }

    // Execute approved operations after timelock
    async executeApprovedOperation(proposal) {
        console.log(`⚡ Executing approved operation: ${proposal.id}`);
        
        const { operation } = proposal;
        
        try {
            switch (operation.type) {
                case 'UPDATE_SECURITY_PARAMS':
                    await this.updateSecurityParameters(operation.params);
                    break;
                case 'PAUSE_SYSTEM':
                    await this.pauseSystemComponent(operation.component);
                    break;
                case 'UPDATE_FEE_STRUCTURE':
                    await this.updateFeeStructure(operation.fees);
                    break;
                case 'ADD_ADMIN':
                    await this.addAdminToCouncil(operation.newAdmin);
                    break;
                case 'REMOVE_ADMIN':
                    await this.removeAdminFromCouncil(operation.adminToRemove);
                    break;
                case 'EMERGENCY_WITHDRAWAL':
                    await this.executeEmergencyWithdrawal(operation.details);
                    break;
                default:
                    throw new Error(`Unknown operation type: ${operation.type}`);
            }
            
            proposal.status = 'executed';
            proposal.executedAt = Date.now();
            
            console.log(`✅ Operation executed successfully: ${proposal.id}`);
            this.logGovernanceAction(proposal);
            
        } catch (error) {
            proposal.status = 'failed';
            proposal.error = error.message;
            console.error(`❌ Operation failed: ${proposal.id}`, error);
            throw error;
        }
    }

    // Security parameter updates (multi-sig required)
    async updateSecurityParameters(params) {
        const allowedParams = [
            'maxTransactionAmount',
            'suspiciousVelocityThreshold', 
            'crossChainThreshold',
            'failedLoginThreshold',
            'monitoringInterval'
        ];

        for (const [key, value] of Object.entries(params)) {
            if (!allowedParams.includes(key)) {
                throw new Error(`Parameter ${key} cannot be modified via governance`);
            }
            
            // Update security monitor thresholds
            if (window.securityMonitor && window.securityMonitor.thresholds) {
                window.securityMonitor.thresholds[key] = value;
            }
        }

        console.log('🔧 Security parameters updated:', params);
    }

    // System pause/resume (multi-sig required)
    async pauseSystemComponent(component) {
        const allowedComponents = [
            'trading',
            'nft-marketplace', 
            'launchpad',
            'cross-chain-bridge',
            'ai-services'
        ];

        if (!allowedComponents.includes(component)) {
            throw new Error(`Component ${component} cannot be paused via governance`);
        }

        // Pause the component
        localStorage.setItem(`governance_pause_${component}`, JSON.stringify({
            pausedAt: Date.now(),
            reason: 'Governance decision',
            pausedBy: 'admin_council'
        }));

        console.log(`⏸️ System component paused by governance: ${component}`);
    }

    // Emergency pause (single admin can trigger)
    async emergencyPause(component, admin, reason) {
        if (!this.isAuthorizedAdmin(admin)) {
            throw new Error('Unauthorized: Only admin council can trigger emergency pause');
        }

        const emergencyAction = {
            id: `emergency_${Date.now()}`,
            type: 'EMERGENCY_PAUSE',
            component,
            triggeredBy: admin,
            reason,
            timestamp: Date.now(),
            autoResumeAt: Date.now() + (4 * 60 * 60 * 1000) // 4 hours auto-resume
        };

        // Immediate pause without timelock
        localStorage.setItem(`emergency_pause_${component}`, JSON.stringify(emergencyAction));
        
        console.log(`🚨 EMERGENCY PAUSE ACTIVATED: ${component}`);
        console.log(`Reason: ${reason}`);
        
        // Notify all admins immediately
        this.notifyEmergencyAction(emergencyAction);
        
        // Schedule auto-resume
        setTimeout(() => {
            this.resumeFromEmergencyPause(component);
        }, 4 * 60 * 60 * 1000);

        return emergencyAction;
    }

    // Community voting (future implementation)
    async initiateCommunitryVote(proposal, requiredQuorum = 1000) {
        if (!this.governanceConfig.communityVotingEnabled) {
            throw new Error('Community voting not yet enabled');
        }

        // This would integrate with actual governance token voting
        const vote = {
            id: `vote_${Date.now()}`,
            proposal,
            requiredQuorum,
            votes: { for: 0, against: 0, abstain: 0 },
            voters: [],
            startTime: Date.now(),
            endTime: Date.now() + (7 * 24 * 60 * 60 * 1000), // 7 days
            status: 'active'
        };

        console.log('🗳️ Community vote initiated:', vote.id);
        return vote;
    }

    // Compliance and audit trail
    logGovernanceAction(proposal) {
        const auditLog = {
            timestamp: Date.now(),
            proposalId: proposal.id,
            operation: proposal.operation,
            signatures: proposal.signatures,
            executedAt: proposal.executedAt,
            status: proposal.status
        };

        // Store audit trail
        const auditKey = `governance_audit_${Date.now()}`;
        localStorage.setItem(auditKey, JSON.stringify(auditLog));
        
        // Add to permanent audit log
        this.addToAuditTrail(auditLog);
    }

    // Helper methods
    isAuthorizedAdmin(principal) {
        return this.adminCouncil.includes(principal);
    }

    getOperationDescription(operation) {
        const descriptions = {
            'UPDATE_SECURITY_PARAMS': 'Update security monitoring parameters',
            'PAUSE_SYSTEM': 'Pause system component for maintenance',
            'UPDATE_FEE_STRUCTURE': 'Modify platform fee structure',
            'ADD_ADMIN': 'Add new administrator to council',
            'REMOVE_ADMIN': 'Remove administrator from council',
            'EMERGENCY_WITHDRAWAL': 'Emergency fund withdrawal'
        };
        return descriptions[operation.type] || 'Unknown operation';
    }

    notifyAdminCouncil(proposal, eventType = 'new_proposal') {
        // Integration point for admin notifications
        console.log(`📧 Admin council notified: ${eventType} for proposal ${proposal.id}`);
        // Could integrate with Slack, email, etc.
    }

    async storePendingOperation(proposal) {
        localStorage.setItem(`pending_op_${proposal.id}`, JSON.stringify(proposal));
    }

    async loadPendingOperations() {
        // Load all pending operations from storage
        for (let i = 0; i < localStorage.length; i++) {
            const key = localStorage.key(i);
            if (key && key.startsWith('pending_op_')) {
                try {
                    const proposal = JSON.parse(localStorage.getItem(key));
                    this.pendingOperations.set(proposal.id, proposal);
                } catch (error) {
                    console.error('Failed to load pending operation:', key, error);
                }
            }
        }
        console.log(`📋 Loaded ${this.pendingOperations.size} pending governance operations`);
    }

    // Public API for integration
    getGovernanceStatus() {
        return {
            multiSigEnabled: this.governanceConfig.multiSigEnabled,
            adminCouncil: this.adminCouncil.length,
            requiredSignatures: this.requiredSignatures,
            pendingOperations: this.pendingOperations.size,
            timelockDuration: this.timelockDuration / (60 * 60 * 1000), // Convert to hours
            emergencyPauseEnabled: this.governanceConfig.emergencyPauseEnabled
        };
    }

    getPendingProposals() {
        return Array.from(this.pendingOperations.values())
            .map(p => ({
                id: p.id,
                description: p.description,
                signatures: p.signatures.length,
                required: p.required,
                status: p.status,
                executeAt: p.executeAt
            }));
    }
}

// Initialize governance controller
window.governanceController = new GovernanceSecurityController();

// Export for use in other modules
if (typeof module !== 'undefined' && module.exports) {
    module.exports = GovernanceSecurityController;
}

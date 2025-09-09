/**
 * 📊 PARTNERSHIP TRACKING DASHBOARD
 * Real-time monitoring system for corporate partnership outreach
 * Tracks progress, response rates, deal pipeline, and revenue projections
 */

class PartnershipTrackingDashboard {
  constructor() {
    this.partnerships = this.initializePartnerships();
    this.outreachActivities = [];
    this.responseTracking = {};
    this.dealPipeline = {};
    this.metrics = this.initializeMetrics();
    this.automatedReporting = true;
  }

  initializePartnerships() {
    return {
      'amazon.shop': {
        company: 'Amazon Inc.',
        domain: 'amazon.shop',
        annualValue: 100000000,
        fiveYearValue: 380000000,
        priority: 'highest',
        status: 'outreach_ready',
        contacts: 4,
        emailsSent: 0,
        responseRate: 0,
        lastActivity: null,
        nextAction: 'initial_outreach',
        probability: 15, // 15% success probability
        timeline: '90 days to agreement'
      },
      'tesla.musk': {
        company: 'Tesla Inc.',
        domain: 'tesla.musk',
        annualValue: 50000000,
        fiveYearValue: 190000000,
        priority: 'highest',
        status: 'outreach_ready',
        contacts: 4,
        emailsSent: 0,
        responseRate: 0,
        lastActivity: null,
        nextAction: 'twitter_engagement',
        probability: 25, // 25% success probability (Elon loves crypto/domains)
        timeline: '60 days to agreement'
      },
      'opensea.nft': {
        company: 'OpenSea',
        domain: 'opensea.nft',
        annualValue: 25000000,
        fiveYearValue: 94000000,
        priority: 'high',
        status: 'outreach_ready',
        contacts: 4,
        emailsSent: 0,
        responseRate: 0,
        lastActivity: null,
        nextAction: 'linkedin_connection',
        probability: 30, // 30% success probability (smaller company, natural fit)
        timeline: '45 days to agreement'
      },
      'superbowl.nfl': {
        company: 'National Football League',
        domain: 'superbowl.nfl',
        annualValue: 75000000,
        fiveYearValue: 275000000,
        priority: 'high',
        status: 'outreach_ready',
        contacts: 4,
        emailsSent: 0,
        responseRate: 0,
        lastActivity: null,
        nextAction: 'conference_networking',
        probability: 20, // 20% success probability (large organization, bureaucracy)
        timeline: '120 days to agreement'
      },
      'bitcoin.legend': {
        company: 'Bitcoin Industry',
        domain: 'bitcoin.legend',
        annualValue: 30000000,
        fiveYearValue: 113000000,
        priority: 'medium',
        status: 'outreach_ready',
        contacts: 4,
        emailsSent: 0,
        responseRate: 0,
        lastActivity: null,
        nextAction: 'crypto_community_engagement',
        probability: 35, // 35% success probability (crypto-native understanding)
        timeline: '75 days to agreement'
      },
      'uniswap.defi': {
        company: 'Uniswap Labs',
        domain: 'uniswap.defi',
        annualValue: 20000000,
        fiveYearValue: 76000000,
        priority: 'medium',
        status: 'outreach_ready',
        contacts: 4,
        emailsSent: 0,
        responseRate: 0,
        lastActivity: null,
        nextAction: 'defi_community_engagement',
        probability: 40, // 40% success probability (natural domain fit, smaller team)
        timeline: '30 days to agreement'
      }
    };
  }

  initializeMetrics() {
    return {
      totalPartnerships: 6,
      totalAnnualValue: 300000000,
      totalFiveYearValue: 1128000000,
      averageDealSize: 50000000,
      totalContacts: 24,
      totalEmailsScheduled: 96,
      overallResponseRate: 0,
      pipelineValue: 0,
      expectedRevenue: 0,
      activeCampaigns: 0,
      completedOutreach: 0,
      meetingsScheduled: 0,
      proposalsSent: 6,
      dealsInNegotiation: 0,
      signedDeals: 0
    };
  }

  logActivity(domain, activity) {
    const timestamp = new Date();
    const activityLog = {
      timestamp,
      domain,
      company: this.partnerships[domain].company,
      activity: activity.type,
      details: activity.details,
      contact: activity.contact,
      outcome: activity.outcome || 'pending',
      nextAction: activity.nextAction,
      priority: activity.priority || 'medium'
    };

    this.outreachActivities.push(activityLog);
    this.partnerships[domain].lastActivity = timestamp;
    
    // Update partnership status based on activity
    this.updatePartnershipStatus(domain, activity);
    
    console.log(`📝 Activity Logged: ${activity.type} for ${domain}`);
    return activityLog;
  }

  updatePartnershipStatus(domain, activity) {
    const partnership = this.partnerships[domain];
    
    switch (activity.type) {
      case 'email_sent':
        partnership.emailsSent++;
        partnership.status = 'outreach_active';
        break;
      case 'response_received':
        partnership.responseRate = (partnership.responseRate * partnership.emailsSent + 100) / (partnership.emailsSent + 1);
        partnership.status = 'engaged';
        break;
      case 'meeting_scheduled':
        partnership.status = 'meeting_scheduled';
        this.metrics.meetingsScheduled++;
        break;
      case 'proposal_sent':
        partnership.status = 'proposal_sent';
        break;
      case 'negotiation_started':
        partnership.status = 'negotiation';
        this.metrics.dealsInNegotiation++;
        break;
      case 'deal_signed':
        partnership.status = 'signed';
        this.metrics.signedDeals++;
        break;
      case 'deal_declined':
        partnership.status = 'declined';
        break;
    }

    this.updateMetrics();
  }

  updateMetrics() {
    // Recalculate pipeline value based on current status and probability
    let pipelineValue = 0;
    let expectedRevenue = 0;
    let activeCampaigns = 0;

    Object.values(this.partnerships).forEach(partnership => {
      if (['outreach_active', 'engaged', 'meeting_scheduled', 'proposal_sent', 'negotiation'].includes(partnership.status)) {
        activeCampaigns++;
        pipelineValue += partnership.annualValue;
        expectedRevenue += partnership.annualValue * (partnership.probability / 100);
      }
    });

    this.metrics.pipelineValue = pipelineValue;
    this.metrics.expectedRevenue = expectedRevenue;
    this.metrics.activeCampaigns = activeCampaigns;
    this.metrics.overallResponseRate = this.calculateOverallResponseRate();
  }

  calculateOverallResponseRate() {
    const totalEmails = Object.values(this.partnerships).reduce((sum, p) => sum + p.emailsSent, 0);
    if (totalEmails === 0) return 0;

    const responses = this.outreachActivities.filter(a => a.activity === 'response_received').length;
    return Math.round((responses / totalEmails) * 100 * 100) / 100; // Round to 2 decimal places
  }

  generateDashboard() {
    const dashboard = {
      timestamp: new Date(),
      summary: this.generateSummary(),
      partnerships: this.generatePartnershipStatus(),
      pipeline: this.generatePipelineAnalysis(),
      activities: this.generateActivitySummary(),
      recommendations: this.generateRecommendations(),
      nextActions: this.generateNextActions()
    };

    return dashboard;
  }

  generateSummary() {
    return {
      totalOpportunities: this.metrics.totalPartnerships,
      totalPotentialValue: `$${(this.metrics.totalAnnualValue / 1000000).toFixed(0)}M annually`,
      expectedRevenue: `$${(this.metrics.expectedRevenue / 1000000).toFixed(1)}M annually`,
      activeCampaigns: this.metrics.activeCampaigns,
      responseRate: `${this.metrics.overallResponseRate}%`,
      meetingsScheduled: this.metrics.meetingsScheduled,
      dealsInProgress: this.metrics.dealsInNegotiation,
      successRate: this.calculateSuccessRate(),
      topOpportunity: this.getTopOpportunity()
    };
  }

  generatePartnershipStatus() {
    return Object.entries(this.partnerships).map(([domain, partnership]) => ({
      domain,
      company: partnership.company,
      status: partnership.status,
      priority: partnership.priority,
      annualValue: `$${(partnership.annualValue / 1000000).toFixed(0)}M`,
      probability: `${partnership.probability}%`,
      expectedValue: `$${(partnership.annualValue * partnership.probability / 100 / 1000000).toFixed(1)}M`,
      contactsMade: partnership.emailsSent,
      responseRate: `${partnership.responseRate.toFixed(1)}%`,
      lastActivity: partnership.lastActivity ? partnership.lastActivity.toDateString() : 'None',
      nextAction: partnership.nextAction,
      timeline: partnership.timeline
    }));
  }

  generatePipelineAnalysis() {
    const stages = {
      outreach_ready: 0,
      outreach_active: 0,
      engaged: 0,
      meeting_scheduled: 0,
      proposal_sent: 0,
      negotiation: 0,
      signed: 0,
      declined: 0
    };

    const stageValues = {
      outreach_ready: 0,
      outreach_active: 0,
      engaged: 0,
      meeting_scheduled: 0,
      proposal_sent: 0,
      negotiation: 0,
      signed: 0,
      declined: 0
    };

    Object.values(this.partnerships).forEach(partnership => {
      stages[partnership.status]++;
      stageValues[partnership.status] += partnership.annualValue;
    });

    return {
      stages,
      stageValues: Object.entries(stageValues).reduce((acc, [stage, value]) => {
        acc[stage] = `$${(value / 1000000).toFixed(0)}M`;
        return acc;
      }, {}),
      conversionFunnel: this.generateConversionFunnel(),
      projectedClosures: this.projectClosures()
    };
  }

  generateConversionFunnel() {
    const total = this.metrics.totalPartnerships;
    return {
      totalOpportunities: total,
      activeOutreach: Math.round(total * 0.8), // 80% will have active outreach
      receivedResponses: Math.round(total * 0.3), // 30% response rate target
      scheduledMeetings: Math.round(total * 0.2), // 20% meeting rate
      sentProposals: Math.round(total * 0.15), // 15% proposal stage
      inNegotiation: Math.round(total * 0.1), // 10% negotiation stage
      signedDeals: Math.round(total * 0.05) // 5% success rate (conservative)
    };
  }

  projectClosures() {
    const projections = [];
    const currentDate = new Date();
    
    Object.entries(this.partnerships).forEach(([domain, partnership]) => {
      if (partnership.status !== 'declined' && partnership.status !== 'signed') {
        const timelineValue = parseInt(partnership.timeline.split(' ')[0]);
        const projectedDate = new Date(currentDate.getTime() + (timelineValue * 24 * 60 * 60 * 1000));
        
        projections.push({
          domain,
          company: partnership.company,
          projectedCloseDate: projectedDate.toDateString(),
          probability: partnership.probability,
          value: partnership.annualValue,
          expectedValue: partnership.annualValue * (partnership.probability / 100)
        });
      }
    });

    return projections.sort((a, b) => new Date(a.projectedCloseDate) - new Date(b.projectedCloseDate));
  }

  generateActivitySummary() {
    const last30Days = this.outreachActivities.filter(
      activity => (new Date() - activity.timestamp) <= (30 * 24 * 60 * 60 * 1000)
    );

    const activityCounts = last30Days.reduce((counts, activity) => {
      counts[activity.activity] = (counts[activity.activity] || 0) + 1;
      return counts;
    }, {});

    return {
      totalActivities: this.outreachActivities.length,
      last30Days: last30Days.length,
      activityBreakdown: activityCounts,
      mostActivePartnership: this.getMostActivePartnership(),
      upcomingActivities: this.getUpcomingActivities()
    };
  }

  getMostActivePartnership() {
    const activityCounts = {};
    this.outreachActivities.forEach(activity => {
      activityCounts[activity.domain] = (activityCounts[activity.domain] || 0) + 1;
    });

    const mostActive = Object.entries(activityCounts).sort((a, b) => b[1] - a[1])[0];
    return mostActive ? { domain: mostActive[0], activities: mostActive[1] } : null;
  }

  getUpcomingActivities() {
    return Object.entries(this.partnerships)
      .filter(([domain, partnership]) => partnership.nextAction !== 'none')
      .map(([domain, partnership]) => ({
        domain,
        company: partnership.company,
        action: partnership.nextAction,
        priority: partnership.priority,
        value: partnership.annualValue
      }))
      .sort((a, b) => b.value - a.value);
  }

  generateRecommendations() {
    const recommendations = [];

    // Priority-based recommendations
    Object.entries(this.partnerships).forEach(([domain, partnership]) => {
      if (partnership.status === 'outreach_ready' && partnership.priority === 'highest') {
        recommendations.push({
          type: 'high_priority_outreach',
          domain,
          action: `Start outreach to ${partnership.company} immediately - ${partnership.annualValue / 1000000}M opportunity`,
          priority: 'urgent'
        });
      }

      if (partnership.emailsSent > 0 && partnership.responseRate === 0 && partnership.emailsSent >= 2) {
        recommendations.push({
          type: 'change_approach',
          domain,
          action: `Try alternative outreach method for ${partnership.company} - no response to ${partnership.emailsSent} emails`,
          priority: 'high'
        });
      }
    });

    // Performance recommendations
    if (this.metrics.overallResponseRate < 10) {
      recommendations.push({
        type: 'improve_messaging',
        action: 'Consider revising email templates - response rate below 10%',
        priority: 'medium'
      });
    }

    if (this.metrics.activeCampaigns < 3) {
      recommendations.push({
        type: 'increase_activity',
        action: 'Increase outreach activity - only ' + this.metrics.activeCampaigns + ' active campaigns',
        priority: 'medium'
      });
    }

    return recommendations.sort((a, b) => {
      const priorityOrder = { urgent: 3, high: 2, medium: 1 };
      return priorityOrder[b.priority] - priorityOrder[a.priority];
    });
  }

  generateNextActions() {
    const actions = [];
    const currentDate = new Date();

    Object.entries(this.partnerships).forEach(([domain, partnership]) => {
      const daysSinceLastActivity = partnership.lastActivity 
        ? Math.floor((currentDate - partnership.lastActivity) / (24 * 60 * 60 * 1000))
        : null;

      let action = {
        domain,
        company: partnership.company,
        currentStatus: partnership.status,
        recommendedAction: partnership.nextAction,
        priority: partnership.priority,
        urgency: 'normal'
      };

      // Determine urgency based on status and timing
      if (partnership.priority === 'highest' && partnership.status === 'outreach_ready') {
        action.urgency = 'urgent';
        action.deadline = 'Today';
      } else if (daysSinceLastActivity > 7 && partnership.status === 'outreach_active') {
        action.urgency = 'high';
        action.deadline = 'This week';
        action.recommendedAction = 'Follow up - no response in 7+ days';
      } else if (partnership.status === 'engaged') {
        action.urgency = 'high';
        action.deadline = 'Within 48 hours';
        action.recommendedAction = 'Schedule meeting while engaged';
      }

      actions.push(action);
    });

    return actions.sort((a, b) => {
      const urgencyOrder = { urgent: 3, high: 2, normal: 1 };
      return urgencyOrder[b.urgency] - urgencyOrder[a.urgency];
    });
  }

  calculateSuccessRate() {
    const totalDeals = this.metrics.signedDeals + Object.values(this.partnerships)
      .filter(p => p.status === 'declined').length;
    
    if (totalDeals === 0) return 'TBD';
    return `${Math.round((this.metrics.signedDeals / totalDeals) * 100)}%`;
  }

  getTopOpportunity() {
    const topPartnership = Object.entries(this.partnerships)
      .sort((a, b) => b[1].annualValue - a[1].annualValue)[0];
    
    return {
      domain: topPartnership[0],
      company: topPartnership[1].company,
      value: `$${topPartnership[1].annualValue / 1000000}M`
    };
  }

  exportDashboardData() {
    return {
      dashboard: this.generateDashboard(),
      rawData: {
        partnerships: this.partnerships,
        activities: this.outreachActivities,
        metrics: this.metrics
      },
      exportTimestamp: new Date()
    };
  }

  startLiveDashboard() {
    console.log('📊 PARTNERSHIP TRACKING DASHBOARD STARTED');
    console.log('🔄 Live monitoring active...\n');
    
    // Display initial dashboard
    this.displayDashboard();
    
    // Set up automated reporting (every hour in production)
    if (this.automatedReporting) {
      setInterval(() => {
        console.log('\n🔄 Dashboard Update:', new Date().toLocaleTimeString());
        this.displayQuickStats();
      }, 60000); // Update every minute for demo
    }
  }

  displayDashboard() {
    const dashboard = this.generateDashboard();
    
    console.log('📊 PARTNERSHIP PIPELINE DASHBOARD');
    console.log('=================================');
    console.log(`📅 Last Updated: ${dashboard.timestamp.toLocaleString()}\n`);
    
    console.log('🎯 SUMMARY METRICS:');
    console.log(`  Total Opportunities: ${dashboard.summary.totalOpportunities}`);
    console.log(`  Total Potential Value: ${dashboard.summary.totalPotentialValue}`);
    console.log(`  Expected Revenue: ${dashboard.summary.expectedRevenue}`);
    console.log(`  Active Campaigns: ${dashboard.summary.activeCampaigns}`);
    console.log(`  Response Rate: ${dashboard.summary.responseRate}`);
    console.log(`  Meetings Scheduled: ${dashboard.summary.meetingsScheduled}`);
    console.log(`  Success Rate: ${dashboard.summary.successRate}\n`);
    
    console.log('🏢 PARTNERSHIP STATUS:');
    dashboard.partnerships.forEach(p => {
      console.log(`  ${p.domain} (${p.company})`);
      console.log(`    Status: ${p.status} | Value: ${p.annualValue} | Probability: ${p.probability}`);
      console.log(`    Expected: ${p.expectedValue} | Next: ${p.nextAction}\n`);
    });
    
    console.log('🚀 TOP RECOMMENDATIONS:');
    dashboard.recommendations.slice(0, 5).forEach((rec, index) => {
      console.log(`  ${index + 1}. [${rec.priority.toUpperCase()}] ${rec.action}`);
    });
    
    console.log('\n⚡ URGENT NEXT ACTIONS:');
    dashboard.nextActions.filter(a => a.urgency === 'urgent' || a.urgency === 'high')
      .slice(0, 5).forEach((action, index) => {
        console.log(`  ${index + 1}. [${action.urgency.toUpperCase()}] ${action.company}: ${action.recommendedAction}`);
      });
  }

  displayQuickStats() {
    const summary = this.generateSummary();
    console.log(`💰 Expected Revenue: ${summary.expectedRevenue} | Active: ${summary.activeCampaigns} | Response Rate: ${summary.responseRate}`);
  }
}

// Export and execute
module.exports = { PartnershipTrackingDashboard };

if (require.main === module) {
  const dashboard = new PartnershipTrackingDashboard();
  
  // Simulate some initial activities for demonstration
  dashboard.logActivity('tesla.musk', {
    type: 'email_sent',
    contact: 'Elon Musk',
    details: 'Initial partnership proposal sent via Twitter DM',
    nextAction: 'await_response'
  });
  
  dashboard.logActivity('amazon.shop', {
    type: 'email_sent',
    contact: 'Andy Jassy',
    details: 'Executive summary email sent to CEO',
    nextAction: 'follow_up_in_3_days'
  });
  
  dashboard.logActivity('opensea.nft', {
    type: 'email_sent',
    contact: 'Devin Finzer',
    details: 'LinkedIn connection request with partnership mention',
    nextAction: 'await_connection_acceptance'
  });
  
  // Start the live dashboard
  dashboard.startLiveDashboard();
  
  // Export dashboard data
  const fs = require('fs');
  const dashboardData = dashboard.exportDashboardData();
  fs.writeFileSync('PARTNERSHIP_DASHBOARD.json', JSON.stringify(dashboardData, null, 2));
  
  console.log('\n✅ Dashboard data exported to PARTNERSHIP_DASHBOARD.json');
  console.log('🎯 Partnership tracking system fully operational!');
}

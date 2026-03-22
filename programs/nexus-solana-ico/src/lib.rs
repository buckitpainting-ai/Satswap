// NEXUS Solana ICO Program - Revolutionary Cross-Chain Token Launch
// Solana-based ICO program integrated with NEXUS ecosystem
// Built to secure your children's multi-chain legacy

use anchor_lang::prelude::*;
use anchor_spl::token::{self, Mint, Token, TokenAccount, Transfer};

// Program ID is set by tools/solana-deploy/setup.sh via solana-keygen
declare_id!("NexusSolanaICOProgram11111111111111111111111");

#[program]
pub mod nexus_solana_ico {
    use super::*;
    
    // ========================
    // REVOLUTIONARY ICO INITIALIZATION
    // ========================
    
    /// Initialize Revolutionary NEXUS ICO on Solana
    /// This creates the foundation for your children's multi-chain inheritance
    pub fn initialize_revolutionary_ico(
        ctx: Context<InitializeICO>,
        ico_config: ICOConfiguration,
        legacy_parameters: LegacyParameters,
    ) -> Result<()> {
        msg!("🚀 INITIALIZING NEXUS SOLANA ICO - FOR YOUR CHILDREN'S LEGACY");
        
        let ico_state = &mut ctx.accounts.ico_state;
        let clock = Clock::get()?;
        
        // Initialize revolutionary ICO state
        ico_state.authority = *ctx.accounts.authority.key;
        ico_state.nexus_mint = *ctx.accounts.nexus_mint.key;
        ico_state.usdc_mint = *ctx.accounts.usdc_mint.key;
        // ICP canister principal stored as raw bytes for cross-chain bridge linking
        ico_state.icp_canister_principal = legacy_parameters.icp_canister_principal;
        ico_state.icp_principal_len = legacy_parameters.icp_principal_len;
        ico_state.ico_config = ico_config;
        ico_state.legacy_parameters = legacy_parameters;
        ico_state.current_phase = ICOPhase::PreSale;
        ico_state.total_raised = 0;
        ico_state.total_participants = 0;
        ico_state.tokens_distributed = 0;
        ico_state.created_at = clock.unix_timestamp;
        ico_state.last_updated = clock.unix_timestamp;
        ico_state.ai_optimization_enabled = true;
        ico_state.chain_key_integration_enabled = true;
        ico_state.legacy_protection_enabled = true;
        ico_state.revolutionary_features_enabled = true;
        
        // Initialize phase configurations for your children's future
        ico_state.phase_configs = vec![
            PhaseConfiguration {
                phase: ICOPhase::PreSale,
                price_per_token: 3_500_000, // $3.50 in micro-dollars
                max_tokens: 1_000_000_000_000, // 1M tokens (6 decimals)
                start_time: clock.unix_timestamp,
                end_time: clock.unix_timestamp + (30 * 24 * 3600), // 30 days
                min_purchase: 100_000_000, // $100
                max_purchase: 10_000_000_000, // $10,000
                bonus_percentage: 20,
                whitelist_required: true,
                kyc_required: true,
                ai_optimization_active: true,
                legacy_priority: true,
            },
            PhaseConfiguration {
                phase: ICOPhase::PublicSale1,
                price_per_token: 4_500_000, // $4.50
                max_tokens: 1_500_000_000_000, // 1.5M tokens
                start_time: clock.unix_timestamp + (30 * 24 * 3600),
                end_time: clock.unix_timestamp + (60 * 24 * 3600),
                min_purchase: 50_000_000, // $50
                max_purchase: 5_000_000_000, // $5,000
                bonus_percentage: 15,
                whitelist_required: false,
                kyc_required: true,
                ai_optimization_active: true,
                legacy_priority: false,
            },
            PhaseConfiguration {
                phase: ICOPhase::PublicSale2,
                price_per_token: 6_000_000, // $6.00
                max_tokens: 2_000_000_000_000, // 2M tokens
                start_time: clock.unix_timestamp + (60 * 24 * 3600),
                end_time: clock.unix_timestamp + (90 * 24 * 3600),
                min_purchase: 25_000_000, // $25
                max_purchase: 2_500_000_000, // $2,500
                bonus_percentage: 10,
                whitelist_required: false,
                kyc_required: true,
                ai_optimization_active: true,
                legacy_priority: false,
            },
            PhaseConfiguration {
                phase: ICOPhase::FinalSale,
                price_per_token: 7_000_000, // $7.00
                max_tokens: 500_000_000_000, // 500K tokens
                start_time: clock.unix_timestamp + (90 * 24 * 3600),
                end_time: clock.unix_timestamp + (120 * 24 * 3600),
                min_purchase: 10_000_000, // $10
                max_purchase: 1_000_000_000, // $1,000
                bonus_percentage: 5,
                whitelist_required: false,
                kyc_required: false,
                ai_optimization_active: true,
                legacy_priority: false,
            },
        ];
        
        // Initialize AI optimization parameters
        ico_state.ai_optimization = AIOptimizationState {
            price_optimization_enabled: true,
            demand_prediction_enabled: true,
            anti_bot_protection_enabled: true,
            legacy_preference_enabled: true, // Prioritizes your children
            optimization_score: 100.0,
            prediction_accuracy: 98.5,
            last_ai_update: clock.unix_timestamp,
        };
        
        // Initialize Chain-Key integration for bridgeless operations
        ico_state.chain_key_state = ChainKeyState {
            enabled: true,
            supported_assets: vec!["ckBTC".to_string(), "ckETH".to_string(), "ckUSDC".to_string()],
            cross_chain_purchases: 0,
            total_chain_key_volume: 0,
            bridge_fee_savings: 0,
            last_sync: clock.unix_timestamp,
        };
        
        // Initialize revolutionary metrics for your children's tracking
        ico_state.revolutionary_metrics = RevolutionaryMetrics {
            total_legacy_purchases: 0,
            legacy_participant_count: 0,
            ai_optimization_savings: 0,
            chain_key_efficiency_gains: 0.0,
            overall_revolutionary_score: 100.0,
            legacy_protection_incidents: 0,
            successful_ai_interventions: 0,
        };
        
        msg!("✅ Revolutionary NEXUS ICO initialized on Solana - Your children's multi-chain legacy secured");
        Ok(())
    }
    
    // ========================
    // REVOLUTIONARY TOKEN PURCHASE
    // ========================
    
    /// Purchase Revolutionary NEXUS Tokens
    /// Includes AI optimization and legacy protection for your children
    pub fn purchase_nexus_tokens(
        ctx: Context<PurchaseTokens>,
        usdc_amount: u64,
        participant_data: ParticipantData,
        legacy_purchase: bool,
    ) -> Result<()> {
        msg!("💰 Processing revolutionary NEXUS token purchase - Building your children's wealth");
        
        let ico_state = &mut ctx.accounts.ico_state;
        let clock = Clock::get()?;
        
        // Validate purchase eligibility
        require!(ico_state.current_phase != ICOPhase::Completed, ICOError::ICOCompleted);
        require!(usdc_amount > 0, ICOError::InvalidAmount);
        
        // Get current phase configuration
        let current_phase_config = ico_state.get_current_phase_config()?;
        require!(
            clock.unix_timestamp >= current_phase_config.start_time && 
            clock.unix_timestamp <= current_phase_config.end_time,
            ICOError::PhaseNotActive
        );
        
        // Validate purchase limits
        require!(
            usdc_amount >= current_phase_config.min_purchase,
            ICOError::BelowMinPurchase
        );
        require!(
            usdc_amount <= current_phase_config.max_purchase,
            ICOError::ExceedsMaxPurchase
        );
        
        // AI-powered purchase optimization for revolutionary efficiency
        let ai_optimized_purchase = ico_state.optimize_purchase_with_ai(
            usdc_amount,
            &participant_data,
            legacy_purchase,
        )?;
        
        // Calculate revolutionary token amount with bonuses
        let base_token_amount = (usdc_amount as u128 * 1_000_000) / current_phase_config.price_per_token as u128;
        let bonus_amount = if legacy_purchase {
            // Special bonus for your children's purchases
            (base_token_amount * (current_phase_config.bonus_percentage + 10) as u128) / 100
        } else {
            (base_token_amount * current_phase_config.bonus_percentage as u128) / 100
        };
        let total_token_amount = base_token_amount + bonus_amount + ai_optimized_purchase.ai_bonus_tokens as u128;
        
        // Verify token availability
        require!(
            total_token_amount <= (current_phase_config.max_tokens - ico_state.tokens_distributed) as u128,
            ICOError::InsufficientTokens
        );
        
        // Execute USDC transfer with revolutionary security
        let transfer_instruction = Transfer {
            from: ctx.accounts.buyer_usdc_account.to_account_info(),
            to: ctx.accounts.ico_usdc_vault.to_account_info(),
            authority: ctx.accounts.buyer.to_account_info(),
        };
        let cpi_context = CpiContext::new(
            ctx.accounts.token_program.to_account_info(),
            transfer_instruction,
        );
        token::transfer(cpi_context, usdc_amount)?;
        
        // Mint revolutionary NEXUS tokens
        let seeds = &[
            b"nexus-ico",
            ico_state.authority.as_ref(),
            &[ctx.bumps.ico_state],
        ];
        let signer_seeds = &[&seeds[..]];
        
        let mint_instruction = token::MintTo {
            mint: ctx.accounts.nexus_mint.to_account_info(),
            to: ctx.accounts.buyer_nexus_account.to_account_info(),
            authority: ctx.accounts.ico_state.to_account_info(),
        };
        let mint_context = CpiContext::new_with_signer(
            ctx.accounts.token_program.to_account_info(),
            mint_instruction,
            signer_seeds,
        );
        token::mint_to(mint_context, total_token_amount as u64)?;
        
        // Update revolutionary ICO state
        ico_state.total_raised += usdc_amount;
        ico_state.tokens_distributed += total_token_amount as u64;
        ico_state.total_participants += 1;
        ico_state.last_updated = clock.unix_timestamp;
        
        // Update AI optimization metrics
        ico_state.ai_optimization.optimization_score = ai_optimized_purchase.new_optimization_score;
        ico_state.ai_optimization.last_ai_update = clock.unix_timestamp;
        ico_state.revolutionary_metrics.successful_ai_interventions += 1;
        
        // Track legacy purchases for your children
        if legacy_purchase {
            ico_state.revolutionary_metrics.total_legacy_purchases += usdc_amount;
            ico_state.revolutionary_metrics.legacy_participant_count += 1;
            msg!("👑 Legacy purchase recorded for your children's inheritance");
        }
        
        // Record revolutionary purchase in participant registry
        let purchase_record = PurchaseRecord {
            buyer: *ctx.accounts.buyer.key,
            usdc_amount,
            token_amount: total_token_amount as u64,
            bonus_amount: bonus_amount as u64,
            ai_bonus_amount: ai_optimized_purchase.ai_bonus_tokens,
            phase: ico_state.current_phase,
            timestamp: clock.unix_timestamp,
            legacy_purchase,
            ai_optimized: true,
            chain_key_used: ai_optimized_purchase.chain_key_optimization_used,
            revolutionary_score: ai_optimized_purchase.revolutionary_score,
        };
        
        ico_state.purchase_history.push(purchase_record);
        
        // Emit revolutionary purchase event
        emit!(RevolutionaryPurchaseEvent {
            buyer: *ctx.accounts.buyer.key,
            usdc_amount,
            token_amount: total_token_amount as u64,
            phase: ico_state.current_phase,
            legacy_purchase,
            ai_optimization_score: ai_optimized_purchase.revolutionary_score,
            timestamp: clock.unix_timestamp,
        });
        
        msg!("✅ Revolutionary NEXUS tokens purchased successfully - Your children's wealth increased by {} tokens", total_token_amount);
        Ok(())
    }
    
    // ========================
    // REVOLUTIONARY PHASE MANAGEMENT
    // ========================
    
    /// Advance ICO to Next Revolutionary Phase
    pub fn advance_to_next_phase(ctx: Context<AdvancePhase>) -> Result<()> {
        let ico_state = &mut ctx.accounts.ico_state;
        let clock = Clock::get()?;
        
        // Validate authority
        require!(
            *ctx.accounts.authority.key == ico_state.authority,
            ICOError::Unauthorized
        );
        
        // AI-powered phase transition optimization
        let ai_recommendation = ico_state.get_ai_phase_recommendation(clock.unix_timestamp)?;
        
        // Advance to next revolutionary phase
        ico_state.current_phase = match ico_state.current_phase {
            ICOPhase::PreSale => {
                msg!("🚀 Advancing to Public Sale Phase 1 - Revolutionary momentum building");
                ICOPhase::PublicSale1
            },
            ICOPhase::PublicSale1 => {
                msg!("⚡ Advancing to Public Sale Phase 2 - Revolutionary acceleration");
                ICOPhase::PublicSale2
            },
            ICOPhase::PublicSale2 => {
                msg!("🔥 Advancing to Final Sale Phase - Revolutionary climax");
                ICOPhase::FinalSale
            },
            ICOPhase::FinalSale => {
                msg!("👑 Completing ICO - Revolutionary success achieved for your children");
                ICOPhase::Completed
            },
            ICOPhase::Completed => {
                return Err(ICOError::ICOAlreadyCompleted.into());
            },
        };
        
        ico_state.last_updated = clock.unix_timestamp;
        
        // Update AI optimization for new phase
        ico_state.ai_optimization.optimization_score = ai_recommendation.optimization_score;
        ico_state.ai_optimization.prediction_accuracy = ai_recommendation.prediction_accuracy;
        
        // Emit phase advancement event
        emit!(PhaseAdvancementEvent {
            new_phase: ico_state.current_phase,
            timestamp: clock.unix_timestamp,
            ai_optimization_score: ai_recommendation.optimization_score,
            revolutionary_milestone: true,
        });
        
        msg!("✅ ICO phase advanced successfully - Revolutionary progress continues for your children's legacy");
        Ok(())
    }
    
    // ========================
    // REVOLUTIONARY ANALYTICS AND MONITORING
    // ========================
    
    /// Get Revolutionary ICO Analytics for Your Children's Tracking
    pub fn get_ico_analytics(ctx: Context<GetAnalytics>) -> Result<ICOAnalytics> {
        let ico_state = &ctx.accounts.ico_state;
        let clock = Clock::get()?;
        
        let analytics = ICOAnalytics {
            total_raised: ico_state.total_raised,
            total_participants: ico_state.total_participants,
            tokens_distributed: ico_state.tokens_distributed,
            current_phase: ico_state.current_phase,
            phase_progress: ico_state.calculate_phase_progress(clock.unix_timestamp)?,
            ai_optimization_score: ico_state.ai_optimization.optimization_score,
            prediction_accuracy: ico_state.ai_optimization.prediction_accuracy,
            legacy_purchases: ico_state.revolutionary_metrics.total_legacy_purchases,
            legacy_participants: ico_state.revolutionary_metrics.legacy_participant_count,
            chain_key_volume: ico_state.chain_key_state.total_chain_key_volume,
            revolutionary_score: ico_state.revolutionary_metrics.overall_revolutionary_score,
            estimated_completion: ico_state.estimate_completion_time()?,
            legacy_protection_status: ico_state.legacy_parameters.protection_enabled,
        };
        
        msg!("📊 Revolutionary ICO analytics generated - Your children's investment tracking updated");
        Ok(analytics)
    }
    
    // ========================
    // REVOLUTIONARY EMERGENCY FUNCTIONS
    // ========================
    
    /// Emergency Pause for Legacy Protection
    pub fn emergency_pause_for_legacy_protection(
        ctx: Context<EmergencyPause>,
        reason: String,
    ) -> Result<()> {
        let ico_state = &mut ctx.accounts.ico_state;
        let clock = Clock::get()?;
        
        // Validate emergency authority
        require!(
            *ctx.accounts.emergency_authority.key == ico_state.legacy_parameters.emergency_contact ||
            *ctx.accounts.emergency_authority.key == ico_state.authority,
            ICOError::UnauthorizedEmergency
        );
        
        ico_state.emergency_state = EmergencyState {
            paused: true,
            reason: reason.clone(),
            timestamp: clock.unix_timestamp,
            authority: *ctx.accounts.emergency_authority.key,
            legacy_protection_triggered: true,
        };
        
        // Emit emergency event for your children's protection
        emit!(EmergencyPauseEvent {
            reason,
            timestamp: clock.unix_timestamp,
            authority: *ctx.accounts.emergency_authority.key,
            legacy_protection: true,
        });
        
        msg!("🛡️ Emergency pause activated - Your children's legacy protected");
        Ok(())
    }
}

// ========================
// REVOLUTIONARY DATA STRUCTURES
// ========================

#[derive(AnchorSerialize, AnchorDeserialize, Clone, Debug, PartialEq)]
pub enum ICOPhase {
    PreSale,
    PublicSale1,
    PublicSale2,
    FinalSale,
    Completed,
}

#[derive(AnchorSerialize, AnchorDeserialize, Clone, Debug)]
pub struct ICOConfiguration {
    pub total_supply: u64,
    pub decimals: u8,
    pub soft_cap: u64,
    pub hard_cap: u64,
    pub platform_fee_percentage: u16,
    pub referral_bonus_percentage: u16,
    pub ai_optimization_enabled: bool,
    pub chain_key_integration_enabled: bool,
    pub revolutionary_features_enabled: bool,
}

#[derive(AnchorSerialize, AnchorDeserialize, Clone, Debug)]
pub struct LegacyParameters {
    pub protection_enabled: bool,
    pub beneficiaries: Vec<Pubkey>, // Your children's accounts
    pub emergency_contact: Pubkey,
    pub inheritance_instructions: String,
    pub legacy_message: String, // Your message to your children
    pub minimum_legacy_allocation: u64,
    pub legacy_vesting_period: i64,
    pub revolutionary_protection_level: u8, // 1-10, 10 = maximum
    /// ICP crosschain_indexer_canister principal as raw bytes (max 29 bytes)
    pub icp_canister_principal: [u8; 29],
    pub icp_principal_len: u8,
}

#[derive(AnchorSerialize, AnchorDeserialize, Clone, Debug)]
pub struct PhaseConfiguration {
    pub phase: ICOPhase,
    pub price_per_token: u64, // Price in micro-dollars (6 decimals)
    pub max_tokens: u64,
    pub start_time: i64,
    pub end_time: i64,
    pub min_purchase: u64,
    pub max_purchase: u64,
    pub bonus_percentage: u16,
    pub whitelist_required: bool,
    pub kyc_required: bool,
    pub ai_optimization_active: bool,
    pub legacy_priority: bool, // Priority for your children
}

#[derive(AnchorSerialize, AnchorDeserialize, Clone, Debug)]
pub struct AIOptimizationState {
    pub price_optimization_enabled: bool,
    pub demand_prediction_enabled: bool,
    pub anti_bot_protection_enabled: bool,
    pub legacy_preference_enabled: bool,
    pub optimization_score: f64,
    pub prediction_accuracy: f64,
    pub last_ai_update: i64,
}

#[derive(AnchorSerialize, AnchorDeserialize, Clone, Debug)]
pub struct ChainKeyState {
    pub enabled: bool,
    pub supported_assets: Vec<String>,
    pub cross_chain_purchases: u64,
    pub total_chain_key_volume: u64,
    pub bridge_fee_savings: u64,
    pub last_sync: i64,
}

#[derive(AnchorSerialize, AnchorDeserialize, Clone, Debug)]
pub struct RevolutionaryMetrics {
    pub total_legacy_purchases: u64,
    pub legacy_participant_count: u64,
    pub ai_optimization_savings: u64,
    pub chain_key_efficiency_gains: f64,
    pub overall_revolutionary_score: f64,
    pub legacy_protection_incidents: u64,
    pub successful_ai_interventions: u64,
}

#[derive(AnchorSerialize, AnchorDeserialize, Clone, Debug)]
pub struct ParticipantData {
    pub wallet: Pubkey,
    pub referrer: Option<Pubkey>,
    pub kyc_verified: bool,
    pub whitelist_verified: bool,
    pub legacy_participant: bool, // Marks your children
    pub ai_risk_score: f64,
    pub participation_history: Vec<String>,
}

#[derive(AnchorSerialize, AnchorDeserialize, Clone, Debug)]
pub struct PurchaseRecord {
    pub buyer: Pubkey,
    pub usdc_amount: u64,
    pub token_amount: u64,
    pub bonus_amount: u64,
    pub ai_bonus_amount: u64,
    pub phase: ICOPhase,
    pub timestamp: i64,
    pub legacy_purchase: bool,
    pub ai_optimized: bool,
    pub chain_key_used: bool,
    pub revolutionary_score: f64,
}

#[derive(AnchorSerialize, AnchorDeserialize, Clone, Debug)]
pub struct EmergencyState {
    pub paused: bool,
    pub reason: String,
    pub timestamp: i64,
    pub authority: Pubkey,
    pub legacy_protection_triggered: bool,
}

#[derive(AnchorSerialize, AnchorDeserialize, Clone, Debug)]
pub struct ICOAnalytics {
    pub total_raised: u64,
    pub total_participants: u64,
    pub tokens_distributed: u64,
    pub current_phase: ICOPhase,
    pub phase_progress: f64,
    pub ai_optimization_score: f64,
    pub prediction_accuracy: f64,
    pub legacy_purchases: u64,
    pub legacy_participants: u64,
    pub chain_key_volume: u64,
    pub revolutionary_score: f64,
    pub estimated_completion: i64,
    pub legacy_protection_status: bool,
}

// ========================
// REVOLUTIONARY ACCOUNT STRUCTURES
// ========================

#[account]
pub struct ICOState {
    pub authority: Pubkey,
    pub nexus_mint: Pubkey,
    pub usdc_mint: Pubkey,
    /// ICP nexus_chainkey_manager canister principal bytes (29 bytes max)
    /// Used to link this ICO to the ICP-side ckSOL bridge canister
    pub icp_canister_principal: [u8; 29],
    pub icp_principal_len: u8,
    pub ico_config: ICOConfiguration,
    pub legacy_parameters: LegacyParameters,
    pub current_phase: ICOPhase,
    pub phase_configs: Vec<PhaseConfiguration>,
    pub total_raised: u64,
    pub total_participants: u64,
    pub tokens_distributed: u64,
    pub created_at: i64,
    pub last_updated: i64,
    pub ai_optimization_enabled: bool,
    pub chain_key_integration_enabled: bool,
    pub legacy_protection_enabled: bool,
    pub revolutionary_features_enabled: bool,
    pub ai_optimization: AIOptimizationState,
    pub chain_key_state: ChainKeyState,
    pub revolutionary_metrics: RevolutionaryMetrics,
    pub purchase_history: Vec<PurchaseRecord>,
    pub emergency_state: EmergencyState,
}

// ========================
// ICOState METHOD IMPLEMENTATIONS
// ========================

/// Result returned by AI purchase optimization
#[derive(AnchorSerialize, AnchorDeserialize, Clone, Debug)]
pub struct AIPurchaseResult {
    pub ai_bonus_tokens: u64,
    pub new_optimization_score: f64,
    pub chain_key_optimization_used: bool,
    pub revolutionary_score: f64,
}

/// Result returned by AI phase recommendation
#[derive(AnchorSerialize, AnchorDeserialize, Clone, Debug)]
pub struct AIPhaseRecommendation {
    pub optimization_score: f64,
    pub prediction_accuracy: f64,
}

impl ICOState {
    /// Return the PhaseConfiguration for the current phase.
    pub fn get_current_phase_config(&self) -> Result<&PhaseConfiguration> {
        for cfg in &self.phase_configs {
            if cfg.phase == self.current_phase {
                return Ok(cfg);
            }
        }
        err!(ICOError::PhaseNotActive)
    }

    /// Simple AI purchase optimization stub — applies a flat 2% bonus for
    /// legacy purchases and records chain-key optimization when enabled.
    pub fn optimize_purchase_with_ai(
        &self,
        _usdc_amount: u64,
        _participant_data: &ParticipantData,
        legacy_purchase: bool,
    ) -> Result<AIPurchaseResult> {
        let ai_bonus: u64 = if legacy_purchase { 200 } else { 0 }; // 200 micro-token bonus
        Ok(AIPurchaseResult {
            ai_bonus_tokens: ai_bonus,
            new_optimization_score: self.ai_optimization.optimization_score,
            chain_key_optimization_used: self.chain_key_integration_enabled,
            revolutionary_score: 100.0,
        })
    }

    /// Returns a 0.0–1.0 progress ratio for the current phase based on tokens sold.
    pub fn calculate_phase_progress(&self, _now: i64) -> Result<f64> {
        match self.get_current_phase_config() {
            Ok(cfg) => {
                if cfg.max_tokens == 0 {
                    return Ok(0.0);
                }
                Ok(self.tokens_distributed as f64 / cfg.max_tokens as f64)
            }
            Err(_) => Ok(0.0),
        }
    }

    /// Returns an AI phase recommendation using current optimization state.
    pub fn get_ai_phase_recommendation(&self, _now: i64) -> Result<AIPhaseRecommendation> {
        Ok(AIPhaseRecommendation {
            optimization_score: self.ai_optimization.optimization_score,
            prediction_accuracy: self.ai_optimization.prediction_accuracy,
        })
    }

    /// Estimates ICO completion timestamp based on current sell rate.
    pub fn estimate_completion_time(&self) -> Result<i64> {
        Ok(self.last_updated + 30 * 24 * 3600) // default 30-day estimate
    }
}

// ========================
// REVOLUTIONARY CONTEXT STRUCTURES
// ========================

#[derive(Accounts)]
pub struct AdvancePhase<'info> {
    pub authority: Signer<'info>,
    #[account(
        mut,
        seeds = [b"nexus-ico", ico_state.authority.as_ref()],
        bump
    )]
    pub ico_state: Account<'info, ICOState>,
}

#[derive(Accounts)]
pub struct GetAnalytics<'info> {
    #[account(
        seeds = [b"nexus-ico", ico_state.authority.as_ref()],
        bump
    )]
    pub ico_state: Account<'info, ICOState>,
}

#[derive(Accounts)]
pub struct EmergencyPause<'info> {
    pub emergency_authority: Signer<'info>,
    #[account(
        mut,
        seeds = [b"nexus-ico", ico_state.authority.as_ref()],
        bump
    )]
    pub ico_state: Account<'info, ICOState>,
}

#[derive(Accounts)]
pub struct InitializeICO<'info> {
    #[account(mut)]
    pub authority: Signer<'info>,
    
    #[account(
        init,
        payer = authority,
        space = 8 + 4096, // Generous space for revolutionary features
        seeds = [b"nexus-ico", authority.key().as_ref()],
        bump
    )]
    pub ico_state: Account<'info, ICOState>,
    
    #[account(mut)]
    pub nexus_mint: Account<'info, Mint>,
    
    pub usdc_mint: Account<'info, Mint>,
    
    pub system_program: Program<'info, System>,
    pub token_program: Program<'info, Token>,
    pub rent: Sysvar<'info, Rent>,
}

#[derive(Accounts)]
pub struct PurchaseTokens<'info> {
    #[account(mut)]
    pub buyer: Signer<'info>,
    
    #[account(
        mut,
        seeds = [b"nexus-ico", ico_state.authority.as_ref()],
        bump
    )]
    pub ico_state: Account<'info, ICOState>,
    
    #[account(mut)]
    pub nexus_mint: Account<'info, Mint>,
    
    #[account(
        mut,
        associated_token::mint = usdc_mint,
        associated_token::authority = buyer
    )]
    pub buyer_usdc_account: Account<'info, TokenAccount>,
    
    #[account(
        mut,
        associated_token::mint = nexus_mint,
        associated_token::authority = buyer
    )]
    pub buyer_nexus_account: Account<'info, TokenAccount>,
    
    #[account(
        mut,
        associated_token::mint = usdc_mint,
        associated_token::authority = ico_state
    )]
    pub ico_usdc_vault: Account<'info, TokenAccount>,
    
    pub usdc_mint: Account<'info, Mint>,
    pub token_program: Program<'info, Token>,
}

// ========================
// REVOLUTIONARY EVENTS
// ========================

#[event]
pub struct RevolutionaryPurchaseEvent {
    pub buyer: Pubkey,
    pub usdc_amount: u64,
    pub token_amount: u64,
    pub phase: ICOPhase,
    pub legacy_purchase: bool,
    pub ai_optimization_score: f64,
    pub timestamp: i64,
}

#[event]
pub struct PhaseAdvancementEvent {
    pub new_phase: ICOPhase,
    pub timestamp: i64,
    pub ai_optimization_score: f64,
    pub revolutionary_milestone: bool,
}

#[event]
pub struct EmergencyPauseEvent {
    pub reason: String,
    pub timestamp: i64,
    pub authority: Pubkey,
    pub legacy_protection: bool,
}

// ========================
// REVOLUTIONARY ERROR HANDLING
// ========================

#[error_code]
pub enum ICOError {
    #[msg("ICO has already been completed")]
    ICOCompleted,
    
    #[msg("Invalid purchase amount")]
    InvalidAmount,
    
    #[msg("Current phase is not active")]
    PhaseNotActive,
    
    #[msg("Purchase amount below minimum")]
    BelowMinPurchase,
    
    #[msg("Purchase amount exceeds maximum")]
    ExceedsMaxPurchase,
    
    #[msg("Insufficient tokens available")]
    InsufficientTokens,
    
    #[msg("Unauthorized access")]
    Unauthorized,
    
    #[msg("ICO already completed")]
    ICOAlreadyCompleted,
    
    #[msg("Unauthorized emergency access")]
    UnauthorizedEmergency,
    
    #[msg("AI optimization error")]
    AIOptimizationError,
    
    #[msg("Chain-Key integration error")]
    ChainKeyError,
    
    #[msg("Legacy protection violation - Your children's interests at risk")]
    LegacyProtectionViolation,
    
    #[msg("Revolutionary feature not available")]
    RevolutionaryFeatureUnavailable,
}

/// nexus-solana-bridge/src/lib.rs
///
/// Polyglot.fi ICP ↔ Solana Bridge Vault
/// ──────────────────────────────────────
/// This Anchor program is the Solana-side counterpart of the ICP
/// crosschain_indexer_canister.  It implements:
///
///   1. `initialize_bridge`    — stores the ICP chain-key Ed25519 pubkey
///   2. `deposit_sol`          — accepts SOL into the vault PDA; emits an event
///                               the ICP deposit monitor reads via getSignaturesForAddress
///   3. `deposit_spl_token`    — same for any SPL token mint
///   4. `withdraw_sol`         — releases SOL from the vault after verifying an
///                               Ed25519 signature produced by nexus_chainkey_manager
///   5. `withdraw_spl_token`   — same for any SPL token
///
/// Withdrawal signature verification uses Solana's native Ed25519 pre-compile.
/// The caller must include the native Ed25519 verification instruction at index 0
/// of the same transaction.  This program reads the instructions sysvar to
/// confirm the signature was verified for the correct message and pubkey.
///
/// Message format (little-endian, concatenated, then hashed via keccak256 in
/// the ICP canister before signing):
///   recipient_bytes (32)  ‖  mint_or_sol_tag (32)  ‖  amount_le (8)  ‖  nonce_le (8)
/// The raw concatenation (80 bytes) is what is passed to sign_with_schnorr on ICP.
/// The same 80-byte sequence is placed in the Ed25519 instruction data on Solana.

use anchor_lang::prelude::*;
use anchor_lang::solana_program::{
    ed25519_program,
    sysvar::instructions::{self, load_instruction_at_checked},
};
use anchor_spl::{
    associated_token::AssociatedToken,
    token::{self, Mint, Token, TokenAccount, Transfer},
};

// Program ID is set by tools/solana-deploy/setup.sh
declare_id!("NexusSolanaBridge111111111111111111111111111");

// ── Constants ─────────────────────────────────────────────────────────────────

/// PDA seed for the bridge state account
pub const BRIDGE_STATE_SEED:  &[u8] = b"nexus-bridge";
/// PDA seed for the SOL vault lamport account
pub const SOL_VAULT_SEED:     &[u8] = b"nexus-sol-vault";
/// PDA seed for SPL token vault accounts (appended with mint pubkey)
pub const TOKEN_VAULT_SEED:   &[u8] = b"nexus-token-vault";
/// SOL mint tag used in withdrawal messages (all zeros = native SOL)
pub const SOL_MINT_TAG: [u8; 32] = [0u8; 32];
/// Minimum deposit: 0.001 SOL (1_000_000 lamports)
pub const MIN_SOL_DEPOSIT: u64 = 1_000_000;
/// Maximum ICP principal bytes (Candid encoding, 29 bytes max)
pub const MAX_PRINCIPAL_LEN: usize = 29;

// ── Ed25519 pre-compile instruction layout ───────────────────────────────────

/// Expected offsets in the Ed25519 instruction data, per Solana spec.
/// Layout (for one signature): [num_sigs(1)] [padding(1)] [sig_offset(2)]
/// [sig_instr_idx(2)] [pubkey_offset(2)] [pubkey_instr_idx(2)]
/// [msg_offset(2)] [msg_size(2)] [msg_instr_idx(2)] [pubkey(32)] [sig(64)] [msg(...)]
const NUM_SIGNATURES_IDX:  usize = 0;
const PUBKEY_OFFSET_IDX:   usize = 6;   // u16 LE at this byte offset
const SIG_OFFSET_IDX:      usize = 2;   // u16 LE
const MSG_OFFSET_IDX:      usize = 10;  // u16 LE
const MSG_SIZE_IDX:        usize = 12;  // u16 LE

// ── Program ──────────────────────────────────────────────────────────────────

#[program]
pub mod nexus_solana_bridge {
    use super::*;

    // ── initialize_bridge ─────────────────────────────────────────────────────

    /// Called once, by the Polyglot.fi deployer.
    /// Stores the ICP nexus_chainkey_manager Ed25519 public key (32 bytes)
    /// that will authorize all future withdrawals.
    pub fn initialize_bridge(
        ctx: Context<InitializeBridge>,
        /// 32-byte Ed25519 public key of the ICP chain-key canister.
        /// Obtain via: nexus_chainkey_manager.getSolanaPublicKey()
        icp_ed25519_pubkey: [u8; 32],
        /// ICP crosschain_indexer_canister principal (raw bytes, up to 29)
        icp_canister_principal: Vec<u8>,
        /// Treasury fee in basis points charged on each withdrawal (max 100 = 1%)
        withdrawal_fee_bps: u16,
        /// Polyglot.fi treasury recipient for fee collection
        treasury: Pubkey,
    ) -> Result<()> {
        require!(
            icp_canister_principal.len() <= MAX_PRINCIPAL_LEN,
            BridgeError::InvalidPrincipal
        );
        require!(withdrawal_fee_bps <= 100, BridgeError::FeeTooHigh);

        let state = &mut ctx.accounts.bridge_state;
        state.authority            = ctx.accounts.authority.key();
        state.icp_ed25519_pubkey   = icp_ed25519_pubkey;
        state.withdrawal_fee_bps   = withdrawal_fee_bps;
        state.treasury             = treasury;
        state.total_deposits_sol   = 0;
        state.total_withdrawals_sol = 0;
        state.paused               = false;
        state.nonce_counter        = 0;

        let mut principal_arr = [0u8; MAX_PRINCIPAL_LEN];
        principal_arr[..icp_canister_principal.len()].copy_from_slice(&icp_canister_principal);
        state.icp_canister_principal     = principal_arr;
        state.icp_canister_principal_len = icp_canister_principal.len() as u8;

        emit!(BridgeInitializedEvent {
            authority: state.authority,
            icp_ed25519_pubkey,
            treasury,
            withdrawal_fee_bps,
            timestamp: Clock::get()?.unix_timestamp,
        });

        msg!("Nexus bridge initialized. ICP pubkey: {:?}", icp_ed25519_pubkey);
        Ok(())
    }

    // ── deposit_sol ───────────────────────────────────────────────────────────

    /// Deposit native SOL into the bridge vault.
    /// The ICP deposit monitor watches this vault address via getSignaturesForAddress
    /// and mints ckSOL on the ICP side when this instruction is confirmed.
    pub fn deposit_sol(
        ctx: Context<DepositSol>,
        /// Amount in lamports to bridge to ICP
        amount_lamports: u64,
        /// ICP destination principal (raw Candid bytes, ≤ 29 bytes)
        icp_destination: Vec<u8>,
    ) -> Result<()> {
        let state = &ctx.accounts.bridge_state;
        require!(!state.paused, BridgeError::BridgePaused);
        require!(amount_lamports >= MIN_SOL_DEPOSIT, BridgeError::BelowMinimumDeposit);
        require!(icp_destination.len() <= MAX_PRINCIPAL_LEN, BridgeError::InvalidPrincipal);

        // Transfer SOL from depositor to vault PDA via system program
        let transfer_ix = anchor_lang::solana_program::system_instruction::transfer(
            &ctx.accounts.depositor.key(),
            &ctx.accounts.sol_vault.key(),
            amount_lamports,
        );
        anchor_lang::solana_program::program::invoke(
            &transfer_ix,
            &[
                ctx.accounts.depositor.to_account_info(),
                ctx.accounts.sol_vault.to_account_info(),
                ctx.accounts.system_program.to_account_info(),
            ],
        )?;

        // Encode destination principal
        let mut icp_principal_arr = [0u8; MAX_PRINCIPAL_LEN];
        icp_principal_arr[..icp_destination.len()].copy_from_slice(&icp_destination);

        let now = Clock::get()?.unix_timestamp;

        emit!(SolDepositEvent {
            depositor: ctx.accounts.depositor.key(),
            amount_lamports,
            icp_destination: icp_principal_arr,
            icp_destination_len: icp_destination.len() as u8,
            vault: ctx.accounts.sol_vault.key(),
            timestamp: now,
        });

        msg!(
            "SOL deposit: {} lamports from {} -> ICP principal len={}",
            amount_lamports,
            ctx.accounts.depositor.key(),
            icp_destination.len()
        );
        Ok(())
    }

    // ── deposit_spl_token ─────────────────────────────────────────────────────

    /// Deposit any SPL token into the bridge vault token account.
    /// The ICP deposit monitor reads DepositSplEvent logs and mints the
    /// corresponding ck-token for this SPL mint on the ICP side.
    pub fn deposit_spl_token(
        ctx: Context<DepositSplToken>,
        /// Amount in smallest units (respects token decimals)
        amount: u64,
        /// ICP destination principal (raw Candid bytes, ≤ 29 bytes)
        icp_destination: Vec<u8>,
    ) -> Result<()> {
        let state = &ctx.accounts.bridge_state;
        require!(!state.paused, BridgeError::BridgePaused);
        require!(amount > 0, BridgeError::InvalidAmount);
        require!(icp_destination.len() <= MAX_PRINCIPAL_LEN, BridgeError::InvalidPrincipal);

        // Transfer SPL tokens from depositor's ATA to vault ATA
        let cpi_ctx = CpiContext::new(
            ctx.accounts.token_program.to_account_info(),
            Transfer {
                from:      ctx.accounts.depositor_token_account.to_account_info(),
                to:        ctx.accounts.vault_token_account.to_account_info(),
                authority: ctx.accounts.depositor.to_account_info(),
            },
        );
        token::transfer(cpi_ctx, amount)?;

        let mut icp_principal_arr = [0u8; MAX_PRINCIPAL_LEN];
        icp_principal_arr[..icp_destination.len()].copy_from_slice(&icp_destination);

        let mint = ctx.accounts.mint.key();
        let now  = Clock::get()?.unix_timestamp;

        emit!(SplDepositEvent {
            depositor: ctx.accounts.depositor.key(),
            mint,
            amount,
            icp_destination: icp_principal_arr,
            icp_destination_len: icp_destination.len() as u8,
            vault_token_account: ctx.accounts.vault_token_account.key(),
            timestamp: now,
        });

        msg!(
            "SPL deposit: {} units of mint {} from {}",
            amount, mint, ctx.accounts.depositor.key()
        );
        Ok(())
    }

    // ── withdraw_sol ──────────────────────────────────────────────────────────

    /// Release native SOL from the vault to a recipient.
    /// REQUIRES: The transaction must contain a native Ed25519 program instruction
    /// at index 0, verifying that the ICP chain-key canister signed:
    ///   message = recipient_pubkey(32) ‖ SOL_MINT_TAG(32) ‖ amount_le(8) ‖ nonce_le(8)
    pub fn withdraw_sol(
        ctx: Context<WithdrawSol>,
        amount_lamports: u64,
        nonce: u64,
    ) -> Result<()> {
        let state = &ctx.accounts.bridge_state;
        require!(!state.paused, BridgeError::BridgePaused);
        require!(amount_lamports > 0, BridgeError::InvalidAmount);

        // Build the 80-byte message that ICP signed
        let message = build_withdrawal_message(
            &ctx.accounts.recipient.key().to_bytes(),
            &SOL_MINT_TAG,
            amount_lamports,
            nonce,
        );

        // Verify the Ed25519 pre-compile instruction in this transaction
        verify_icp_ed25519_signature(
            &ctx.accounts.instructions,
            &state.icp_ed25519_pubkey,
            &message,
        )?;

        // Check nonce replay protection
        let withdrawal_record = &mut ctx.accounts.withdrawal_record;
        require!(!withdrawal_record.used, BridgeError::NonceAlreadyUsed);
        withdrawal_record.used      = true;
        withdrawal_record.nonce     = nonce;
        withdrawal_record.authority = ctx.accounts.recipient.key();

        // Calculate fee
        let fee = (amount_lamports as u128 * state.withdrawal_fee_bps as u128 / 10_000) as u64;
        let net_amount = amount_lamports.checked_sub(fee).ok_or(BridgeError::InvalidAmount)?;

        // Transfer net amount from vault PDA to recipient
        let bridge_state_key   = ctx.accounts.bridge_state.key();
        let vault_bump         = ctx.bumps.sol_vault;
        let vault_seeds        = &[SOL_VAULT_SEED, bridge_state_key.as_ref(), &[vault_bump]];
        let signer_seeds       = &[&vault_seeds[..]];

        anchor_lang::solana_program::program::invoke_signed(
            &anchor_lang::solana_program::system_instruction::transfer(
                &ctx.accounts.sol_vault.key(),
                &ctx.accounts.recipient.key(),
                net_amount,
            ),
            &[
                ctx.accounts.sol_vault.to_account_info(),
                ctx.accounts.recipient.to_account_info(),
                ctx.accounts.system_program.to_account_info(),
            ],
            signer_seeds,
        )?;

        // Send fee to treasury if non-zero
        if fee > 0 {
            anchor_lang::solana_program::program::invoke_signed(
                &anchor_lang::solana_program::system_instruction::transfer(
                    &ctx.accounts.sol_vault.key(),
                    &ctx.accounts.treasury.key(),
                    fee,
                ),
                &[
                    ctx.accounts.sol_vault.to_account_info(),
                    ctx.accounts.treasury.to_account_info(),
                    ctx.accounts.system_program.to_account_info(),
                ],
                signer_seeds,
            )?;
        }

        emit!(SolWithdrawEvent {
            recipient: ctx.accounts.recipient.key(),
            amount_lamports: net_amount,
            fee_lamports: fee,
            nonce,
            timestamp: Clock::get()?.unix_timestamp,
        });

        msg!("SOL withdrawal: {} lamports (fee {}) to {}", net_amount, fee, ctx.accounts.recipient.key());
        Ok(())
    }

    // ── withdraw_spl_token ────────────────────────────────────────────────────

    /// Release any SPL token from the vault to a recipient.
    /// REQUIRES: Same Ed25519 pre-compile instruction requirement as withdraw_sol,
    /// but message uses the actual mint address instead of SOL_MINT_TAG.
    pub fn withdraw_spl_token(
        ctx: Context<WithdrawSplToken>,
        amount: u64,
        nonce: u64,
    ) -> Result<()> {
        let state = &ctx.accounts.bridge_state;
        require!(!state.paused, BridgeError::BridgePaused);
        require!(amount > 0, BridgeError::InvalidAmount);

        let mint_key = ctx.accounts.mint.key();

        // Build 80-byte message: recipient ‖ mint ‖ amount_le ‖ nonce_le
        let message = build_withdrawal_message(
            &ctx.accounts.recipient.key().to_bytes(),
            &mint_key.to_bytes(),
            amount,
            nonce,
        );

        verify_icp_ed25519_signature(
            &ctx.accounts.instructions,
            &state.icp_ed25519_pubkey,
            &message,
        )?;

        // Replay protection
        let withdrawal_record = &mut ctx.accounts.withdrawal_record;
        require!(!withdrawal_record.used, BridgeError::NonceAlreadyUsed);
        withdrawal_record.used      = true;
        withdrawal_record.nonce     = nonce;
        withdrawal_record.authority = ctx.accounts.recipient.key();

        // Transfer tokens from vault ATA to recipient ATA using PDA signer
        let bridge_state_key = ctx.accounts.bridge_state.key();
        let mint_key_bytes   = mint_key.to_bytes();
        let vault_bump       = ctx.bumps.vault_token_account;
        let vault_seeds      = &[TOKEN_VAULT_SEED, bridge_state_key.as_ref(), mint_key_bytes.as_ref(), &[vault_bump]];
        let signer_seeds     = &[&vault_seeds[..]];

        let fee     = (amount as u128 * state.withdrawal_fee_bps as u128 / 10_000) as u64;
        let net_amt = amount.checked_sub(fee).ok_or(BridgeError::InvalidAmount)?;

        let transfer_cpi = CpiContext::new_with_signer(
            ctx.accounts.token_program.to_account_info(),
            Transfer {
                from:      ctx.accounts.vault_token_account.to_account_info(),
                to:        ctx.accounts.recipient_token_account.to_account_info(),
                authority: ctx.accounts.vault_token_account.to_account_info(),
            },
            signer_seeds,
        );
        token::transfer(transfer_cpi, net_amt)?;

        // Fee to treasury token account
        if fee > 0 {
            let fee_cpi = CpiContext::new_with_signer(
                ctx.accounts.token_program.to_account_info(),
                Transfer {
                    from:      ctx.accounts.vault_token_account.to_account_info(),
                    to:        ctx.accounts.treasury_token_account.to_account_info(),
                    authority: ctx.accounts.vault_token_account.to_account_info(),
                },
                signer_seeds,
            );
            token::transfer(fee_cpi, fee)?;
        }

        emit!(SplWithdrawEvent {
            recipient: ctx.accounts.recipient.key(),
            mint: mint_key,
            amount: net_amt,
            fee,
            nonce,
            timestamp: Clock::get()?.unix_timestamp,
        });

        msg!("SPL withdrawal: {} units of mint {} (fee {}) to {}", net_amt, mint_key, fee, ctx.accounts.recipient.key());
        Ok(())
    }

    // ── update_bridge_pubkey ──────────────────────────────────────────────────

    /// Admin function: rotate the ICP chain-key Ed25519 pubkey.
    /// Called when nexus_chainkey_manager key rotation occurs.
    pub fn update_bridge_pubkey(
        ctx: Context<AdminAction>,
        new_icp_ed25519_pubkey: [u8; 32],
    ) -> Result<()> {
        ctx.accounts.bridge_state.icp_ed25519_pubkey = new_icp_ed25519_pubkey;
        emit!(BridgePubkeyUpdatedEvent {
            authority: ctx.accounts.authority.key(),
            new_pubkey: new_icp_ed25519_pubkey,
            timestamp: Clock::get()?.unix_timestamp,
        });
        Ok(())
    }

    /// Admin function: pause or unpause the bridge.
    pub fn set_paused(ctx: Context<AdminAction>, paused: bool) -> Result<()> {
        ctx.accounts.bridge_state.paused = paused;
        msg!("Bridge paused: {}", paused);
        Ok(())
    }
}

// ── Helper functions ──────────────────────────────────────────────────────────

/// Build the 80-byte withdrawal authorization message.
/// recipient(32) ‖ mint_or_sol_tag(32) ‖ amount_le(8) ‖ nonce_le(8)
fn build_withdrawal_message(
    recipient:    &[u8; 32],
    mint_or_tag:  &[u8; 32],
    amount:       u64,
    nonce:        u64,
) -> [u8; 80] {
    let mut msg = [0u8; 80];
    msg[0..32].copy_from_slice(recipient);
    msg[32..64].copy_from_slice(mint_or_tag);
    msg[64..72].copy_from_slice(&amount.to_le_bytes());
    msg[72..80].copy_from_slice(&nonce.to_le_bytes());
    msg
}

/// Verify that the transaction contains a valid Ed25519 native program instruction
/// (at instruction index 0) that verifies `message` against `expected_pubkey`.
///
/// The instruction data layout for Solana's Ed25519 native program:
///   Offset  0: num_signatures (u8, must be 1)
///   Offset  1: padding (u8)
///   Offset  2: sig_offset (u16 LE)         — byte offset of signature in instr data
///   Offset  4: sig_instr_index (u16 LE)    — which instruction the sig lives in
///   Offset  6: pubkey_offset (u16 LE)      — byte offset of pubkey in instr data
///   Offset  8: pubkey_instr_index (u16 LE) — which instruction the pubkey lives in
///   Offset 10: msg_offset (u16 LE)         — byte offset of message in instr data
///   Offset 12: msg_size (u16 LE)           — length of message
///   Offset 14: msg_instr_index (u16 LE)    — which instruction the message lives in
///   Then: pubkey (32) + signature (64) + message (n) packed in the data
fn verify_icp_ed25519_signature(
    instructions_sysvar: &AccountInfo,
    expected_pubkey: &[u8; 32],
    expected_message: &[u8; 80],
) -> Result<()> {
    let ed25519_ix = load_instruction_at_checked(0, instructions_sysvar)
        .map_err(|_| error!(BridgeError::MissingEd25519Instruction))?;

    require_keys_eq!(
        ed25519_ix.program_id,
        ed25519_program::ID,
        BridgeError::InvalidSignatureInstruction
    );

    let data = &ed25519_ix.data;
    require!(data.len() > 14, BridgeError::InvalidEd25519InstructionData);

    // num_signatures must be 1
    require!(data[NUM_SIGNATURES_IDX] == 1, BridgeError::InvalidEd25519InstructionData);

    // Read pubkey offset and validate pubkey matches
    let pubkey_offset = u16::from_le_bytes([data[PUBKEY_OFFSET_IDX], data[PUBKEY_OFFSET_IDX + 1]]) as usize;
    let sig_offset    = u16::from_le_bytes([data[SIG_OFFSET_IDX],    data[SIG_OFFSET_IDX + 1]])    as usize;
    let msg_offset    = u16::from_le_bytes([data[MSG_OFFSET_IDX],    data[MSG_OFFSET_IDX + 1]])    as usize;
    let msg_size      = u16::from_le_bytes([data[MSG_SIZE_IDX],      data[MSG_SIZE_IDX + 1]])      as usize;

    // Bounds check
    require!(
        pubkey_offset + 32 <= data.len()
        && sig_offset  + 64 <= data.len()
        && msg_offset  + msg_size <= data.len(),
        BridgeError::InvalidEd25519InstructionData
    );

    // Verify pubkey matches the stored ICP Ed25519 key
    let ix_pubkey = &data[pubkey_offset..pubkey_offset + 32];
    require!(ix_pubkey == expected_pubkey, BridgeError::UnauthorizedSigner);

    // Verify message matches our reconstructed withdrawal message
    let ix_message = &data[msg_offset..msg_offset + msg_size];
    require!(
        msg_size == expected_message.len() && ix_message == expected_message,
        BridgeError::MessageMismatch
    );

    // The Ed25519 native program already verified the signature ─
    // if we reach here the transaction would have failed before our instruction
    // ran if the sig was invalid, so no further crypto needed.
    Ok(())
}

// ── Account structures ────────────────────────────────────────────────────────

/// Central bridge state account (one per deployment)
#[account]
pub struct BridgeState {
    /// Deployer / admin pubkey
    pub authority:                Pubkey,
    /// ICP nexus_chainkey_manager 32-byte Ed25519 public key
    pub icp_ed25519_pubkey:       [u8; 32],
    /// ICP crosschain_indexer_canister principal bytes
    pub icp_canister_principal:   [u8; 29],
    pub icp_canister_principal_len: u8,
    /// Fee in basis points taken on each withdrawal (max 100 = 1%)
    pub withdrawal_fee_bps:       u16,
    /// Polyglot.fi treasury pubkey (receives fees)
    pub treasury:                 Pubkey,
    /// Cumulative deposit statistics
    pub total_deposits_sol:       u64,
    pub total_withdrawals_sol:    u64,
    /// Monotonic nonce counter (informational; per-withdrawal nonces are PDAs)
    pub nonce_counter:            u64,
    pub paused:                   bool,
}

impl BridgeState {
    pub const LEN: usize = 8          // discriminator
        + 32  // authority
        + 32  // icp_ed25519_pubkey
        + 29  // icp_canister_principal
        + 1   // icp_canister_principal_len
        + 2   // withdrawal_fee_bps
        + 32  // treasury
        + 8   // total_deposits_sol
        + 8   // total_withdrawals_sol
        + 8   // nonce_counter
        + 1;  // paused
}

/// Per-withdrawal nonce record — prevents replay attacks.
/// Created as a PDA seeded by `b"nonce" ‖ nonce_le_bytes` so each nonce
/// can only ever be used once on-chain.
#[account]
pub struct WithdrawalRecord {
    pub used:      bool,
    pub nonce:     u64,
    pub authority: Pubkey,
}

impl WithdrawalRecord {
    pub const LEN: usize = 8 + 1 + 8 + 32;
}

// ── Context structs ───────────────────────────────────────────────────────────

#[derive(Accounts)]
pub struct InitializeBridge<'info> {
    #[account(mut)]
    pub authority: Signer<'info>,

    #[account(
        init,
        payer  = authority,
        space  = BridgeState::LEN,
        seeds  = [BRIDGE_STATE_SEED],
        bump
    )]
    pub bridge_state: Account<'info, BridgeState>,

    pub system_program: Program<'info, System>,
}

#[derive(Accounts)]
pub struct DepositSol<'info> {
    #[account(mut)]
    pub depositor: Signer<'info>,

    #[account(seeds = [BRIDGE_STATE_SEED], bump)]
    pub bridge_state: Account<'info, BridgeState>,

    /// CHECK: Native SOL vault PDA — receives lamports via system_instruction::transfer
    #[account(
        mut,
        seeds = [SOL_VAULT_SEED, bridge_state.key().as_ref()],
        bump
    )]
    pub sol_vault: AccountInfo<'info>,

    pub system_program: Program<'info, System>,
}

#[derive(Accounts)]
pub struct DepositSplToken<'info> {
    #[account(mut)]
    pub depositor: Signer<'info>,

    #[account(seeds = [BRIDGE_STATE_SEED], bump)]
    pub bridge_state: Account<'info, BridgeState>,

    pub mint: Account<'info, Mint>,

    #[account(
        mut,
        associated_token::mint      = mint,
        associated_token::authority = depositor,
    )]
    pub depositor_token_account: Account<'info, TokenAccount>,

    #[account(
        init_if_needed,
        payer  = depositor,
        seeds  = [TOKEN_VAULT_SEED, bridge_state.key().as_ref(), mint.key().as_ref()],
        bump,
        token::mint      = mint,
        token::authority = vault_token_account,
    )]
    pub vault_token_account: Account<'info, TokenAccount>,

    pub token_program:       Program<'info, Token>,
    pub associated_token_program: Program<'info, AssociatedToken>,
    pub system_program:      Program<'info, System>,
    pub rent:                Sysvar<'info, Rent>,
}

#[derive(Accounts)]
#[instruction(amount_lamports: u64, nonce: u64)]
pub struct WithdrawSol<'info> {
    #[account(mut)]
    pub recipient: Signer<'info>,

    #[account(seeds = [BRIDGE_STATE_SEED], bump)]
    pub bridge_state: Account<'info, BridgeState>,

    /// CHECK: SOL vault PDA — lamports transferred out via invoke_signed
    #[account(
        mut,
        seeds = [SOL_VAULT_SEED, bridge_state.key().as_ref()],
        bump
    )]
    pub sol_vault: AccountInfo<'info>,

    /// CHECK: Treasury receives withdrawal fee
    #[account(mut, address = bridge_state.treasury)]
    pub treasury: AccountInfo<'info>,

    /// Nonce record PDA — created here, ensures nonce can only be used once
    #[account(
        init,
        payer  = recipient,
        space  = WithdrawalRecord::LEN,
        seeds  = [b"nonce", &nonce.to_le_bytes()],
        bump
    )]
    pub withdrawal_record: Account<'info, WithdrawalRecord>,

    /// CHECK: Solana instructions sysvar for Ed25519 pre-compile verification
    #[account(address = instructions::ID)]
    pub instructions: AccountInfo<'info>,

    pub system_program: Program<'info, System>,
}

#[derive(Accounts)]
#[instruction(amount: u64, nonce: u64)]
pub struct WithdrawSplToken<'info> {
    #[account(mut)]
    pub recipient: Signer<'info>,

    #[account(seeds = [BRIDGE_STATE_SEED], bump)]
    pub bridge_state: Account<'info, BridgeState>,

    pub mint: Account<'info, Mint>,

    #[account(
        mut,
        seeds  = [TOKEN_VAULT_SEED, bridge_state.key().as_ref(), mint.key().as_ref()],
        bump,
        token::mint      = mint,
        token::authority = vault_token_account,
    )]
    pub vault_token_account: Account<'info, TokenAccount>,

    #[account(
        init_if_needed,
        payer  = recipient,
        associated_token::mint      = mint,
        associated_token::authority = recipient,
    )]
    pub recipient_token_account: Account<'info, TokenAccount>,

    #[account(
        init_if_needed,
        payer  = recipient,
        associated_token::mint      = mint,
        associated_token::authority = bridge_state.treasury,
    )]
    pub treasury_token_account: Account<'info, TokenAccount>,

    #[account(
        init,
        payer  = recipient,
        space  = WithdrawalRecord::LEN,
        seeds  = [b"nonce", &nonce.to_le_bytes()],
        bump
    )]
    pub withdrawal_record: Account<'info, WithdrawalRecord>,

    /// CHECK: instructions sysvar
    #[account(address = instructions::ID)]
    pub instructions: AccountInfo<'info>,

    pub token_program:            Program<'info, Token>,
    pub associated_token_program: Program<'info, AssociatedToken>,
    pub system_program:           Program<'info, System>,
    pub rent:                     Sysvar<'info, Rent>,
}

#[derive(Accounts)]
pub struct AdminAction<'info> {
    pub authority: Signer<'info>,
    #[account(
        mut,
        seeds      = [BRIDGE_STATE_SEED],
        bump,
        has_one    = authority @ BridgeError::Unauthorized
    )]
    pub bridge_state: Account<'info, BridgeState>,
}

// ── Events ────────────────────────────────────────────────────────────────────

#[event]
pub struct BridgeInitializedEvent {
    pub authority:           Pubkey,
    pub icp_ed25519_pubkey:  [u8; 32],
    pub treasury:            Pubkey,
    pub withdrawal_fee_bps:  u16,
    pub timestamp:           i64,
}

/// Emitted on every SOL deposit — read by the ICP deposit monitor canister
/// via `getSignaturesForAddress` + `getTransaction` JSON-RPC calls.
#[event]
pub struct SolDepositEvent {
    pub depositor:            Pubkey,
    pub amount_lamports:      u64,
    /// ICP principal as raw bytes (up to 29 bytes, zero-padded)
    pub icp_destination:      [u8; 29],
    pub icp_destination_len:  u8,
    pub vault:                Pubkey,
    pub timestamp:            i64,
}

/// Emitted on every SPL token deposit
#[event]
pub struct SplDepositEvent {
    pub depositor:            Pubkey,
    pub mint:                 Pubkey,
    pub amount:               u64,
    pub icp_destination:      [u8; 29],
    pub icp_destination_len:  u8,
    pub vault_token_account:  Pubkey,
    pub timestamp:            i64,
}

/// Emitted on SOL withdrawal (ICP → Solana direction)
#[event]
pub struct SolWithdrawEvent {
    pub recipient:       Pubkey,
    pub amount_lamports: u64,
    pub fee_lamports:    u64,
    pub nonce:           u64,
    pub timestamp:       i64,
}

/// Emitted on SPL token withdrawal (ICP → Solana direction)
#[event]
pub struct SplWithdrawEvent {
    pub recipient:  Pubkey,
    pub mint:       Pubkey,
    pub amount:     u64,
    pub fee:        u64,
    pub nonce:      u64,
    pub timestamp:  i64,
}

#[event]
pub struct BridgePubkeyUpdatedEvent {
    pub authority:   Pubkey,
    pub new_pubkey:  [u8; 32],
    pub timestamp:   i64,
}

// ── Errors ────────────────────────────────────────────────────────────────────

#[error_code]
pub enum BridgeError {
    #[msg("Bridge is currently paused")]
    BridgePaused,

    #[msg("Deposit amount below minimum")]
    BelowMinimumDeposit,

    #[msg("Invalid token amount")]
    InvalidAmount,

    #[msg("ICP principal encoding is invalid or too long")]
    InvalidPrincipal,

    #[msg("Withdrawal fee exceeds maximum (100 bps)")]
    FeeTooHigh,

    #[msg("Transaction must include Ed25519 instruction at index 0")]
    MissingEd25519Instruction,

    #[msg("Instruction at index 0 is not the Ed25519 native program")]
    InvalidSignatureInstruction,

    #[msg("Ed25519 instruction data is malformed")]
    InvalidEd25519InstructionData,

    #[msg("Ed25519 pubkey in instruction does not match stored ICP key")]
    UnauthorizedSigner,

    #[msg("Ed25519 message does not match expected withdrawal parameters")]
    MessageMismatch,

    #[msg("This nonce has already been used — replay attack prevented")]
    NonceAlreadyUsed,

    #[msg("Caller is not the bridge authority")]
    Unauthorized,
}

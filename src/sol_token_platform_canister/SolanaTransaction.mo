import Array  "mo:base/Array";
import Blob   "mo:base/Blob";
import Buffer "mo:base/Buffer";
import Nat    "mo:base/Nat";
import Nat8   "mo:base/Nat8";
import Nat32  "mo:base/Nat32";
import Nat64  "mo:base/Nat64";
import Text   "mo:base/Text";

/// Solana transaction building utilities for ICP canisters.
///
/// Provides base58/base64 encoding, compact-u16 varint encoding, LE integer
/// packing, and full Solana transaction message construction for creating
/// an SPL token mint account on Solana mainnet.
///
/// Flow expected by the caller:
///   1.  Derive payer and mint Ed25519 public keys via sign_with_schnorr.
///   2.  Fetch recentBlockhash from Solana JSON-RPC.
///   3.  Call buildCreateMintMessage() → raw message bytes.
///   4.  Call sign_with_schnorr twice with the message bytes (payer path,
///       mint path).
///   5.  Call assembleTransaction(sig1, sig2, message) → wire bytes.
///   6.  base64Encode(wire bytes) → submit via sendTransaction JSON-RPC.
module {

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  // WELL-KNOWN PROGRAM ADDRESSES (raw 32-byte arrays)
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  // System Program : 11111111111111111111111111111111
  public let SYSTEM_PROGRAM : [Nat8] = [
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
  ];

  // SPL Token Program : TokenkegQfeZyiNwAJbNbGKPFXCWuBvf9Ss623VQ5DA
  // Hex: 06ddf6e1d765a193d9cbe146ceeb79ac1cb485ed5f5b37913a8cf5857eff00a9
  public let TOKEN_PROGRAM : [Nat8] = [
    6, 221, 246, 225, 215, 101, 161, 147,
    217, 203, 225,  70, 206, 235, 121, 172,
    28, 180, 133, 237,  95,  91,  55, 145,
    58, 140, 245, 133, 126, 255,   0, 169
  ];

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  // INTEGER PACKING
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  public func encodeU32LE(n : Nat32) : [Nat8] {
    [ Nat8.fromNat(Nat32.toNat(n         & 0xff)),
      Nat8.fromNat(Nat32.toNat((n >> 8)  & 0xff)),
      Nat8.fromNat(Nat32.toNat((n >> 16) & 0xff)),
      Nat8.fromNat(Nat32.toNat((n >> 24) & 0xff)) ]
  };

  public func encodeU64LE(n : Nat64) : [Nat8] {
    [ Nat8.fromNat(Nat64.toNat(n         & 0xff)),
      Nat8.fromNat(Nat64.toNat((n >> 8)  & 0xff)),
      Nat8.fromNat(Nat64.toNat((n >> 16) & 0xff)),
      Nat8.fromNat(Nat64.toNat((n >> 24) & 0xff)),
      Nat8.fromNat(Nat64.toNat((n >> 32) & 0xff)),
      Nat8.fromNat(Nat64.toNat((n >> 40) & 0xff)),
      Nat8.fromNat(Nat64.toNat((n >> 48) & 0xff)),
      Nat8.fromNat(Nat64.toNat((n >> 56) & 0xff)) ]
  };

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  // COMPACT-U16 (Solana wire varint)
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  public func encodeCompactU16(n : Nat) : [Nat8] {
    if      (n <= 0x7f)   { [Nat8.fromNat(n)] }
    else if (n <= 0x3fff) {
      [ Nat8.fromNat(n % 128 + 128),
        Nat8.fromNat((n / 128) % 128) ]
    } else {
      [ Nat8.fromNat(n % 128 + 128),
        Nat8.fromNat((n / 128) % 128 + 128),
        Nat8.fromNat((n / 16384) % 4) ]
    }
  };

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  // BASE-58
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  private let BASE58_ALPHA : [Char] = [
    '1','2','3','4','5','6','7','8','9',
    'A','B','C','D','E','F','G','H','J','K','L','M',
    'N','P','Q','R','S','T','U','V','W','X','Y','Z',
    'a','b','c','d','e','f','g','h','i','j','k','m',
    'n','o','p','q','r','s','t','u','v','w','x','y','z'
  ];

  /// Encode raw bytes to a base58 string (Bitcoin / Solana alphabet).
  public func base58Encode(bytes : [Nat8]) : Text {
    // Count leading zero bytes → map to leading '1' characters.
    var lz = 0;
    label lp for (b in bytes.vals()) {
      if (b == 0) { lz += 1 } else { break lp };
    };

    // Allocate enough room for the converted digits (⌈len × log256/log58⌉ + 1).
    let maxLen = bytes.size() * 137 / 100 + 2;
    let digits = Array.init<Nat8>(maxLen, 0);
    var digitsLen = 1;

    for (b in bytes.vals()) {
      var carry = Nat8.toNat(b);
      var i = 0;
      while (i < digitsLen) {
        carry += 256 * Nat8.toNat(digits[i]);
        digits[i] := Nat8.fromNat(carry % 58);
        carry /= 58;
        i += 1;
      };
      while (carry > 0) {
        digits[digitsLen] := Nat8.fromNat(carry % 58);
        carry /= 58;
        digitsLen += 1;
      };
    };

    let buf = Buffer.Buffer<Char>(lz + digitsLen);
    var z = 0;
    while (z < lz) { buf.add('1'); z += 1 };
    var i = digitsLen;
    while (i > 0) { i -= 1; buf.add(BASE58_ALPHA[Nat8.toNat(digits[i])]) };
    Text.fromIter(buf.vals())
  };

  /// Decode a base58-encoded string.  Returns null on invalid character.
  public func base58Decode(s : Text) : ?[Nat8] {
    let chars = Text.toArray(s);

    var lz = 0;
    label lp for (c in chars.vals()) {
      if (c == '1') { lz += 1 } else { break lp };
    };

    let maxLen = chars.size() * 74 / 100 + 2;
    let digits = Array.init<Nat8>(maxLen, 0);
    var digitsLen = 1;

    for (c in chars.vals()) {
      // Find character value in alphabet.
      var charVal : ?Nat = null;
      var idx = 0;
      for (ac in BASE58_ALPHA.vals()) {
        if (ac == c) { charVal := ?idx };
        idx += 1;
      };
      let cv = switch (charVal) {
        case null { return null };
        case (?v) v;
      };

      var carry = cv;
      var i = 0;
      while (i < digitsLen) {
        carry += 58 * Nat8.toNat(digits[i]);
        digits[i] := Nat8.fromNat(carry % 256);
        carry /= 256;
        i += 1;
      };
      while (carry > 0) {
        digits[digitsLen] := Nat8.fromNat(carry % 256);
        carry /= 256;
        digitsLen += 1;
      };
    };

    let buf = Buffer.Buffer<Nat8>(lz + digitsLen);
    var z = 0;
    while (z < lz) { buf.add(0); z += 1 };
    var i = digitsLen;
    while (i > 0) { i -= 1; buf.add(digits[i]) };
    ?Buffer.toArray(buf)
  };

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  // BASE-64 (RFC 4648, for sendTransaction JSON-RPC payload)
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  private let B64 : [Char] = [
    'A','B','C','D','E','F','G','H','I','J','K','L','M',
    'N','O','P','Q','R','S','T','U','V','W','X','Y','Z',
    'a','b','c','d','e','f','g','h','i','j','k','l','m',
    'n','o','p','q','r','s','t','u','v','w','x','y','z',
    '0','1','2','3','4','5','6','7','8','9','+','/'
  ];

  public func base64Encode(bytes : [Nat8]) : Text {
    let n = bytes.size();
    let buf = Buffer.Buffer<Char>((n * 4 + 2) / 3 + 4);
    var i = 0;
    while (i + 2 < n) {
      let b0 = Nat8.toNat(bytes[i]);
      let b1 = Nat8.toNat(bytes[i + 1]);
      let b2 = Nat8.toNat(bytes[i + 2]);
      buf.add(B64[ b0 / 4 ]);
      buf.add(B64[(b0 % 4) * 16 + b1 / 16]);
      buf.add(B64[(b1 % 16) * 4 + b2 / 64]);
      buf.add(B64[ b2 % 64 ]);
      i += 3;
    };
    if (i + 1 == n) {
      let b0 = Nat8.toNat(bytes[i]);
      buf.add(B64[b0 / 4]);
      buf.add(B64[(b0 % 4) * 16]);
      buf.add('='); buf.add('=');
    } else if (i + 2 == n) {
      let b0 = Nat8.toNat(bytes[i]);
      let b1 = Nat8.toNat(bytes[i + 1]);
      buf.add(B64[b0 / 4]);
      buf.add(B64[(b0 % 4) * 16 + b1 / 16]);
      buf.add(B64[(b1 % 16) * 4]);
      buf.add('=');
    };
    Text.fromIter(buf.vals())
  };

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  // SOLANA TRANSACTION MESSAGE BUILDER
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  /// Build the raw unsigned Solana transaction message for creating an SPL
  /// token mint account.  The caller must sign this message with both the
  /// payer key and the mint key before assembling the final transaction.
  ///
  /// Account layout in the message (4 accounts):
  ///   [0] payer        — writable signer   (platform treasury Ed25519 key)
  ///   [1] mint         — writable signer   (new unique derived Ed25519 key)
  ///   [2] sys_program  — readonly unsigned (11111111…)
  ///   [3] tok_program  — readonly unsigned (TokenkegQ…)
  ///
  /// Instructions:
  ///   1. SystemProgram::CreateAccount  → allocates 82-byte mint account storage
  ///   2. TokenProgram::InitializeMint2 → initialises the mint (no rent sysvar required)
  ///
  /// Parameters:
  ///   payerPubkey     — 32 bytes, platform's treasury Solana public key
  ///   mintPubkey      — 32 bytes, unique derived mint public key
  ///   mintAuthority   — 32 bytes, who can call MintTo later (e.g. user's wallet)
  ///   decimals        — SPL token decimal places (0–18)
  ///   recentBlockhash — 32 bytes, obtained from getLatestBlockhash RPC call
  ///   lamports        — rent-exempt lamports for 82-byte account (≥ 1,461,600)
  public func buildCreateMintMessage(
    payerPubkey     : [Nat8],
    mintPubkey      : [Nat8],
    mintAuthority   : [Nat8],
    decimals        : Nat8,
    recentBlockhash : [Nat8],
    lamports        : Nat64,
  ) : [Nat8] {
    let buf = Buffer.Buffer<Nat8>(280);

    // ── Message header (3 bytes) ────────────────────────────────────────────
    buf.add(2);   // num_required_signatures
    buf.add(0);   // num_readonly_signed_accounts
    buf.add(2);   // num_readonly_unsigned_accounts

    // ── Static account list (4 pubkeys = 4 × 32 = 128 bytes) ───────────────
    for (b in encodeCompactU16(4).vals()) { buf.add(b) };
    for (b in payerPubkey.vals())    { buf.add(b) };   // [0] writable signer
    for (b in mintPubkey.vals())     { buf.add(b) };   // [1] writable signer
    for (b in SYSTEM_PROGRAM.vals()) { buf.add(b) };   // [2] readonly unsigned
    for (b in TOKEN_PROGRAM.vals())  { buf.add(b) };   // [3] readonly unsigned

    // ── Recent blockhash (32 bytes) ─────────────────────────────────────────
    for (b in recentBlockhash.vals()) { buf.add(b) };

    // ── Instruction count = 2 ───────────────────────────────────────────────
    for (b in encodeCompactU16(2).vals()) { buf.add(b) };

    // ── Instruction 1: SystemProgram::CreateAccount ─────────────────────────
    // program_id_index = 2 (SYSTEM_PROGRAM)
    buf.add(2);
    // accounts: payer[0], mint[1]
    for (b in encodeCompactU16(2).vals()) { buf.add(b) };
    buf.add(0); buf.add(1);
    // data = discriminant(u32 LE=0) | lamports(u64 LE) | space(u64 LE=82) | owner(32 bytes=TOKEN_PROGRAM)
    let d1 = Buffer.Buffer<Nat8>(52);
    for (b in encodeU32LE(0)      .vals()) { d1.add(b) };  // CreateAccount = 0
    for (b in encodeU64LE(lamports).vals()) { d1.add(b) };
    for (b in encodeU64LE(82)     .vals()) { d1.add(b) };  // mint account = 82 bytes
    for (b in TOKEN_PROGRAM.vals())        { d1.add(b) };  // owner = token program
    for (b in encodeCompactU16(d1.size()).vals()) { buf.add(b) };
    for (b in d1.vals()) { buf.add(b) };

    // ── Instruction 2: TokenProgram::InitializeMint2 (discriminant=20) ─────
    // program_id_index = 3 (TOKEN_PROGRAM)
    buf.add(3);
    // accounts: mint[1] only
    for (b in encodeCompactU16(1).vals()) { buf.add(b) };
    buf.add(1);
    // data layout (67 bytes total, matches @solana/spl-token layout):
    //   u8  instruction = 20
    //   u8  decimals
    //   [32] mint_authority
    //   u8  freeze_authority_option = 0 (None)
    //   [32] freeze_authority = zeros (always present even when None)
    let d2 = Buffer.Buffer<Nat8>(67);
    d2.add(20);
    d2.add(decimals);
    for (b in mintAuthority.vals()) { d2.add(b) };
    d2.add(0);  // freeze_authority_option = None
    var z = 0;
    while (z < 32) { d2.add(0); z += 1 };  // freeze_authority placeholder = zeros
    for (b in encodeCompactU16(d2.size()).vals()) { buf.add(b) };
    for (b in d2.vals()) { buf.add(b) };

    Buffer.toArray(buf)
  };

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  // TRANSACTION ASSEMBLY
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  /// Assemble a fully-signed Solana transaction wire format from:
  ///   sig1    — 64-byte payer Ed25519 signature (over the message bytes)
  ///   sig2    — 64-byte mint Ed25519 signature  (over the same message bytes)
  ///   message — raw message bytes from buildCreateMintMessage()
  ///
  /// Wire format: [compact-u16: 2] [sig1: 64] [sig2: 64] [message: N]
  public func assembleTransaction(
    sig1    : [Nat8],
    sig2    : [Nat8],
    message : [Nat8],
  ) : [Nat8] {
    let buf = Buffer.Buffer<Nat8>(1 + 64 + 64 + message.size());
    for (b in encodeCompactU16(2).vals()) { buf.add(b) };
    for (b in sig1.vals())    { buf.add(b) };
    for (b in sig2.vals())    { buf.add(b) };
    for (b in message.vals()) { buf.add(b) };
    Buffer.toArray(buf)
  };

  // Associated Token Account Program: ATokenGPvbdGVxr1b2hvZbsiqW5xWH25efTNsLJA8knL
  public let ATA_PROGRAM : [Nat8] = [
    140,151,37,143,78,36,137,241,187,61,16,41,20,142,13,131,
    11,90,19,153,218,255,16,132,4,142,123,216,219,233,248,89
  ];

  /// Build a Solana transaction message that:
  ///   1. Creates (idempotent) the Associated Token Account for `walletBytes`
  ///   2. Mints `amount` raw units of `mintBytes` into that ATA
  ///
  /// Only one signature required: the payer / mint authority (`payerBytes`).
  /// Account layout:
  ///   [0] payer (signer, writable)
  ///   [1] ata   (writable)
  ///   [2] mint  (writable)
  ///   [3] wallet (readonly)
  ///   [4] system_program (readonly)
  ///   [5] token_program  (readonly)
  ///   [6] ata_program    (readonly)
  public func buildMintToMessage(
    payerBytes : [Nat8],   // 32 bytes — mint authority public key
    mintBytes  : [Nat8],   // 32 bytes — SPL mint address
    ataBytes   : [Nat8],   // 32 bytes — recipient's associated token account
    walletBytes: [Nat8],   // 32 bytes — recipient wallet (owner of ATA)
    amount     : Nat64,    // raw token units
    blockhash  : [Nat8],   // 32 bytes — recent blockhash
  ) : [Nat8] {
    let buf = Buffer.Buffer<Nat8>(512);

    // ── Header ─────────────────────────────────────────────────────────────
    // numRequiredSignatures=1, numReadonlySignedAccounts=0, numReadonlyUnsignedAccounts=4
    buf.add(1); buf.add(0); buf.add(4);

    // ── Accounts (7) ───────────────────────────────────────────────────────
    for (b in encodeCompactU16(7).vals()) { buf.add(b) };
    for (b in payerBytes .vals()) { buf.add(b) }; // [0] signer writable
    for (b in ataBytes   .vals()) { buf.add(b) }; // [1] writable
    for (b in mintBytes  .vals()) { buf.add(b) }; // [2] writable
    for (b in walletBytes.vals()) { buf.add(b) }; // [3] readonly
    for (b in SYSTEM_PROGRAM.vals()) { buf.add(b) }; // [4] readonly
    for (b in TOKEN_PROGRAM .vals()) { buf.add(b) }; // [5] readonly
    for (b in ATA_PROGRAM   .vals()) { buf.add(b) }; // [6] readonly

    // ── Blockhash ──────────────────────────────────────────────────────────
    for (b in blockhash.vals()) { buf.add(b) };

    // ── 2 Instructions ─────────────────────────────────────────────────────
    for (b in encodeCompactU16(2).vals()) { buf.add(b) };

    // ── Instruction 1: createIdempotentATA ─────────────────────────────────
    // program = [6] (ATA_PROGRAM)
    buf.add(6);
    // accounts: payer[0], ata[1], wallet[3], mint[2], sys[4], tok[5]
    for (b in encodeCompactU16(6).vals()) { buf.add(b) };
    buf.add(0); buf.add(1); buf.add(3); buf.add(2); buf.add(4); buf.add(5);
    // data: [1] = idempotent variant
    for (b in encodeCompactU16(1).vals()) { buf.add(b) };
    buf.add(1);

    // ── Instruction 2: mintTo ──────────────────────────────────────────────
    // program = [5] (TOKEN_PROGRAM)
    buf.add(5);
    // accounts: mint[2], ata[1], authority[0]
    for (b in encodeCompactU16(3).vals()) { buf.add(b) };
    buf.add(2); buf.add(1); buf.add(0);
    // data: discriminant=7 (1 byte) + amount (8 bytes LE)
    for (b in encodeCompactU16(9).vals()) { buf.add(b) };
    buf.add(7);
    for (b in encodeU64LE(amount).vals()) { buf.add(b) };

    Buffer.toArray(buf)
  };

  // Metaplex Token Metadata Program: metaqbxxUerdq28cj1RbAWkYQm3ybzjb6a8bt518x1s
  public let META_PROGRAM : [Nat8] = [
    11,112,101,177,227,209,124,69, 56,157, 82,127,107,  4,195,205,
    88,184,108,115, 26,160,253,181, 73,182,209,188,  3,248, 41, 70
  ];

  /// Build a Solana transaction message for Metaplex CreateMetadataAccountV3.
  ///
  /// Creates (or overwrites if already present) the on-chain name/symbol/uri
  /// metadata for an SPL mint so wallets display it correctly.
  ///
  /// The platform key is used as payer, mintAuthority, AND updateAuthority
  /// (all three map to account index 0 in the message).
  ///
  /// Account layout (5 unique accounts):
  ///   [0] payer / mintAuthority / updateAuthority — writable signer
  ///   [1] metadataPDA                             — writable unsigned
  ///   [2] mint                                    — readonly unsigned
  ///   [3] system_program                          — readonly unsigned
  ///   [4] metadata_program (invoked program)      — readonly unsigned
  ///
  /// Pre-compute metadataPDA off-chain:
  ///   seeds = ["metadata", META_PROGRAM, mint]
  ///   program = META_PROGRAM
  public func buildCreateMetadataV3Message(
    payerBytes   : [Nat8],   // 32 bytes — platform treasury / mintAuthority
    mintBytes    : [Nat8],   // 32 bytes — SPL mint address
    metadataPDA  : [Nat8],   // 32 bytes — pre-computed Metaplex metadata PDA
    name         : Text,     // token name (e.g. "GROK ICP")
    symbol       : Text,     // token symbol (e.g. "GROK")
    uri          : Text,     // metadata URI (can be empty string)
    blockhash    : [Nat8],   // 32 bytes — recent Solana blockhash
  ) : [Nat8] {
    let buf = Buffer.Buffer<Nat8>(512);

    // Header: 1 sig required, 0 readonly signed, 3 readonly unsigned
    buf.add(1); buf.add(0); buf.add(3);

    // 5 accounts
    for (b in encodeCompactU16(5).vals()) { buf.add(b) };
    for (b in payerBytes   .vals()) { buf.add(b) }; // [0] writable signer
    for (b in metadataPDA  .vals()) { buf.add(b) }; // [1] writable unsigned
    for (b in mintBytes    .vals()) { buf.add(b) }; // [2] readonly unsigned
    for (b in SYSTEM_PROGRAM.vals()) { buf.add(b) }; // [3] readonly unsigned
    for (b in META_PROGRAM  .vals()) { buf.add(b) }; // [4] readonly unsigned (program)

    // Blockhash
    for (b in blockhash.vals()) { buf.add(b) };

    // 1 instruction
    for (b in encodeCompactU16(1).vals()) { buf.add(b) };

    // Instruction: CreateMetadataAccountV3
    buf.add(4); // program_id_index = META_PROGRAM at [4]

    // Accounts: metadata[1], mint[2], mintAuthority[0], payer[0], updateAuthority[0], systemProgram[3]
    for (b in encodeCompactU16(6).vals()) { buf.add(b) };
    buf.add(1); buf.add(2); buf.add(0); buf.add(0); buf.add(0); buf.add(3);

    // Instruction data (Borsh-serialized CreateMetadataAccountV3InstructionData)
    let nameBytes   = Blob.toArray(Text.encodeUtf8(name));
    let symBytes    = Blob.toArray(Text.encodeUtf8(symbol));
    let uriBytes    = Blob.toArray(Text.encodeUtf8(uri));

    let dataLen =
      1 +                        // discriminant = 33
      4 + nameBytes.size() +     // u32 length prefix + name bytes
      4 + symBytes.size()  +     // u32 length prefix + symbol bytes
      4 + uriBytes.size()  +     // u32 length prefix + uri bytes
      2 +                        // sellerFeeBasisPoints: u16 = 0
      1 +                        // creators: Option = None (0)
      1 +                        // collection: Option = None (0)
      1 +                        // uses: Option = None (0)
      1 +                        // isMutable: bool = true (1)
      1;                         // collectionDetails: Option = None (0)

    for (b in encodeCompactU16(dataLen).vals()) { buf.add(b) };
    buf.add(33); // CreateMetadataAccountV3 discriminant

    // name
    for (b in encodeU32LE(Nat32.fromNat(nameBytes.size())).vals()) { buf.add(b) };
    for (b in nameBytes.vals()) { buf.add(b) };
    // symbol
    for (b in encodeU32LE(Nat32.fromNat(symBytes.size())).vals()) { buf.add(b) };
    for (b in symBytes.vals()) { buf.add(b) };
    // uri
    for (b in encodeU32LE(Nat32.fromNat(uriBytes.size())).vals()) { buf.add(b) };
    for (b in uriBytes.vals()) { buf.add(b) };
    // sellerFeeBasisPoints = 0
    buf.add(0); buf.add(0);
    // creators = None
    buf.add(0);
    // collection = None
    buf.add(0);
    // uses = None
    buf.add(0);
    // isMutable = true
    buf.add(1);
    // collectionDetails = None
    buf.add(0);

    Buffer.toArray(buf)
  };

  /// Assemble a single-signer Solana wire transaction.
  /// Wire format: [compact-u16: 1] [sig: 64] [message: N]
  public func assembleSingleSig(
    sig     : [Nat8],
    message : [Nat8],
  ) : [Nat8] {
    let buf = Buffer.Buffer<Nat8>(1 + 64 + message.size());
    for (b in encodeCompactU16(1).vals()) { buf.add(b) };
    for (b in sig    .vals()) { buf.add(b) };
    for (b in message.vals()) { buf.add(b) };
    Buffer.toArray(buf)
  };

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  // JSON FIELD EXTRACTION (for Solana RPC responses)
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  /// Extract the value of a string field from a simple JSON response.
  /// Works for {"...", "fieldName":"RESULT", ...} shapes.
  /// Returns null if the field is not found.
  public func jsonExtractString(json : Text, key : Text) : ?Text {
    let needle = "\"" # key # "\":\"";
    let parts  = Text.split(json, #text(needle));
    ignore parts.next(); // everything before the first match
    switch (parts.next()) {
      case null  null;
      case (?after) {
        let endParts = Text.split(after, #text("\""));
        endParts.next()
      };
    }
  };
}

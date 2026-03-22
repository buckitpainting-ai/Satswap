/// BitcoinRune.mo — Bitcoin Rune etching primitives for the ZenLaunch canister.
///
/// Provides:
///   • Pure-Motoko SHA-256 + BIP-340 tagged hashing
///   • LEB128 varint encoding (Runes protocol payload)
///   • Rune name → base-26 u128 number conversion
///   • Runestone OP_RETURN payload builder
///   • P2TR (Taproot) scriptPubKey builder
///   • bech32m address encoder (bc1p…)
///   • Bitcoin wire-format varint, LE int helpers
///   • Unsigned Rune etching transaction builder
///   • BIP-341 key-path sighash computation
///   • Signed transaction assembler (patches witness)
///   • UTXO selector (largest-first)
///   • Hex encoder (for txid display)
///
/// Designed to work with ICP threshold Schnorr bip340secp256k1 — the caller
/// passes the 32-byte sighash to sign_with_schnorr and hands the 64-byte
/// signature back to assembleSignedTx.

import Array   "mo:base/Array";
import Blob    "mo:base/Blob";
import Buffer  "mo:base/Buffer";
import Char    "mo:base/Char";
import Int     "mo:base/Int";
import Iter    "mo:base/Iter";
import Nat     "mo:base/Nat";
import Nat8    "mo:base/Nat8";
import Nat32   "mo:base/Nat32";
import Nat64   "mo:base/Nat64";
import Text    "mo:base/Text";

module {

  // ══════════════════════════════════════════════════════════════════════════
  // PUBLIC TYPES
  // ══════════════════════════════════════════════════════════════════════════

  public type Utxo = {
    outpoint : { txid : Blob; vout : Nat32 };
    value    : Nat64;   // satoshis
    height   : Nat32;
  };

  public type RuneEtchParams = {
    name         : Text;   // All-caps A–Z (with optional • spacers), max 28 chars
    symbol       : Text;   // First character used as Unicode symbol; max 1 char recommended
    divisibility : Nat;    // 0–38 decimal places
    premine      : Nat;    // Base units to premine to the creator
    supply       : Nat;    // Total supply
    hasMintTerms : Bool;   // Include open-mint terms (CAP + AMOUNT)
    mintAmount   : Nat;    // Per-tx mintable amount (if hasMintTerms)
    mintCap      : Nat;    // Max number of mints allowed (if hasMintTerms)
    // Optional parent inscription — links this Rune to an Ordinal (PARENT tag 13)
    parentOutpoint : ?{ txidLE : [Nat8]; vout : Nat32 };
  };

  public type UnsignedTxResult = {
    txBytes : [Nat8];   // Segwit-serialised tx with 0-byte witness placeholder
    sighash : [Nat8];   // 32-byte BIP-341 sighash — pass to sign_with_schnorr
    txid    : [Nat8];   // 32-byte txid (SHA256d of non-witness serialisation)
  };

  /// Result of building a 2-input etching tx (reveal output + fee UTXO).
  /// Both inputs are P2TR key-path spends by the etch key.
  public type UnsignedTx2SigResult = {
    txBytes  : [Nat8];  // Segwit-serialised tx with 2 placeholder witnesses
    sighash0 : [Nat8];  // Sighash for input 0 (reveal output, 546 sat)
    sighash1 : [Nat8];  // Sighash for input 1 (fee UTXO)
    txid     : [Nat8];  // 32-byte txid
  };

  /// Result of building the inscription COMMIT transaction.
  /// Sign `sighash` with the etching key (path "rune_etch") via sign_with_schnorr.
  public type CommitTxResult = {
    txBytes    : [Nat8];  // segwit-serialised commit tx
    sighash    : [Nat8];  // 32-byte BIP-341 key-path sighash
    txid       : [Nat8];  // 32-byte txid
    p2trScript : [Nat8];  // P2TR scriptPubKey of the commit output (watch for UTXO)
    address    : Text;    // bech32m commit address to monitor
  };

  /// Result of building the inscription REVEAL transaction.
  /// Sign `sighash` with the inscription key (path "inscription_reveal").
  /// Then call assembleRevealSignedTx(txBytes, sig, inscriptionScript, controlBlock).
  public type RevealTxResult = {
    txBytes           : [Nat8];  // segwit-serialised reveal tx (witness placeholder)
    sighash           : [Nat8];  // 32-byte BIP-341 script-path sighash
    txid              : [Nat8];  // 32-byte txid of reveal tx
    inscriptionScript : [Nat8];  // full inscription envelope script
    controlBlock      : [Nat8];  // BIP-341 control block (leaf_ver|parity, NUMS_X)
    parentOutpointLE  : [Nat8];  // 36-byte (txid_LE[32] || vout_LE4) for PARENT tag
  };

  /// Result of building a self-funded reveal tx (fee UTXO in input 1, change output 1).
  public type RevealTxWithFeeResult = {
    txBytes           : [Nat8];  // segwit-serialised tx with placeholder witnesses
    sighash0          : [Nat8];  // script-path sighash for input 0 (inscription_reveal key)
    sighash1          : [Nat8];  // key-path sighash for input 1 (rune_etch key)
    txid              : [Nat8];  // 32-byte txid
    inscriptionScript : [Nat8];
    controlBlock      : [Nat8];
    changeAmt         : Nat64;   // sat value of change output (vout 1)
  };

  // ══════════════════════════════════════════════════════════════════════════
  // SHA-256 (pure Motoko)
  // ══════════════════════════════════════════════════════════════════════════

  private let K256 : [Nat32] = [
    0x428a2f98, 0x71374491, 0xb5c0fbcf, 0xe9b5dba5,
    0x3956c25b, 0x59f111f1, 0x923f82a4, 0xab1c5ed5,
    0xd807aa98, 0x12835b01, 0x243185be, 0x550c7dc3,
    0x72be5d74, 0x80deb1fe, 0x9bdc06a7, 0xc19bf174,
    0xe49b69c1, 0xefbe4786, 0x0fc19dc6, 0x240ca1cc,
    0x2de92c6f, 0x4a7484aa, 0x5cb0a9dc, 0x76f988da,
    0x983e5152, 0xa831c66d, 0xb00327c8, 0xbf597fc7,
    0xc6e00bf3, 0xd5a79147, 0x06ca6351, 0x14292967,
    0x27b70a85, 0x2e1b2138, 0x4d2c6dfc, 0x53380d13,
    0x650a7354, 0x766a0abb, 0x81c2c92e, 0x92722c85,
    0xa2bfe8a1, 0xa81a664b, 0xc24b8b70, 0xc76c51a3,
    0xd192e819, 0xd6990624, 0xf40e3585, 0x106aa070,
    0x19a4c116, 0x1e376c08, 0x2748774c, 0x34b0bcb5,
    0x391c0cb3, 0x4ed8aa4a, 0x5b9cca4f, 0x682e6ff3,
    0x748f82ee, 0x78a5636f, 0x84c87814, 0x8cc70208,
    0x90befffa, 0xa4506ceb, 0xbef9a3f7, 0xc67178f2,
  ];

  private func rotr32(x : Nat32, n : Nat32) : Nat32 {
    (x >> n) | (x << (32 - n))
  };

  /// Compute SHA-256 of raw bytes.
  public func sha256(data : [Nat8]) : [Nat8] {
    let msgLen : Nat = data.size();
    let bitLen : Nat64 = Nat64.fromNat(msgLen) * 8;

    // Padding: append 0x80, then zeros to reach len ≡ 56 (mod 64), then 8-byte BE bit count
    let r = msgLen % 64;
    let padLen : Nat = if (r < 56) { 56 - r } else { 120 - r };
    // fullLen = msgLen + 0x80(1) + zero-pad(padLen-1) + length(8) = msgLen + padLen + 8
    // Verify multiple of 64:
    //   if r < 56: padLen = 56-r → msgLen + 56-r + 8 = (msgLen-r) + 64 ≡ 0 (mod 64) ✓
    //   if r ≥ 56: padLen = 120-r → msgLen + 120-r + 8 = (msgLen-r) + 128 ≡ 0 (mod 64) ✓
    let fullLen : Nat = msgLen + padLen + 8;

    let msg = Buffer.Buffer<Nat8>(fullLen);
    for (b in data.vals())    { msg.add(b) };
    msg.add(0x80);
    var z = 1;
    while (z < padLen) { msg.add(0x00); z += 1 };
    // 8-byte big-endian bit length
    msg.add(Nat8.fromNat(Nat64.toNat((bitLen >> 56) & 0xff)));
    msg.add(Nat8.fromNat(Nat64.toNat((bitLen >> 48) & 0xff)));
    msg.add(Nat8.fromNat(Nat64.toNat((bitLen >> 40) & 0xff)));
    msg.add(Nat8.fromNat(Nat64.toNat((bitLen >> 32) & 0xff)));
    msg.add(Nat8.fromNat(Nat64.toNat((bitLen >> 24) & 0xff)));
    msg.add(Nat8.fromNat(Nat64.toNat((bitLen >> 16) & 0xff)));
    msg.add(Nat8.fromNat(Nat64.toNat((bitLen >> 8)  & 0xff)));
    msg.add(Nat8.fromNat(Nat64.toNat( bitLen        & 0xff)));

    let padded = Buffer.toArray(msg);
    assert (padded.size() == fullLen);

    // Initial hash values (first 32 bits of fractional parts of sqrt of first 8 primes)
    var h0 : Nat32 = 0x6a09e667;
    var h1 : Nat32 = 0xbb67ae85;
    var h2 : Nat32 = 0x3c6ef372;
    var h3 : Nat32 = 0xa54ff53a;
    var h4 : Nat32 = 0x510e527f;
    var h5 : Nat32 = 0x9b05688c;
    var h6 : Nat32 = 0x1f83d9ab;
    var h7 : Nat32 = 0x5be0cd19;

    // Process each 64-byte block
    var blk = 0;
    while (blk < fullLen) {
      let w = Array.init<Nat32>(64, 0);
      var j = 0;
      // Load 16 big-endian 32-bit words
      while (j < 16) {
        let off = blk + j * 4;
        w[j] :=  (Nat32.fromNat(Nat8.toNat(padded[off]))     << 24)
               | (Nat32.fromNat(Nat8.toNat(padded[off + 1])) << 16)
               | (Nat32.fromNat(Nat8.toNat(padded[off + 2])) << 8)
               |  Nat32.fromNat(Nat8.toNat(padded[off + 3]));
        j += 1;
      };
      // Extend to 64 words
      while (j < 64) {
        let s0 = rotr32(w[j-15], 7) ^ rotr32(w[j-15], 18) ^ (w[j-15] >> 3);
        let s1 = rotr32(w[j-2], 17) ^ rotr32(w[j-2],  19) ^ (w[j-2]  >> 10);
        w[j] := w[j-16] +% s0 +% w[j-7] +% s1;
        j += 1;
      };
      // Compression
      var a = h0; var b = h1; var c = h2; var d = h3;
      var e = h4; var f = h5; var g = h6; var h = h7;
      j := 0;
      while (j < 64) {
        let s1  = rotr32(e, 6) ^ rotr32(e, 11) ^ rotr32(e, 25);
        let ch  = (e & f) ^ (Nat32.bitnot(e) & g);
        let t1  = h +% s1 +% ch +% K256[j] +% w[j];
        let s0  = rotr32(a, 2) ^ rotr32(a, 13) ^ rotr32(a, 22);
        let maj = (a & b) ^ (a & c) ^ (b & c);
        let t2  = s0 +% maj;
        h := g; g := f; f := e; e := d +% t1;
        d := c; c := b; b := a; a := t1 +% t2;
        j += 1;
      };
      h0 +%= a; h1 +%= b; h2 +%= c; h3 +%= d;
      h4 +%= e; h5 +%= f; h6 +%= g; h7 +%= h;
      blk += 64;
    };

    // Produce 32-byte digest (big-endian)
    func w32(x : Nat32) : [Nat8] {[
      Nat8.fromNat(Nat32.toNat((x >> 24) & 0xff)),
      Nat8.fromNat(Nat32.toNat((x >> 16) & 0xff)),
      Nat8.fromNat(Nat32.toNat((x >> 8)  & 0xff)),
      Nat8.fromNat(Nat32.toNat( x        & 0xff)),
    ]};
    Array.flatten([w32(h0), w32(h1), w32(h2), w32(h3),
                   w32(h4), w32(h5), w32(h6), w32(h7)])
  };

  // SHA-256d (double SHA-256) — used for txid computation
  private func sha256d(data : [Nat8]) : [Nat8] { sha256(sha256(data)) };

  // BIP-340 tagged hash: SHA256(SHA256(tag) || SHA256(tag) || msg)
  public func taggedHash(tag : Text, msg : [Nat8]) : [Nat8] {
    let tagBytes = Blob.toArray(Text.encodeUtf8(tag));
    let tagHash  = sha256(tagBytes);
    let pre = Buffer.Buffer<Nat8>(64 + msg.size());
    for (b in tagHash.vals()) { pre.add(b) };
    for (b in tagHash.vals()) { pre.add(b) };
    for (b in msg.vals())     { pre.add(b) };
    sha256(Buffer.toArray(pre))
  };

  // ══════════════════════════════════════════════════════════════════════════
  // HEX ENCODING
  // ══════════════════════════════════════════════════════════════════════════

  private let HEX_CHARS : [Char] = ['0','1','2','3','4','5','6','7',
                                     '8','9','a','b','c','d','e','f'];

  /// Encode bytes as a lowercase hex string.
  public func toHex(bytes : [Nat8]) : Text {
    var r = "";
    for (b in bytes.vals()) {
      r #= Text.fromChar(HEX_CHARS[Nat8.toNat(b) / 16]);
      r #= Text.fromChar(HEX_CHARS[Nat8.toNat(b) % 16]);
    };
    r
  };

  // ══════════════════════════════════════════════════════════════════════════
  // LEB128 UNSIGNED VARINT (Runes protocol)
  // ══════════════════════════════════════════════════════════════════════════

  /// Encode a non-negative integer as LEB128 unsigned varint bytes.
  public func encodeLEB128(n : Nat) : [Nat8] {
    if (n == 0) { return [0] };
    let buf = Buffer.Buffer<Nat8>(8);
    var v = n;
    while (v > 0) {
      let lo = v % 128;
      v /= 128;
      buf.add(Nat8.fromNat(if (v > 0) { lo + 128 } else { lo }));
    };
    Buffer.toArray(buf)
  };

  private func appendLEB(buf : Buffer.Buffer<Nat8>, n : Nat) {
    for (b in encodeLEB128(n).vals()) { buf.add(b) }
  };

  // ══════════════════════════════════════════════════════════════════════════
  // RUNE NAME → NUMBER (bijective base-26, as per the Runes protocol / ord)
  // ══════════════════════════════════════════════════════════════════════════

  /// Convert a rune name (uppercase A–Z, optional • spacers) to its u128 index.
  /// Follows the ord encoding: 'A'=0, 'B'=1, …, 'Z'=25, 'AA'=26, 'AB'=27, …
  public func runeNameToNumber(name : Text) : Nat {
    var x : Nat = 0;
    var idx : Nat = 0;
    for (c in Text.toIter(name)) {
      if (c != '•') {
        if (idx > 0) { x += 1; x *= 26 }
        else         { x *= 26 };
        x += Nat32.toNat(Char.toNat32(c)) - Nat32.toNat(Char.toNat32('A'));
        idx += 1;
      };
    };
    x
  };

  // ══════════════════════════════════════════════════════════════════════════
  // RUNESTONE ENCODER (OP_RETURN OP_13 payload)
  // ══════════════════════════════════════════════════════════════════════════
  //
  // Tag layout (Runes protocol v0.14+):
  //   2  = FLAGS       (2=etch, 3=etch+terms)
  //   4  = RUNE        (name as base-26 u128)
  //   6  = PREMINE
  //   8  = CAP         (max mint count, iff terms)
  //  10  = AMOUNT      (per-tx mint amount, iff terms)
  //   1  = DIVISIBILITY (odd → etching field)
  //   3  = SPACERS     (odd → etching field)
  //   5  = SYMBOL      (Unicode code point, odd → etching field)
  //   0  = BODY        (separates Edicts — not used for pure etch)

  /// Compute the SPACERS bitmask from a Rune name containing • separators.
  /// Bit N is set when there is a spacer AFTER the Nth letter (0-indexed).
  /// Example: "WLFI•UNLOCK•THE•SATS" → bits 3, 9, 12 set → 8+512+4096 = 4616
  public func computeSpacers(name : Text) : Nat {
    var mask     : Nat = 0;
    var letterIdx : Nat = 0;
    for (c in Text.toIter(name)) {
      if (c == '•') {
        if (letterIdx > 0) {
          var p : Nat = 1;
          var k : Nat = 0;
          while (k < letterIdx - 1) { p := p * 2; k += 1 };
          mask += p;
        };
      } else {
        letterIdx += 1;
      };
    };
    mask
  };

  /// Build the raw Runestone payload (the bytes after OP_RETURN OP_13).
  /// `pointer` = POINTER tag (output index that receives premined runes);
  ///   null means default (first non-OP_RETURN output = output 1).
  public func encodeRunestone(p : RuneEtchParams, pointer : ?Nat) : [Nat8] {
    let buf = Buffer.Buffer<Nat8>(128);

    // FLAGS tag 2
    let flags : Nat = if (p.hasMintTerms) { 3 } else { 1 };
    appendLEB(buf, 2); appendLEB(buf, flags);

    // RUNE tag 4 — name as base-26 number (• chars stripped)
    appendLEB(buf, 4); appendLEB(buf, runeNameToNumber(p.name));

    // PREMINE tag 6 (if any)
    if (p.premine > 0) { appendLEB(buf, 6); appendLEB(buf, p.premine) };

    // CAP tag 8 & AMOUNT tag 10 (open-mint terms)
    if (p.hasMintTerms) {
      appendLEB(buf, 8);  appendLEB(buf, p.mintCap);
      appendLEB(buf, 10); appendLEB(buf, p.mintAmount);
    };

    // DIVISIBILITY tag 1 (odd = etching field)
    if (p.divisibility > 0) { appendLEB(buf, 1); appendLEB(buf, p.divisibility) };

    // SPACERS tag 3 — computed from the • chars in the name
    let spacers = computeSpacers(p.name);
    if (spacers > 0)      { appendLEB(buf, 3); appendLEB(buf, spacers) };

    // SYMBOL tag 5 (first character of the symbol string)
    if (Text.size(p.symbol) > 0) {
      let symCodePoint = switch (Text.toIter(p.symbol).next()) {
        case (?c) { Nat32.toNat(Char.toNat32(c)) };
        case null { 0 };
      };
      appendLEB(buf, 5); appendLEB(buf, symCodePoint);
    };

    // POINTER tag 22 — redirect premined runes to a specific output index
    switch (pointer) {
      case null    { };
      case (?idx)  { appendLEB(buf, 22); appendLEB(buf, idx) };
    };

    // PARENT tag 13 — link this Rune to a parent Ordinal inscription
    // Encoded as 3 LEB128 values: lo16 (bytes 0-15 of txid LE), hi16 (bytes 16-31), vout
    switch (p.parentOutpoint) {
      case null { };
      case (?parent) {
        // First value: bytes 0-15 of txid interpreted as little-endian u128
        var lo : Nat = 0;
        var i  : Nat = 15;
        while (i > 0) { lo := lo * 256 + Nat8.toNat(parent.txidLE[i]); i -= 1; };
        lo := lo * 256 + Nat8.toNat(parent.txidLE[0]);
        // Second value: bytes 16-31 of txid as little-endian u128
        var hi : Nat = 0;
        i := 31;
        while (i > 16) { hi := hi * 256 + Nat8.toNat(parent.txidLE[i]); i -= 1; };
        hi := hi * 256 + Nat8.toNat(parent.txidLE[16]);
        // Third value: vout as u32
        let vout = Nat32.toNat(parent.vout);
        appendLEB(buf, 13); appendLEB(buf, lo);
        appendLEB(buf, 13); appendLEB(buf, hi);
        appendLEB(buf, 13); appendLEB(buf, vout);
      };
    };

    Buffer.toArray(buf)
  };

  // ══════════════════════════════════════════════════════════════════════════
  // SCRIPT BUILDERS
  // ══════════════════════════════════════════════════════════════════════════

  /// Build OP_RETURN OP_13 <payload> — the Runes protocol output script.
  public func buildOpReturnScript(payload : [Nat8]) : [Nat8] {
    let len = payload.size();
    let buf = Buffer.Buffer<Nat8>(len + 4);
    buf.add(0x6a); // OP_RETURN
    buf.add(0x5d); // OP_13 (Runes sentinel)
    // Minimal-push encoding
    if      (len == 0)    { () }
    else if (len <= 75)   { buf.add(Nat8.fromNat(len)) }
    else if (len <= 255)  { buf.add(0x4c); buf.add(Nat8.fromNat(len)) }
    else                  { buf.add(0x4d);
                            buf.add(Nat8.fromNat(len % 256));
                            buf.add(Nat8.fromNat(len / 256)) };
    for (b in payload.vals()) { buf.add(b) };
    Buffer.toArray(buf)
  };

  /// Build a P2TR scriptPubKey: OP_1 <32-byte-x-only-pubkey>
  /// The 32-byte key MUST be the tweaked output key Q (as returned by
  /// ICP's schnorr_public_key with bip340secp256k1).
  public func buildP2TRScript(xOnlyKey32 : [Nat8]) : [Nat8] {
    let buf = Buffer.Buffer<Nat8>(34);
    buf.add(0x51); // OP_1 (witness version 1)
    buf.add(0x20); // push 32 bytes
    var i = 0;
    while (i < 32) {
      buf.add(if (i < xOnlyKey32.size()) { xOnlyKey32[i] } else { 0 });
      i += 1;
    };
    Buffer.toArray(buf)
  };

  // ══════════════════════════════════════════════════════════════════════════
  // BECH32M ADDRESS ENCODER (for P2TR / bc1p… addresses)
  // ══════════════════════════════════════════════════════════════════════════

  private let BECH32_CHARSET : [Char] = [
    'q','p','z','r','y','9','x','8','g','f','2','t','v','d','w','0',
    's','3','j','n','5','4','k','h','c','e','6','m','u','a','7','l'
  ];
  private let BECH32M_CONST : Nat32 = 0x2bc830a3;

  // GF(2^5) generator polynomial coefficients for bech32/bech32m polymod
  private let BECH32_GEN : [Nat32] = [
    0x3b6a57b2, 0x26508e6d, 0x1ea119fa, 0x3d4233dd, 0x2a1462b3
  ];

  private func bech32Polymod(values : [Nat32]) : Nat32 {
    var chk : Nat32 = 1;
    for (v in values.vals()) {
      let top = chk >> 25;
      chk := ((chk & 0x1ffffff) << 5) ^ v;
      var i = 0;
      while (i < 5) {
        chk ^= if (((top >> Nat32.fromNat(i)) & 1) == 1) { BECH32_GEN[i] } else { 0 };
        i += 1;
      };
    };
    chk
  };

  // Expand HRP for polymod: [high5bits…, 0, low5bits…]
  private func hrpExpand(hrp : Text) : [Nat32] {
    let chars = Iter.toArray(Text.toIter(hrp));
    let n = chars.size();
    let buf = Buffer.Buffer<Nat32>(2 * n + 1);
    for (c in chars.vals()) { buf.add(Char.toNat32(c) >> 5) };
    buf.add(0);
    for (c in chars.vals()) { buf.add(Char.toNat32(c) & 31) };
    Buffer.toArray(buf)
  };

  // Convert 8-bit groups to 5-bit groups (for witness program encoding)
  private func convertBits8to5(data : [Nat8]) : [Nat32] {
    let buf = Buffer.Buffer<Nat32>(data.size() * 2);
    var acc : Nat32 = 0;
    var bits : Nat32 = 0;
    for (b in data.vals()) {
      acc := (acc << 8) | Nat32.fromNat(Nat8.toNat(b));
      bits += 8;
      while (bits >= 5) {
        bits -= 5;
        buf.add((acc >> bits) & 0x1f);
      };
    };
    // Padding
    if (bits > 0) { buf.add((acc << (5 - bits)) & 0x1f) };
    Buffer.toArray(buf)
  };

  /// Derive the bech32m P2TR address (bc1p…) from a 32-byte x-only pubkey.
  /// `network` must be "mainnet", "testnet", or "regtest".
  public func p2trAddress(xOnlyKey32 : [Nat8], network : Text) : Text {
    let hrp = if (network == "mainnet") { "bc" }
              else if (network == "testnet") { "tb" }
              else { "bcrt" };

    // Witness version 1, 5-bit groups of the 32-byte witness program
    let data5 = convertBits8to5(xOnlyKey32);

    // Prepend witness version 1 (= value 1 in 5-bit space)
    let payload = Buffer.Buffer<Nat32>(data5.size() + 1);
    payload.add(1); // witness version 1
    for (v in data5.vals()) { payload.add(v) };
    let payloadArr = Buffer.toArray(payload);

    // Compute checksum: polymod(hrpExpand || payload || [0,0,0,0,0,0]) ^ BECH32M_CONST
    let expanded = hrpExpand(hrp);
    let chkInput = Buffer.Buffer<Nat32>(expanded.size() + payloadArr.size() + 6);
    for (v in expanded.vals())   { chkInput.add(v) };
    for (v in payloadArr.vals()) { chkInput.add(v) };
    for (_ in Iter.range(0, 5))  { chkInput.add(0) };
    let checksum = bech32Polymod(Buffer.toArray(chkInput)) ^ BECH32M_CONST;

    // Construct address string: hrp + "1" + encoded(payload) + encoded(checksum)
    var addr = hrp # "1";
    for (v in payloadArr.vals()) {
      addr #= Text.fromChar(BECH32_CHARSET[Nat32.toNat(v)]);
    };
    var i : Nat32 = 0;
    while (i < 6) {
      let v = (checksum >> ((5 - i) * 5)) & 0x1f;
      addr #= Text.fromChar(BECH32_CHARSET[Nat32.toNat(v)]);
      i += 1;
    };
    addr
  };

  // ══════════════════════════════════════════════════════════════════════════
  // BECH32 / BECH32M DECODER  (P2WPKH bc1q… and P2TR bc1p…)
  // ══════════════════════════════════════════════════════════════════════════

  // Reverse lookup: bech32 character → 5-bit value, or null if invalid.
  private func bech32CharVal(c : Char) : ?Nat32 {
    var i : Nat = 0;
    while (i < BECH32_CHARSET.size()) {
      if (BECH32_CHARSET[i] == c) { return ?Nat32.fromNat(i) };
      i += 1;
    };
    null
  };

  // Convert an array of 5-bit groups → 8-bit bytes, stripping padding.
  // Returns null if the padding bits are non-zero (malformed data).
  private func bits5to8(data : [Nat32]) : ?[Nat8] {
    let buf  = Buffer.Buffer<Nat8>(data.size());
    var acc  : Nat32 = 0;
    var bits : Nat32 = 0;
    for (v in data.vals()) {
      acc  := (acc << 5) | (v & 0x1f);
      bits += 5;
      if (bits >= 8) {
        bits -= 8;
        buf.add(Nat8.fromNat(Nat32.toNat((acc >> bits) & 0xff)));
      };
    };
    // Padding bits must all be zero and fewer than 5
    if (bits >= 5 or (bits > 0 and (acc & ((Nat32.fromNat(1) << bits) - 1)) != 0)) {
      return null;
    };
    ?Buffer.toArray(buf)
  };

  /// Decode a Segregated Witness address (bech32 P2WPKH/P2WSH or bech32m P2TR).
  /// Returns ?(witnessVersion, witnessProgram) or null if malformed.
  public func decodeBech32Witness(addr : Text) : ?(Nat, [Nat8]) {
    // Lower-case the input (ASCII only — bech32 addresses are ASCII)
    let lower   = Text.map(addr, func(c : Char) : Char {
      if (Char.isUppercase(c)) { Char.fromNat32(Char.toNat32(c) + 32) } else { c }
    });
    let chars   = Iter.toArray(Text.toIter(lower));

    // Find the last '1' separator
    var sepIdx  : Int = -1;
    var i       : Nat = chars.size();
    while (i > 0) {
      i -= 1;
      if (chars[i] == '1') { sepIdx := i; i := 0 };
    };
    if (sepIdx < 1) return null;
    let sep     : Nat = Int.abs(sepIdx);

    // data chars = everything after the separator
    let dataLen = chars.size() - sep - 1;
    if (dataLen < 8) return null;  // witness version(1) + 2B program min + 6B checksum

    // Decode each data char to 5-bit value
    let values = Buffer.Buffer<Nat32>(dataLen);
    var j = sep + 1;
    while (j < chars.size()) {
      switch (bech32CharVal(chars[j])) {
        case null  { return null };
        case (?v)  { values.add(v) };
      };
      j += 1;
    };
    let vArr = Buffer.toArray(values);

    // vArr[0] = witness version; vArr[1..dataLen-7] = program in 5-bit; vArr[last 6] = checksum
    let ver      = Nat32.toNat(vArr[0]);
    if (ver > 16) return null;
    let progLen5 = dataLen - 1 - 6;
    if (progLen5 < 1) return null;

    let prog5 = Array.tabulate<Nat32>(progLen5, func(k) { vArr[k + 1] });
    switch (bits5to8(prog5)) {
      case null    { null };
      case (?prog) {
        let n = prog.size();
        // Minimal sanity: v0 → 20B (P2WPKH) or 32B (P2WSH); v1 → 32B (P2TR)
        if (ver == 0 and n != 20 and n != 32) return null;
        if (ver >= 1 and n != 32)             return null;
        ?(ver, prog)
      };
    }
  };

  /// Build a P2WPKH (bc1q…) scriptPubKey from a 20-byte HASH160.
  /// Result: OP_0 <0x14> <hash20>  (22 bytes)
  public func buildP2WPKHScript(hash20 : [Nat8]) : [Nat8] {
    if (hash20.size() != 20) return [];
    let buf = Buffer.Buffer<Nat8>(22);
    buf.add(0x00); buf.add(0x14);
    for (b in hash20.vals()) { buf.add(b) };
    Buffer.toArray(buf)
  };

  /// Decode any native SegWit address to its scriptPubKey bytes.
  /// Handles P2WPKH (bc1q, 22B), P2WSH (bc1q, 34B), P2TR (bc1p, 34B).
  /// Returns null for legacy / P2SH / malformed addresses.
  public func decodeAddressToScript(addr : Text) : ?[Nat8] {
    switch (decodeBech32Witness(addr)) {
      case null        { null };
      case (?(0, prog)) {
        if (prog.size() == 20) {
          ?buildP2WPKHScript(prog)           // P2WPKH
        } else {
          // P2WSH: OP_0 <0x20> <hash32>
          let buf = Buffer.Buffer<Nat8>(34);
          buf.add(0x00); buf.add(0x20);
          for (b in prog.vals()) { buf.add(b) };
          ?Buffer.toArray(buf)
        }
      };
      case (?(_, prog)) {
        ?buildP2TRScript(prog)               // P2TR (witness version ≥ 1)
      };
    }
  };

  // ══════════════════════════════════════════════════════════════════════════
  // BITCOIN WIRE-FORMAT HELPERS
  // ══════════════════════════════════════════════════════════════════════════

  private func varInt(n : Nat) : [Nat8] {
    if      (n < 0xfd)     { [Nat8.fromNat(n)] }
    else if (n <= 0xffff)  { [0xfd, Nat8.fromNat(n % 256), Nat8.fromNat(n / 256)] }
    else if (n <= 0xffffffff) {[
      0xfe,
      Nat8.fromNat(n % 256),
      Nat8.fromNat((n / 0x100) % 256),
      Nat8.fromNat((n / 0x10000) % 256),
      Nat8.fromNat((n / 0x1000000) % 256),
    ]}
    else { [0xff, 0,0,0,0,0,0,0,0] } // >4GB not expected here
  };

  private func u32LE(n : Nat32) : [Nat8] {[
    Nat8.fromNat(Nat32.toNat(n         & 0xff)),
    Nat8.fromNat(Nat32.toNat((n >> 8)  & 0xff)),
    Nat8.fromNat(Nat32.toNat((n >> 16) & 0xff)),
    Nat8.fromNat(Nat32.toNat((n >> 24) & 0xff)),
  ]};

  private func u64LE(n : Nat64) : [Nat8] {[
    Nat8.fromNat(Nat64.toNat(n         & 0xff)),
    Nat8.fromNat(Nat64.toNat((n >> 8)  & 0xff)),
    Nat8.fromNat(Nat64.toNat((n >> 16) & 0xff)),
    Nat8.fromNat(Nat64.toNat((n >> 24) & 0xff)),
    Nat8.fromNat(Nat64.toNat((n >> 32) & 0xff)),
    Nat8.fromNat(Nat64.toNat((n >> 40) & 0xff)),
    Nat8.fromNat(Nat64.toNat((n >> 48) & 0xff)),
    Nat8.fromNat(Nat64.toNat((n >> 56) & 0xff)),
  ]};

  // Append an array to a buffer
  private func appendArr(buf : Buffer.Buffer<Nat8>, arr : [Nat8]) {
    for (b in arr.vals()) { buf.add(b) }
  };

  // ══════════════════════════════════════════════════════════════════════════
  // UNSIGNED RUNE ETCHING TRANSACTION BUILDER
  // ══════════════════════════════════════════════════════════════════════════
  //
  // Transaction layout:
  //   Version   : 2 (LE32)
  //   Marker    : 0x00 (segwit)
  //   Flag      : 0x01 (segwit)
  //   Inputs    : 1  — the funded P2TR UTXO
  //   Outputs   : 1 or 2
  //               [0] OP_RETURN <Runestone>   (0 sat)
  //               [1] P2TR change             (input - fee, if > dust)
  //   Witnesses : 1 empty stack item (placeholder, patched after signing)
  //   Locktime  : 0 (LE32)

  /// Build the unsigned Rune etching transaction.
  ///
  /// Returns `txBytes` (with a 0-byte witness placeholder), the 32-byte
  /// BIP-341 `sighash` ready to pass to `sign_with_schnorr`, and the
  /// 32-byte `txid` of this transaction.
  ///
  /// After receiving the 64-byte Schnorr signature, call `assembleSignedTx`.
  public func buildEtchingTx(
    utxo         : Utxo,
    p2trScript   : [Nat8],   // scriptPubKey of the *input* UTXO (= P2TR of our key)
    runeParams   : RuneEtchParams,
    feeRate      : Nat64,    // sat/vbyte (use median from bitcoin_get_current_fee_percentiles)
    _network     : Text,     // reserved — caller uses this to derive address via p2trAddress()
    premineScript : ?[Nat8], // optional: scriptPubKey of the premine-destination address
  ) : UnsignedTxResult {

    // ── Two-pass fee/pointer calculation ─────────────────────────────────────
    // The POINTER tag value depends on whether a change output exists (hasChange),
    // but hasChange depends on the fee, which depends on the opRetScript size,
    // which depends on the pointer value. We break this cycle with two passes:
    //   Pass 1: assume pointer=?2 (worst-case opRet size) → compute hasChange
    //   Pass 2: set pointer correctly → rebuild opRet → recompute fee/changeAmt
    let dustLimit   : Nat64 = 546;
    let extraOut    : Nat64 = switch (premineScript) { case null 0; case _ 31 }; // P2WPKH output
    let premineDust : Nat64 = switch (premineScript) { case null 0; case _ dustLimit };

    // Pass 1: conservative estimate using pointer=?2
    let runestone1  = encodeRunestone(runeParams,
      switch (premineScript) { case null null; case (?_) ?2 });
    let opRet1      = buildOpReturnScript(runestone1);
    let fee1        : Nat64 = feeRate * (141 + Nat64.fromNat(opRet1.size()) + extraOut);
    let hasChange   : Bool  = utxo.value > fee1 + dustLimit + premineDust;

    // Pass 2: correct pointer value now that hasChange is known
    let pointer : ?Nat = switch (premineScript) {
      case null  { null };
      case (?_)  { if (hasChange) { ?2 } else { ?1 } };
    };
    let runestone   = encodeRunestone(runeParams, pointer);
    let opRetScript = buildOpReturnScript(runestone);
    let fee         : Nat64 = feeRate * (141 + Nat64.fromNat(opRetScript.size()) + extraOut);
    let changeAmt   : Nat64 = if (hasChange) { utxo.value - fee - premineDust } else { 0 };

    // txid of the input outpoint, reversed (Bitcoin wire format is LE)
    let txidArr    = Blob.toArray(utxo.outpoint.txid);
    let txidLE     = Array.tabulate<Nat8>(32, func(i) { txidArr[31 - i] });

    // Sequence: 0xfffffffd (enable RBF)
    let seqBytes : [Nat8] = [0xfd, 0xff, 0xff, 0xff];
    let version  : [Nat8] = [2, 0, 0, 0];
    let locktime : [Nat8] = [0, 0, 0, 0];

    // Change scriptPubKey = same P2TR as input (send change back to same address)
    let changeScript = p2trScript;

    // Build segwit serialised transaction
    let buf = Buffer.Buffer<Nat8>(512);
    appendArr(buf, version);
    buf.add(0x00); buf.add(0x01);           // segwit marker + flag
    appendArr(buf, varInt(1));              // 1 input
    appendArr(buf, txidLE);
    appendArr(buf, u32LE(utxo.outpoint.vout));
    buf.add(0x00);                          // empty scriptSig
    appendArr(buf, seqBytes);
    let outCount = if (hasChange and premineScript != null) { 3 }
                   else if (hasChange or premineScript != null) { 2 }
                   else { 1 };
    appendArr(buf, varInt(outCount));
    // Output 0: OP_RETURN Runestone (0 sat)
    appendArr(buf, u64LE(0));
    appendArr(buf, varInt(opRetScript.size()));
    appendArr(buf, opRetScript);
    // Output 1: P2TR change (back to canister)
    if (hasChange) {
      appendArr(buf, u64LE(changeAmt));
      appendArr(buf, varInt(changeScript.size()));
      appendArr(buf, changeScript);
    };
    // Output 2: premine destination (P2WPKH or P2TR of the user's Bitcoin address)
    switch (premineScript) {
      case null    { };
      case (?sc2)  {
        appendArr(buf, u64LE(dustLimit));
        appendArr(buf, varInt(sc2.size()));
        appendArr(buf, sc2);
      };
    };
    // Witness for input 0: 1 empty stack item (placeholder)
    buf.add(0x01);  // 1 witness item
    buf.add(0x00);  // 0 bytes (placeholder — replaced when signing)
    appendArr(buf, locktime);
    let txBytes = Buffer.toArray(buf);

    // ── BIP-341 sighash (key-path, SIGHASH_DEFAULT = 0x00) ─────────────────
    let sighash = taprootSighash(
      txidLE, utxo.outpoint.vout, utxo.value, p2trScript,
      opRetScript, changeScript, changeAmt, hasChange,
      premineScript, dustLimit,
    );

    // ── txid = SHA256d of non-witness serialisation ─────────────────────────
    let noWit = Buffer.Buffer<Nat8>(300);
    appendArr(noWit, version);
    appendArr(noWit, varInt(1));
    appendArr(noWit, txidLE);
    appendArr(noWit, u32LE(utxo.outpoint.vout));
    noWit.add(0x00);
    appendArr(noWit, seqBytes);
    appendArr(noWit, varInt(outCount));
    appendArr(noWit, u64LE(0));
    appendArr(noWit, varInt(opRetScript.size()));
    appendArr(noWit, opRetScript);
    if (hasChange) {
      appendArr(noWit, u64LE(changeAmt));
      appendArr(noWit, varInt(changeScript.size()));
      appendArr(noWit, changeScript);
    };
    switch (premineScript) {
      case null    { };
      case (?sc2)  {
        appendArr(noWit, u64LE(dustLimit));
        appendArr(noWit, varInt(sc2.size()));
        appendArr(noWit, sc2);
      };
    };
    appendArr(noWit, locktime);
    let txid = sha256d(Buffer.toArray(noWit));

    { txBytes; sighash; txid }
  };

  // ══════════════════════════════════════════════════════════════════════════
  // BIP-341 KEY-PATH SIGHASH
  // ══════════════════════════════════════════════════════════════════════════
  //
  // hash_type = 0x00 (SIGHASH_DEFAULT)
  // Common signature message:
  //   epoch(1) || sig_type(1) || nVersion(4) || nLockTime(4)
  //   || sha_prevouts(32) || sha_amounts(32) || sha_scriptpubkeys(32)
  //   || sha_sequences(32) || sha_outputs(32)
  //   || spend_type(1=key-path,no-annex) || input_index(4)

  private func taprootSighash(
    prevTxidLE   : [Nat8],
    prevVout     : Nat32,
    amount       : Nat64,
    scriptPubKey : [Nat8],
    out0Script   : [Nat8],
    out1Script   : [Nat8],
    out1Amount   : Nat64,
    hasOut1      : Bool,
    out2Script   : ?[Nat8],    // optional premine-destination output
    out2Amount   : Nat64,
  ) : [Nat8] {

    // sha_prevouts = SHA256(txid_le || vout_le32)
    let prevBuf = Buffer.Buffer<Nat8>(36);
    appendArr(prevBuf, prevTxidLE);
    appendArr(prevBuf, u32LE(prevVout));
    let shaPrevouts = sha256(Buffer.toArray(prevBuf));

    // sha_amounts = SHA256(amount_le64)
    let shaAmounts = sha256(u64LE(amount));

    // sha_scriptpubkeys = SHA256(varint(len) || scriptPubKey)
    let spkBuf = Buffer.Buffer<Nat8>(40);
    appendArr(spkBuf, varInt(scriptPubKey.size()));
    appendArr(spkBuf, scriptPubKey);
    let shaScriptPubkeys = sha256(Buffer.toArray(spkBuf));

    // sha_sequences = SHA256(sequence_frbf_le32)
    let shaSequences = sha256([0xfd, 0xff, 0xff, 0xff]);

    // sha_outputs = SHA256(all outputs serialised)
    let outBuf = Buffer.Buffer<Nat8>(256);
    appendArr(outBuf, u64LE(0));                         // output 0 value (0 for OP_RETURN)
    appendArr(outBuf, varInt(out0Script.size()));
    appendArr(outBuf, out0Script);
    if (hasOut1) {
      appendArr(outBuf, u64LE(out1Amount));
      appendArr(outBuf, varInt(out1Script.size()));
      appendArr(outBuf, out1Script);
    };
    switch (out2Script) {
      case null    { };
      case (?sc2)  {
        appendArr(outBuf, u64LE(out2Amount));
        appendArr(outBuf, varInt(sc2.size()));
        appendArr(outBuf, sc2);
      };
    };
    let shaOutputs = sha256(Buffer.toArray(outBuf));

    // Assemble the common signature message (178 bytes for 1 key-path input)
    let msg = Buffer.Buffer<Nat8>(200);
    msg.add(0x00);                           // epoch = 0
    msg.add(0x00);                           // sighash_type = SIGHASH_DEFAULT
    appendArr(msg, [2, 0, 0, 0]);            // nVersion = 2
    appendArr(msg, [0, 0, 0, 0]);            // nLockTime = 0
    appendArr(msg, shaPrevouts);
    appendArr(msg, shaAmounts);
    appendArr(msg, shaScriptPubkeys);
    appendArr(msg, shaSequences);
    appendArr(msg, shaOutputs);
    msg.add(0x00);                           // spend_type: key-path, no annex
    appendArr(msg, [0, 0, 0, 0]);            // input_index = 0

    // BIP-341 tagged hash "TapSighash"
    taggedHash("TapSighash", Buffer.toArray(msg))
  };

  // ══════════════════════════════════════════════════════════════════════════
  // SIGNED TRANSACTION ASSEMBLER
  // ══════════════════════════════════════════════════════════════════════════

  /// Patch the 64-byte Schnorr `signature` into the witness of `txBytes`.
  ///
  /// The unsigned tx ends with: … 0x01(itemCount) 0x00(len=0) [locktime 4B]
  /// This replaces the 0x00 placeholder with 0x40 <64-byte sig>.
  public func assembleSignedTx(txBytes : [Nat8], signature : [Nat8]) : [Nat8] {
    // Strip the last 6 bytes (0x01, 0x00, lt0, lt1, lt2, lt3)
    let n = txBytes.size();
    let prefixLen = if (n >= 6) { n - 6 } else { 0 };
    let buf = Buffer.Buffer<Nat8>(txBytes.size() + 65);
    var i = 0;
    while (i < prefixLen) { buf.add(txBytes[i]); i += 1 };
    buf.add(0x01);   // 1 witness item
    buf.add(0x40);   // 64 bytes
    for (b in signature.vals()) { buf.add(b) };
    // Re-append locktime (last 4 bytes of original)
    i := txBytes.size() - 4;
    while (i < txBytes.size()) { buf.add(txBytes[i]); i += 1 };
    Buffer.toArray(buf)
  };

  // ══════════════════════════════════════════════════════════════════════════
  // 2-INPUT ETCHING TX ASSEMBLER (for CPFP fee bump)
  // ══════════════════════════════════════════════════════════════════════════

  /// Patch two Schnorr signatures into a 2-input tx produced by buildEtchingTxWithFeeInput.
  /// The unsigned tx ends with: … [0x01,0x00] [0x01,0x00] [locktime 4B]
  public func assembleSignedTx2Inputs(txBytes : [Nat8], sig0 : [Nat8], sig1 : [Nat8]) : [Nat8] {
    let n = txBytes.size();
    // Last 8 bytes: 01 00 01 00 lt0 lt1 lt2 lt3
    let prefixLen = n - 8;
    let buf = Buffer.Buffer<Nat8>(n + 128);
    var i = 0;
    while (i < prefixLen) { buf.add(txBytes[i]); i += 1 };
    buf.add(0x01); buf.add(0x40);
    for (b in sig0.vals()) { buf.add(b) };
    buf.add(0x01); buf.add(0x40);
    for (b in sig1.vals()) { buf.add(b) };
    i := n - 4;
    while (i < n) { buf.add(txBytes[i]); i += 1 };
    Buffer.toArray(buf)
  };

  // ══════════════════════════════════════════════════════════════════════════
  // SIMPLE 1-IN / 1-OUT P2TR KEY-PATH TRANSFER
  // Used to move an inscription (or any UTXO) from the canister's etch address
  // to a destination address.
  // ══════════════════════════════════════════════════════════════════════════

  /// Build a simple 1-input P2TR key-path spend to a single destination output.
  /// inputScript  : scriptPubKey of the input UTXO (P2TR of the spending key)
  /// destScript   : scriptPubKey of the destination address
  /// feeRate      : sat/vbyte
  public func buildSimpleTransfer(
    utxo        : Utxo,
    inputScript : [Nat8],
    destScript  : [Nat8],
    feeRate     : Nat64,
  ) : UnsignedTxResult {
    // 1-in 1-out P2TR key-path: ~111 vbytes (NW=41+10+31=82, witness=65+2 weight/4=17) → 99? 
    // Conservative: NW = version(4)+marker(1)+flag(1)+inCount(1)+in(41)+outCount(1)+out(8+1+34)+locktime(4) = 96
    // Witness weight = 1(item count)+1(len)+64(sig) = 66 weight units
    // vbytes = ceil((96*4 + 66) / 4) = ceil(450/4) = 113
    let vbytes : Nat64 = 113;
    let fee    : Nat64 = feeRate * vbytes;
    let outAmt : Nat64 = if (utxo.value > fee) { utxo.value - fee } else { 0 };

    let txidArr = Blob.toArray(utxo.outpoint.txid);
    let txidLE  = Array.tabulate<Nat8>(32, func(i) { txidArr[31 - i] });
    let seq     : [Nat8] = [0xfd, 0xff, 0xff, 0xff];
    let version : [Nat8] = [2, 0, 0, 0];
    let locktime: [Nat8] = [0, 0, 0, 0];

    // Build segwit tx
    let buf = Buffer.Buffer<Nat8>(256);
    appendArr(buf, version);
    buf.add(0x00); buf.add(0x01);        // segwit marker + flag
    appendArr(buf, varInt(1));           // 1 input
    appendArr(buf, txidLE);
    appendArr(buf, u32LE(utxo.outpoint.vout));
    buf.add(0x00);                       // empty scriptSig
    appendArr(buf, seq);
    appendArr(buf, varInt(1));           // 1 output
    appendArr(buf, u64LE(outAmt));
    appendArr(buf, varInt(destScript.size()));
    appendArr(buf, destScript);
    buf.add(0x01); buf.add(0x00);        // witness: 1 item, 0 bytes (placeholder)
    appendArr(buf, locktime);
    let txBytes = Buffer.toArray(buf);

    // BIP-341 key-path sighash (SIGHASH_DEFAULT, 1 input)
    let prevBuf = Buffer.Buffer<Nat8>(36);
    appendArr(prevBuf, txidLE);
    appendArr(prevBuf, u32LE(utxo.outpoint.vout));
    let shaPrevouts     = sha256(Buffer.toArray(prevBuf));
    let shaAmounts      = sha256(u64LE(utxo.value));
    let spkBuf = Buffer.Buffer<Nat8>(40);
    appendArr(spkBuf, varInt(inputScript.size()));
    appendArr(spkBuf, inputScript);
    let shaScriptPubkeys = sha256(Buffer.toArray(spkBuf));
    let shaSequences    = sha256([0xfd, 0xff, 0xff, 0xff]);
    let outBuf = Buffer.Buffer<Nat8>(64);
    appendArr(outBuf, u64LE(outAmt));
    appendArr(outBuf, varInt(destScript.size()));
    appendArr(outBuf, destScript);
    let shaOutputs = sha256(Buffer.toArray(outBuf));
    let msg = Buffer.Buffer<Nat8>(200);
    msg.add(0x00);                       // epoch
    msg.add(0x00);                       // sighash_type = SIGHASH_DEFAULT
    appendArr(msg, [2, 0, 0, 0]);        // nVersion
    appendArr(msg, [0, 0, 0, 0]);        // nLockTime
    appendArr(msg, shaPrevouts);
    appendArr(msg, shaAmounts);
    appendArr(msg, shaScriptPubkeys);
    appendArr(msg, shaSequences);
    appendArr(msg, shaOutputs);
    msg.add(0x00);                       // spend_type: key-path, no annex
    appendArr(msg, [0, 0, 0, 0]);        // input_index = 0
    let sighash = taggedHash("TapSighash", Buffer.toArray(msg));

    // txid = SHA256d of non-witness serialisation
    let noWit = Buffer.Buffer<Nat8>(200);
    appendArr(noWit, version);
    appendArr(noWit, varInt(1));
    appendArr(noWit, txidLE);
    appendArr(noWit, u32LE(utxo.outpoint.vout));
    noWit.add(0x00);
    appendArr(noWit, seq);
    appendArr(noWit, varInt(1));
    appendArr(noWit, u64LE(outAmt));
    appendArr(noWit, varInt(destScript.size()));
    appendArr(noWit, destScript);
    appendArr(noWit, locktime);
    let txid = sha256d(Buffer.toArray(noWit));

    { txBytes; sighash; txid }
  };

  // ══════════════════════════════════════════════════════════════════════════
  // 2-INPUT ETCHING TX BUILDER (reveal output + fee UTXO, CPFP)
  // ══════════════════════════════════════════════════════════════════════════

  /// Build an etching tx with two P2TR key-path inputs:
  ///   input 0: revealUtxo (546 sat dust from reveal tx)
  ///   input 1: feeUtxo   (fee-paying UTXO at same etch P2TR address)
  /// packageFeeRate covers the combined package vbytes (reveal + this etch tx).
  /// revealVbytes: pre-computed virtual size of the reveal tx for CPFP fee calc.
  public func buildEtchingTxWithFeeInput(
    revealUtxo     : Utxo,
    feeUtxo        : Utxo,
    p2trScript     : [Nat8],
    runeParams     : RuneEtchParams,
    revealVbytes   : Nat64,
    packageFeeRate : Nat64,
    _network       : Text,
    premineScript  : ?[Nat8],
  ) : UnsignedTx2SigResult {
    let dustLimit   : Nat64 = 546;
    let premineDust : Nat64 = switch (premineScript) { case null 0; case _ dustLimit };
    let extraOut    : Nat64 = switch (premineScript) { case null 0; case _ 31 };

    // Compute etch tx vbytes: base 2-input P2TR key-path
    // Non-witness: 10 + 2×41 = 92; outputs ≈ opRet + change(43) + premine(extraOut)
    // Witness: marker(1)+flag(1) counted once, 2×(1+1+64)=132; weight=(92+outputs)×4+2+132
    // Approximation: 199 + opRet.size() + extraOut vbytes (vs 141 for 1-input)
    let runestone1  = encodeRunestone(runeParams, null);
    let opRet1      = buildOpReturnScript(runestone1);
    let etchVbytes  : Nat64 = 199 + Nat64.fromNat(opRet1.size()) + extraOut;

    let packageFee  : Nat64 = packageFeeRate * (revealVbytes + etchVbytes);
    let totalIn     : Nat64 = revealUtxo.value + feeUtxo.value;
    let changeAmt   : Nat64 = if (totalIn > premineDust + packageFee + dustLimit) {
                                totalIn - premineDust - packageFee
                              } else { 0 };
    let hasChange   : Bool  = changeAmt >= dustLimit;

    let pointer : ?Nat = switch (premineScript) {
      case null { null };
      case (?_) { if (hasChange) { ?2 } else { ?1 } };
    };
    let runestone   = encodeRunestone(runeParams, pointer);
    let opRetScript = buildOpReturnScript(runestone);

    let revTxidArr = Blob.toArray(revealUtxo.outpoint.txid);
    let revTxidLE  = Array.tabulate<Nat8>(32, func(i) { revTxidArr[31 - i] });
    let feeTxidArr = Blob.toArray(feeUtxo.outpoint.txid);
    let feeTxidLE  = Array.tabulate<Nat8>(32, func(i) { feeTxidArr[31 - i] });
    let seqBytes   : [Nat8] = [0xfd, 0xff, 0xff, 0xff];
    let version    : [Nat8] = [2, 0, 0, 0];
    let locktime   : [Nat8] = [0, 0, 0, 0];
    let changeScript = p2trScript;

    let outCount = if (hasChange and premineScript != null) { 3 }
                   else if (hasChange or premineScript != null) { 2 }
                   else { 1 };

    // Build segwit tx
    let buf = Buffer.Buffer<Nat8>(600);
    appendArr(buf, version);
    buf.add(0x00); buf.add(0x01);       // segwit marker + flag
    appendArr(buf, varInt(2));          // 2 inputs
    appendArr(buf, revTxidLE); appendArr(buf, u32LE(revealUtxo.outpoint.vout));
    buf.add(0x00); appendArr(buf, seqBytes);
    appendArr(buf, feeTxidLE); appendArr(buf, u32LE(feeUtxo.outpoint.vout));
    buf.add(0x00); appendArr(buf, seqBytes);
    appendArr(buf, varInt(outCount));
    appendArr(buf, u64LE(0));           // OP_RETURN (0 sat)
    appendArr(buf, varInt(opRetScript.size())); appendArr(buf, opRetScript);
    if (hasChange) {
      appendArr(buf, u64LE(changeAmt));
      appendArr(buf, varInt(changeScript.size())); appendArr(buf, changeScript);
    };
    switch (premineScript) {
      case null    { };
      case (?sc2)  {
        appendArr(buf, u64LE(dustLimit));
        appendArr(buf, varInt(sc2.size())); appendArr(buf, sc2);
      };
    };
    buf.add(0x01); buf.add(0x00);       // input 0 witness placeholder
    buf.add(0x01); buf.add(0x00);       // input 1 witness placeholder
    appendArr(buf, locktime);
    let txBytes = Buffer.toArray(buf);

    // BIP-341 multi-input shared hash components
    let prevBuf = Buffer.Buffer<Nat8>(72);
    appendArr(prevBuf, revTxidLE); appendArr(prevBuf, u32LE(revealUtxo.outpoint.vout));
    appendArr(prevBuf, feeTxidLE); appendArr(prevBuf, u32LE(feeUtxo.outpoint.vout));
    let shaPrevouts = sha256(Buffer.toArray(prevBuf));

    let amtBuf = Buffer.Buffer<Nat8>(16);
    appendArr(amtBuf, u64LE(revealUtxo.value));
    appendArr(amtBuf, u64LE(feeUtxo.value));
    let shaAmounts = sha256(Buffer.toArray(amtBuf));

    let spkBuf = Buffer.Buffer<Nat8>(80);
    appendArr(spkBuf, varInt(p2trScript.size())); appendArr(spkBuf, p2trScript);
    appendArr(spkBuf, varInt(p2trScript.size())); appendArr(spkBuf, p2trScript);
    let shaScriptPubkeys = sha256(Buffer.toArray(spkBuf));

    let seqBuf = Buffer.Buffer<Nat8>(8);
    appendArr(seqBuf, [0xfd, 0xff, 0xff, 0xff]);
    appendArr(seqBuf, [0xfd, 0xff, 0xff, 0xff]);
    let shaSequences = sha256(Buffer.toArray(seqBuf));

    let outBuf = Buffer.Buffer<Nat8>(256);
    appendArr(outBuf, u64LE(0));
    appendArr(outBuf, varInt(opRetScript.size())); appendArr(outBuf, opRetScript);
    if (hasChange) {
      appendArr(outBuf, u64LE(changeAmt));
      appendArr(outBuf, varInt(changeScript.size())); appendArr(outBuf, changeScript);
    };
    switch (premineScript) {
      case null    { };
      case (?sc2)  {
        appendArr(outBuf, u64LE(dustLimit));
        appendArr(outBuf, varInt(sc2.size())); appendArr(outBuf, sc2);
      };
    };
    let shaOutputs = sha256(Buffer.toArray(outBuf));

    let mkSig = func(inputIndex : Nat32) : [Nat8] {
      let msg = Buffer.Buffer<Nat8>(200);
      msg.add(0x00); msg.add(0x00);       // epoch, hash_type=DEFAULT
      appendArr(msg, [2, 0, 0, 0]);       // nVersion
      appendArr(msg, [0, 0, 0, 0]);       // nLockTime
      appendArr(msg, shaPrevouts);
      appendArr(msg, shaAmounts);
      appendArr(msg, shaScriptPubkeys);
      appendArr(msg, shaSequences);
      appendArr(msg, shaOutputs);
      msg.add(0x00);                      // spend_type: key-path, no annex
      appendArr(msg, u32LE(inputIndex));  // input_index
      taggedHash("TapSighash", Buffer.toArray(msg))
    };

    let sighash0 = mkSig(0);
    let sighash1 = mkSig(1);

    // txid from non-witness serialisation
    let noWit = Buffer.Buffer<Nat8>(400);
    appendArr(noWit, version);
    appendArr(noWit, varInt(2));
    appendArr(noWit, revTxidLE); appendArr(noWit, u32LE(revealUtxo.outpoint.vout));
    noWit.add(0x00); appendArr(noWit, seqBytes);
    appendArr(noWit, feeTxidLE); appendArr(noWit, u32LE(feeUtxo.outpoint.vout));
    noWit.add(0x00); appendArr(noWit, seqBytes);
    appendArr(noWit, varInt(outCount));
    appendArr(noWit, u64LE(0));
    appendArr(noWit, varInt(opRetScript.size())); appendArr(noWit, opRetScript);
    if (hasChange) {
      appendArr(noWit, u64LE(changeAmt));
      appendArr(noWit, varInt(changeScript.size())); appendArr(noWit, changeScript);
    };
    switch (premineScript) {
      case null    { };
      case (?sc2)  {
        appendArr(noWit, u64LE(dustLimit));
        appendArr(noWit, varInt(sc2.size())); appendArr(noWit, sc2);
      };
    };
    appendArr(noWit, locktime);
    let txid = sha256d(Buffer.toArray(noWit));

    { txBytes; sighash0; sighash1; txid }
  };

  // ══════════════════════════════════════════════════════════════════════════
  // SIMPLE P2TR-TO-P2TR SWEEP TRANSACTION BUILDER
  // ══════════════════════════════════════════════════════════════════════════

  /// Build an unsigned single-input, single-output P2TR sweep transaction.
  /// Used by adminSweepBtcFromKey to recover UTXOs from a previous etch address.
  /// Caller is responsible for computing `outAmount = utxo.value - fee`.
  public func buildSweepTx(
    utxo         : Utxo,
    inputScript  : [Nat8],  // P2TR scriptPubKey of the input
    outputScript : [Nat8],  // P2TR scriptPubKey of the destination
    outAmount    : Nat64,
  ) : UnsignedTxResult {
    let txidArr  = Blob.toArray(utxo.outpoint.txid);
    let txidLE   = Array.tabulate<Nat8>(32, func(i) { txidArr[31 - i] });
    let seqBytes : [Nat8] = [0xfd, 0xff, 0xff, 0xff];
    let version  : [Nat8] = [2, 0, 0, 0];
    let locktime : [Nat8] = [0, 0, 0, 0];

    // Serialise segwit transaction
    let buf = Buffer.Buffer<Nat8>(220);
    appendArr(buf, version);
    buf.add(0x00); buf.add(0x01);       // segwit marker + flag
    appendArr(buf, varInt(1));          // 1 input
    appendArr(buf, txidLE);
    appendArr(buf, u32LE(utxo.outpoint.vout));
    buf.add(0x00);                      // empty scriptSig
    appendArr(buf, seqBytes);
    appendArr(buf, varInt(1));          // 1 output
    appendArr(buf, u64LE(outAmount));
    appendArr(buf, varInt(outputScript.size()));
    appendArr(buf, outputScript);
    buf.add(0x01); buf.add(0x00);       // witness: 1 item, 0 bytes (placeholder)
    appendArr(buf, locktime);
    let txBytes = Buffer.toArray(buf);

    // BIP-341 key-path sighash (SIGHASH_DEFAULT)
    let prevBuf = Buffer.Buffer<Nat8>(36);
    appendArr(prevBuf, txidLE);
    appendArr(prevBuf, u32LE(utxo.outpoint.vout));
    let shaPrevouts     = sha256(Buffer.toArray(prevBuf));
    let shaAmounts      = sha256(u64LE(utxo.value));
    let spkBuf = Buffer.Buffer<Nat8>(40);
    appendArr(spkBuf, varInt(inputScript.size()));
    appendArr(spkBuf, inputScript);
    let shaScriptPubkeys = sha256(Buffer.toArray(spkBuf));
    let shaSequences    = sha256([0xfd, 0xff, 0xff, 0xff]);
    let outBuf = Buffer.Buffer<Nat8>(60);
    appendArr(outBuf, u64LE(outAmount));
    appendArr(outBuf, varInt(outputScript.size()));
    appendArr(outBuf, outputScript);
    let shaOutputs = sha256(Buffer.toArray(outBuf));
    let sigMsg = Buffer.Buffer<Nat8>(200);
    sigMsg.add(0x00); sigMsg.add(0x00);   // epoch, SIGHASH_DEFAULT
    appendArr(sigMsg, [2, 0, 0, 0]);      // nVersion
    appendArr(sigMsg, [0, 0, 0, 0]);      // nLockTime
    appendArr(sigMsg, shaPrevouts);
    appendArr(sigMsg, shaAmounts);
    appendArr(sigMsg, shaScriptPubkeys);
    appendArr(sigMsg, shaSequences);
    appendArr(sigMsg, shaOutputs);
    sigMsg.add(0x00);                     // spend_type: key-path, no annex
    appendArr(sigMsg, [0, 0, 0, 0]);      // input_index = 0
    let sighash = taggedHash("TapSighash", Buffer.toArray(sigMsg));

    // Non-witness serialisation for txid
    let noWit = Buffer.Buffer<Nat8>(160);
    appendArr(noWit, version);
    appendArr(noWit, varInt(1));
    appendArr(noWit, txidLE);
    appendArr(noWit, u32LE(utxo.outpoint.vout));
    noWit.add(0x00);
    appendArr(noWit, seqBytes);
    appendArr(noWit, varInt(1));
    appendArr(noWit, u64LE(outAmount));
    appendArr(noWit, varInt(outputScript.size()));
    appendArr(noWit, outputScript);
    appendArr(noWit, locktime);
    let txid = sha256d(Buffer.toArray(noWit));

    { txBytes; sighash; txid }
  };

  // ══════════════════════════════════════════════════════════════════════════
  // UTXO SELECTOR (largest-first, meets minimum value)
  // ══════════════════════════════════════════════════════════════════════════

  /// Select the smallest UTXO that still covers `minValue` satoshis.
  /// Returns `null` if no UTXO is large enough.
  public func selectUtxo(utxos : [Utxo], minValue : Nat64) : ?Utxo {
    var best : ?Utxo = null;
    for (u in utxos.vals()) {
      if (u.value >= minValue) {
        switch (best) {
          case null    { best := ?u };
          case (?prev) { if (u.value < prev.value) { best := ?u } };
        };
      };
    };
    best
  };

  // ══════════════════════════════════════════════════════════════════════════
  // SECP256K1 ELLIPTIC CURVE ARITHMETIC
  // ══════════════════════════════════════════════════════════════════════════
  // Used to compute the tweaked P2TR output key for inscription commit transactions.
  // Formula: Q_output = Q_internal + taggedHash("TapTweak", Q_internal||leafHash) * G

  private let _P  : Nat = 0xFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFEFFFFFC2F;
  private let _GX : Nat = 0x79BE667EF9DCBBAC55A06295CE870B07029BFCDB2DCE28D959F2815B16F81798;
  private let _GY : Nat = 0x483ADA7726A3C4655DA4FBFC0E1108A8FD17B448A68554199C47D08FFB10D4B8;
  private type ECPoint = { #Inf; #Pt : { x : Nat; y : Nat } };

  private func _fsub(a : Nat, b : Nat) : Nat {
    let am = a % _P; let bm = b % _P;
    if (am >= bm) { am - bm } else { am + _P - bm }
  };
  private func _fmul(a : Nat, b : Nat) : Nat { (a % _P) * (b % _P) % _P };
  private func _fpow(base : Nat, exp : Nat) : Nat {
    var r : Nat = 1; var b = base % _P; var e = exp;
    while (e > 0) {
      if (e % 2 == 1) { r := _fmul(r, b) };
      b := _fmul(b, b); e /= 2;
    }; r
  };
  private func _finv(a : Nat) : Nat { _fpow(a, _P - 2) };

  private func _liftX(x : Nat) : ?{ pt : ECPoint; parity : Nat8 } {
    let ysq = (_fpow(x, 3) + 7) % _P;
    let y   = _fpow(ysq, (_P + 1) / 4);
    if (_fmul(y, y) != ysq) return null;
    let ye    = if (y % 2 == 0) { y } else { _P - y };
    let parity : Nat8 = if (y % 2 == 0) { 0 } else { 1 };
    ?{ pt = #Pt({ x; y = ye }); parity }
  };

  private func _ecAdd(p1 : ECPoint, p2 : ECPoint) : ECPoint {
    switch (p1, p2) {
      case (#Inf, _) { p2 };
      case (_, #Inf) { p1 };
      case (#Pt(a), #Pt(b)) {
        if (a.x == b.x) {
          if (a.y != b.y or a.y == 0) return #Inf;
          // Doubling: lam = 3x² / 2y
          let lam  = _fmul(_fmul(3, _fmul(a.x, a.x)), _finv(_fmul(2, a.y)));
          let x3   = _fsub(_fmul(lam, lam), (2 * (a.x % _P)) % _P);
          let y3   = _fsub(_fmul(lam, _fsub(a.x, x3)), a.y);
          #Pt({ x = x3; y = y3 })
        } else {
          // Addition: lam = (y2 - y1) / (x2 - x1)
          let lam  = _fmul(_fsub(b.y, a.y), _finv(_fsub(b.x, a.x)));
          let x3   = _fsub(_fmul(lam, lam), (a.x + b.x) % _P);
          let y3   = _fsub(_fmul(lam, _fsub(a.x, x3)), a.y);
          #Pt({ x = x3; y = y3 })
        }
      };
    }
  };

  private func _ecMul(k : Nat, pt : ECPoint) : ECPoint {
    var r : ECPoint = #Inf; var addend = pt; var scalar = k;
    while (scalar > 0) {
      if (scalar % 2 == 1) { r := _ecAdd(r, addend) };
      addend := _ecAdd(addend, addend); scalar /= 2;
    }; r
  };

  private func _nat32BE(n : Nat) : [Nat8] {
    let buf = Array.init<Nat8>(32, 0 : Nat8);
    var v = n; var i : Nat = 32;
    while (v > 0 and i > 0) { i -= 1; buf[i] := Nat8.fromNat(v % 256); v /= 256 };
    Array.freeze(buf)
  };

  private func _bytes32Nat(b : [Nat8]) : Nat {
    var n : Nat = 0;
    for (byte in b.vals()) { n := n * 256 + Nat8.toNat(byte) }; n
  };

  // ══════════════════════════════════════════════════════════════════════════
  // TAPROOT KEY TWEAKING
  // ══════════════════════════════════════════════════════════════════════════

  // Standard BIP-341 NUMS (Nothing Up My Sleeve) unspendable internal key.
  // = 0x50929b74c1a04954b78b4b6035e97a5e078a5a0f28ec96d547bfee9ace803ac0
  // This is the canonical "key-path disabled" internal key used by ord inscriptions.
  public let NUMS_X : [Nat8] = [
    0x50,0x92,0x9b,0x74,0xc1,0xa0,0x49,0x54,0xb7,0x8b,0x4b,0x60,0x35,0xe9,0x7a,0x5e,
    0x07,0x8a,0x5a,0x0f,0x28,0xec,0x96,0xd5,0x47,0xbf,0xee,0x9a,0xce,0x80,0x3a,0xc0,
  ];

  /// Compute BIP-341 tapleaf hash for leaf version 0xC0 and a script.
  /// tapLeafHash = taggedHash("TapLeaf", leafVersion || compact_size(script) || script)
  public func tapLeafHash(script : [Nat8]) : [Nat8] {
    let buf = Buffer.Buffer<Nat8>(script.size() + 3);
    buf.add(0xc0); // leaf version
    appendArr(buf, varInt(script.size()));
    appendArr(buf, script);
    taggedHash("TapLeaf", Buffer.toArray(buf))
  };

  /// Compute the tweaked P2TR output key given the NUMS internal key and a merkle root.
  /// Returns { outputKeyX : [Nat8]; parity : Nat8 } where parity is 0 (even y) or 1 (odd y).
  /// The control block leaf_version byte = 0xC0 | parity.
  public func tapTweakKey(merkleRoot : [Nat8]) : { outputKeyX : [Nat8]; parity : Nat8 } {
    // tweak = taggedHash("TapTweak", NUMS_X || merkleRoot)
    let tweakMsg = Buffer.Buffer<Nat8>(64);
    appendArr(tweakMsg, NUMS_X);
    appendArr(tweakMsg, merkleRoot);
    let tweakBytes = taggedHash("TapTweak", Buffer.toArray(tweakMsg));
    let tweak      = _bytes32Nat(tweakBytes);

    let G : ECPoint = #Pt({ x = _GX; y = _GY });
    let numsNat     = _bytes32Nat(NUMS_X);

    switch (_liftX(numsNat)) {
      case null {
        // Fallback: should never happen with the standard NUMS point
        { outputKeyX = NUMS_X; parity = 0 }
      };
      case (?lifted) {
        let tweakPt  = _ecMul(tweak, G);
        let outputPt = _ecAdd(lifted.pt, tweakPt);
        switch (outputPt) {
          case (#Inf) { { outputKeyX = NUMS_X; parity = 0 } };
          case (#Pt(q)) {
            let xBytes = _nat32BE(q.x);
            let p : Nat8 = Nat8.fromNat(q.y % 2);
            { outputKeyX = xBytes; parity = p }
          };
        }
      };
    }
  };

  // ══════════════════════════════════════════════════════════════════════════
  // ORDINALS INSCRIPTION SCRIPT BUILDER
  // ══════════════════════════════════════════════════════════════════════════

  /// Build a minimal Bitcoin script push for data of any length.
  private func _scriptPush(data : [Nat8]) : [Nat8] {
    let n = data.size();
    let buf = Buffer.Buffer<Nat8>(n + 5);
    if      (n == 0)     { buf.add(0x00) }
    else if (n <= 75)    { buf.add(Nat8.fromNat(n)) }
    else if (n <= 255)   { buf.add(0x4c); buf.add(Nat8.fromNat(n)) }
    else if (n <= 65535) { buf.add(0x4d);
                           buf.add(Nat8.fromNat(n % 256));
                           buf.add(Nat8.fromNat(n / 256)) }
    else                 { buf.add(0x4e);
                           buf.add(Nat8.fromNat(n % 256));
                           buf.add(Nat8.fromNat((n / 0x100) % 256));
                           buf.add(Nat8.fromNat((n / 0x10000) % 256));
                           buf.add(Nat8.fromNat(n / 0x1000000)) };
    appendArr(buf, data);
    Buffer.toArray(buf)
  };

  /// Build the ord inscription envelope script (v5+ format):
  ///   <signingKey32> OP_CHECKSIG
  ///   OP_FALSE OP_IF
  ///     "ord"  OP_1 <contentType>
  ///     OP_0   <chunk1>  [OP_0 <chunk2> ...]
  ///   OP_ENDIF
  ///
  /// `signingKey` = 32-byte x-only Schnorr key (from ICP path "inscription_reveal").
  /// Content is split into 520-byte chunks (Bitcoin script max push).
  public func buildInscriptionScript(
    signingKey  : [Nat8],
    contentType : Text,
    content     : [Nat8],
  ) : [Nat8] {
    let CHUNK : Nat = 520;
    let buf = Buffer.Buffer<Nat8>(content.size() + 128);
    // <signingKey> OP_CHECKSIG
    appendArr(buf, _scriptPush(signingKey));
    buf.add(0xac); // OP_CHECKSIG
    // OP_FALSE OP_IF
    buf.add(0x00); // OP_FALSE (pushes empty bytes — false branch guard)
    buf.add(0x63); // OP_IF
    // "ord" tag marker
    appendArr(buf, _scriptPush(Blob.toArray(Text.encodeUtf8("ord"))));
    // OP_1 <content-type>
    buf.add(0x51);
    appendArr(buf, _scriptPush(Blob.toArray(Text.encodeUtf8(contentType))));
    // OP_0 <data chunks>
    var offset : Nat = 0;
    while (offset < content.size()) {
      let end   = if (offset + CHUNK < content.size()) { offset + CHUNK } else { content.size() };
      let chunk = Array.tabulate<Nat8>(end - offset, func(i) { content[offset + i] });
      buf.add(0x00); // OP_0 separator
      appendArr(buf, _scriptPush(chunk));
      offset := end;
    };
    buf.add(0x68); // OP_ENDIF
    Buffer.toArray(buf)
  };

  // ══════════════════════════════════════════════════════════════════════════
  // INSCRIPTION COMMIT TRANSACTION BUILDER
  // ══════════════════════════════════════════════════════════════════════════
  //
  // Commit tx layout:
  //   Inputs  : 1 — the funded P2TR UTXO (signed key-path by "rune_etch" key)
  //   Outputs : [0] P2TR commit output (546 sat, tweaked NUMS key commits to inscription leaf)
  //             [1] P2TR change back to etching key (if any)

  /// Build the inscription COMMIT transaction.
  ///
  /// `utxo`             — existing funded P2TR UTXO to spend as input.
  /// `inputP2trScript`  — scriptPubKey of the `utxo` (P2TR of the etching key).
  /// `inscriptionScript`— from buildInscriptionScript(); used to derive commit address.
  /// `feeRate`          — sat/vbyte.
  /// `network`          — "mainnet" | "testnet" | "regtest".
  ///
  /// Sign the returned `sighash` with key path ["rune_etch"] (key-path P2TR spend).
  public func buildCommitTx(
    utxo              : Utxo,
    inputP2trScript   : [Nat8],
    inscriptionScript : [Nat8],
    feeRate           : Nat64,
    network           : Text,
  ) : CommitTxResult {
    // Derive commit P2TR address from NUMS key tweaked by the leaf hash
    let leafHash   = tapLeafHash(inscriptionScript);
    let tweaked    = tapTweakKey(leafHash);
    let commitScr  = buildP2TRScript(tweaked.outputKeyX);
    let commitAddr = p2trAddress(tweaked.outputKeyX, network);
    let dustAmt    : Nat64 = 546;

    // Fee estimate: 1 P2TR input + 2 P2TR outputs ≈ 155 vbytes
    let estVBytes : Nat64 = 155;
    let fee       : Nat64 = feeRate * estVBytes;
    let hasChange : Bool  = utxo.value > fee + dustAmt + 546;
    let changeAmt : Nat64 = if (hasChange) { utxo.value - fee - dustAmt } else { 0 };
    let outCount          = if (hasChange) { 2 } else { 1 };

    let txidArr = Blob.toArray(utxo.outpoint.txid);
    let txidLE  = Array.tabulate<Nat8>(32, func(i) { txidArr[31 - i] });
    let seq     : [Nat8] = [0xfd, 0xff, 0xff, 0xff];
    let ver     : [Nat8] = [2, 0, 0, 0];
    let lt      : [Nat8] = [0, 0, 0, 0];

    let buf = Buffer.Buffer<Nat8>(256);
    appendArr(buf, ver);
    buf.add(0x00); buf.add(0x01); // segwit marker + flag
    appendArr(buf, varInt(1));    // 1 input
    appendArr(buf, txidLE);
    appendArr(buf, u32LE(utxo.outpoint.vout));
    buf.add(0x00);                // empty scriptSig
    appendArr(buf, seq);
    appendArr(buf, varInt(outCount));
    // Output 0: commit P2TR (546 sat)
    appendArr(buf, u64LE(dustAmt));
    appendArr(buf, varInt(commitScr.size()));
    appendArr(buf, commitScr);
    // Output 1: change
    if (hasChange) {
      appendArr(buf, u64LE(changeAmt));
      appendArr(buf, varInt(inputP2trScript.size()));
      appendArr(buf, inputP2trScript);
    };
    buf.add(0x01); buf.add(0x00); // witness placeholder
    appendArr(buf, lt);
    let txBytes = Buffer.toArray(buf);

    // BIP-341 key-path sighash (1 input, outputs: commit + optional change)
    let sighash = _commitSighash(
      txidLE, utxo.outpoint.vout, utxo.value, inputP2trScript,
      commitScr, dustAmt, if (hasChange) { ?inputP2trScript } else { null }, changeAmt,
    );

    // txid = SHA256d of non-witness serialisation
    let nw = Buffer.Buffer<Nat8>(200);
    appendArr(nw, ver);
    appendArr(nw, varInt(1));
    appendArr(nw, txidLE);
    appendArr(nw, u32LE(utxo.outpoint.vout));
    nw.add(0x00); appendArr(nw, seq);
    appendArr(nw, varInt(outCount));
    appendArr(nw, u64LE(dustAmt));
    appendArr(nw, varInt(commitScr.size())); appendArr(nw, commitScr);
    if (hasChange) {
      appendArr(nw, u64LE(changeAmt));
      appendArr(nw, varInt(inputP2trScript.size())); appendArr(nw, inputP2trScript);
    };
    appendArr(nw, lt);
    let txid = sha256d(Buffer.toArray(nw));

    { txBytes; sighash; txid; p2trScript = commitScr; address = commitAddr }
  };

  // BIP-341 key-path sighash for commit tx (1 input, 1-2 outputs)
  private func _commitSighash(
    prevTxidLE  : [Nat8],
    prevVout    : Nat32,
    amount      : Nat64,
    scriptPubKey: [Nat8],
    out0Script  : [Nat8],
    out0Amount  : Nat64,
    out1Script  : ?[Nat8],
    out1Amount  : Nat64,
  ) : [Nat8] {
    let prevBuf = Buffer.Buffer<Nat8>(36);
    appendArr(prevBuf, prevTxidLE); appendArr(prevBuf, u32LE(prevVout));
    let shaPrevouts     = sha256(Buffer.toArray(prevBuf));
    let shaAmounts      = sha256(u64LE(amount));
    let spkBuf          = Buffer.Buffer<Nat8>(40);
    appendArr(spkBuf, varInt(scriptPubKey.size())); appendArr(spkBuf, scriptPubKey);
    let shaScriptPubkeys = sha256(Buffer.toArray(spkBuf));
    let shaSequences    = sha256([0xfd, 0xff, 0xff, 0xff]);
    let outBuf = Buffer.Buffer<Nat8>(128);
    appendArr(outBuf, u64LE(out0Amount));
    appendArr(outBuf, varInt(out0Script.size())); appendArr(outBuf, out0Script);
    switch (out1Script) {
      case null {};
      case (?sc) {
        appendArr(outBuf, u64LE(out1Amount));
        appendArr(outBuf, varInt(sc.size())); appendArr(outBuf, sc);
      };
    };
    let shaOutputs = sha256(Buffer.toArray(outBuf));
    let msg = Buffer.Buffer<Nat8>(200);
    msg.add(0x00); msg.add(0x00);        // epoch, hash_type=DEFAULT
    appendArr(msg, [2, 0, 0, 0]);        // nVersion
    appendArr(msg, [0, 0, 0, 0]);        // nLockTime
    appendArr(msg, shaPrevouts); appendArr(msg, shaAmounts);
    appendArr(msg, shaScriptPubkeys); appendArr(msg, shaSequences);
    appendArr(msg, shaOutputs);
    msg.add(0x00);                       // spend_type: key-path, no annex
    appendArr(msg, [0, 0, 0, 0]);        // input_index = 0
    taggedHash("TapSighash", Buffer.toArray(msg))
  };

  // ══════════════════════════════════════════════════════════════════════════
  // INSCRIPTION REVEAL TRANSACTION BUILDER
  // ══════════════════════════════════════════════════════════════════════════
  //
  // Reveal tx: script-path spend of the commit output.
  //   Input  : commit P2TR UTXO (546 sat)
  //   Output : 546-sat P2TR dust back to the etching key address
  //            (this output becomes the parent UTXO for the Rune etching tx)
  //
  // Witness (3 items): sig || inscriptionScript || controlBlock
  // controlBlock = [0xC0 | parity] || NUMS_X[32]  (single-leaf, no merkle proof)
  //
  // Sign `sighash` with the inscription key (path "inscription_reveal").

  /// Build the inscription REVEAL transaction.
  ///
  /// `commitUtxo`        — the commit P2TR UTXO (546 sat, from buildCommitTx).
  /// `commitP2trScript`  — scriptPubKey of the commit output.
  /// `inscriptionScript` — exact same bytes used in buildCommitTx.
  /// `inscriptionKeyX`   — 32-byte x-only key from schnorr_public_key(path="inscription_reveal").
  ///                       This is the key embedded in inscriptionScript.
  /// `dustP2trScript`    — P2TR output scriptPubKey for 546-sat reveal output (etching key).
  /// `parity`            — parity byte of the commit output key (from tapTweakKey).
  public func buildRevealTx(
    commitUtxo        : Utxo,
    commitP2trScript  : [Nat8],
    inscriptionScript : [Nat8],
    dustP2trScript    : [Nat8],   // P2TR of etching key — receives the 546 sat
    parity            : Nat8,
  ) : RevealTxResult {
    let dustAmt   : Nat64 = 546;
    let txidArr   = Blob.toArray(commitUtxo.outpoint.txid);
    let txidLE    = Array.tabulate<Nat8>(32, func(i) { txidArr[31 - i] });
    let seq       : [Nat8] = [0xfd, 0xff, 0xff, 0xff];
    let ver       : [Nat8] = [2, 0, 0, 0];
    let lt        : [Nat8] = [0, 0, 0, 0];

    // Control block: [leaf_version|parity (1B), NUMS_X (32B)]
    let ctrlBuf = Buffer.Buffer<Nat8>(33);
    ctrlBuf.add(Nat8.fromNat(0xc0 + Nat8.toNat(parity)));
    appendArr(ctrlBuf, NUMS_X);
    let controlBlock = Buffer.toArray(ctrlBuf);

    // Build tx with witness placeholder (3 items with zero-length entries)
    // We'll insert real witness in assembleRevealSignedTx
    let buf = Buffer.Buffer<Nat8>(2048 + inscriptionScript.size());
    appendArr(buf, ver);
    buf.add(0x00); buf.add(0x01);   // segwit
    appendArr(buf, varInt(1));      // 1 input
    appendArr(buf, txidLE);
    appendArr(buf, u32LE(commitUtxo.outpoint.vout));
    buf.add(0x00);                  // empty scriptSig
    appendArr(buf, seq);
    appendArr(buf, varInt(1));      // 1 output (dust back to etching key)
    appendArr(buf, u64LE(dustAmt));
    appendArr(buf, varInt(dustP2trScript.size()));
    appendArr(buf, dustP2trScript);
    // Witness placeholder: 3 items, all 0-byte (replaced by assembleRevealSignedTx)
    buf.add(0x03);  // 3 witness items
    buf.add(0x00);  // sig placeholder (0 bytes)
    buf.add(0x00);  // script placeholder
    buf.add(0x00);  // control block placeholder
    appendArr(buf, lt);
    let txBytes = Buffer.toArray(buf);

    // Leaf hash for the inscription script
    let leafHash = tapLeafHash(inscriptionScript);

    // BIP-341 script-path sighash (ext_flag = 1, spend_type = 0x02)
    let sighash = _revealSighash(
      txidLE, commitUtxo.outpoint.vout, commitUtxo.value,
      commitP2trScript, dustP2trScript, dustAmt, leafHash,
    );

    // txid (non-witness serialisation)
    let nw = Buffer.Buffer<Nat8>(128);
    appendArr(nw, ver);
    appendArr(nw, varInt(1));
    appendArr(nw, txidLE);
    appendArr(nw, u32LE(commitUtxo.outpoint.vout));
    nw.add(0x00); appendArr(nw, seq);
    appendArr(nw, varInt(1));
    appendArr(nw, u64LE(dustAmt));
    appendArr(nw, varInt(dustP2trScript.size())); appendArr(nw, dustP2trScript);
    appendArr(nw, lt);
    let txid = sha256d(Buffer.toArray(nw));

    // Parent outpoint (for PARENT tag in later Runestone): reveal txid LE || vout=0 LE32
    let parentBuf = Buffer.Buffer<Nat8>(36);
    appendArr(parentBuf, txid);     // txid is already in "natural" 32-byte order
    appendArr(parentBuf, [0, 0, 0, 0]); // vout = 0 (the dust output of reveal tx)
    let parentOutpointLE = Buffer.toArray(parentBuf);

    { txBytes; sighash; txid; inscriptionScript; controlBlock; parentOutpointLE }
  };

  // BIP-341 script-path sighash for reveal tx (1 input spending commit P2TR via script-path)
  private func _revealSighash(
    prevTxidLE    : [Nat8],
    prevVout      : Nat32,
    amount        : Nat64,
    scriptPubKey  : [Nat8],  // commit P2TR scriptPubKey
    out0Script    : [Nat8],  // reveal output scriptPubKey (dust P2TR)
    out0Amount    : Nat64,
    leafHash      : [Nat8],  // tapLeafHash of inscription script
  ) : [Nat8] {
    let prevBuf = Buffer.Buffer<Nat8>(36);
    appendArr(prevBuf, prevTxidLE); appendArr(prevBuf, u32LE(prevVout));
    let shaPrevouts     = sha256(Buffer.toArray(prevBuf));
    let shaAmounts      = sha256(u64LE(amount));
    let spkBuf          = Buffer.Buffer<Nat8>(40);
    appendArr(spkBuf, varInt(scriptPubKey.size())); appendArr(spkBuf, scriptPubKey);
    let shaScriptPubkeys = sha256(Buffer.toArray(spkBuf));
    let shaSequences    = sha256([0xfd, 0xff, 0xff, 0xff]);
    let outBuf = Buffer.Buffer<Nat8>(64);
    appendArr(outBuf, u64LE(out0Amount));
    appendArr(outBuf, varInt(out0Script.size())); appendArr(outBuf, out0Script);
    let shaOutputs = sha256(Buffer.toArray(outBuf));

    let msg = Buffer.Buffer<Nat8>(220);
    msg.add(0x00); msg.add(0x00);         // epoch, hash_type=DEFAULT
    appendArr(msg, [2, 0, 0, 0]);         // nVersion
    appendArr(msg, [0, 0, 0, 0]);         // nLockTime
    appendArr(msg, shaPrevouts); appendArr(msg, shaAmounts);
    appendArr(msg, shaScriptPubkeys); appendArr(msg, shaSequences);
    appendArr(msg, shaOutputs);
    msg.add(0x02);                        // spend_type: ext_flag=1(script-path), no annex
    appendArr(msg, [0, 0, 0, 0]);         // input_index = 0
    // Script-path extension: tapleaf_hash || key_version(0x00) || codesep_pos(0xFFFFFFFF)
    appendArr(msg, leafHash);             // 32 bytes
    msg.add(0x00);                        // key_version = 0
    appendArr(msg, [0xff, 0xff, 0xff, 0xff]); // codesep_pos = no separator

    taggedHash("TapSighash", Buffer.toArray(msg))
  };

  /// Patch the 3-item witness into a reveal transaction produced by buildRevealTx.
  ///
  /// The unsigned tx has witness: 0x03 0x00 0x00 0x00 (item count, 3 zero-len items).
  /// This replaces them with:  sig (64B) || inscriptionScript || controlBlock.
  /// Build a reveal tx where the fee UTXO is input 1 — both inputs are signed,
  /// the change goes to feeP2trScript (vout 1).  Both this tx and the etch tx
  /// can be broadcast via standard mempool (no CPFP package relay needed).
  public func buildRevealTxWithFee(
    commitUtxo        : Utxo,
    feeUtxo           : Utxo,
    commitP2trScript  : [Nat8],
    feeP2trScript     : [Nat8],  // P2TR of etch key (key-path spend for input 1)
    inscriptionScript : [Nat8],
    dustP2trScript    : [Nat8],  // P2TR for dust output (usually same as feeP2trScript)
    parity            : Nat8,
    feeRate           : Nat64,
  ) : RevealTxWithFeeResult {
    let dustAmt : Nat64 = 546;

    // Vbyte estimate: NW=178 (2-in 2-out P2TR) + witness for script-path + key-path
    let inscSize       = inscriptionScript.size();
    let inscVarIntSz : Nat64 = if (inscSize < 253) { 1 } else if (inscSize < 65536) { 3 } else { 5 };
    // weight = NW*4 + segwit_overhead(2) + in0_witness(1+65+varInt+insc+34) + in1_witness(1+65)
    let witnessWeight : Nat64 = 2 + 1 + 65 + inscVarIntSz + Nat64.fromNat(inscSize) + 34 + 1 + 65;
    let vbytes : Nat64        = (178 * 4 + witnessWeight + 3) / 4;
    let fee    : Nat64        = vbytes * feeRate;
    let totalIn : Nat64       = commitUtxo.value + feeUtxo.value;
    let changeAmt : Nat64     = if (totalIn > dustAmt + fee) { totalIn - dustAmt - fee } else { 0 };
    let hasChange : Bool      = changeAmt >= dustAmt;
    let outCount : Nat        = if (hasChange) { 2 } else { 1 };

    let ctrlBuf = Buffer.Buffer<Nat8>(33);
    ctrlBuf.add(Nat8.fromNat(0xc0 + Nat8.toNat(parity)));
    appendArr(ctrlBuf, NUMS_X);
    let controlBlock = Buffer.toArray(ctrlBuf);

    let commitTxidArr = Blob.toArray(commitUtxo.outpoint.txid);
    let commitTxidLE  = Array.tabulate<Nat8>(32, func(i) { commitTxidArr[31 - i] });
    let feeTxidArr    = Blob.toArray(feeUtxo.outpoint.txid);
    let feeTxidLE     = Array.tabulate<Nat8>(32, func(i) { feeTxidArr[31 - i] });
    let seq : [Nat8]  = [0xfd, 0xff, 0xff, 0xff];
    let ver : [Nat8]  = [2, 0, 0, 0];
    let lt  : [Nat8]  = [0, 0, 0, 0];

    // Tx body with placeholder witnesses: in0=[03 00 00 00], in1=[01 00]
    let buf = Buffer.Buffer<Nat8>(2048 + inscriptionScript.size());
    appendArr(buf, ver);
    buf.add(0x00); buf.add(0x01);   // segwit
    appendArr(buf, varInt(2));      // 2 inputs
    appendArr(buf, commitTxidLE); appendArr(buf, u32LE(commitUtxo.outpoint.vout));
    buf.add(0x00); appendArr(buf, seq);
    appendArr(buf, feeTxidLE);    appendArr(buf, u32LE(feeUtxo.outpoint.vout));
    buf.add(0x00); appendArr(buf, seq);
    appendArr(buf, varInt(outCount));
    appendArr(buf, u64LE(dustAmt));
    appendArr(buf, varInt(dustP2trScript.size())); appendArr(buf, dustP2trScript);
    if (hasChange) {
      appendArr(buf, u64LE(changeAmt));
      appendArr(buf, varInt(feeP2trScript.size())); appendArr(buf, feeP2trScript);
    };
    // in0 placeholder: 3 items (script-path), all 0-len
    buf.add(0x03); buf.add(0x00); buf.add(0x00); buf.add(0x00);
    // in1 placeholder: 1 item (key-path), 0-len
    buf.add(0x01); buf.add(0x00);
    appendArr(buf, lt);
    let txBytes = Buffer.toArray(buf);

    // BIP-341 shared hash components for both inputs
    let prevBuf = Buffer.Buffer<Nat8>(72);
    appendArr(prevBuf, commitTxidLE); appendArr(prevBuf, u32LE(commitUtxo.outpoint.vout));
    appendArr(prevBuf, feeTxidLE);    appendArr(prevBuf, u32LE(feeUtxo.outpoint.vout));
    let shaPrevouts = sha256(Buffer.toArray(prevBuf));

    let amtBuf = Buffer.Buffer<Nat8>(16);
    appendArr(amtBuf, u64LE(commitUtxo.value));
    appendArr(amtBuf, u64LE(feeUtxo.value));
    let shaAmounts = sha256(Buffer.toArray(amtBuf));

    let spkBuf = Buffer.Buffer<Nat8>(80);
    appendArr(spkBuf, varInt(commitP2trScript.size())); appendArr(spkBuf, commitP2trScript);
    appendArr(spkBuf, varInt(feeP2trScript.size()));    appendArr(spkBuf, feeP2trScript);
    let shaScriptPubkeys = sha256(Buffer.toArray(spkBuf));

    let seqBuf = Buffer.Buffer<Nat8>(8);
    appendArr(seqBuf, [0xfd, 0xff, 0xff, 0xff]);
    appendArr(seqBuf, [0xfd, 0xff, 0xff, 0xff]);
    let shaSequences = sha256(Buffer.toArray(seqBuf));

    let outBuf = Buffer.Buffer<Nat8>(128);
    appendArr(outBuf, u64LE(dustAmt));
    appendArr(outBuf, varInt(dustP2trScript.size())); appendArr(outBuf, dustP2trScript);
    if (hasChange) {
      appendArr(outBuf, u64LE(changeAmt));
      appendArr(outBuf, varInt(feeP2trScript.size())); appendArr(outBuf, feeP2trScript);
    };
    let shaOutputs = sha256(Buffer.toArray(outBuf));

    // Sighash 0: script-path spend (commit UTXO, input_index=0)
    let leafHash = tapLeafHash(inscriptionScript);
    let msg0 = Buffer.Buffer<Nat8>(220);
    msg0.add(0x00); msg0.add(0x00);
    appendArr(msg0, [2, 0, 0, 0]); appendArr(msg0, [0, 0, 0, 0]);
    appendArr(msg0, shaPrevouts); appendArr(msg0, shaAmounts);
    appendArr(msg0, shaScriptPubkeys); appendArr(msg0, shaSequences);
    appendArr(msg0, shaOutputs);
    msg0.add(0x02);                          // spend_type: script-path, no annex
    appendArr(msg0, u32LE(0));               // input_index = 0
    appendArr(msg0, leafHash);               // tapleaf_hash
    msg0.add(0x00);                          // key_version = 0
    appendArr(msg0, [0xff, 0xff, 0xff, 0xff]); // codesep_pos
    let sighash0 = taggedHash("TapSighash", Buffer.toArray(msg0));

    // Sighash 1: key-path spend (fee UTXO, input_index=1)
    let msg1 = Buffer.Buffer<Nat8>(200);
    msg1.add(0x00); msg1.add(0x00);
    appendArr(msg1, [2, 0, 0, 0]); appendArr(msg1, [0, 0, 0, 0]);
    appendArr(msg1, shaPrevouts); appendArr(msg1, shaAmounts);
    appendArr(msg1, shaScriptPubkeys); appendArr(msg1, shaSequences);
    appendArr(msg1, shaOutputs);
    msg1.add(0x00);                          // spend_type: key-path, no annex
    appendArr(msg1, u32LE(1));               // input_index = 1
    let sighash1 = taggedHash("TapSighash", Buffer.toArray(msg1));

    // txid from non-witness serialisation
    let nw = Buffer.Buffer<Nat8>(256);
    appendArr(nw, ver);
    appendArr(nw, varInt(2));
    appendArr(nw, commitTxidLE); appendArr(nw, u32LE(commitUtxo.outpoint.vout));
    nw.add(0x00); appendArr(nw, seq);
    appendArr(nw, feeTxidLE); appendArr(nw, u32LE(feeUtxo.outpoint.vout));
    nw.add(0x00); appendArr(nw, seq);
    appendArr(nw, varInt(outCount));
    appendArr(nw, u64LE(dustAmt));
    appendArr(nw, varInt(dustP2trScript.size())); appendArr(nw, dustP2trScript);
    if (hasChange) {
      appendArr(nw, u64LE(changeAmt));
      appendArr(nw, varInt(feeP2trScript.size())); appendArr(nw, feeP2trScript);
    };
    appendArr(nw, lt);
    let txid = sha256d(Buffer.toArray(nw));

    { txBytes; sighash0; sighash1; txid; inscriptionScript; controlBlock; changeAmt }
  };

  /// Assemble a fully-signed reveal tx built by buildRevealTxWithFee.
  /// Input 0 gets a 3-item script-path witness; input 1 gets a 1-item key-path witness.
  /// Replaces the 10-byte tail: [03 00 00 00 01 00] (6B placeholders) + [locktime 4B].
  public func assembleRevealTxWithFee(
    txBytes           : [Nat8],
    sig0              : [Nat8],  // 64-byte Schnorr sig — inscription_reveal key
    sig1              : [Nat8],  // 64-byte Schnorr sig — rune_etch key
    inscriptionScript : [Nat8],
    controlBlock      : [Nat8],
  ) : [Nat8] {
    let n = txBytes.size();
    let prefixLen = n - 10;  // strip 6B placeholders + 4B locktime
    let buf = Buffer.Buffer<Nat8>(n + sig0.size() + inscriptionScript.size() + controlBlock.size() + 20);
    var i = 0;
    while (i < prefixLen) { buf.add(txBytes[i]); i += 1 };
    // Input 0: script-path witness (3 items)
    buf.add(0x03);
    buf.add(0x40); for (b in sig0.vals()) { buf.add(b) };
    appendArr(buf, varInt(inscriptionScript.size())); appendArr(buf, inscriptionScript);
    appendArr(buf, varInt(controlBlock.size()));      appendArr(buf, controlBlock);
    // Input 1: key-path witness (1 item)
    buf.add(0x01);
    buf.add(0x40); for (b in sig1.vals()) { buf.add(b) };
    // Re-append locktime
    i := n - 4;
    while (i < n) { buf.add(txBytes[i]); i += 1 };
    Buffer.toArray(buf)
  };

  public func assembleRevealSignedTx(
    txBytes           : [Nat8],
    signature         : [Nat8],   // 64-byte Schnorr sig from sign_with_schnorr
    inscriptionScript : [Nat8],
    controlBlock      : [Nat8],
  ) : [Nat8] {
    // Unsigned tx ends with: 0x03 0x00 0x00 0x00 [locktime 4B]
    // Strip last 8 bytes (placeholder witness + locktime) and rebuild
    let n = txBytes.size();
    let prefixLen = if (n >= 8) { n - 8 } else { 0 };
    let buf = Buffer.Buffer<Nat8>(n + signature.size() + inscriptionScript.size() + controlBlock.size() + 20);
    var i = 0;
    while (i < prefixLen) { buf.add(txBytes[i]); i += 1 };
    // 3-item witness
    buf.add(0x03);
    // Item 1: signature (64 bytes)
    buf.add(0x40); for (b in signature.vals()) { buf.add(b) };
    // Item 2: inscription script
    appendArr(buf, varInt(inscriptionScript.size()));
    appendArr(buf, inscriptionScript);
    // Item 3: control block
    appendArr(buf, varInt(controlBlock.size()));
    appendArr(buf, controlBlock);
    // Re-append locktime (last 4 bytes of original tx)
    i := txBytes.size() - 4;
    while (i < txBytes.size()) { buf.add(txBytes[i]); i += 1 };
    Buffer.toArray(buf)
  };

}

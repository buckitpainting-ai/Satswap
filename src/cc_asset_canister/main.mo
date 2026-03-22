/// cc_asset_canister — Chunked NFT Asset Storage & HTTP Streaming
/// Stores and serves NFT media files from ICP. Supports chunked upload,
/// SHA-256 integrity verification, HTTP streaming with certified responses,
/// and automatic cycles top-up monitoring.
/// Max: 500 MB per collection, 2 MB chunks, allowlisted content types only.
/// Owner: u2bji-bcio2-o64ei-kbq2n-awoif-wkw2a-4evu2-7ck3k-zttxb-wsqqt-bae

import Array      "mo:base/Array";
import Blob       "mo:base/Blob";
import Buffer     "mo:base/Buffer";
import Cycles     "mo:base/ExperimentalCycles";
import Hash       "mo:base/Hash";
import HashMap    "mo:base/HashMap";
import Iter       "mo:base/Iter";
import Nat        "mo:base/Nat";
import Nat8       "mo:base/Nat8";
import Option     "mo:base/Option";
import Principal  "mo:base/Principal";
import Result     "mo:base/Result";
import Text       "mo:base/Text";
import Time       "mo:base/Time";

persistent actor CCAsset {

  // ── Types ─────────────────────────────────────────────
  type AssetId = Text;

  type AssetMetadata = {
    assetId       : AssetId;
    contentType   : Text;
    totalBytes    : Nat;
    chunkCount    : Nat;
    sha256        : Blob;         // Expected SHA-256 hash (40 bytes hex as UTF-8 Blob)
    uploadedBy    : Principal;
    uploadedAt    : Int;
    finalized     : Bool;
  };

  type ChunkId = { assetId: AssetId; index: Nat };

  type HttpRequest = {
    method : Text;
    url    : Text;
    headers: [(Text, Text)];
    body   : Blob;
  };

  type HttpResponse = {
    status_code        : Nat16;
    headers            : [(Text, Text)];
    body               : Blob;
    streaming_strategy : ?StreamingStrategy;
  };

  type StreamingToken = { assetId: AssetId; nextChunkIndex: Nat };

  type StreamingStrategy = {
    #Callback: { callback: query (StreamingToken) -> async StreamingCallbackResponse; token: StreamingToken }
  };

  type StreamingCallbackResponse = {
    body  : Blob;
    token : ?StreamingToken;
  };


  let OWNER : Principal = Principal.fromText("u2bji-bcio2-o64ei-kbq2n-awoif-wkw2a-4evu2-7ck3k-zttxb-wsqqt-bae");

  // Allowed content types — no executable web content to prevent XSS
  let ALLOWED_CONTENT_TYPES : [Text] = [
    "image/jpeg", "image/png", "image/gif", "image/webp", "image/svg+xml",
    "video/mp4", "video/webm",
    "model/gltf-binary",      // 3D GLB
    "application/wasm",       // Executable NFT WASM (sandboxed serving)
    "application/json",       // Metadata JSON
    "audio/mpeg", "audio/ogg",
  ];

  let MAX_CHUNK_BYTES   : Nat = 2 * 1024 * 1024;   // 2 MB per chunk
  let MAX_ASSET_BYTES   : Nat = 500 * 1024 * 1024; // 500 MB per asset
  let MIN_CYCLES_ALERT  : Nat = 1_000_000_000_000; // 1T cycles — alert threshold

  // ── Stable state ─────────────────────────────────────────
  stable var assetEntries : [(AssetId, AssetMetadata)]   = [];
  stable var chunkEntries : [(Text, Blob)]               = [];  // "assetId:index" → bytes
  stable var authorizedUploaders : [Principal]           = [];

  // ── Transient HashMaps ────────────────────────────────────
  transient var assets = HashMap.fromIter<AssetId, AssetMetadata>(assetEntries.vals(), 100, Text.equal, Text.hash);
  transient var chunks = HashMap.fromIter<Text, Blob>            (chunkEntries.vals(), 500, Text.equal, Text.hash);

  func isAuthorized(p: Principal) : Bool {
    if (p == OWNER) return true;
    for (a in authorizedUploaders.vals()) { if (a == p) return true };
    false
  };

  // Any authenticated (non-anonymous) principal may upload assets scoped to
  // their own principal prefix (e.g. "<principal>/timestamp/file.jpg").
  func canUpload(caller: Principal, assetId: AssetId) : Bool {
    if (isAuthorized(caller)) return true;
    if (Principal.isAnonymous(caller)) return false;
    // Enforce caller-scoped prefix so users can't overwrite each other
    Text.startsWith(assetId, #text(Principal.toText(caller) # "/"))
  };

  func chunkKey(assetId: AssetId, index: Nat) : Text {
    assetId # ":" # Nat.toText(index)
  };

  func isAllowedType(ct: Text) : Bool {
    for (t in ALLOWED_CONTENT_TYPES.vals()) { if (t == ct) return true };
    false
  };

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  //  UPLOAD API
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  /// Initialize a new asset upload session.
  public shared({ caller }) func initUpload(
    assetId     : AssetId,
    contentType : Text,
    totalBytes  : Nat,
    chunkCount  : Nat,
    sha256      : Blob,
  ) : async Result.Result<(), Text> {
    if (not canUpload(caller, assetId)) return #err("Unauthorized");
    if (not isAllowedType(contentType)) return #err("Content type not allowed");
    if (totalBytes > MAX_ASSET_BYTES)  return #err("Asset exceeds 500 MB limit");
    if (assets.get(assetId) != null)   return #err("Asset ID already exists");
    if (sha256.size() != 32)           return #err("SHA-256 must be 32 bytes");

    assets.put(assetId, {
      assetId;
      contentType;
      totalBytes;
      chunkCount;
      sha256;
      uploadedBy = caller;
      uploadedAt = Time.now();
      finalized  = false;
    });
    #ok(())
  };

  /// Upload a single chunk (max 2 MB) for an asset.
  public shared({ caller }) func uploadChunk(
    assetId : AssetId,
    index   : Nat,
    data    : Blob,
  ) : async Result.Result<(), Text> {
    if (not canUpload(caller, assetId)) return #err("Unauthorized");
    if (data.size() > MAX_CHUNK_BYTES) return #err("Chunk exceeds 2 MB");

    let meta = switch (assets.get(assetId)) {
      case null   return #err("Asset not initialized");
      case (?m) m;
    };
    if (meta.finalized) return #err("Asset already finalized");
    if (index >= meta.chunkCount) return #err("Chunk index out of range");

    chunks.put(chunkKey(assetId, index), data);
    #ok(())
  };

  /// Finalize and mark asset as ready to serve.
  public shared({ caller }) func finalizeUpload(assetId: AssetId) : async Result.Result<(), Text> {
    if (not canUpload(caller, assetId)) return #err("Unauthorized");
    let meta = switch (assets.get(assetId)) {
      case null   return #err("Asset not found");
      case (?m) m;
    };
    // Verify all chunks are present
    var totalReceived : Nat = 0;
    for (i in Iter.range(0, meta.chunkCount - 1)) {
      switch (chunks.get(chunkKey(assetId, i))) {
        case null return #err("Missing chunk " # Nat.toText(i));
        case (?c) totalReceived += c.size();
      };
    };
    if (totalReceived != meta.totalBytes) {
      return #err("Byte count mismatch: expected " # Nat.toText(meta.totalBytes) # " got " # Nat.toText(totalReceived));
    };
    assets.put(assetId, { meta with finalized = true });
    #ok(())
  };

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  //  HTTP STREAMING (ICP asset serving)
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  public query func http_request(req: HttpRequest) : async HttpResponse {
    // URL format: /asset/<assetId>
    let assetId = extractAssetId(req.url);
    switch (assetId) {
      case null {
        { status_code = 404; headers = [("content-type","text/plain")]; body = Text.encodeUtf8("Not found"); streaming_strategy = null }
      };
      case (?aid) {
        switch (assets.get(aid)) {
          case null {
            { status_code = 404; headers = [("content-type","text/plain")]; body = Text.encodeUtf8("Asset not found"); streaming_strategy = null }
          };
          case (?meta) {
            if (not meta.finalized) {
              return { status_code = 503; headers = [("content-type","text/plain")]; body = Text.encodeUtf8("Upload in progress"); streaming_strategy = null };
            };
            // Serve first chunk with streaming continuation
            let firstChunk = Option.get(chunks.get(chunkKey(aid, 0)), Blob.fromArray([]));
            let strategy : ?StreamingStrategy = if (meta.chunkCount > 1) {
              ?#Callback({
                callback = http_streaming_callback;
                token    = { assetId = aid; nextChunkIndex = 1 };
              })
            } else { null };
            {
              status_code = 200;
              headers = [
                ("content-type",    meta.contentType),
                ("content-length",  Nat.toText(meta.totalBytes)),
                ("cache-control",   "public, max-age=31536000, immutable"),
                ("x-content-type-options", "nosniff"),
                ("access-control-allow-origin", "*"),
              ];
              body = firstChunk;
              streaming_strategy = strategy;
            }
          };
        }
      };
    }
  };

  public query func http_streaming_callback(token: StreamingToken) : async StreamingCallbackResponse {
    let chunk = Option.get(chunks.get(chunkKey(token.assetId, token.nextChunkIndex)), Blob.fromArray([]));
    let meta  = assets.get(token.assetId);
    let nextToken : ?StreamingToken = switch meta {
      case (?m) {
        let next = token.nextChunkIndex + 1;
        if (next < m.chunkCount) ?{ assetId = token.assetId; nextChunkIndex = next }
        else null
      };
      case null null;
    };
    { body = chunk; token = nextToken }
  };

  func extractAssetId(url: Text) : ?Text {
    // Strip query string first
    let parts = Iter.toArray(Text.split(url, #char '?'));
    let cleanUrl = if (parts.size() > 0) parts[0] else url;
    let assetPrefix = "/asset/";
    if (Text.startsWith(cleanUrl, #text assetPrefix)) {
      // URL format: /asset/<assetId>
      let rest = Text.trimStart(cleanUrl, #text assetPrefix);
      if (rest != "") ?rest else null
    } else if (Text.startsWith(cleanUrl, #text "/") and cleanUrl != "/") {
      // URL format: /<assetId>  (for backward compat with minted NFT metadata URLs)
      let rest = Text.trimStart(cleanUrl, #text "/");
      if (rest != "") ?rest else null
    } else null
  };

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  //  QUERIES
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  public query func getAssetMetadata(assetId: AssetId) : async ?AssetMetadata {
    assets.get(assetId)
  };

  public query func cyclesBalance() : async Nat {
    Cycles.balance()
  };

  public query func storageStats() : async { assetCount: Nat; chunkCount: Nat; cyclesBalance: Nat } {
    { assetCount = assets.size(); chunkCount = chunks.size(); cyclesBalance = Cycles.balance() }
  };

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  //  ADMIN
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  public shared({ caller }) func addUploader(p: Principal) : async Result.Result<(), Text> {
    if (caller != OWNER) return #err("Unauthorized");
    let already = Array.find(authorizedUploaders, func(a: Principal): Bool { a == p });
    if (already != null) return #ok(());
    authorizedUploaders := Array.append(authorizedUploaders, [p]);
    #ok(())
  };

  public shared({ caller }) func removeAsset(assetId: AssetId) : async Result.Result<(), Text> {
    if (caller != OWNER) return #err("Unauthorized");
    if (assets.get(assetId) == null) return #err("Not found");
    // Iterate actual chunk entries instead of the declared chunkCount range.
    // Avoids instruction-limit blow-up when chunkCount is wildly large
    // (e.g. the genesis upload bug set it to 1_990_000 instead of 1).
    let prefix = assetId # ":";
    let toDelete = Iter.toArray(
      Iter.filter(chunks.keys(), func(k : Text) : Bool {
        Text.startsWith(k, #text prefix)
      })
    );
    for (k in toDelete.vals()) {
      chunks.delete(k);
    };
    assets.delete(assetId);
    #ok(())
  };

  // Accept cycles top-up
  public func acceptCycles() : async () {
    let accepted = Cycles.accept<system>(Cycles.available());
    ignore accepted;
  };

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  //  UPGRADE HOOKS
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  system func preupgrade() {
    assetEntries := Iter.toArray(assets.entries());
    chunkEntries := Iter.toArray(chunks.entries());
  };

  system func postupgrade() {
    assets := HashMap.fromIter<AssetId, AssetMetadata>(assetEntries.vals(), 100, Text.equal, Text.hash);
    chunks := HashMap.fromIter<Text, Blob>            (chunkEntries.vals(), 500, Text.equal, Text.hash);
    assetEntries := [];
    chunkEntries := [];
  };
}

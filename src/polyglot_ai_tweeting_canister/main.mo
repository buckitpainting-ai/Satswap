// ============================================================================
// POLYGLOT AI TWEETING — MAIN CANISTER
// Central actor orchestrating: character selection → payment → content
// moderation → D-ID animation (via ElevenLabs TTS) → Twitter posting.
//
// All stable state lives here. Module files (Characters, Jobs, Payments,
// VideoGen, TwitterApi) provide types and pure helpers.
// ============================================================================

import Array       "mo:base/Array";
import Blob        "mo:base/Blob";
import Buffer      "mo:base/Buffer";
import Cycles      "mo:base/ExperimentalCycles";
import Error       "mo:base/Error";
import Float       "mo:base/Float";
import HashMap     "mo:base/HashMap";
import Int         "mo:base/Int";
import Iter        "mo:base/Iter";
import Nat         "mo:base/Nat";
import Nat8        "mo:base/Nat8";
import Nat64       "mo:base/Nat64";
import Option      "mo:base/Option";
import Principal   "mo:base/Principal";
import Result      "mo:base/Result";
import Text        "mo:base/Text";
import Time        "mo:base/Time";

import Chars       "Characters";
import Jobs        "Jobs";
import Pay         "Payments";
import VG          "VideoGen";
import TW          "TwitterApi";

persistent actor PolyglotAITweeting {

    // =========================================================================
    // ── ICP MANAGEMENT CANISTER (HTTP Outcalls) ───────────────────────────────
    // =========================================================================

    private let ic : actor {
        http_request : VG.HttpRequestArgs -> async VG.HttpResponsePayload;
    } = actor "aaaaa-aa";

    // =========================================================================
    // ── STABLE STATE ──────────────────────────────────────────────────────────
    // =========================================================================

    // Admin principal (set at deploy time, updateable by current admin)
    private stable var adminPrincipal : Text = "u2bji-bcio2-o64ei-kbq2n-awoif-wkw2a-4evu2-7ck3k-zttxb-wsqqt-bae";

    // Own canister principal text (used to build deposit account info for the frontend)
    private stable var canisterPrincipalText : Text = "zf6un-jyaaa-aaaal-qv5mq-cai";

    // API Keys (set by admin after deploy — never hardcoded in source)
    private stable var didApiKey         : Text = "";   // D-ID API key (Basic auth: base64(email:api_key))
    private stable var didApiBase        : Text = "https://api.d-id.com";
    private stable var elevenLabsApiKey  : Text = "";   // ElevenLabs xi-api-key header value
    private stable var openAiModerationKey : Text = ""; // OpenAI API key for moderation endpoint
    private stable var twitterServiceBearerToken : Text = "";  // Service account OAuth2 bearer
    private stable var twitterServiceUsername    : Text = "PolyglotAITweet"; // The service X handle
    // OAuth redirect config (for user-account PKCE flow)
    private stable var twitterClientId     : Text = "";
    private stable var twitterCallbackUrl  : Text = "";

    // Character registry
    private stable var characterList : [Chars.Character] = [];
    private stable var charInitDone  : Bool = false;

    // User avatar blobs (for custom character upload-from-device flow)
    // Stored as (avatarId, (imageBlob, contentType))
    private stable var userAvatarEntries : [(Text, (Blob, Text))] = [];
    private transient var userAvatarStore = HashMap.fromIter<Text, (Blob, Text)>(
        userAvatarEntries.vals(), 50, Text.equal, Text.hash
    );

    // Job storage
    private stable var jobEntries   : [(Text, Jobs.Job)] = [];
    private transient var jobs = HashMap.fromIter<Text, Jobs.Job>(
        jobEntries.vals(), 100, Text.equal, Text.hash
    );

    // Payment records
    private stable var paymentEntries : [(Text, Pay.PaymentRecord)] = [];
    private transient var payments = HashMap.fromIter<Text, Pay.PaymentRecord>(
        paymentEntries.vals(), 100, Text.equal, Text.hash
    );

    // User Twitter OAuth tokens (user principal → access token)
    private stable var userTwitterTokenEntries : [(Text, Text)] = [];
    private transient var userTwitterTokens = HashMap.fromIter<Text, Text>(
        userTwitterTokenEntries.vals(), 50, Text.equal, Text.hash
    );

    // Exchange rates: token symbol → ckUSDC micro-units per 1 token
    // Defaults: ICP=$5, ckBTC=$65000, ckETH=$3000, ckSOL=$150
    private stable var rateEntries : [(Text, Nat)] = [
        ("ckUSDC", 1_000_000),
        ("ckBTC",  65_000_000_000),  // $65000 * 1e6
        ("ICP",    5_000_000),       // $5 * 1e6
        ("ckSOL",  150_000_000),     // $150 * 1e6
        ("ckETH",  3_000_000_000),   // $3000 * 1e6
    ];
    private transient var rates = HashMap.fromIter<Text, Nat>(
        rateEntries.vals(), 10, Text.equal, Text.hash
    );

    // Job ID counter
    private stable var jobCounter : Nat = 0;

    // Moderation: allow/block list (admin-managed)
    private stable var blockedTerms : [Text] = [];

    // Timer state for background processing
    private stable var lastTimerFired : Int = 0;

    // User credits: principal text → credit balance
    private stable var userCreditEntries : [(Text, Nat)] = [];
    private transient var userCredits = HashMap.fromIter<Text, Nat>(
        userCreditEntries.vals(), 100, Text.equal, Text.hash
    );

    // Credit packs: (packId, credits, usdCents)
    // Admin-configurable via setCreditPacks
    private stable var creditPackEntries : [(Text, Nat, Nat)] = [
        ("starter", 5,  500),   // $5.00
        ("popular", 15, 1200),  // $12.00 — 20% off
        ("pro",     50, 3500),  // $35.00 — 30% off
    ];

    // =========================================================================
    // ── SYSTEM HOOKS ──────────────────────────────────────────────────────────
    // =========================================================================

    system func preupgrade() {
        jobEntries              := Iter.toArray(jobs.entries());
        paymentEntries          := Iter.toArray(payments.entries());
        userTwitterTokenEntries := Iter.toArray(userTwitterTokens.entries());
        rateEntries             := Iter.toArray(rates.entries());
        userAvatarEntries       := Iter.toArray(userAvatarStore.entries());
        userCreditEntries       := Iter.toArray(userCredits.entries());
    };

    system func postupgrade() {
        jobs              := HashMap.fromIter<Text, Jobs.Job>(jobEntries.vals(), 100, Text.equal, Text.hash);
        payments          := HashMap.fromIter<Text, Pay.PaymentRecord>(paymentEntries.vals(), 100, Text.equal, Text.hash);
        userTwitterTokens := HashMap.fromIter<Text, Text>(userTwitterTokenEntries.vals(), 50, Text.equal, Text.hash);
        rates             := HashMap.fromIter<Text, Nat>(rateEntries.vals(), 10, Text.equal, Text.hash);
        userAvatarStore   := HashMap.fromIter<Text, (Blob, Text)>(userAvatarEntries.vals(), 20, Text.equal, Text.hash);
        userCredits       := HashMap.fromIter<Text, Nat>(userCreditEntries.vals(), 100, Text.equal, Text.hash);
        if (not charInitDone) {
            characterList := Chars.seedCharacters(Time.now());
            charInitDone  := true;
        };
    };

    // Timer: fires every 15 seconds to process queued jobs
    system func timer(setGlobalTimer : Nat64 -> ()) : async () {
        lastTimerFired := Time.now();
        await _processQueuedJobs();
        setGlobalTimer(Nat64.fromIntWrap(Time.now() + 15_000_000_000)); // 15s
    };

    // =========================================================================
    // ── HTTP TRANSFORM (required for deterministic HTTP outcalls) ─────────────
    // =========================================================================

    public query func transform_response(raw : VG.TransformRawResponse) : async VG.HttpResponsePayload {
        {
            status  = raw.status;
            headers = [];           // Strip all headers — only body matters
            body    = raw.body;
        }
    };

    // =========================================================================
    // ── INIT (first run) ──────────────────────────────────────────────────────
    // =========================================================================

    private func _ensureInit() {
        if (not charInitDone) {
            characterList := Chars.seedCharacters(Time.now());
            charInitDone  := true;
        };
    };

    // =========================================================================
    // ── PUBLIC QUERIES ────────────────────────────────────────────────────────
    // =========================================================================

    public query func getCharacters() : async [Chars.Character] {
        _ensureInit();
        Array.filter<Chars.Character>(characterList, func(c) { c.isActive })
    };

    public query func getCharacter(id : Text) : async ?Chars.Character {
        _ensureInit();
        Array.find<Chars.Character>(characterList, func(c) { c.id == id })
    };

    public query func getSupportedLanguages() : async [(Text, Text)] {
        Jobs.supportedLanguages()
    };

    public query func getJob(jobId : Text) : async ?Jobs.JobSummary {
        switch (jobs.get(jobId)) {
            case null     { null };
            case (?job)   { ?Jobs.toSummary(job) };
        }
    };

    public shared query(msg) func getJobFull(jobId : Text) : async ?Jobs.Job {
        let caller = msg.caller;
        switch (jobs.get(jobId)) {
            case null   { null };
            case (?job) {
                // Only the job owner or admin can see the full job
                if (job.userPrincipal == Principal.toText(caller) or
                    Principal.toText(caller) == adminPrincipal) {
                    ?job
                } else { null }
            };
        }
    };

    public shared query(msg) func getMyJobs() : async [Jobs.JobSummary] {
        let caller = msg.caller;
        let userText = Principal.toText(caller);
        let buf = Buffer.Buffer<Jobs.JobSummary>(10);
        for (job in jobs.vals()) {
            if (job.userPrincipal == userText) {
                buf.add(Jobs.toSummary(job));
            };
        };
        Buffer.toArray(buf)
    };

    // Get fee estimate for a character + token combination
    public query func getFeeEstimate(
        characterId        : Text,
        paymentToken       : Jobs.SupportedToken,
        userAccountPosting : Bool,
    ) : async ?{ feeAmount : Nat; tokenSymbol : Text; usdEquivalent : Text } {
        _ensureInit();
        switch (Array.find<Chars.Character>(characterList, func(c) { c.id == characterId })) {
            case null { null };
            case (?char) {
                let feeUsdc = Chars.tierFeeUSDC(char.pricingTier, userAccountPosting);
                let tokenSym = Pay.tokenSymbol(paymentToken);
                let rate = switch (rates.get(tokenSym)) {
                    case null  { 1_000_000 };
                    case (?r)  { r };
                };
                let feeInToken = Pay.convertFee(feeUsdc, paymentToken, rate);
                let usdCents = feeUsdc / 10_000;
                let usdDisplay = Nat.toText(usdCents / 100) # "." #
                    (if (usdCents % 100 < 10) "0" else "") # Nat.toText(usdCents % 100);
                ?{ feeAmount = feeInToken; tokenSymbol = tokenSym; usdEquivalent = usdDisplay }
            };
        }
    };

    // Health check / canister info
    public query func getInfo() : async {
        version      : Text;
        totalJobs    : Nat;
        totalChars   : Nat;
        serviceHandle: Text;
    } {
        {
            version       = "1.0.0";
            totalJobs     = jobs.size();
            totalChars    = characterList.size();
            serviceHandle = twitterServiceUsername;
        }
    };

    // =========================================================================
    // ── JOB CREATION ─────────────────────────────────────────────────────────
    // =========================================================================

    // Public entry point: create a new video tweet job.
    //
    // Prerequisites:
    //   • User has called icrc2_approve on the token ledger to allow this
    //     canister to pull `feeAmount` tokens.
    //   • The fee amount can be obtained via getFeeEstimate().
    //
    // Flow: moderation pre-check → pull payment → queue job → return jobId
    public shared(msg) func createJob(
        characterId    : Text,
        messageText    : Text,
        languageCode   : Text,
        postingMode    : Jobs.PostingMode,
        paymentToken   : Jobs.SupportedToken,
        userAvatarUrl  : ?Text,           // Only for user-uploaded characters
    ) : async Result.Result<Text, Text> {
        let caller = msg.caller;
        _ensureInit();

        // ── 1. Validate inputs ────────────────────────────────────────────────
        if (messageText.size() == 0)   { return #err("Message cannot be empty") };
        if (messageText.size() > 280)  { return #err("Message exceeds 280 characters") };
        if (languageCode.size() == 0)  { return #err("Language code required") };

        // ── 2. Validate character ──────────────────────────────────────────────
        let charOpt = Array.find<Chars.Character>(characterList, func(c) {
            c.id == characterId and c.isActive
        });
        let char = switch charOpt {
            case null    { return #err("Character not found: " # characterId) };
            case (?c)    { c };
        };

        // User-uploaded characters require a user-provided avatar URL
        if (char.isUserUploaded) {
            switch userAvatarUrl {
                case null { return #err("User avatar URL required for user-uploaded character") };
                case _    { };
            };
        };

        // User-account posting requires a stored access token
        switch postingMode {
            case (#UserAccount(_)) {
                let userText = Principal.toText(caller);
                switch (userTwitterTokens.get(userText)) {
                    case null { return #err("Please connect your Twitter account first via /auth/twitter") };
                    case _    { };
                };
            };
            case _ { };
        };

        // ── 3. Quick local content check (before spending cycles on moderation) ─
        let localCheck = _localModerationCheck(messageText);
        if (not localCheck.ok) {
            return #err("Content policy violation: " # localCheck.reason);
        };

        // ── 4. Calculate fee and pull payment ─────────────────────────────────
        let userAccountPosting = switch postingMode { case (#UserAccount(_)) true; case _ false };
        let feeUsdc = Chars.tierFeeUSDC(char.pricingTier, userAccountPosting);
        let tokenSym = Pay.tokenSymbol(paymentToken);
        let rate = switch (rates.get(tokenSym)) { case null 1_000_000; case (?r) r };
        let feeInToken = Pay.convertFee(feeUsdc, paymentToken, rate);

        // Pull payment via ICRC-2 transfer_from
        let now = Time.now();
        jobCounter += 1;
        let jobId = Jobs.makeJobId(now, jobCounter);

        let payResult = await _pullPayment(caller, paymentToken, feeInToken, jobId);
        switch payResult {
            case (#err(e)) { return #err("Payment failed: " # e) };
            case (#ok(_))  { };
        };

        // ── 5. Create the job ─────────────────────────────────────────────────
        let resolvedToken = switch postingMode {
            case (#UserAccount(tok)) tok;
            case (#ServiceAccount)   "";
        };

        let job : Jobs.Job = {
            id               = jobId;
            userPrincipal    = Principal.toText(caller);
            characterId      = characterId;
            messageText      = messageText;
            languageCode     = languageCode;
            postingMode      = postingMode;
            paymentToken     = paymentToken;
            feeAmountBase    = feeInToken;
            status           = #Queued;
            failureReason    = null;
            audioUrl         = null;
            didTaskId        = null;
            videoUrl         = null;
            tweetId          = null;
            tweetUrl         = null;
            mediaId          = null;
            createdAt        = now;
            updatedAt        = now;
            postedAt         = null;
            userTwitterToken = if (resolvedToken == "") null else ?resolvedToken;
            userAvatarUrl    = userAvatarUrl;
        };

        jobs.put(jobId, job);
        #ok(jobId)
    };

    // =========================================================================
    // ── PIPELINE STEPS (called by timer or admin) ─────────────────────────────
    // =========================================================================

    // Step 1: Run content moderation then submit to D-ID
    // Transitions: Queued → Moderating → SubmittedToDID
    public func processJob(jobId : Text) : async Result.Result<Text, Text> {
        let job = switch (jobs.get(jobId)) {
            case null   { return #err("Job not found") };
            case (?j)   { j };
        };

        if (job.status != #Queued) {
            return #err("Job is not in Queued state: " # Jobs.statusLabel(job.status));
        };

        // Update to Moderating
        _updateJobStatus(jobId, #Moderating, null);

        // ── AI content moderation ─────────────────────────────────────────────
        let modResult = await _moderateContent(job.messageText);
        if (not modResult) {
            _updateJobStatus(jobId, #ModerationFailed, ?"Message did not pass content moderation");
            await _issueRefund(jobId);
            return #err("Content moderation failed");
        };

        // ── Submit to D-ID (using text+voice mode — simpler, no separate TTS call) ─
        _updateJobStatus(jobId, #GeneratingAudio, null);

        let char = switch (Array.find<Chars.Character>(characterList, func(c) { c.id == job.characterId })) {
            case null   { 
                _updateJobStatus(jobId, #Failed, ?"Character not found");
                await _issueRefund(jobId);
                return #err("Character not found");
            };
            case (?c)   { c };
        };

        let voiceId   = Chars.resolveVoiceId(char, job.languageCode);
        let avatarUrl = switch (job.userAvatarUrl) { case null char.avatarImageUrl; case (?u) u };
        let reqBody   = VG.buildDIDTalkBodyWithText(avatarUrl, job.messageText, voiceId, job.languageCode);

        let submitResult = await _submitToDID(reqBody);
        switch submitResult {
            case (#Err(e)) {
                _updateJobStatus(jobId, #Failed, ?("D-ID submit failed: " # e));
                await _issueRefund(jobId);
                return #err("D-ID submission failed: " # e);
            };
            case (#Ok(taskId)) {
                _updateJobStatusWithDIDTask(jobId, #SubmittedToDID, taskId);
                return #ok("Submitted to D-ID, task_id: " # taskId);
            };
        };
    };

    // Step 2: Poll D-ID for video completion
    // Transitions: SubmittedToDID → VideoReady (or Failed)
    public func pollJobVideo(jobId : Text) : async Result.Result<Text, Text> {
        let job = switch (jobs.get(jobId)) {
            case null   { return #err("Job not found") };
            case (?j)   { j };
        };

        if (job.status != #SubmittedToDID) {
            return #err("Job not in SubmittedToDID state");
        };

        let taskId = switch (job.didTaskId) {
            case null   { return #err("No D-ID task_id stored") };
            case (?t)   { t };
        };

        let pollResult = await _pollDID(taskId);
        switch pollResult {
            case (#Pending) {
                return #ok("Still processing");
            };
            case (#Failed(e)) {
                _updateJobStatus(jobId, #Failed, ?("D-ID processing failed: " # e));
                await _issueRefund(jobId);
                return #err("D-ID failed: " # e);
            };
            case (#Done(videoUrl)) {
                _updateJobWithVideoUrl(jobId, videoUrl);
                // Immediately try to post
                return await _postJobToTwitter(jobId, videoUrl);
            };
        };
    };

    // Step 3: Post job to Twitter (called internally after video is ready)
    private func _postJobToTwitter(jobId : Text, videoUrl : Text) : async Result.Result<Text, Text> {
        let job = switch (jobs.get(jobId)) {
            case null   { return #err("Job not found") };
            case (?j)   { j };
        };

        _updateJobStatus(jobId, #PostingToTwitter, null);

        // Download video bytes from D-ID CDN
        let videoBytes = await _downloadVideo(videoUrl);
        switch videoBytes {
            case (#err(e)) {
                _updateJobStatus(jobId, #Failed, ?("Video download failed: " # e));
                await _issueRefund(jobId);
                return #err(e);
            };
            case (#ok(bytes)) {
                // Determine which token to use for Twitter OAuth
                let bearerToken = switch (job.postingMode) {
                    case (#ServiceAccount)         { twitterServiceBearerToken };
                    case (#UserAccount(_)) {
                        switch (userTwitterTokens.get(job.userPrincipal)) {
                            case null  { twitterServiceBearerToken }; // fallback
                            case (?t)  { t };
                        }
                    };
                };

                // Upload video to Twitter
                let mediaResult = await _uploadVideoToTwitter(bytes, bearerToken);
                switch mediaResult {
                    case (#Err(e)) {
                        _updateJobStatus(jobId, #Failed, ?("Twitter upload failed: " # e));
                        await _issueRefund(jobId);
                        return #err(e);
                    };
                    case (#Ok(mediaId)) {
                        // Post the tweet
                        let caption = TW.buildCaption(job.messageText, job.languageCode);
                        let username = switch (job.postingMode) {
                            case (#ServiceAccount)   { twitterServiceUsername };
                            case (#UserAccount(_)) {
                                // Extract from stored token record (simplified: use service handle)
                                twitterServiceUsername
                            };
                        };
                        let tweetResult = await _postTweet(caption, mediaId, bearerToken, username);
                        switch tweetResult {
                            case (#Err(e)) {
                                _updateJobStatus(jobId, #Failed, ?("Tweet post failed: " # e));
                                await _issueRefund(jobId);
                                return #err(e);
                            };
                            case (#Ok({ tweetId; tweetUrl })) {
                                _finalizeJob(jobId, mediaId, tweetId, tweetUrl);
                                return #ok(tweetUrl);
                            };
                        };
                    };
                };
            };
        };
    };

    // =========================================================================
    // ── BACKGROUND JOB PROCESSOR ─────────────────────────────────────────────
    // =========================================================================

    private func _processQueuedJobs() : async () {
        // Process up to 3 jobs per timer tick to avoid exhausting cycles
        var processed : Nat = 0;
        for (job in jobs.vals()) {
            if (processed < 3) {
                if (job.status == #Queued) {
                    ignore await processJob(job.id);
                    processed += 1;
                } else if (job.status == #SubmittedToDID) {
                    ignore await pollJobVideo(job.id);
                    processed += 1;
                };
            };
        };
    };

    // =========================================================================
    // ── HTTP OUTCALL: CONTENT MODERATION (OpenAI) ────────────────────────────
    // =========================================================================

    private func _moderateContent(text : Text) : async Bool {
        // Fast local check first
        let local = _localModerationCheck(text);
        if (not local.ok) return false;

        // If no OpenAI key configured, skip external check
        if (openAiModerationKey == "") return true;

        let body = "{\"input\":\"" # VG.escapeJson(text) # "\"}";
        let bodyBytes = Blob.toArray(Text.encodeUtf8(body));

        let req : VG.HttpRequestArgs = {
            url               = "https://api.openai.com/v1/moderations";
            max_response_bytes = ?2048;
            headers = [
                { name = "Content-Type";  value = "application/json" },
                { name = "Authorization"; value = "Bearer " # openAiModerationKey },
            ];
            body    = ?bodyBytes;
            method  = #post;
            transform = ?{ function = transform_response; context = Blob.fromArray([]) };
        };

        try {
            Cycles.add(VG.HTTP_OUTCALL_CYCLES);
            let resp = await ic.http_request(req);
            let bodyText = switch (Text.decodeUtf8(Blob.fromArray(resp.body))) {
                case null  { return true }; // can't decode → be permissive
                case (?t)  { t };
            };
            // OpenAI moderation response: { "results": [{ "flagged": false, ... }] }
            // Simple check: if "\"flagged\":true" appears, block
            not Text.contains(bodyText, #text "\"flagged\":true")
        } catch (_) {
            true // On error, be permissive
        }
    };

    private func _localModerationCheck(text : Text) : { ok : Bool; reason : Text } {
        let lower = Text.toLowercase(text);
        for (term in blockedTerms.vals()) {
            if (Text.contains(lower, #text term)) {
                return { ok = false; reason = "Blocked term detected" };
            };
        };
        { ok = true; reason = "" }
    };

    // =========================================================================
    // ── HTTP OUTCALL: D-ID ───────────────────────────────────────────────────
    // =========================================================================

    private func _submitToDID(requestBody : Text) : async VG.DIDSubmitResult {
        if (didApiKey == "") return #Err("D-ID API key not configured");

        let bodyBytes = Blob.toArray(Text.encodeUtf8(requestBody));
        let req : VG.HttpRequestArgs = {
            url               = didApiBase # "/talks";
            max_response_bytes = ?4096;
            headers = [
                { name = "Content-Type";  value = "application/json" },
                { name = "Authorization"; value = "Basic " # didApiKey },
                { name = "accept";        value = "application/json" },
            ];
            body    = ?bodyBytes;
            method  = #post;
            transform = ?{ function = transform_response; context = Blob.fromArray([]) };
        };

        try {
            Cycles.add(VG.HTTP_OUTCALL_CYCLES);
            let resp = await ic.http_request(req);
            let bodyText = switch (Text.decodeUtf8(Blob.fromArray(resp.body))) {
                case null  { return #Err("Could not decode D-ID response") };
                case (?t)  { t };
            };
            VG.parseDIDSubmitResponse(bodyText)
        } catch (e) {
            #Err("D-ID HTTP error: " # Error.message(e))
        }
    };

    private func _pollDID(taskId : Text) : async VG.DIDPollResult {
        if (didApiKey == "") return #Failed("D-ID API key not configured");

        let url = VG.buildDIDPollUrl(didApiBase, taskId);
        let req : VG.HttpRequestArgs = {
            url               = url;
            max_response_bytes = ?8192;
            headers = [
                { name = "Authorization"; value = "Basic " # didApiKey },
                { name = "accept";        value = "application/json" },
            ];
            body    = null;
            method  = #get;
            transform = ?{ function = transform_response; context = Blob.fromArray([]) };
        };

        try {
            Cycles.add(VG.POLL_OUTCALL_CYCLES);
            let resp = await ic.http_request(req);
            let bodyText = switch (Text.decodeUtf8(Blob.fromArray(resp.body))) {
                case null  { return #Failed("Could not decode D-ID poll response") };
                case (?t)  { t };
            };
            VG.parseDIDPollResponse(bodyText)
        } catch (e) {
            #Failed("D-ID poll HTTP error: " # Error.message(e))
        }
    };

    // =========================================================================
    // ── HTTP OUTCALL: DOWNLOAD VIDEO ─────────────────────────────────────────
    // =========================================================================

    private func _downloadVideo(url : Text) : async Result.Result<[Nat8], Text> {
        let req : VG.HttpRequestArgs = {
            url               = url;
            max_response_bytes = ?52_428_800; // 50MB max
            headers           = [];
            body              = null;
            method            = #get;
            transform = ?{ function = transform_response; context = Blob.fromArray([]) };
        };

        try {
            Cycles.add(50_000_000_000); // 50B cycles for large download
            let resp = await ic.http_request(req);
            if (resp.status >= 200 and resp.status < 300) {
                #ok(resp.body)
            } else {
                #err("Video download HTTP " # Nat.toText(resp.status))
            }
        } catch (e) {
            #err("Video download failed: " # Error.message(e))
        }
    };

    // =========================================================================
    // ── HTTP OUTCALL: TWITTER ─────────────────────────────────────────────────
    // =========================================================================

    private func _uploadVideoToTwitter(
        videoBytes   : [Nat8],
        bearerToken  : Text,
    ) : async TW.MediaUploadResult {
        if (bearerToken == "") return #Err("Twitter bearer token not configured");

        let totalBytes = videoBytes.size();

        // ── INIT ──────────────────────────────────────────────────────────────
        let initBody  = TW.buildMediaInitBody(totalBytes, "video/mp4", "tweet_video");
        let initBytes = Blob.toArray(Text.encodeUtf8(initBody));
        let initReq : VG.HttpRequestArgs = {
            url               = TW.MEDIA_UPLOAD_URL;
            max_response_bytes = ?4096;
            headers = [
                TW.bearerAuthHeader(bearerToken),
                TW.formContentTypeHeader(),
            ];
            body    = ?initBytes;
            method  = #post;
            transform = ?{ function = transform_response; context = Blob.fromArray([]) };
        };

        let mediaId : Text = try {
            Cycles.add(TW.HTTP_OUTCALL_CYCLES);
            let resp = await ic.http_request(initReq);
            let bodyText = switch (Text.decodeUtf8(Blob.fromArray(resp.body))) {
                case null  { return #Err("Can't decode Twitter INIT response") };
                case (?t)  { t };
            };
            switch (TW.parseMediaId(bodyText)) {
                case (#Err(e)) { return #Err("Twitter INIT failed: " # e) };
                case (#Ok(id)) { id };
            }
        } catch (e) {
            return #Err("Twitter INIT HTTP error: " # Error.message(e))
        };

        // ── APPEND (chunked) ─────────────────────────────────────────────────
        let chunkSize = TW.CHUNK_SIZE_BYTES;
        var segIdx    : Nat = 0;
        var offset    : Nat = 0;

        while (offset < totalBytes) {
            let end = Nat.min(offset + chunkSize, totalBytes);
            let chunk = Array.subArray<Nat8>(videoBytes, offset, end - offset);
            let chunkB64 = VG.base64Encode(chunk);
            let appendBody  = TW.buildMediaAppendBody(mediaId, segIdx, chunkB64);
            let appendBytes = Blob.toArray(Text.encodeUtf8(appendBody));
            let appendReq : VG.HttpRequestArgs = {
                url               = TW.MEDIA_UPLOAD_URL;
                max_response_bytes = ?1024;
                headers = [
                    TW.bearerAuthHeader(bearerToken),
                    TW.formContentTypeHeader(),
                ];
                body    = ?appendBytes;
                method  = #post;
                transform = ?{ function = transform_response; context = Blob.fromArray([]) };
            };

            try {
                Cycles.add(TW.HTTP_OUTCALL_CYCLES);
                let resp = await ic.http_request(appendReq);
                if (resp.status < 200 or resp.status >= 300) {
                    return #Err("Twitter APPEND HTTP " # Nat.toText(resp.status));
                };
            } catch (e) {
                return #Err("Twitter APPEND failed: " # Error.message(e));
            };

            offset += chunkSize;
            segIdx += 1;
        };

        // ── FINALIZE ──────────────────────────────────────────────────────────
        let finalBody  = TW.buildMediaFinalizeBody(mediaId);
        let finalBytes = Blob.toArray(Text.encodeUtf8(finalBody));
        let finalReq : VG.HttpRequestArgs = {
            url               = TW.MEDIA_UPLOAD_URL;
            max_response_bytes = ?4096;
            headers = [
                TW.bearerAuthHeader(bearerToken),
                TW.formContentTypeHeader(),
            ];
            body    = ?finalBytes;
            method  = #post;
            transform = ?{ function = transform_response; context = Blob.fromArray([]) };
        };

        try {
            Cycles.add(TW.HTTP_OUTCALL_CYCLES);
            let resp = await ic.http_request(finalReq);
            let bodyText = switch (Text.decodeUtf8(Blob.fromArray(resp.body))) {
                case null  { return #Err("Can't decode Twitter FINALIZE response") };
                case (?t)  { t };
            };
            // Check processing status
            switch (TW.parseMediaStatus(bodyText)) {
                case (#Failed(e)) { return #Err("Twitter media finalize failed: " # e) };
                case _            { };  // Ready or still processing — we return mediaId either way
            };
        } catch (e) {
            return #Err("Twitter FINALIZE HTTP error: " # Error.message(e));
        };

        #Ok(mediaId)
    };

    private func _postTweet(
        caption     : Text,
        mediaId     : Text,
        bearerToken : Text,
        username    : Text,
    ) : async TW.TweetResult {
        let body  = TW.buildTweetBody(caption, mediaId);
        let bytes = Blob.toArray(Text.encodeUtf8(body));
        let req : VG.HttpRequestArgs = {
            url               = TW.TWEETS_URL;
            max_response_bytes = ?4096;
            headers = [
                TW.bearerAuthHeader(bearerToken),
                TW.jsonContentTypeHeader(),
            ];
            body    = ?bytes;
            method  = #post;
            transform = ?{ function = transform_response; context = Blob.fromArray([]) };
        };

        try {
            Cycles.add(TW.HTTP_OUTCALL_CYCLES);
            let resp = await ic.http_request(req);
            let bodyText = switch (Text.decodeUtf8(Blob.fromArray(resp.body))) {
                case null  { return #Err("Can't decode tweet response") };
                case (?t)  { t };
            };
            TW.parseTweetId(bodyText, username)
        } catch (e) {
            #Err("Post tweet HTTP error: " # Error.message(e))
        }
    };

    // =========================================================================
    // ── CREDITS: BUY & QUERY ─────────────────────────────────────────────────
    // =========================================================================

    // Return available credit packs
    public query func getCreditPacks() : async [(Text, Nat, Nat)] {
        creditPackEntries
    };

    // Return the exact token amount a user must pre-approve to buy a pack.
    // (Frontend uses this to set the ICRC-2 allowance before calling buyCredits.)
    public query func getPackTokenCost(packId : Text, token : Jobs.SupportedToken) : async Result.Result<Nat, Text> {
        let packOpt = Array.find<(Text, Nat, Nat)>(creditPackEntries, func((id, _, _)) { id == packId });
        let (_, _, usdCents) = switch packOpt {
            case null     { return #err("Unknown credit pack: " # packId) };
            case (?p)     { p };
        };
        let tokenSym   = Pay.tokenSymbol(token);
        let rate       = switch (rates.get(tokenSym)) { case null 1_000_000; case (?r) r };
        let usdMicro   = usdCents * 10_000;               // cents → ckUSDC micro-units
        let tokenAmount = usdMicro * 1_000_000 / rate + Pay.ledgerFee(token);
        #ok(tokenAmount)
    };

    // Return caller's current credit balance
    public shared query(msg) func getMyCredits() : async Nat {
        switch (userCredits.get(Principal.toText(msg.caller))) {
            case null  { 0 };
            case (?b)  { b };
        }
    };

    // Return the ICRC-1 deposit account for the caller on this canister.
    // Users send tokens to owner=canister + subaccount=principalToSubaccount(caller).
    public shared query(msg) func getMyDepositAccount() : async { owner : Text; subaccount : [Nat8] } {
        {
            owner      = canisterPrincipalText;
            subaccount = Blob.toArray(principalToSubaccount(msg.caller));
        }
    };

    // Purchase a credit pack using any supported token via ICRC-2.
    // The token amount is calculated from the pack's USD price and current rates.
    // Caller must have pre-approved the canister to spend at least that amount.
    public shared(msg) func buyCredits(
        packId : Text,
        token  : Jobs.SupportedToken,
    ) : async Result.Result<Nat, Text> {
        let caller = msg.caller;
        if (Principal.isAnonymous(caller)) return #err("Must be authenticated to buy credits");

        // Find the pack
        let packOpt = Array.find<(Text, Nat, Nat)>(creditPackEntries, func((id, _, _)) { id == packId });
        let (_, credits, usdCents) = switch packOpt {
            case null     { return #err("Unknown credit pack: " # packId) };
            case (?p)     { p };
        };

        // Convert USD cents to token amount using current rates
        let tokenSym = Pay.tokenSymbol(token);
        let rate = switch (rates.get(tokenSym)) { case null 1_000_000; case (?r) r };
        // rate = ckUSDC micro-units per 1 token; 1 ckUSDC micro-unit = $0.000001
        // usdCents / 100 = USD; * 1_000_000 = ckUSDC micro-units
        let usdMicro   = usdCents * 10_000;  // USD cents → ckUSDC micro-units
        let tokenAmount = usdMicro * 1_000_000 / rate + Pay.ledgerFee(token);

        // Pull payment
        let now = Time.now();
        let txId = "credits_" # Principal.toText(caller) # "_" # Int.toText(now / 1_000_000_000);
        let payResult = await _pullPayment(caller, token, tokenAmount, txId);
        switch payResult {
            case (#err(e)) { return #err("Payment failed: " # e) };
            case (#ok(_))  { };
        };

        // Credit the user
        let callerText = Principal.toText(caller);
        let prev = switch (userCredits.get(callerText)) { case null 0; case (?b) b };
        let newBalance = prev + credits;
        userCredits.put(callerText, newBalance);
        #ok(newBalance)
    };

    // Purchase credits using tokens already deposited to the caller's canister subaccount.
    // No ICRC-2 approval required — the canister calls icrc1_transfer from its own subaccount.
    public shared(msg) func buyCreditsFromWallet(
        packId : Text,
        token  : Jobs.SupportedToken,
    ) : async Result.Result<Nat, Text> {
        let caller = msg.caller;
        if (Principal.isAnonymous(caller)) return #err("Must be authenticated");

        let packOpt = Array.find<(Text, Nat, Nat)>(creditPackEntries, func((id, _, _)) { id == packId });
        let (_, wkCredits, wkUsdCents) = switch packOpt {
            case null  { return #err("Unknown credit pack: " # packId) };
            case (?p)  { p };
        };

        let tokenSym    = Pay.tokenSymbol(token);
        let rate        = switch (rates.get(tokenSym)) { case null 1_000_000; case (?r) r };
        let usdMicro    = wkUsdCents * 10_000;
        let tokenAmount = usdMicro * 1_000_000 / rate + Pay.ledgerFee(token);

        let ledgerId = Pay.ledgerCanisterId(token);
        let ledger : actor {
            icrc1_transfer : (Pay.TransferArg) -> async Pay.TransferResult;
        } = actor(ledgerId);

        let now     = Time.now();
        let txLabel = "wk_" # Principal.toText(caller) # "_" # Int.toText(now / 1_000_000_000);
        let args : Pay.TransferArg = {
            from_subaccount = ?principalToSubaccount(caller);
            to              = { owner = Principal.fromText("mauj5-iiaaa-aaaan-q4rja-cai"); subaccount = null };
            amount          = tokenAmount;
            fee             = ?Pay.ledgerFee(token);
            memo            = ?Text.encodeUtf8("PAT:wk:" # txLabel);
            created_at_time = null;
        };

        try {
            let result = await ledger.icrc1_transfer(args);
            switch result {
                case (#Ok(txId)) {
                    let payRecord : Pay.PaymentRecord = {
                        jobId         = txLabel;
                        payer         = caller;
                        token         = token;
                        amountCharged = tokenAmount;
                        txId          = ?txId;
                        refundTxId    = null;
                        status        = #Confirmed;
                    };
                    payments.put(txLabel, payRecord);
                };
                case (#Err(e)) {
                    return #err("Transfer failed: " # debug_show(e))
                };
            }
        } catch (e) {
            return #err("Ledger call failed: " # Error.message(e))
        };

        let wkCallerText = Principal.toText(caller);
        let wkPrev       = switch (userCredits.get(wkCallerText)) { case null 0; case (?b) b };
        let wkNewBalance = wkPrev + wkCredits;
        userCredits.put(wkCallerText, wkNewBalance);
        #ok(wkNewBalance)
    };

    // Admin: manually grant credits (for support / promotions)
    public shared(msg) func adminGrantCredits(user : Text, amount : Nat) : async Result.Result<(), Text> {
        if (not _isAdmin(msg.caller)) return #err("Unauthorized");
        let prev = switch (userCredits.get(user)) { case null 0; case (?b) b };
        userCredits.put(user, prev + amount);
        #ok()
    };

    // Admin: update credit pack definitions
    public shared(msg) func setCreditPacks(packs : [(Text, Nat, Nat)]) : async Result.Result<(), Text> {
        if (not _isAdmin(msg.caller)) return #err("Unauthorized");
        creditPackEntries := packs;
        #ok()
    };

    // =========================================================================
    // ── PAYMENT: PULL TOKEN FROM WALLET ──────────────────────────────────────
    // =========================================================================
    // ── PAYMENT: PULL TOKEN FROM WALLET (used by buyCredits) ─────────────────
    // =========================================================================

    private func _pullPayment(
        caller       : Principal,
        token        : Jobs.SupportedToken,
        amount       : Nat,
        jobId        : Text,
    ) : async Result.Result<Nat, Text> {
        let ledgerId = Pay.ledgerCanisterId(token);
        let ledger : actor {
            icrc2_transfer_from : (Pay.TransferFromArgs) -> async Pay.TransferFromResult;
        } = actor(ledgerId);

        let args : Pay.TransferFromArgs = {
            spender_subaccount = null;
            from    = { owner = caller; subaccount = null };
            to      = { owner = Principal.fromText("mauj5-iiaaa-aaaan-q4rja-cai"); subaccount = null };
            amount  = amount;
            fee     = ?Pay.ledgerFee(token);
            memo    = ?Text.encodeUtf8("PAT:" # jobId);
            created_at_time = null;
        };

        try {
            let result = await ledger.icrc2_transfer_from(args);
            switch result {
                case (#Ok(txId)) {
                    let payRecord : Pay.PaymentRecord = {
                        jobId         = jobId;
                        payer         = caller;
                        token         = token;
                        amountCharged = amount;
                        txId          = ?txId;
                        refundTxId    = null;
                        status        = #Confirmed;
                    };
                    payments.put(jobId, payRecord);
                    #ok(txId)
                };
                case (#Err(e)) {
                    #err("ICRC-2 transfer_from failed: " # debug_show(e))
                };
            }
        } catch (e) {
            #err("Payment ledger call failed: " # Error.message(e))
        }
    };

    // On job failure: return the credits to the user so they can retry later.
    private func _issueRefund(jobId : Text) : async () {
        switch (jobs.get(jobId)) {
            case null { return };
            case (?job) {
                let cost = job.feeAmountBase; // credits spent on this job
                if (cost == 0) return;
                let prev = switch (userCredits.get(job.userPrincipal)) { case null 0; case (?b) b };
                userCredits.put(job.userPrincipal, prev + cost);
                _updateJobStatus(jobId, #Refunded, null);
            };
        };
    };

    // =========================================================================
    // ── STATE MUTATION HELPERS ────────────────────────────────────────────────
    // =========================================================================

    private func _updateJobStatus(jobId : Text, status : Jobs.JobStatus, reason : ?Text) {
        switch (jobs.get(jobId)) {
            case null { };
            case (?job) {
                let updated = { job with
                    status        = status;
                    failureReason = if (reason != null) reason else job.failureReason;
                    updatedAt     = Time.now();
                };
                jobs.put(jobId, updated);
            };
        };
    };

    private func _updateJobStatusWithDIDTask(jobId : Text, status : Jobs.JobStatus, taskId : Text) {
        switch (jobs.get(jobId)) {
            case null { };
            case (?job) {
                let updated = { job with
                    status    = status;
                    didTaskId = ?taskId;
                    updatedAt = Time.now();
                };
                jobs.put(jobId, updated);
            };
        };
    };

    private func _updateJobWithVideoUrl(jobId : Text, videoUrl : Text) {
        switch (jobs.get(jobId)) {
            case null { };
            case (?job) {
                let updated = { job with
                    status    = #VideoReady;
                    videoUrl  = ?videoUrl;
                    updatedAt = Time.now();
                };
                jobs.put(jobId, updated);
            };
        };
    };

    private func _finalizeJob(jobId : Text, mediaId : Text, tweetId : Text, tweetUrl : Text) {
        switch (jobs.get(jobId)) {
            case null { };
            case (?job) {
                let now = Time.now();
                let updated = { job with
                    status    = #Posted;
                    mediaId   = ?mediaId;
                    tweetId   = ?tweetId;
                    tweetUrl  = ?tweetUrl;
                    postedAt  = ?now;
                    updatedAt = now;
                };
                jobs.put(jobId, updated);
            };
        };
    };

    // =========================================================================
    // ── TWITTER OAUTH2 PKCE (User Account Connection) ────────────────────────
    // =========================================================================

    // Store user's OAuth2 access token (received after PKCE callback)
    public shared(msg) func storeUserTwitterToken(accessToken : Text) : async Result.Result<(), Text> {
        let caller = msg.caller;
        if (accessToken.size() == 0) { return #err("Empty access token") };
        userTwitterTokens.put(Principal.toText(caller), accessToken);
        #ok()
    };

    // Remove user's stored Twitter token (disconnect)
    public shared(msg) func disconnectTwitter() : async () {
        userTwitterTokens.delete(Principal.toText(msg.caller));
    };

    public shared query(msg) func hasTwitterConnected() : async Bool {
        switch (userTwitterTokens.get(Principal.toText(msg.caller))) {
            case null  { false };
            case _     { true  };
        }
    };

    // Return OAuth2 authorization URL for PKCE flow
    public shared query(msg) func getTwitterAuthUrl() : async Text {
        let state = Principal.toText(msg.caller); // CSRF protection
        "https://twitter.com/i/oauth2/authorize?" #
        "response_type=code" #
        "&client_id=" # twitterClientId #
        "&redirect_uri=" # TW.urlEncode(twitterCallbackUrl) #
        "&scope=" # TW.urlEncode("tweet.write tweet.read users.read offline.access") #
        "&state=" # state #
        "&code_challenge=challenge" #  // In production: real PKCE code_challenge
        "&code_challenge_method=plain"
    };

    // =========================================================================
    // ── ADMIN FUNCTIONS ───────────────────────────────────────────────────────
    // =========================================================================

    // Convert a principal to a 32-byte ICRC-1 subaccount blob.
    // Format: [len, ...principalBytes, 0...0]  — matches the JS implementation in the frontend.
    private func principalToSubaccount(p : Principal) : Blob {
        let bytes = Blob.toArray(Principal.toBlob(p));
        let size  = bytes.size();
        Blob.fromArray(Array.tabulate<Nat8>(32, func(i) {
            if      (i == 0)    Nat8.fromNat(size)
            else if (i <= size) bytes[i - 1]
            else                0
        }))
    };

    private func _isAdmin(caller : Principal) : Bool {
        Principal.toText(caller) == adminPrincipal
    };

    public shared(msg) func setApiKeys(
        _didKey         : Text,
        _didBase        : Text,
        _elevenKey      : Text,
        _openAiModKey   : Text,
        _twServiceToken : Text,
        _twServiceUser  : Text,
        _twClientId     : Text,
        _twCallback     : Text,
    ) : async Result.Result<(), Text> {
        if (not _isAdmin(msg.caller)) return #err("Unauthorized");
        didApiKey                 := _didKey;
        didApiBase                := _didBase;
        elevenLabsApiKey          := _elevenKey;
        openAiModerationKey       := _openAiModKey;
        twitterServiceBearerToken := _twServiceToken;
        twitterServiceUsername    := _twServiceUser;
        twitterClientId           := _twClientId;
        twitterCallbackUrl        := _twCallback;
        #ok()
    };

    public shared(msg) func setAdmin(newAdmin : Text) : async Result.Result<(), Text> {
        if (not _isAdmin(msg.caller)) return #err("Unauthorized");
        adminPrincipal := newAdmin;
        #ok()
    };

    // Force re-seed all default characters from Characters.mo (overwrites stable list)
    public shared(msg) func adminReloadCharacters() : async Result.Result<Nat, Text> {
        if (not _isAdmin(msg.caller)) return #err("Unauthorized");
        characterList := Chars.seedCharacters(Time.now());
        charInitDone  := true;
        #ok(characterList.size())
    };

    // Update exchange rates (USD price per token in ckUSDC micro-units)
    public shared(msg) func updateRates(
        newRates : [(Text, Nat)],
    ) : async Result.Result<(), Text> {
        if (not _isAdmin(msg.caller)) return #err("Unauthorized");
        for ((sym, rate) in newRates.vals()) {
            rates.put(sym, rate);
        };
        #ok()
    };

    // Add/update a character (admin only for preset characters)
    public shared(msg) func upsertCharacter(char : Chars.Character) : async Result.Result<(), Text> {
        if (not _isAdmin(msg.caller)) return #err("Unauthorized");
        let updated = Buffer.Buffer<Chars.Character>(characterList.size() + 1);
        var found = false;
        for (c in characterList.vals()) {
            if (c.id == char.id) { updated.add(char); found := true }
            else                 { updated.add(c) };
        };
        if (not found) updated.add(char);
        characterList := Buffer.toArray(updated);
        #ok()
    };

    // Register a user-uploaded custom character (any authenticated caller)
    // The caller becomes the owner. They must supply a public HTTPS image URL.
    public shared(msg) func registerUserCharacter(
        name          : Text,
        description   : Text,
        avatarImageUrl: Text,
        thumbnailUrl  : Text,
    ) : async Result.Result<Text, Text> {
        let caller = msg.caller;
        if (Principal.isAnonymous(caller)) return #err("Must be authenticated to create a custom character");
        if (name.size() == 0 or name.size() > 60) return #err("Name must be 1–60 characters");
        if (not Text.startsWith(avatarImageUrl, #text "https://")) return #err("Avatar URL must start with https://");
        if (description.size() > 200) return #err("Description max 200 characters");

        let now = Time.now();
        // Unique ID based on caller principal + timestamp
        let charId = "user_" # Text.replace(Principal.toText(caller), #char '-', "_") # "_" # Int.toText(now / 1_000_000_000);

        let userChar : Chars.Character = {
            id             = charId;
            name           = name;
            description    = if (description.size() > 0) description else "My custom character";
            characterType  = #UserUploaded;
            pricingTier    = #Standard;
            avatarImageUrl = avatarImageUrl;
            previewVideoUrl= "";
            thumbnailUrl   = if (thumbnailUrl.size() > 0) thumbnailUrl else avatarImageUrl;
            voiceMap       = [("en", "21m00Tcm4TlvDq8ikWAM")]; // ElevenLabs default "Rachel" voice
            defaultVoiceId = "21m00Tcm4TlvDq8ikWAM";
            isActive       = true;
            isUserUploaded = true;
            ownerPrincipal = ?Principal.toText(caller);
            createdAt      = now;
        };

        let buf = Buffer.Buffer<Chars.Character>(characterList.size() + 1);
        for (c in characterList.vals()) { buf.add(c) };
        buf.add(userChar);
        characterList := Buffer.toArray(buf);
        #ok(charId)
    };

    // Toggle a character active/inactive
    public shared(msg) func setCharacterActive(charId : Text, active : Bool) : async Result.Result<(), Text> {
        if (not _isAdmin(msg.caller)) return #err("Unauthorized");
        let updated = Array.map<Chars.Character, Chars.Character>(characterList, func(c) {
            if (c.id == charId) { { c with isActive = active } } else { c }
        });
        characterList := updated;
        #ok()
    };

    // Update blocked terms list
    public shared(msg) func setBlockedTerms(terms : [Text]) : async Result.Result<(), Text> {
        if (not _isAdmin(msg.caller)) return #err("Unauthorized");
        blockedTerms := terms;
        #ok()
    };

    // Admin: manually trigger job processing (for debugging)
    public shared(msg) func adminProcessJob(jobId : Text) : async Result.Result<Text, Text> {
        if (not _isAdmin(msg.caller)) return #err("Unauthorized");
        await processJob(jobId)
    };

    public shared(msg) func adminPollJob(jobId : Text) : async Result.Result<Text, Text> {
        if (not _isAdmin(msg.caller)) return #err("Unauthorized");
        await pollJobVideo(jobId)
    };

    // Admin: grant refund to any failed job
    public shared(msg) func adminRefundJob(jobId : Text) : async Result.Result<(), Text> {
        if (not _isAdmin(msg.caller)) return #err("Unauthorized");
        await _issueRefund(jobId);
        #ok()
    };

    // Admin: get all jobs (for monitoring)
    public shared query(msg) func adminGetAllJobs() : async Result.Result<[Jobs.JobSummary], Text> {
        if (Principal.toText(msg.caller) != adminPrincipal) return #err("Unauthorized");
        let buf = Buffer.Buffer<Jobs.JobSummary>(jobs.size());
        for (job in jobs.vals()) { buf.add(Jobs.toSummary(job)) };
        #ok(Buffer.toArray(buf))
    };

    // =========================================================================
    // ── AVATAR BLOB STORAGE ───────────────────────────────────────────────────
    // =========================================================================

    // Store compressed image bytes uploaded by user; return public URL.
    // The URL is served by the http_request handler below.
    public shared(msg) func storeUserAvatarBlob(
        imageBytes  : [Nat8],
        contentType : Text,
    ) : async Result.Result<Text, Text> {
        let caller = msg.caller;
        if (Principal.isAnonymous(caller)) return #err("Must be authenticated to upload an avatar");
        if (imageBytes.size() == 0)          return #err("Empty image");
        if (imageBytes.size() > 1_500_000)   return #err("Image too large (max ~1.5 MB after compression)");
        let allowed : [Text] = ["image/jpeg", "image/png", "image/webp"];
        let validType = switch (Array.find<Text>(allowed, func(t) { t == contentType })) {
            case null  { false };
            case _     { true  };
        };
        if (not validType) return #err("Unsupported content type. Use JPEG, PNG, or WebP.");

        let now     = Time.now();
        let avatarId = "av_" # Text.replace(Principal.toText(caller), #char '-', "x") # "_" # Int.toText(now / 1_000_000_000);
        userAvatarStore.put(avatarId, (Blob.fromArray(imageBytes), contentType));
        let url = "https://zf6un-jyaaa-aaaal-qv5mq-cai.raw.icp0.io/avatar/" # avatarId;
        #ok(url)
    };

    // =========================================================================
    // ── HTTP REQUEST HANDLER (serves stored avatar images) ────────────────────
    // =========================================================================

    public query func http_request(request : {
        url     : Text;
        method  : Text;
        headers : [(Text, Text)];
        body    : Blob;
    }) : async {
        status_code        : Nat16;
        headers            : [(Text, Text)];
        body               : Blob;
        streaming_strategy : ?();
        upgrade            : ?Bool;
    } {
        // Strip query params from URL
        let urlIter = Text.split(request.url, #char '?');
        let rawPath = switch (urlIter.next()) {
            case null   { request.url };
            case (?p)   { p };
        };

        if (Text.startsWith(rawPath, #text "/avatar/")) {
            let avatarId = Text.trimStart(rawPath, #text "/avatar/");
            switch (userAvatarStore.get(avatarId)) {
                case null {
                    { status_code = 404; headers = [("content-type", "text/plain")]; body = Text.encodeUtf8("Not found"); streaming_strategy = null; upgrade = null }
                };
                case (?(bytes, ct)) {
                    { status_code = 200; headers = [("content-type", ct), ("cache-control", "public, max-age=31536000")]; body = bytes; streaming_strategy = null; upgrade = null }
                };
            }
        } else {
            { status_code = 404; headers = [("content-type", "text/plain")]; body = Text.encodeUtf8("Not found"); streaming_strategy = null; upgrade = null }
        }
    };
}

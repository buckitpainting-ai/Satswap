// ============================================================================
// POLYGLOT AI TWEETING — JOB QUEUE MODULE
// Pure type / helper module (no actor state). All stable state lives in main.mo.
// ============================================================================

module Jobs {

    // -------------------------------------------------------------------------
    // Job Status State Machine
    //
    //  Queued
    //    │
    //    ▼
    //  Moderating ──► ModerationFailed (→ Refunded)
    //    │
    //    ▼
    //  GeneratingAudio (ElevenLabs TTS)
    //    │
    //    ▼
    //  SubmittedToD_ID (task_id stored, polling needed)
    //    │
    //    ▼
    //  VideoReady (video_url stored)
    //    │
    //    ▼
    //  PostingToTwitter
    //    │
    //    ▼
    //  Posted (tweet_url stored)
    //
    //  Any step can transition to:
    //  Failed → Refunded
    // -------------------------------------------------------------------------

    public type JobStatus = {
        #Queued;
        #Moderating;
        #ModerationFailed;
        #GeneratingAudio;
        #SubmittedToDID;      // D-ID task submitted, polling for completion
        #VideoReady;
        #PostingToTwitter;
        #Posted;
        #Failed;
        #Refunded;
    };

    public type PostingMode = {
        #ServiceAccount;           // Post via Polyglot AI Tweeting's own X account
        #UserAccount : Text;       // Post via user's own X account (stores OAuth access token)
    };

    public type SupportedToken = {
        #ckUSDC;
        #ckBTC;
        #ICP;
        #ckSOL;
        #ckETH;
    };

    public type Job = {
        id               : Text;
        userPrincipal    : Text;
        characterId      : Text;
        messageText      : Text;    // User's message (≤280 chars)
        languageCode     : Text;    // "en", "es", "ja", etc.
        postingMode      : PostingMode;
        paymentToken     : SupportedToken;
        feeAmountBase    : Nat;     // fee in token's smallest unit (paid at creation)
        status           : JobStatus;
        failureReason    : ?Text;
        // Pipeline artifacts
        audioUrl         : ?Text;   // ElevenLabs output audio URL
        didTaskId        : ?Text;   // D-ID task ID for polling
        videoUrl         : ?Text;   // Final generated video URL
        tweetId          : ?Text;
        tweetUrl         : ?Text;
        mediaId          : ?Text;   // Twitter media_id after upload
        // Timestamps
        createdAt        : Int;
        updatedAt        : Int;
        postedAt         : ?Int;
        // User account OAuth (set if postingMode = #UserAccount)
        userTwitterToken : ?Text;   // Encrypted OAuth bearer token
        // User-uploaded character image URL (if characterId starts with "user_")
        userAvatarUrl    : ?Text;
    };

    public type JobSummary = {
        id          : Text;
        characterId : Text;
        messageText : Text;
        languageCode: Text;
        status      : JobStatus;
        tweetUrl    : ?Text;
        createdAt   : Int;
        updatedAt   : Int;
    };

    // -------------------------------------------------------------------------
    // Helpers
    // -------------------------------------------------------------------------

    // Convert JobStatus to a human-readable string for the frontend
    public func statusLabel(status : JobStatus) : Text {
        switch status {
            case (#Queued)            { "Queued" };
            case (#Moderating)        { "Checking content..." };
            case (#ModerationFailed)  { "Content rejected" };
            case (#GeneratingAudio)   { "Generating voice..." };
            case (#SubmittedToDID)    { "Animating character..." };
            case (#VideoReady)        { "Video ready, posting..." };
            case (#PostingToTwitter)  { "Posting to X..." };
            case (#Posted)            { "Posted!" };
            case (#Failed)            { "Failed" };
            case (#Refunded)          { "Refunded" };
        }
    };

    // Returns true if the job is in a terminal state
    public func isTerminal(status : JobStatus) : Bool {
        switch status {
            case (#ModerationFailed) { true };
            case (#Posted)           { true };
            case (#Failed)           { true };
            case (#Refunded)         { true };
            case _                   { false };
        }
    };

    // Returns true if the job is eligible for a refund
    public func isRefundable(status : JobStatus) : Bool {
        switch status {
            case (#ModerationFailed) { true };
            case (#Failed)           { true };
            case _                   { false };
        }
    };

    // Summarise a job for public query responses
    public func toSummary(job : Job) : JobSummary {
        {
            id          = job.id;
            characterId = job.characterId;
            messageText = job.messageText;
            languageCode= job.languageCode;
            status      = job.status;
            tweetUrl    = job.tweetUrl;
            createdAt   = job.createdAt;
            updatedAt   = job.updatedAt;
        }
    };

    // Generate a job ID: "job_<timestamp>_<counter>"
    public func makeJobId(now : Int, counter : Nat) : Text {
        "job_" # debug_show(now) # "_" # debug_show(counter)
    };

    // Supported language codes with display names for the UI
    public func supportedLanguages() : [(Text, Text)] {
        [
            ("en", "English"),
            ("es", "Español"),
            ("fr", "Français"),
            ("de", "Deutsch"),
            ("pt", "Português"),
            ("it", "Italiano"),
            ("ja", "日本語"),
            ("ko", "한국어"),
            ("zh", "中文"),
            ("ar", "العربية"),
            ("hi", "हिन्दी"),
            ("nl", "Nederlands"),
            ("pl", "Polski"),
            ("tr", "Türkçe"),
            ("sv", "Svenska"),
            ("ru", "Русский"),
            ("no", "Norsk"),
            ("da", "Dansk"),
            ("uk", "Українська"),
            ("id", "Bahasa Indonesia"),
            ("vi", "Tiếng Việt"),
            ("th", "ภาษาไทย"),
        ]
    };

    // ElevenLabs language code mapping (ElevenLabs uses ISO 639-1 codes)
    // Returns the ElevenLabs-accepted language code for a given app language code
    public func toElevenLabsLang(langCode : Text) : Text {
        switch langCode {
            case ("zh") { "zh" };
            case ("ko") { "ko" };
            case ("ja") { "ja" };
            case ("ar") { "ar" };
            case ("hi") { "hi" };
            case _      { langCode };  // Most map 1:1
        }
    };
}

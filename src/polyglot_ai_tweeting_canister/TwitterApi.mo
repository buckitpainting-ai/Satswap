// ============================================================================
// POLYGLOT AI TWEETING — TWITTER API MODULE
// Handles Twitter API v2 video upload and tweet creation via ICP HTTP outcalls.
//
// Two posting modes:
//   A. Service Account  — uses OAuth1.0a app-level tokens (admin-configured)
//   B. User Account     — uses OAuth2 Bearer token for the connected user
//
// Twitter video upload pipeline (v1.1 media upload endpoint):
//   1. INIT   — POST /media/upload?command=INIT   → media_id
//   2. APPEND — POST /media/upload?command=APPEND (chunked, base64)
//   3. FINALIZE → POST /media/upload?command=FINALIZE
//   4. STATUS  — GET  /media/upload?command=STATUS (poll until succeeded)
//   5. TWEET  — POST /2/tweets  { text, media: { media_ids: [media_id] } }
//
// Note: ICP HTTP outcall size limit is ~2MB per call. Twitter video must be
// chunked accordingly. For large videos (>2MB) we send multiple APPEND calls.
// ============================================================================

import Nat   "mo:base/Nat";
import Text  "mo:base/Text";
import VideoGen "VideoGen";

module Twitter {

    // Re-export HTTP types (same as VideoGen)
    public type HttpHeader             = VideoGen.HttpHeader;
    public type HttpMethod             = VideoGen.HttpMethod;
    public type HttpRequestArgs        = VideoGen.HttpRequestArgs;
    public type HttpResponsePayload    = VideoGen.HttpResponsePayload;
    public type TransformRawResponseFunction = VideoGen.TransformRawResponseFunction;
    public type TransformRawResponse   = VideoGen.TransformRawResponse;

    // -------------------------------------------------------------------------
    // Twitter API endpoints
    // -------------------------------------------------------------------------

    public let MEDIA_UPLOAD_URL : Text = "https://upload.twitter.com/1.1/media/upload.json";
    public let TWEETS_URL       : Text = "https://api.twitter.com/2/tweets";
    public let MEDIA_STATUS_URL : Text = "https://upload.twitter.com/1.1/media/upload.json?command=STATUS";

    // -------------------------------------------------------------------------
    // Result types
    // -------------------------------------------------------------------------

    public type MediaUploadResult = {
        #Ok  : Text;    // media_id string
        #Err : Text;
    };

    public type TweetResult = {
        #Ok  : { tweetId : Text; tweetUrl : Text };
        #Err : Text;
    };

    public type MediaStatusResult = {
        #Ready;
        #Processing : Nat;   // % complete
        #Failed     : Text;
    };

    // -------------------------------------------------------------------------
    // Request body builders
    // -------------------------------------------------------------------------

    // Build the INIT form body: multipart/form-data as application/x-www-form-urlencoded
    public func buildMediaInitBody(
        totalBytes  : Nat,
        mediaType   : Text,    // "video/mp4"
        mediaCategory : Text,  // "tweet_video"
    ) : Text {
        "command=INIT" #
        "&total_bytes=" # Nat.toText(totalBytes) #
        "&media_type=" # urlEncode(mediaType) #
        "&media_category=" # urlEncode(mediaCategory)
    };

    // Build the APPEND form body (base64 chunk)
    public func buildMediaAppendBody(
        mediaId    : Text,
        segmentIdx : Nat,
        chunk      : Text,    // base64 encoded chunk
    ) : Text {
        "command=APPEND" #
        "&media_id=" # mediaId #
        "&segment_index=" # Nat.toText(segmentIdx) #
        "&media_data=" # urlEncode(chunk)
    };

    // Build the FINALIZE form body
    public func buildMediaFinalizeBody(mediaId : Text) : Text {
        "command=FINALIZE&media_id=" # mediaId
    };

    // Build the tweet JSON body
    public func buildTweetBody(
        text    : Text,
        mediaId : Text,
    ) : Text {
        "{\"text\":\"" # VideoGen.escapeJson(text) #
        "\",\"media\":{\"media_ids\":[\"" # mediaId # "\"]}}"
    };

    // Build tweet body with reply (for tagging users)
    public func buildTweetBodyWithReply(
        text      : Text,
        mediaId   : Text,
        replyToId : Text,
    ) : Text {
        "{\"text\":\"" # VideoGen.escapeJson(text) #
        "\",\"media\":{\"media_ids\":[\"" # mediaId # "\"]}," #
        "\"reply\":{\"in_reply_to_tweet_id\":\"" # replyToId # "\"}}"
    };

    // -------------------------------------------------------------------------
    // JSON parsers
    // -------------------------------------------------------------------------

    // Parse media_id from INIT response: {"media_id": 12345, "media_id_string": "12345", ...}
    public func parseMediaId(body : Text) : MediaUploadResult {
        switch (VideoGen.extractJsonString(body, "media_id_string")) {
            case null {
                // Fallback: parse numeric media_id
                switch (extractJsonNumber(body, "media_id")) {
                    case null  { #Err("No media_id in response: " # body) };
                    case (?id) { #Ok(id) };
                }
            };
            case (?id) { #Ok(id) };
        }
    };

    // Parse tweet ID from response: { "data": { "id": "...", "text": "..." } }
    public func parseTweetId(body : Text, username : Text) : TweetResult {
        // Navigate into "data" object
        let dataIdx = VideoGen.extractJsonString(body, "id");
        switch dataIdx {
            case null  { #Err("No tweet id in response: " # body) };
            case (?id) {
                let url = "https://x.com/" # username # "/status/" # id;
                #Ok({ tweetId = id; tweetUrl = url })
            };
        }
    };

    // Parse media processing status
    public func parseMediaStatus(body : Text) : MediaStatusResult {
        // { "processing_info": { "state": "succeeded"|"failed"|"in_progress", "progress_percent": 80 } }
        switch (VideoGen.extractJsonString(body, "state")) {
            case null { #Ready };  // No processing_info = immediately ready
            case (?state) {
                if (state == "succeeded") { #Ready }
                else if (state == "failed") { #Failed("Twitter media processing failed") }
                else {
                    let pct = switch (extractJsonNumber(body, "progress_percent")) {
                        case null  { 0 };
                        case (?p)  {
                            switch (Nat.fromText(p)) {
                                case null  { 0 };
                                case (?n)  { n };
                            }
                        };
                    };
                    #Processing(pct)
                }
            };
        }
    };

    // -------------------------------------------------------------------------
    // OAuth header builders
    // -------------------------------------------------------------------------

    // Build Authorization header value for service account (OAuth2 Bearer token)
    // For Twitter API v2 user-context operations, OAuth1.0a is needed for service account.
    // For simplicity in v1, service account uses "Bearer <app_access_token>" (OAuth2 App-Only).
    // For posting to user's own account, "Bearer <oauth2_user_access_token>" is used.
    public func bearerAuthHeader(token : Text) : HttpHeader {
        { name = "Authorization"; value = "Bearer " # token }
    };

    // Content-Type for form-encoded uploads
    public func formContentTypeHeader() : HttpHeader {
        { name = "Content-Type"; value = "application/x-www-form-urlencoded" }
    };

    // Content-Type for JSON tweets
    public func jsonContentTypeHeader() : HttpHeader {
        { name = "Content-Type"; value = "application/json" }
    };

    // -------------------------------------------------------------------------
    // Tweet caption builder
    // -------------------------------------------------------------------------

    // Build the caption text for the tweet.
    // Respects the 280 char limit. Appends #PolyglotAITweeting hashtag and
    // a "via @PolyglotAITweet" attribution if space allows.
    public func buildCaption(userMessage : Text, languageCode : Text) : Text {
        let hashtag    = " #PolyglotAITweeting";
        let attribution = " via @PolyglotAITweet";
        let maxLen = 280;
        let fullCandidate = userMessage # hashtag # attribution;
        if (fullCandidate.size() <= maxLen) { fullCandidate }
        else if ((userMessage # hashtag).size() <= maxLen) { userMessage # hashtag }
        else if (userMessage.size() <= maxLen) { userMessage }
        else { truncateText(userMessage, 277) # "..." }
    };

    // -------------------------------------------------------------------------
    // Utility
    // -------------------------------------------------------------------------

    // Minimal URL encoder for form data (encode special chars as %XX)
    public func urlEncode(s : Text) : Text {
        var out = "";
        for (c in s.chars()) {
            if      (c == ' ')  { out #= "+" }
            else if (c == '/')  { out #= "%2F" }
            else if (c == '+')  { out #= "%2B" }
            else if (c == '=')  { out #= "%3D" }
            else if (c == '&')  { out #= "%26" }
            else if (c == '#')  { out #= "%23" }
            else if (c == '\u{22}')  { out #= "%22" }
            else if (c == ':')  { out #= "%3A" }
            else if (c == ';')  { out #= "%3B" }
            else if (c == ',')  { out #= "%2C" }
            else                { out #= Text.fromChar(c) };
        };
        out
    };

    // Extract a numeric field from JSON as text
    // e.g. {"media_id": 1234567890} → Some("1234567890")
    func extractJsonNumber(json : Text, key : Text) : ?Text {
        let needle = "\"" # key # "\":";
        switch (findSubstring(json, needle)) {
            case null { null };
            case (?start) {
                let after = subText(json, start + needle.size(), json.size());
                // skip whitespace
                var begin : Nat = 0;
                for (c in after.chars()) {
                    if (c == ' ' or c == '\t') begin += 1 else begin := begin;
                };
                var num = "";
                var i : Nat = 0;
                for (c in after.chars()) {
                    if (i >= begin) {
                        if (c >= '0' and c <= '9') { num #= Text.fromChar(c) }
                        else if (num.size() > 0) { } // done
                    };
                    i += 1;
                };
                if (num.size() > 0) ?num else null
            };
        }
    };

    func findSubstring(haystack : Text, needle : Text) : ?Nat {
        let hs = haystack.size();
        let ns = needle.size();
        if (ns > hs) return null;
        var i : Nat = 0;
        while (i + ns <= hs) {
            if (subText(haystack, i, i + ns) == needle) return ?i;
            i += 1;
        };
        null
    };

    func subText(t : Text, from : Nat, to : Nat) : Text {
        var result = "";
        var i : Nat = 0;
        for (c in t.chars()) {
            if (i >= from and i < to) { result #= Text.fromChar(c) };
            i += 1;
        };
        result
    };

    func truncateText(t : Text, maxChars : Nat) : Text {
        var result = "";
        var i : Nat = 0;
        for (c in t.chars()) {
            if (i < maxChars) { result #= Text.fromChar(c) };
            i += 1;
        };
        result
    };

    // Max chunk size for Twitter media upload APPEND (bytes, pre-base64)
    // Twitter supports up to 5MB per chunk. We use 512KB to stay within ICP limits.
    public let CHUNK_SIZE_BYTES : Nat = 512_000;

    public let HTTP_OUTCALL_CYCLES : Nat = 21_000_000_000;
}

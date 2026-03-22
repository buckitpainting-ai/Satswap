// ============================================================================
// POLYGLOT AI TWEETING — VIDEO GENERATION MODULE
// HTTP outcall helpers for ElevenLabs TTS and D-ID Talking Photo API.
// These functions are called from the main actor (which holds the API keys).
//
// Pipeline:
//   1. ElevenLabs: POST /v1/text-to-speech/{voice_id}
//      → Returns audio blob (mp3). We then upload it to a temp storage location
//        or pass the raw audio to D-ID.
//      → In practice on ICP we store the audio bytes in canister memory and
//        construct a data URI, or upload to D-ID directly via base64.
//
//   2. D-ID Talks: POST /talks
//      { source_url: <avatar_image_url>, script: { type:"audio", audio_url } }
//      → Returns { id: <task_id> }  (status = "created")
//
//   3. D-ID Poll: GET /talks/{task_id}
//      → { status: "started"|"processing"|"done"|"error", result_url? }
//      → When status == "done", result_url contains the MP4 video.
// ============================================================================

import Float "mo:base/Float";
import Int   "mo:base/Int";
import Iter  "mo:base/Iter";
import Nat8  "mo:base/Nat8";
import Text  "mo:base/Text";

module VideoGen {

    // -------------------------------------------------------------------------
    // Shared HTTP types (mirrors https_ai_integration.mo pattern)
    // -------------------------------------------------------------------------

    public type HttpHeader = {
        name  : Text;
        value : Text;
    };

    public type HttpMethod = {
        #get;
        #post;
        #head;
    };

    public type HttpRequestArgs = {
        url               : Text;
        max_response_bytes : ?Nat64;
        headers           : [HttpHeader];
        body              : ?[Nat8];
        method            : HttpMethod;
        transform         : ?TransformRawResponseFunction;
    };

    public type HttpResponsePayload = {
        status  : Nat;
        headers : [HttpHeader];
        body    : [Nat8];
    };

    public type TransformRawResponseFunction = {
        function : shared query TransformRawResponse -> async HttpResponsePayload;
        context  : Blob;
    };

    public type TransformRawResponse = {
        status  : Nat;
        body    : [Nat8];
        headers : [HttpHeader];
        context : Blob;
    };

    // -------------------------------------------------------------------------
    // ElevenLabs response wrapper
    // -------------------------------------------------------------------------

    public type TTSResult = {
        #Ok  : [Nat8];   // Raw MP3 bytes
        #Err : Text;
    };

    // -------------------------------------------------------------------------
    // D-ID response types
    // -------------------------------------------------------------------------

    public type DIDSubmitResult = {
        #Ok  : Text;    // D-ID task_id
        #Err : Text;
    };

    public type DIDPollResult = {
        #Pending;
        #Done    : Text;  // result_url (MP4)
        #Failed  : Text;  // error message
    };

    // -------------------------------------------------------------------------
    // Request body builders
    // -------------------------------------------------------------------------

    // Build the ElevenLabs TTS request JSON body.
    // model_id: "eleven_multilingual_v2" for best multi-language quality
    public func buildTTSBody(
        text      : Text,
        langCode  : Text,   // used for model selection hint
        stability : Float,
        clarity   : Float,
    ) : Text {
        let modelId = if (langCode == "en") "eleven_monolingual_v1" else "eleven_multilingual_v2";
        "{\"text\":\"" # escapeJson(text) #
        "\",\"model_id\":\"" # modelId #
        "\",\"voice_settings\":{\"stability\":" # floatToText(stability) #
        ",\"similarity_boost\":" # floatToText(clarity) # "}}"
    };

    // Build D-ID /talks request body.
    // audioBase64: the ElevenLabs audio encoded as base64 data URI
    public func buildDIDTalkBody(
        avatarImageUrl : Text,
        audioBase64    : Text,   // "data:audio/mp3;base64,<base64_encoded_bytes>"
        driverExpression : Text, // "neutral" | "happy" | "surprise"
    ) : Text {
        // D-ID Talks API v1 request
        "{\"source_url\":\"" # avatarImageUrl #
        "\",\"script\":{\"type\":\"audio\",\"audio_url\":\"" # audioBase64 #
        "\"},\"config\":{\"stitch\":true,\"result_format\":\"mp4\"}," #
        "\"driver_url\":\"bank://lively\"}"
    };

    // Build D-ID /talks with text+voice (no separate audio upload needed).
    // This is the simpler path: D-ID calls ElevenLabs internally using a voice_id.
    public func buildDIDTalkBodyWithText(
        avatarImageUrl : Text,
        messageText    : Text,
        elevenLabsVoiceId : Text,
        langCode       : Text,
    ) : Text {
        // D-ID /talks with ElevenLabs provider integration
        "{\"source_url\":\"" # avatarImageUrl #
        "\",\"script\":{" #
        "\"type\":\"text\"," #
        "\"input\":\"" # escapeJson(messageText) # "\"," #
        "\"provider\":{" #
        "\"type\":\"elevenlabs\"," #
        "\"voice_id\":\"" # elevenLabsVoiceId # "\"," #
        "\"voice_config\":{\"model_id\":\"eleven_multilingual_v2\"}" #
        "}}," #
        "\"config\":{\"stitch\":true,\"result_format\":\"mp4\"}," #
        "\"driver_url\":\"bank://lively\"}"
    };

    // Build D-ID poll request URL
    public func buildDIDPollUrl(apiBase : Text, taskId : Text) : Text {
        apiBase # "/talks/" # taskId
    };

    // -------------------------------------------------------------------------
    // Simple JSON field extractors (no external JSON library on ICP)
    // Extracts the first string value for a given key from a flat JSON response.
    // -------------------------------------------------------------------------

    // Extract string value: "key":"value" → "value"
    public func extractJsonString(json : Text, key : Text) : ?Text {
        let needle = "\"" # key # "\":\"";
        switch (findSubstring(json, needle)) {
            case null { null };
            case (?start) {
                let afterNeedle = subText(json, start + needle.size(), json.size());
                switch (findSubstring(afterNeedle, "\"")) {
                    case null { null };
                    case (?endIdx) { ?subText(afterNeedle, 0, endIdx) };
                }
            };
        }
    };

    // Parse D-ID poll response for status and result_url
    public func parseDIDPollResponse(body : Text) : DIDPollResult {
        let statusOpt = extractJsonString(body, "status");
        switch statusOpt {
            case null    { #Failed("No status field in D-ID response") };
            case (?st) {
                if (st == "done") {
                    switch (extractJsonString(body, "result_url")) {
                        case null     { #Failed("No result_url in done response") };
                        case (?url)   { #Done(url) };
                    }
                } else if (st == "error") {
                    let msg = switch (extractJsonString(body, "description")) {
                        case null  { "D-ID error (no description)" };
                        case (?m)  { m };
                    };
                    #Failed(msg)
                } else {
                    // "created" | "started" | "processing"
                    #Pending
                }
            };
        }
    };

    // Parse D-ID submit response to get task id
    public func parseDIDSubmitResponse(body : Text) : DIDSubmitResult {
        switch (extractJsonString(body, "id")) {
            case null    { #Err("No id in D-ID submit response: " # body) };
            case (?id)   { #Ok(id) };
        }
    };

    // -------------------------------------------------------------------------
    // Utility functions
    // -------------------------------------------------------------------------

    // Escape special chars for JSON string embedding (minimal set)
    public func escapeJson(s : Text) : Text {
        var out = "";
        for (c in s.chars()) {
            if      (c == '\u{22}')  { out #= "\\\"" }
            else if (c == '\\') { out #= "\\\\" }
            else if (c == '\n') { out #= "\\n"  }
            else if (c == '\r') { out #= "\\r"  }
            else if (c == '\t') { out #= "\\t"  }
            else                { out #= Text.fromChar(c) };
        };
        out
    };

    // Minimal float to text (2 decimal places)
    func floatToText(f : Float) : Text {
        let intPart  = Float.toInt(Float.floor(f));
        let fracPart = Float.toInt(Float.floor((f - Float.fromInt(intPart)) * 100.0));
        Int.toText(intPart) # "." # (if (fracPart < 10) "0" else "") # Int.toText(fracPart)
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

    // Encode bytes as base64 string (for passing audio to D-ID)
    public func base64Encode(bytes : [Nat8]) : Text {
        let chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/";
        let charsArray : [Char] = chars.chars() |> Iter.toArray(_);
        var result = "";
        let n = bytes.size();
        var i : Nat = 0;
        while (i + 2 < n) {
            let b0 = bytes[i];
            let b1 = bytes[i + 1];
            let b2 = bytes[i + 2];
            result #= Text.fromChar(charsArray[ Nat8.toNat(b0 >> 2) ]);
            result #= Text.fromChar(charsArray[ Nat8.toNat((b0 & 0x03) << 4 | b1 >> 4) ]);
            result #= Text.fromChar(charsArray[ Nat8.toNat((b1 & 0x0F) << 2 | b2 >> 6) ]);
            result #= Text.fromChar(charsArray[ Nat8.toNat(b2 & 0x3F) ]);
            i += 3;
        };
        if (i + 1 == n) {
            let b0 = bytes[i];
            result #= Text.fromChar(charsArray[ Nat8.toNat(b0 >> 2) ]);
            result #= Text.fromChar(charsArray[ Nat8.toNat((b0 & 0x03) << 4) ]);
            result #= "==";
        } else if (i + 2 == n) {
            let b0 = bytes[i];
            let b1 = bytes[i + 1];
            result #= Text.fromChar(charsArray[ Nat8.toNat(b0 >> 2) ]);
            result #= Text.fromChar(charsArray[ Nat8.toNat((b0 & 0x03) << 4 | b1 >> 4) ]);
            result #= Text.fromChar(charsArray[ Nat8.toNat((b1 & 0x0F) << 2) ]);
            result #= "=";
        };
        result
    };

    // Cycles budget per HTTP outcall: ~21B should be sufficient
    public let HTTP_OUTCALL_CYCLES : Nat = 21_000_000_000;

    // Cycles for polling calls (smaller responses)
    public let POLL_OUTCALL_CYCLES : Nat = 10_000_000_000;
}

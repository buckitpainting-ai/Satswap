// ============================================================================
// POLYGLOT AI TWEETING — CHARACTER REGISTRY MODULE
// Crypto/Bitcoin world animated characters, hosted on ICP frontend canister.
// Thumbnail & avatar images served from fqxzh-3aaaa-aaaas-qfqsq-cai.icp0.io
// ============================================================================

import Array "mo:base/Array";

module Characters {

    // -------------------------------------------------------------------------
    // Types
    // -------------------------------------------------------------------------

    public type CharacterType = {
        #Cartoon;
        #Animal;
        #Fantasy;
        #HistoricalStyle;
        #UserUploaded;
    };

    public type PricingTier = {
        #Basic;      // 1 credit
        #Standard;   // 2 credits
        #Premium;    // 3 credits
    };

    // Per-language voice ID map: language code -> ElevenLabs voice_id
    public type VoiceMap = [(Text, Text)];

    public type Character = {
        id              : Text;
        name            : Text;
        description     : Text;
        characterType   : CharacterType;
        pricingTier     : PricingTier;
        avatarImageUrl  : Text;   // D-ID source image URL
        previewVideoUrl : Text;   // Sample video (empty = not generated yet)
        thumbnailUrl    : Text;   // Card thumbnail
        voiceMap        : VoiceMap;
        defaultVoiceId  : Text;
        isActive        : Bool;
        isUserUploaded  : Bool;
        ownerPrincipal  : ?Text;
        createdAt       : Int;
    };

    // -------------------------------------------------------------------------
    // Default character library — 25 Bitcoin/Crypto world figures
    // Image base: https://fqxzh-3aaaa-aaaas-qfqsq-cai.icp0.io/pat/thumbs/
    // -------------------------------------------------------------------------

    let BASE = "https://fqxzh-3aaaa-aaaas-qfqsq-cai.icp0.io/pat/thumbs/";

    public func defaultCharacters() : [Character] {
        [
            {
                id              = "char_001";
                name            = "Donald Trump";
                description     = "The 47th President — now a full-on Bitcoin believer. MAGA meets diamond hands. Very tremendous tweets, believe me.";
                characterType   = #HistoricalStyle;
                pricingTier     = #Premium;
                avatarImageUrl  = BASE # "char_001.svg";
                previewVideoUrl = "";
                thumbnailUrl    = BASE # "char_001.svg";
                voiceMap        = [("en","voice_trump_en"),("es","voice_trump_es"),("fr","voice_trump_fr"),("de","voice_trump_de"),("ja","voice_trump_ja"),("ko","voice_trump_ko"),("pt","voice_trump_pt"),("zh","voice_trump_zh")];
                defaultVoiceId  = "voice_trump_en";
                isActive        = true;
                isUserUploaded  = false;
                ownerPrincipal  = null;
                createdAt       = 0;
            },
            {
                id              = "char_002";
                name            = "Satoshi Nakamoto";
                description     = "The mysterious creator of Bitcoin. No one knows who he really is — but his whitepaper changed the world forever.";
                characterType   = #HistoricalStyle;
                pricingTier     = #Premium;
                avatarImageUrl  = BASE # "char_002.svg";
                previewVideoUrl = "";
                thumbnailUrl    = BASE # "char_002.svg";
                voiceMap        = [("en","voice_satoshi_en"),("es","voice_satoshi_es"),("fr","voice_satoshi_fr"),("de","voice_satoshi_de"),("ja","voice_satoshi_ja"),("ko","voice_satoshi_ko"),("pt","voice_satoshi_pt"),("zh","voice_satoshi_zh")];
                defaultVoiceId  = "voice_satoshi_en";
                isActive        = true;
                isUserUploaded  = false;
                ownerPrincipal  = null;
                createdAt       = 0;
            },
            {
                id              = "char_003";
                name            = "Bitcoin Bull";
                description     = "A raging cartoon bull in a suit, laser eyes blazing, always bullish. Number go up — forever.";
                characterType   = #Cartoon;
                pricingTier     = #Standard;
                avatarImageUrl  = BASE # "char_003.svg";
                previewVideoUrl = "";
                thumbnailUrl    = BASE # "char_003.svg";
                voiceMap        = [("en","voice_btcbull_en"),("es","voice_btcbull_es"),("fr","voice_btcbull_fr"),("de","voice_btcbull_de"),("ja","voice_btcbull_ja"),("ko","voice_btcbull_ko"),("pt","voice_btcbull_pt"),("zh","voice_btcbull_zh")];
                defaultVoiceId  = "voice_btcbull_en";
                isActive        = true;
                isUserUploaded  = false;
                ownerPrincipal  = null;
                createdAt       = 0;
            },
            {
                id              = "char_004";
                name            = "Vitalik Buterin";
                description     = "The boy-genius behind Ethereum. Speaks 7 languages, hates maximalists, loves long walks through the Merge.";
                characterType   = #HistoricalStyle;
                pricingTier     = #Premium;
                avatarImageUrl  = BASE # "char_004.svg";
                previewVideoUrl = "";
                thumbnailUrl    = BASE # "char_004.svg";
                voiceMap        = [("en","voice_vitalik_en"),("es","voice_vitalik_es"),("fr","voice_vitalik_fr"),("de","voice_vitalik_de"),("ja","voice_vitalik_ja"),("ko","voice_vitalik_ko"),("pt","voice_vitalik_pt"),("zh","voice_vitalik_zh")];
                defaultVoiceId  = "voice_vitalik_en";
                isActive        = true;
                isUserUploaded  = false;
                ownerPrincipal  = null;
                createdAt       = 0;
            },
            {
                id              = "char_005";
                name            = "Michael Saylor";
                description     = "MicroStrategy's chairman who bet the entire company on Bitcoin. Permanent laser eyes. Zero sell orders. Ever.";
                characterType   = #HistoricalStyle;
                pricingTier     = #Standard;
                avatarImageUrl  = BASE # "char_005.svg";
                previewVideoUrl = "";
                thumbnailUrl    = BASE # "char_005.svg";
                voiceMap        = [("en","voice_saylor_en"),("es","voice_saylor_es"),("fr","voice_saylor_fr"),("de","voice_saylor_de"),("ja","voice_saylor_ja"),("ko","voice_saylor_ko"),("pt","voice_saylor_pt"),("zh","voice_saylor_zh")];
                defaultVoiceId  = "voice_saylor_en";
                isActive        = true;
                isUserUploaded  = false;
                ownerPrincipal  = null;
                createdAt       = 0;
            },
            {
                id              = "char_006";
                name            = "Elon Musk";
                description     = "Techno-king, Doge evangelist, Twitter buyer. One tweet = 20% market move. Handle with care.";
                characterType   = #HistoricalStyle;
                pricingTier     = #Premium;
                avatarImageUrl  = BASE # "char_006.svg";
                previewVideoUrl = "";
                thumbnailUrl    = BASE # "char_006.svg";
                voiceMap        = [("en","voice_elon_en"),("es","voice_elon_es"),("fr","voice_elon_fr"),("de","voice_elon_de"),("ja","voice_elon_ja"),("ko","voice_elon_ko"),("pt","voice_elon_pt"),("zh","voice_elon_zh")];
                defaultVoiceId  = "voice_elon_en";
                isActive        = true;
                isUserUploaded  = false;
                ownerPrincipal  = null;
                createdAt       = 0;
            },
            {
                id              = "char_007";
                name            = "Doge";
                description     = "The original meme coin mascot. Much tweet. Very crypto. Such moon. Wow.";
                characterType   = #Animal;
                pricingTier     = #Basic;
                avatarImageUrl  = BASE # "char_007.svg";
                previewVideoUrl = "";
                thumbnailUrl    = BASE # "char_007.svg";
                voiceMap        = [("en","voice_doge_en"),("es","voice_doge_es"),("fr","voice_doge_fr"),("de","voice_doge_de"),("ja","voice_doge_ja"),("ko","voice_doge_ko"),("pt","voice_doge_pt"),("zh","voice_doge_zh")];
                defaultVoiceId  = "voice_doge_en";
                isActive        = true;
                isUserUploaded  = false;
                ownerPrincipal  = null;
                createdAt       = 0;
            },
            {
                id              = "char_008";
                name            = "Pepe";
                description     = "The most degen frog on the internet. From 4chan to the blockchain. Rarest of all Pepes.";
                characterType   = #Cartoon;
                pricingTier     = #Basic;
                avatarImageUrl  = BASE # "char_008.svg";
                previewVideoUrl = "";
                thumbnailUrl    = BASE # "char_008.svg";
                voiceMap        = [("en","voice_pepe_en"),("es","voice_pepe_es"),("fr","voice_pepe_fr"),("de","voice_pepe_de"),("ja","voice_pepe_ja"),("ko","voice_pepe_ko"),("pt","voice_pepe_pt"),("zh","voice_pepe_zh")];
                defaultVoiceId  = "voice_pepe_en";
                isActive        = true;
                isUserUploaded  = false;
                ownerPrincipal  = null;
                createdAt       = 0;
            },
            {
                id              = "char_009";
                name            = "Diamond Hands";
                description     = "A crystalline warrior who has never sold. Down 90%? Still holding. Forged in the fires of every bear market.";
                characterType   = #Fantasy;
                pricingTier     = #Standard;
                avatarImageUrl  = BASE # "char_009.svg";
                previewVideoUrl = "";
                thumbnailUrl    = BASE # "char_009.svg";
                voiceMap        = [("en","voice_diamond_en"),("es","voice_diamond_es"),("fr","voice_diamond_fr"),("de","voice_diamond_de"),("ja","voice_diamond_ja"),("ko","voice_diamond_ko"),("pt","voice_diamond_pt"),("zh","voice_diamond_zh")];
                defaultVoiceId  = "voice_diamond_en";
                isActive        = true;
                isUserUploaded  = false;
                ownerPrincipal  = null;
                createdAt       = 0;
            },
            {
                id              = "char_010";
                name            = "Crypto Karen";
                description     = "Demands to speak to the blockchain's manager. Bought the top, blames the devs. Let me speak to your liquidity pool!";
                characterType   = #Cartoon;
                pricingTier     = #Basic;
                avatarImageUrl  = BASE # "char_010.svg";
                previewVideoUrl = "";
                thumbnailUrl    = BASE # "char_010.svg";
                voiceMap        = [("en","voice_karen_en"),("es","voice_karen_es"),("fr","voice_karen_fr"),("de","voice_karen_de"),("ja","voice_karen_ja"),("ko","voice_karen_ko"),("pt","voice_karen_pt"),("zh","voice_karen_zh")];
                defaultVoiceId  = "voice_karen_en";
                isActive        = true;
                isUserUploaded  = false;
                ownerPrincipal  = null;
                createdAt       = 0;
            },
            {
                id              = "char_011";
                name            = "Nakamoto Bot";
                description     = "An AI trained on every Satoshi forum post. Speaks only in riddles and cryptographic proofs. Possibly sentient.";
                characterType   = #Fantasy;
                pricingTier     = #Standard;
                avatarImageUrl  = BASE # "char_011.svg";
                previewVideoUrl = "";
                thumbnailUrl    = BASE # "char_011.svg";
                voiceMap        = [("en","voice_nakabot_en"),("es","voice_nakabot_es"),("fr","voice_nakabot_fr"),("de","voice_nakabot_de"),("ja","voice_nakabot_ja"),("ko","voice_nakabot_ko"),("pt","voice_nakabot_pt"),("zh","voice_nakabot_zh")];
                defaultVoiceId  = "voice_nakabot_en";
                isActive        = true;
                isUserUploaded  = false;
                ownerPrincipal  = null;
                createdAt       = 0;
            },
            {
                id              = "char_012";
                name            = "Moon Girl";
                description     = "Always to the moon, never back. Rocket emojis are her native language. Bear markets? She's never heard of them.";
                characterType   = #Fantasy;
                pricingTier     = #Standard;
                avatarImageUrl  = BASE # "char_012.svg";
                previewVideoUrl = "";
                thumbnailUrl    = BASE # "char_012.svg";
                voiceMap        = [("en","voice_moon_en"),("es","voice_moon_es"),("fr","voice_moon_fr"),("de","voice_moon_de"),("ja","voice_moon_ja"),("ko","voice_moon_ko"),("pt","voice_moon_pt"),("zh","voice_moon_zh")];
                defaultVoiceId  = "voice_moon_en";
                isActive        = true;
                isUserUploaded  = false;
                ownerPrincipal  = null;
                createdAt       = 0;
            },
            {
                id              = "char_013";
                name            = "Crypto Whale";
                description     = "Moves markets with a single wallet transaction. Accumulates in silence. Dumps on your stop-loss. It's nothing personal.";
                characterType   = #Cartoon;
                pricingTier     = #Standard;
                avatarImageUrl  = BASE # "char_013.svg";
                previewVideoUrl = "";
                thumbnailUrl    = BASE # "char_013.svg";
                voiceMap        = [("en","voice_whale_en"),("es","voice_whale_es"),("fr","voice_whale_fr"),("de","voice_whale_de"),("ja","voice_whale_ja"),("ko","voice_whale_ko"),("pt","voice_whale_pt"),("zh","voice_whale_zh")];
                defaultVoiceId  = "voice_whale_en";
                isActive        = true;
                isUserUploaded  = false;
                ownerPrincipal  = null;
                createdAt       = 0;
            },
            {
                id              = "char_014";
                name            = "Laser President";
                description     = "An unnamed world leader with permanent laser eyes. Every policy speech ends with a Bitcoin price prediction.";
                characterType   = #Fantasy;
                pricingTier     = #Premium;
                avatarImageUrl  = BASE # "char_014.svg";
                previewVideoUrl = "";
                thumbnailUrl    = BASE # "char_014.svg";
                voiceMap        = [("en","voice_laser_en"),("es","voice_laser_es"),("fr","voice_laser_fr"),("de","voice_laser_de"),("ja","voice_laser_ja"),("ko","voice_laser_ko"),("pt","voice_laser_pt"),("zh","voice_laser_zh")];
                defaultVoiceId  = "voice_laser_en";
                isActive        = true;
                isUserUploaded  = false;
                ownerPrincipal  = null;
                createdAt       = 0;
            },
            {
                id              = "char_015";
                name            = "Crypto Bro";
                description     = "Just dropped out of college to go all-in. Portfolio is 100% shitcoins. Still somehow explaining DeFi to his parents.";
                characterType   = #Cartoon;
                pricingTier     = #Basic;
                avatarImageUrl  = BASE # "char_015.svg";
                previewVideoUrl = "";
                thumbnailUrl    = BASE # "char_015.svg";
                voiceMap        = [("en","voice_cryptobro_en"),("es","voice_cryptobro_es"),("fr","voice_cryptobro_fr"),("de","voice_cryptobro_de"),("ja","voice_cryptobro_ja"),("ko","voice_cryptobro_ko"),("pt","voice_cryptobro_pt"),("zh","voice_cryptobro_zh")];
                defaultVoiceId  = "voice_cryptobro_en";
                isActive        = true;
                isUserUploaded  = false;
                ownerPrincipal  = null;
                createdAt       = 0;
            },
            {
                id              = "char_016";
                name            = "Hal Finney";
                description     = "The first person to receive a Bitcoin transaction from Satoshi. A true cypherpunk legend. Running Bitcoin since 2009.";
                characterType   = #HistoricalStyle;
                pricingTier     = #Standard;
                avatarImageUrl  = BASE # "char_016.svg";
                previewVideoUrl = "";
                thumbnailUrl    = BASE # "char_016.svg";
                voiceMap        = [("en","voice_halfinney_en"),("es","voice_halfinney_es"),("fr","voice_halfinney_fr"),("de","voice_halfinney_de"),("ja","voice_halfinney_ja"),("ko","voice_halfinney_ko"),("pt","voice_halfinney_pt"),("zh","voice_halfinney_zh")];
                defaultVoiceId  = "voice_halfinney_en";
                isActive        = true;
                isUserUploaded  = false;
                ownerPrincipal  = null;
                createdAt       = 0;
            },
            {
                id              = "char_017";
                name            = "Silk Road";
                description     = "A cloaked figure from the dark web's most famous marketplace. Preaches freedom, privacy, and the power of peer-to-peer.";
                characterType   = #Fantasy;
                pricingTier     = #Premium;
                avatarImageUrl  = BASE # "char_017.svg";
                previewVideoUrl = "";
                thumbnailUrl    = BASE # "char_017.svg";
                voiceMap        = [("en","voice_silkroad_en"),("es","voice_silkroad_es"),("fr","voice_silkroad_fr"),("de","voice_silkroad_de"),("ja","voice_silkroad_ja"),("ko","voice_silkroad_ko"),("pt","voice_silkroad_pt"),("zh","voice_silkroad_zh")];
                defaultVoiceId  = "voice_silkroad_en";
                isActive        = true;
                isUserUploaded  = false;
                ownerPrincipal  = null;
                createdAt       = 0;
            },
            {
                id              = "char_018";
                name            = "Warren B.";
                description     = "The oracle of Omaha who called Bitcoin rat poison squared. Still doesn't have a smartphone. Somehow worth $100B.";
                characterType   = #HistoricalStyle;
                pricingTier     = #Standard;
                avatarImageUrl  = BASE # "char_018.svg";
                previewVideoUrl = "";
                thumbnailUrl    = BASE # "char_018.svg";
                voiceMap        = [("en","voice_warren_en"),("es","voice_warren_es"),("fr","voice_warren_fr"),("de","voice_warren_de"),("ja","voice_warren_ja"),("ko","voice_warren_ko"),("pt","voice_warren_pt"),("zh","voice_warren_zh")];
                defaultVoiceId  = "voice_warren_en";
                isActive        = true;
                isUserUploaded  = false;
                ownerPrincipal  = null;
                createdAt       = 0;
            },
            {
                id              = "char_019";
                name            = "CZ";
                description     = "Founder of the world's largest crypto exchange. Always posting SAFU. Mysteriously moves between jurisdictions.";
                characterType   = #HistoricalStyle;
                pricingTier     = #Standard;
                avatarImageUrl  = BASE # "char_019.svg";
                previewVideoUrl = "";
                thumbnailUrl    = BASE # "char_019.svg";
                voiceMap        = [("en","voice_cz_en"),("es","voice_cz_es"),("fr","voice_cz_fr"),("de","voice_cz_de"),("ja","voice_cz_ja"),("ko","voice_cz_ko"),("pt","voice_cz_pt"),("zh","voice_cz_zh")];
                defaultVoiceId  = "voice_cz_en";
                isActive        = true;
                isUserUploaded  = false;
                ownerPrincipal  = null;
                createdAt       = 0;
            },
            {
                id              = "char_020";
                name            = "Peter Schiff";
                description     = "The eternal gold bug. Has predicted 4,000 of the last zero Bitcoin crashes. Loudly wrong since 2010.";
                characterType   = #HistoricalStyle;
                pricingTier     = #Basic;
                avatarImageUrl  = BASE # "char_020.svg";
                previewVideoUrl = "";
                thumbnailUrl    = BASE # "char_020.svg";
                voiceMap        = [("en","voice_schiff_en"),("es","voice_schiff_es"),("fr","voice_schiff_fr"),("de","voice_schiff_de"),("ja","voice_schiff_ja"),("ko","voice_schiff_ko"),("pt","voice_schiff_pt"),("zh","voice_schiff_zh")];
                defaultVoiceId  = "voice_schiff_en";
                isActive        = true;
                isUserUploaded  = false;
                ownerPrincipal  = null;
                createdAt       = 0;
            },
            {
                id              = "char_021";
                name            = "SBF";
                description     = "The curly-haired effective altruist who lost $8 billion in a weekend. Effective Altruism was going great until it wasn't.";
                characterType   = #HistoricalStyle;
                pricingTier     = #Premium;
                avatarImageUrl  = BASE # "char_021.svg";
                previewVideoUrl = "";
                thumbnailUrl    = BASE # "char_021.svg";
                voiceMap        = [("en","voice_sbf_en"),("es","voice_sbf_es"),("fr","voice_sbf_fr"),("de","voice_sbf_de"),("ja","voice_sbf_ja"),("ko","voice_sbf_ko"),("pt","voice_sbf_pt"),("zh","voice_sbf_zh")];
                defaultVoiceId  = "voice_sbf_en";
                isActive        = true;
                isUserUploaded  = false;
                ownerPrincipal  = null;
                createdAt       = 0;
            },
            {
                id              = "char_022";
                name            = "Crypto Wizard";
                description     = "A mystical sage who has read every whitepaper ever written. Speaks in tokenomics. Wears a chart-patterned robe.";
                characterType   = #Fantasy;
                pricingTier     = #Premium;
                avatarImageUrl  = BASE # "char_022.svg";
                previewVideoUrl = "";
                thumbnailUrl    = BASE # "char_022.svg";
                voiceMap        = [("en","voice_wizard_en"),("es","voice_wizard_es"),("fr","voice_wizard_fr"),("de","voice_wizard_de"),("ja","voice_wizard_ja"),("ko","voice_wizard_ko"),("pt","voice_wizard_pt"),("zh","voice_wizard_zh")];
                defaultVoiceId  = "voice_wizard_en";
                isActive        = true;
                isUserUploaded  = false;
                ownerPrincipal  = null;
                createdAt       = 0;
            },
            {
                id              = "char_023";
                name            = "Meta Bro";
                description     = "Pivoted from social media to the metaverse to AI. Still wearing the same grey t-shirt. Everything is a platform.";
                characterType   = #Cartoon;
                pricingTier     = #Standard;
                avatarImageUrl  = BASE # "char_023.svg";
                previewVideoUrl = "";
                thumbnailUrl    = BASE # "char_023.svg";
                voiceMap        = [("en","voice_meta_en"),("es","voice_meta_es"),("fr","voice_meta_fr"),("de","voice_meta_de"),("ja","voice_meta_ja"),("ko","voice_meta_ko"),("pt","voice_meta_pt"),("zh","voice_meta_zh")];
                defaultVoiceId  = "voice_meta_en";
                isActive        = true;
                isUserUploaded  = false;
                ownerPrincipal  = null;
                createdAt       = 0;
            },
            {
                id              = "char_024";
                name            = "Bitcoin Maxi";
                description     = "All other coins are scams. Byzantine fault tolerance is their love language. Wears a orange ₿ hoodie 365 days a year.";
                characterType   = #Cartoon;
                pricingTier     = #Basic;
                avatarImageUrl  = BASE # "char_024.svg";
                previewVideoUrl = "";
                thumbnailUrl    = BASE # "char_024.svg";
                voiceMap        = [("en","voice_maxi_en"),("es","voice_maxi_es"),("fr","voice_maxi_fr"),("de","voice_maxi_de"),("ja","voice_maxi_ja"),("ko","voice_maxi_ko"),("pt","voice_maxi_pt"),("zh","voice_maxi_zh")];
                defaultVoiceId  = "voice_maxi_en";
                isActive        = true;
                isUserUploaded  = false;
                ownerPrincipal  = null;
                createdAt       = 0;
            },
            {
                id              = "char_025";
                name            = "Crypto Princess";
                description     = "Royalty of the on-chain realm. Her portfolio is diversified across 40 chains. Her crown is made of cold storage devices.";
                characterType   = #Fantasy;
                pricingTier     = #Standard;
                avatarImageUrl  = BASE # "char_025.svg";
                previewVideoUrl = "";
                thumbnailUrl    = BASE # "char_025.svg";
                voiceMap        = [("en","voice_princess_en"),("es","voice_princess_es"),("fr","voice_princess_fr"),("de","voice_princess_de"),("ja","voice_princess_ja"),("ko","voice_princess_ko"),("pt","voice_princess_pt"),("zh","voice_princess_zh")];
                defaultVoiceId  = "voice_princess_en";
                isActive        = true;
                isUserUploaded  = false;
                ownerPrincipal  = null;
                createdAt       = 0;
            },
        ]
    };

    // -------------------------------------------------------------------------
    // Helpers — kept for main.mo compatibility
    // -------------------------------------------------------------------------

    // Alias: main.mo calls seedCharacters() on first init
    public func seedCharacters(_now : Int) : [Character] {
        defaultCharacters()
    };

    // Credit cost per tier (in credits). +1 if posting to user's own account.
    // Basic=1, Standard=2, Premium=3
    public func tierCredits(tier : PricingTier, userAccount : Bool) : Nat {
        let base : Nat = switch tier {
            case (#Basic)    { 1 };
            case (#Standard) { 2 };
            case (#Premium)  { 3 };
        };
        base + (if userAccount 1 else 0)
    };

    // Legacy alias used by getFeeEstimate (returns ckUSDC micro-units for display)
    // Basic=$1.50, Standard=$3.00, Premium=$5.00  (+$1.00 for own account)
    public func tierFeeUSDC(tier : PricingTier, userAccount : Bool) : Nat {
        let base : Nat = switch tier {
            case (#Basic)    { 1_500_000 };
            case (#Standard) { 3_000_000 };
            case (#Premium)  { 5_000_000 };
        };
        base + (if userAccount 1_000_000 else 0)
    };

    // Resolve the best available voice ID for a character + language code
    public func resolveVoiceId(char : Character, langCode : Text) : Text {
        switch (Array.find<(Text,Text)>(char.voiceMap, func((l,_)) { l == langCode })) {
            case (?(_,vid)) { vid };
            case null       { char.defaultVoiceId };
        }
    };
}

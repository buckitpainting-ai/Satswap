// 🌐 Enhanced DNS Bridge - Revolutionary Domain System
// Supporting 32 TLDs with 28 Core Ecosystem Domains Mapped
// Part of $10M+ Premium Domain Portfolio

import Text "mo:base/Text";
import Result "mo:base/Result";
import Debug "mo:base/Debug";
import Blob "mo:base/Blob";

// 🎯 ALL 32 SUPPORTED TLDs
private let SUPPORTED_TLDS : [Text] = [
    "zen", "btc", "eth", "sol", "icp", "matic", "arb", "op", "avax", "dot",
    "atom", "defi", "nft", "dao", "web3", "crypto", "dex", "swap", "shop", 
    "store", "app", "game", "ai", "meme", "fun", "cool", "space", "pizza", 
    "coffee", "music", "art", "photo"
];

// 🏠 ECOSYSTEM DOMAINS (Live Production Mapping)
private let ECOSYSTEM_DOMAINS : [(Text, Text)] = [
    // 🌟 PRIMARY WELLNESS PLATFORM (.zen domains)
    ("polyglot.zen", "houma-xiaaa-aaaan-qz5xq-cai.icp0.io"),
    ("wellness.zen", "houma-xiaaa-aaaan-qz5xq-cai.icp0.io"),
    
    // 🎯 PREMIUM FRONTEND DOMAINS - Direct Frontend Integration
    ("trading.btc", "houma-xiaaa-aaaan-qz5xq-cai.icp0.io/trading.html"),     // ZenSwap Trading Interface
    ("wallet.btc", "houma-xiaaa-aaaan-qz5xq-cai.icp0.io/wallet.html"),       // Multi-Chain Wallet Interface
    ("marketplace.btc", "houma-xiaaa-aaaan-qz5xq-cai.icp0.io/marketplace.html"), // NFT Marketplace Interface
    ("launchpad.btc", "houma-xiaaa-aaaan-qz5xq-cai.icp0.io/launchpad.html"), // Token Launchpad Interface
    ("stake.btc", "houma-xiaaa-aaaan-qz5xq-cai.icp0.io/stake-btc-app.html"), // Staking Platform Interface
    
    // 💎 PREMIUM PERSONALITY DOMAINS (.btc) - Individual Pages
    ("satoshi.btc", "houma-xiaaa-aaaan-qz5xq-cai.icp0.io/satoshi-btc.html"), // Bitcoin Creator Tribute
    ("dorsey.btc", "houma-xiaaa-aaaan-qz5xq-cai.icp0.io/dorsey-btc.html"),   // Twitter Founder Tribute
    ("bezos.btc", "houma-xiaaa-aaaan-qz5xq-cai.icp0.io/bezos-btc.html"),     // Amazon Founder Domain
    ("buffett.btc", "houma-xiaaa-aaaan-qz5xq-cai.icp0.io/buffett-btc.html"), // Investment Legend Domain
    ("gates.btc", "houma-xiaaa-aaaan-qz5xq-cai.icp0.io/gates-btc.html"),     // Microsoft Founder Domain
    ("saylor.btc", "houma-xiaaa-aaaan-qz5xq-cai.icp0.io/saylor-btc.html"),   // Bitcoin Advocate Domain
    
    // 🚀 PREMIUM INNOVATION DOMAINS (.musk) - Tesla Authority
    ("tesla.musk", "houma-xiaaa-aaaan-qz5xq-cai.icp0.io/tesla-musk.html"),   // Tesla Innovation Authority
    
    // ₿ LEGACY CORE ECOSYSTEM PLATFORMS (.btc domains)
    ("analytics.btc", "gr47x-uqaaa-aaaan-qz5ta-cai.icp0.io"),        // DeFi Analytics
    ("gaming.btc", "f5lpa-7qaaa-aaaan-qz5za-cai.icp0.io"),           // Gaming Platform
    ("bitcoin.btc", "qb76e-niaaa-aaaan-qz6lq-cai.icp0.io"),          // Bitcoin L2 Revolution
    
    // � DEX & TRADING (.btc domains)
    ("swap.btc", "gy7ul-cyaaa-aaaan-qz5sq-cai.icp0.io"),             // ZenSwap DEX
    ("dex.btc", "gy7ul-cyaaa-aaaan-qz5sq-cai.icp0.io"),              // DEX Interface
    
    // 🧘 ULTIMATE CRYPTO DOMAINS (Brand Protection)
    ("ethereum.eth", "gy7ul-cyaaa-aaaan-qz5sq-cai.icp0.io"),         // Ultimate Domain
    ("solana.sol", "gy7ul-cyaaa-aaaan-qz5sq-cai.icp0.io"),           // Ultimate Domain
    
    // 🌐 PREMIUM BRAND PROTECTION 
    ("polyglot.btc", "houma-xiaaa-aaaan-qz5xq-cai.icp0.io"),         // Brand Protection
    ("polyglot.eth", "houma-xiaaa-aaaan-qz5xq-cai.icp0.io"),         // Brand Protection
    ("polyglot.sol", "houma-xiaaa-aaaan-qz5xq-cai.icp0.io"),         // Brand Protection
    
    // � AI & AUTOMATION (.btc domains)
    ("ai.btc", "sjfbb-7iaaa-aaaan-qz6hq-cai.icp0.io"),               // AI Services
    
    // 🎭 ENTERTAINMENT & LIFESTYLE (.btc domains)
    ("meme.btc", "hhxh4-baaaa-aaaan-qz5wa-cai.icp0.io"),             // Meme Platform
    ("fun.btc", "hhxh4-baaaa-aaaan-qz5wa-cai.icp0.io"),              // Fun Platform
    
    // 🏛️ GOVERNANCE (.btc domains)
    ("dao.btc", "quypj-maaaa-aaaan-qz6ia-cai.icp0.io"),              // DAO Platform
    
    // � COMMERCIAL (.btc domains)
    ("shop.btc", "vzfue-giaaa-aaaao-a4oya-cai.icp0.io"),             // Commerce
    ("store.btc", "vzfue-giaaa-aaaao-a4oya-cai.icp0.io"),            // Store
    
    // 💎 GENERIC CRYPTO (.btc domains)
    ("crypto.btc", "gy7ul-cyaaa-aaaan-qz5sq-cai.icp0.io"),           // Generic Crypto
    ("defi.btc", "gy7ul-cyaaa-aaaan-qz5sq-cai.icp0.io"),             // DeFi Hub
    ("nft.btc", "vzfue-giaaa-aaaao-a4oya-cai.icp0.io"),              // NFT Hub
    ("web3.btc", "houma-xiaaa-aaaan-qz5xq-cai.icp0.io")              // Web3 Hub
];

// 🔗 POLYART DOMAIN REGISTRY CANISTER
private let POLYART_CANISTER_ID = "vzfue-giaaa-aaaao-a4oya-cai";

// 🌐 ENHANCED HTTP REQUEST HANDLER FOR ALL TLDs
public query func http_request(request: {
    method: Text;
    url: Text; 
    headers: [(Text, Text)];
    body: [Nat8];
}) : async {
    status_code: Nat16;
    headers: [(Text, Text)];
    body: [Nat8];
    streaming_strategy: ?{callback: shared () -> async ()};
} {
    
    let url = request.url;
    let host = getHostFromHeaders(request.headers);
    
    Debug.print("🌐 HTTP Request - URL: " # url # " Host: " # host);
    
    // Extract TLD and domain
    switch(extractDomainAndTLD(host)) {
        case(?{domain; tld}) {
            Debug.print("🎯 Domain detected: " # domain # "." # tld);
            return await handleDomainRequest(domain, tld, url);
        };
        case(null) {
            Debug.print("❌ Unsupported domain: " # host);
            return unsupportedDomainResponse(host);
        };
    }
};

// 🔍 EXTRACT DOMAIN AND TLD FROM HOST
private func extractDomainAndTLD(host: Text) : ?{domain: Text; tld: Text} {
    for (tld in SUPPORTED_TLDS.vals()) {
        let tldPattern = "." # tld;
        if (Text.endsWith(host, #text(tldPattern))) {
            let domain = Text.trimEnd(host, #text(tldPattern));
            return ?{domain = domain; tld = tld};
        };
    };
    null
};

// 📄 SERVE FRONTEND FILE (Direct HTML serving for premium domains)
private func serveFrontendFile(filePath: Text, domain: Text) : {
    status_code: Nat16;
    headers: [(Text, Text)];
    body: [Nat8];
    streaming_strategy: ?{callback: shared () -> async ()};
} {
    // Extract filename from full path
    let pathParts = Text.split(filePath, #char('/'));
    var fileName = "";
    for (part in pathParts) {
        fileName := part; // Get the last part (filename)
    };
    
    // Create redirect response to the frontend canister with the specific file
    let redirectUrl = "https://" # filePath;
    
    Debug.print("📄 Serving frontend file: " # fileName # " for domain: " # domain);
    
    {
        status_code = 302; // Temporary redirect
        headers = [
            ("Location", redirectUrl),
            ("Cache-Control", "public, max-age=300"), // 5 minutes cache
            ("X-Domain-Type", "premium-frontend"),
            ("X-Served-Domain", domain)
        ];
        body = Text.encodeUtf8("Redirecting to " # domain # " frontend...") |> Blob.toArray(_);
        streaming_strategy = null;
    }
};

// 🎯 HANDLE DOMAIN REQUEST (Main Routing Logic)
private func handleDomainRequest(domain: Text, tld: Text, url: Text) : async {
    status_code: Nat16;
    headers: [(Text, Text)];
    body: [Nat8];
    streaming_strategy: ?{callback: shared () -> async ()};
} {
    
    // 1. Check if it's an ecosystem domain (HIGHEST PRIORITY - All TLDs)
    let fullDomain = domain # "." # tld;
    for ((ecosystemDomain, targetCanister) in ECOSYSTEM_DOMAINS.vals()) {
        if (fullDomain == ecosystemDomain) {
            Debug.print("� Routing ecosystem domain: " # fullDomain # " → " # targetCanister);
            
            // Check if it's a frontend file path (contains .html)
            if (Text.contains(targetCanister, #text(".html"))) {
                Debug.print("📄 Serving frontend file for: " # fullDomain);
                return serveFrontendFile(targetCanister, fullDomain);
            } else {
                Debug.print("🔗 Redirecting to canister: " # fullDomain);
                return redirectTo("https://" # targetCanister # url);
            };
        };
    };
    
    // 2. Check if domain is registered in PolyArt
    switch(await verifyDomainRegistration(fullDomain)) {
        case(#registered(owner)) {
            Debug.print("✅ Domain registered: " # fullDomain # " Owner: " # debug_show(owner));
            return await serveDomainContent(domain, tld, url, owner);
        };
        case(#available) {
            Debug.print("🔓 Domain available: " # fullDomain);
            return domainAvailableForPurchase(fullDomain);
        };
        case(#error(msg)) {
            Debug.print("❌ Error checking domain: " # msg);
            return errorResponse("Domain verification failed: " # msg);
        };
    }
};

// ✅ VERIFY DOMAIN REGISTRATION WITH POLYART
private func verifyDomainRegistration(fullDomain: Text) : async {
    #registered: Principal;
    #available;
    #error: Text;
} {
    try {
        // Call PolyArt canister to check domain ownership
        let polyartActor = actor(POLYART_CANISTER_ID) : actor {
            getDomainOwner: query (Text) -> async ?Principal;
            isDomainRegistered: query (Text) -> async Bool;
        };
        
        switch(await polyartActor.getDomainOwner(fullDomain)) {
            case(?owner) { #registered(owner) };
            case(null) {
                // Double-check if domain is registered but owner lookup failed
                let isRegistered = await polyartActor.isDomainRegistered(fullDomain);
                if (isRegistered) {
                    #error("Domain registered but owner lookup failed");
                } else {
                    #available
                }
            };
        };
    } catch (error) {
        #error("Failed to connect to domain registry: " # debug_show(error))
    }
}

// 🏗️ SERVE DOMAIN CONTENT (User's Website or Default)
private func serveDomainContent(domain: Text, tld: Text, url: Text, owner: Principal) : async {
    status_code: Nat16;
    headers: [(Text, Text)];
    body: [Nat8];
    streaming_strategy: ?{callback: shared () -> async ()};
} {
    let fullDomain = domain # "." # tld;
    
    // Check if user has configured a website
    for ((websiteId, website) in websites.entries()) {
        if (website.domain == fullDomain and website.isPublished) {
            Debug.print("🌐 Serving custom website for: " # fullDomain);
            return serveCustomWebsite(website, url);
        };
    };
    
    // No custom website configured - show default domain page
    Debug.print("📄 Serving default page for: " # fullDomain);
    return defaultDomainPage(fullDomain, owner);
};

// 🎨 SERVE CUSTOM WEBSITE
private func serveCustomWebsite(website: Website, url: Text) : {
    status_code: Nat16;
    headers: [(Text, Text)];
    body: [Nat8];
    streaming_strategy: ?{callback: shared () -> async ()};
} {
    let html = "<!DOCTYPE html><html><head>" #
              "<title>" # website.settings.seoTitle # "</title>" #
              "<meta name=\"description\" content=\"" # website.settings.seoDescription # "\">" #
              "<meta name=\"viewport\" content=\"width=device-width, initial-scale=1.0\">" #
              "<style>" # website.content.css # "</style>" #
              "</head><body>" # website.content.html #
              "<script>" # website.content.js # "</script>" #
              "</body></html>";
    
    return {
        status_code = 200;
        headers = [
            ("content-type", "text/html; charset=utf-8"),
            ("cache-control", "public, max-age=3600")
        ];
        body = Text.encodeUtf8(html);
        streaming_strategy = null;
    };
}

// 🏠 DEFAULT DOMAIN PAGE (For registered domains without websites)
private func defaultDomainPage(domain: Text, owner: Principal) : {
    status_code: Nat16;
    headers: [(Text, Text)];
    body: [Nat8];
    streaming_strategy: ?{callback: shared () -> async ()};
} {
    let html = "<!DOCTYPE html><html><head>" #
              "<title>" # domain # " - Polyglot Domain</title>" #
              "<meta name=\"viewport\" content=\"width=device-width, initial-scale=1.0\">" #
              "<style>" #
              "body { font-family: Arial, sans-serif; text-align: center; padding: 50px; background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); color: white; }" #
              ".container { max-width: 600px; margin: 0 auto; }" #
              "h1 { font-size: 3em; margin-bottom: 20px; }" #
              ".domain { color: #FFD700; }" #
              "p { font-size: 1.2em; margin-bottom: 30px; }" #
              ".button { display: inline-block; padding: 15px 30px; background: #FFD700; color: #333; text-decoration: none; border-radius: 25px; font-weight: bold; transition: transform 0.2s; }" #
              ".button:hover { transform: scale(1.05); }" #
              "</style></head><body>" #
              "<div class=\"container\">" #
              "<h1>🌐 <span class=\"domain\">" # domain # "</span></h1>" #
              "<p>This domain is registered in the Polyglot Domain Registry</p>" #
              "<p>Owner: " # debug_show(owner) # "</p>" #
              "<a href=\"https://polyglot.fi/domains\" class=\"button\">🏗️ Build Your Website</a>" #
              "</div></body></html>";
    
    return {
        status_code = 200;
        headers = [("content-type", "text/html; charset=utf-8")];
        body = Text.encodeUtf8(html);
        streaming_strategy = null;
    };
}

// 🛒 DOMAIN AVAILABLE FOR PURCHASE
private func domainAvailableForPurchase(domain: Text) : {
    status_code: Nat16;
    headers: [(Text, Text)];
    body: [Nat8];
    streaming_strategy: ?{callback: shared () -> async ()};
} {
    let html = "<!DOCTYPE html><html><head>" #
              "<title>" # domain # " - Available for Purchase</title>" #
              "<meta name=\"viewport\" content=\"width=device-width, initial-scale=1.0\">" #
              "<style>" #
              "body { font-family: Arial, sans-serif; text-align: center; padding: 50px; background: linear-gradient(135deg, #11998e 0%, #38ef7d 100%); color: white; }" #
              ".container { max-width: 600px; margin: 0 auto; }" #
              "h1 { font-size: 3em; margin-bottom: 20px; }" #
              ".domain { color: #FFD700; animation: pulse 2s infinite; }" #
              "@keyframes pulse { 0% { transform: scale(1); } 50% { transform: scale(1.05); } 100% { transform: scale(1); } }" #
              "p { font-size: 1.2em; margin-bottom: 30px; }" #
              ".button { display: inline-block; padding: 15px 30px; background: #FFD700; color: #333; text-decoration: none; border-radius: 25px; font-weight: bold; margin: 10px; transition: transform 0.2s; }" #
              ".button:hover { transform: scale(1.05); }" #
              "</style></head><body>" #
              "<div class=\"container\">" #
              "<h1>🌟 <span class=\"domain\">" # domain # "</span> is Available!</h1>" #
              "<p>Register this domain now and own it forever on the Internet Computer</p>" #
              "<a href=\"https://polyglot.fi/domains?domain=" # domain # "\" class=\"button\">💎 Register Domain</a>" #
              "<a href=\"https://polyglot.fi/domains\" class=\"button\">🌐 Browse All Domains</a>" #
              "</div></body></html>";
    
    return {
        status_code = 200;
        headers = [("content-type", "text/html; charset=utf-8")];
        body = Text.encodeUtf8(html);
        streaming_strategy = null;
    };
}

// ❌ ERROR RESPONSES
private func unsupportedDomainResponse(host: Text) : {
    status_code: Nat16;
    headers: [(Text, Text)];
    body: [Nat8];
    streaming_strategy: ?{callback: shared () -> async ()};
} {
    let html = "<!DOCTYPE html><html><head><title>Domain Not Supported</title></head>" #
              "<body><h1>❌ Domain Not Supported</h1>" #
              "<p>The domain <strong>" # host # "</strong> is not supported by Polyglot Domain Registry.</p>" #
              "<p>Supported TLDs: .zen, .btc, .eth, .sol, .icp, .defi, .nft, .dao, and 26 more!</p>" #
              "<a href=\"https://polyglot.fi/domains\">🌐 Browse Available Domains</a>" #
              "</body></html>";
    
    return {
        status_code = 404;
        headers = [("content-type", "text/html; charset=utf-8")];
        body = Text.encodeUtf8(html);
        streaming_strategy = null;
    };
}

private func errorResponse(message: Text) : {
    status_code: Nat16;
    headers: [(Text, Text)];
    body: [Nat8];
    streaming_strategy: ?{callback: shared () -> async ()};
} {
    return {
        status_code = 500;
        headers = [("content-type", "text/plain")];
        body = Text.encodeUtf8("Error: " # message);
        streaming_strategy = null;
    };
}

// 🔄 REDIRECT HELPER
private func redirectTo(destination: Text) : {
    status_code: Nat16;
    headers: [(Text, Text)];
    body: [Nat8];
    streaming_strategy: ?{callback: shared () -> async ()};
} {
    return {
        status_code = 302;
        headers = [
            ("location", destination),
            ("content-type", "text/html")
        ];
        body = Text.encodeUtf8("<html><body>Redirecting to " # destination # "</body></html>");
        streaming_strategy = null;
    };
}

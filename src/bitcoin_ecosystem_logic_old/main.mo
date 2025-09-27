// 🟠 BITCOIN ECOSYSTEM CANISTER - satoshi.btc
// Comprehensive Bitcoin Layer 2, Fork & Infrastructure Directory
// The ultimate Bitcoin ecosystem reference powered by Internet Computer

import Debug "mo:base/Debug";
import HashMap "mo:base/HashMap";
import Text "mo:base/Text";
import Array "mo:base/Array";
import Iter "mo:base/Iter";
import Time "mo:base/Time";
import Result "mo:base/Result";

actor BitcoinEcosystem {

    // Types for Bitcoin ecosystem projects
    public type ProjectCategory = {
        #Layer2;
        #Sidechain;
        #Fork;
        #Privacy;
        #Infrastructure;
        #DeFi;
        #Wrapped;
        #Lightning;
        #Ordinals;
    };

    public type BitcoinProject = {
        id: Text;
        name: Text;
        symbol: Text;
        category: ProjectCategory;
        description: Text;
        website: Text;
        marketCap: ?Nat;
        isActive: Bool;
        launchDate: Text;
        features: [Text];
    };

    public type ProjectStats = {
        totalProjects: Nat;
        activeProjects: Nat;
        categoryCounts: [(ProjectCategory, Nat)];
        lastUpdated: Int;
    };

    // State variables
    private stable var projectEntries: [(Text, BitcoinProject)] = [];
    private var projects = HashMap.fromIter<Text, BitcoinProject>(
        projectEntries.vals(), 10, Text.equal, Text.hash
    );

    // Initialize with core Bitcoin ecosystem projects
    private func initializeProjects() {
        // Lightning Network
        projects.put("lightning", {
            id = "lightning";
            name = "Lightning Network";
            symbol = "LN";
            category = #Lightning;
            description = "Layer 2 payment channel network for instant Bitcoin transactions";
            website = "https://lightning.network";
            marketCap = null;
            isActive = true;
            launchDate = "2018";
            features = ["Instant payments", "Micropayments", "Scalability"];
        });

        // Liquid Network
        projects.put("liquid", {
            id = "liquid";
            name = "Liquid Network";
            symbol = "L-BTC";
            category = #Sidechain;
            description = "Federated sidechain for fast, confidential Bitcoin transactions";
            website = "https://liquid.net";
            marketCap = null;
            isActive = true;
            launchDate = "2018";
            features = ["Confidential transactions", "Issued assets", "2-minute blocks"];
        });

        // Stacks
        projects.put("stacks", {
            id = "stacks";
            name = "Stacks";
            symbol = "STX";
            category = #Layer2;
            description = "Smart contracts and DApps anchored to Bitcoin security";
            website = "https://stacks.co";
            marketCap = ?2500000000; // ~$2.5B example
            isActive = true;
            launchDate = "2021";
            features = ["Smart contracts", "DeFi", "NFTs", "Proof of Transfer"];
        });

        // Bitcoin Cash
        projects.put("bitcoin-cash", {
            id = "bitcoin-cash";
            name = "Bitcoin Cash";
            symbol = "BCH";
            category = #Fork;
            description = "Bitcoin fork with increased block size for faster transactions";
            website = "https://bitcoincash.org";
            marketCap = ?8000000000; // ~$8B example
            isActive = true;
            launchDate = "2017";
            features = ["32MB blocks", "Low fees", "Fast confirmations"];
        });

        // RSK
        projects.put("rsk", {
            id = "rsk";
            name = "RSK (Rootstock)";
            symbol = "RBTC";
            category = #Sidechain;
            description = "Smart contract platform secured by Bitcoin's hashpower";
            website = "https://rsk.co";
            marketCap = null;
            isActive = true;
            launchDate = "2018";
            features = ["EVM compatible", "Merge-mining", "Smart contracts"];
        });

        // Add more projects...
        addWrappedBitcoinProjects();
        addPrivacyProjects();
        addOrdinalsProjects();
    };

    private func addWrappedBitcoinProjects() {
        projects.put("wbtc", {
            id = "wbtc";
            name = "Wrapped Bitcoin";
            symbol = "WBTC";
            category = #Wrapped;
            description = "Bitcoin on Ethereum blockchain for DeFi applications";
            website = "https://wbtc.network";
            marketCap = ?15000000000; // ~$15B example
            isActive = true;
            launchDate = "2019";
            features = ["ERC-20 token", "DeFi integration", "1:1 Bitcoin backing"];
        });

        projects.put("ckbtc", {
            id = "ckbtc";
            name = "Chain-key Bitcoin";
            symbol = "ckBTC";
            category = #Wrapped;
            description = "Bitcoin on Internet Computer with no bridge required";
            website = "https://internetcomputer.org";
            marketCap = ?1000000000; // ~$1B example
            isActive = true;
            launchDate = "2023";
            features = ["Native integration", "No bridges", "Smart contracts"];
        });
    };

    private func addPrivacyProjects() {
        projects.put("monero", {
            id = "monero";
            name = "Monero";
            symbol = "XMR";
            category = #Privacy;
            description = "Privacy-focused cryptocurrency with ring signatures";
            website = "https://getmonero.org";
            marketCap = ?3000000000; // ~$3B example
            isActive = true;
            launchDate = "2014";
            features = ["Ring signatures", "Stealth addresses", "Privacy by default"];
        });

        projects.put("zcash", {
            id = "zcash";
            name = "Zcash";
            symbol = "ZEC";
            category = #Privacy;
            description = "Privacy coin using zero-knowledge proofs";
            website = "https://z.cash";
            marketCap = ?800000000; // ~$800M example
            isActive = true;
            launchDate = "2016";
            features = ["zk-SNARKs", "Selective disclosure", "Privacy optional"];
        });
    };

    private func addOrdinalsProjects() {
        projects.put("ordinals", {
            id = "ordinals";
            name = "Ordinals Protocol";
            symbol = "ORD";
            category = #Ordinals;
            description = "NFT inscriptions directly on Bitcoin blockchain";
            website = "https://ordinals.com";
            marketCap = null;
            isActive = true;
            launchDate = "2023";
            features = ["Bitcoin NFTs", "Inscriptions", "Satoshi numbering"];
        });

        projects.put("brc20", {
            id = "brc20";
            name = "BRC-20 Tokens";
            symbol = "BRC20";
            category = #Ordinals;
            description = "Fungible tokens on Bitcoin using Ordinals";
            website = "https://domo-2.gitbook.io/brc-20-experiment/";
            marketCap = null;
            isActive = true;
            launchDate = "2023";
            features = ["Bitcoin tokens", "JSON inscriptions", "Experimental"];
        });
    };

    // Public functions
    public func getAllProjects(): async [BitcoinProject] {
        if (projects.size() == 0) {
            initializeProjects();
        };
        Iter.toArray(projects.vals())
    };

    public func getProjectsByCategory(category: ProjectCategory): async [BitcoinProject] {
        if (projects.size() == 0) {
            initializeProjects();
        };
        
        let filtered = Iter.filter(projects.vals(), func(project: BitcoinProject): Bool {
            project.category == category
        });
        Iter.toArray(filtered)
    };

    public func getProject(id: Text): async ?BitcoinProject {
        if (projects.size() == 0) {
            initializeProjects();
        };
        projects.get(id)
    };

    public func getStats(): async ProjectStats {
        if (projects.size() == 0) {
            initializeProjects();
        };

        let allProjects = Iter.toArray(projects.vals());
        let activeCount = Array.foldLeft<BitcoinProject, Nat>(
            allProjects, 0, func(acc, project) = if (project.isActive) acc + 1 else acc
        );

        // Count by category
        let categoryCounts = [
            (#Layer2, countByCategory(#Layer2)),
            (#Sidechain, countByCategory(#Sidechain)),
            (#Fork, countByCategory(#Fork)),
            (#Privacy, countByCategory(#Privacy)),
            (#Infrastructure, countByCategory(#Infrastructure)),
            (#DeFi, countByCategory(#DeFi)),
            (#Wrapped, countByCategory(#Wrapped)),
            (#Lightning, countByCategory(#Lightning)),
            (#Ordinals, countByCategory(#Ordinals)),
        ];

        {
            totalProjects = projects.size();
            activeProjects = activeCount;
            categoryCounts = categoryCounts;
            lastUpdated = Time.now();
        }
    };

    private func countByCategory(category: ProjectCategory): Nat {
        let filtered = Iter.filter(projects.vals(), func(project: BitcoinProject): Bool {
            project.category == category
        });
        Iter.size(filtered)
    };

    public func addProject(project: BitcoinProject): async Result.Result<Text, Text> {
        switch (projects.get(project.id)) {
            case (?existing) {
                #err("Project with ID already exists: " # project.id)
            };
            case null {
                projects.put(project.id, project);
                #ok("Project added successfully: " # project.name)
            };
        }
    };

    public func updateProject(id: Text, project: BitcoinProject): async Result.Result<Text, Text> {
        switch (projects.get(id)) {
            case null {
                #err("Project not found: " # id)
            };
            case (?existing) {
                projects.put(id, project);
                #ok("Project updated successfully: " # project.name)
            };
        }
    };

    public func searchProjects(query: Text): async [BitcoinProject] {
        if (projects.size() == 0) {
            initializeProjects();
        };

        let lowerQuery = Text.map(query, func(c: Char): Char {
            if (c >= 'A' and c <= 'Z') {
                Char.fromNat32(Char.toNat32(c) + 32)
            } else { c }
        });

        let filtered = Iter.filter(projects.vals(), func(project: BitcoinProject): Bool {
            let lowerName = Text.map(project.name, func(c: Char): Char {
                if (c >= 'A' and c <= 'Z') {
                    Char.fromNat32(Char.toNat32(c) + 32)
                } else { c }
            });
            let lowerSymbol = Text.map(project.symbol, func(c: Char): Char {
                if (c >= 'A' and c <= 'Z') {
                    Char.fromNat32(Char.toNat32(c) + 32)
                } else { c }
            });
            
            Text.contains(lowerName, #text lowerQuery) or 
            Text.contains(lowerSymbol, #text lowerQuery) or
            Text.contains(project.description, #text query)
        });
        
        Iter.toArray(filtered)
    };

    // System functions
    system func preupgrade() {
        projectEntries := Iter.toArray(projects.entries());
    };

    system func postupgrade() {
        projectEntries := [];
        if (projects.size() == 0) {
            initializeProjects();
        };
    };

    // Health check
    public func health(): async Text {
        "🟠 Bitcoin Ecosystem Canister - Running on satoshi.btc domain"
    };
}

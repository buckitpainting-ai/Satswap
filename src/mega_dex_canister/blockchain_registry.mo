/**
 * Blockchain Registry Module
 *
 * This module provides a comprehensive registry of all supported blockchains,
 * including their properties, RPC endpoints, and other relevant information.
 * It serves as the central repository for blockchain metadata in the Mega DEX system.
 */

import Array "mo:base/Array";
import Buffer "mo:base/Buffer";
import Debug "mo:base/Debug";
import HashMap "mo:base/HashMap";
import Iter "mo:base/Iter";
import Nat "mo:base/Nat";
import Option "mo:base/Option";
import Text "mo:base/Text";
import Time "mo:base/Time";
import TrieMap "mo:base/TrieMap";

module {
    public type ChainId = Text;
    
    public type NetworkType = {
        #mainnet;
        #testnet;
        #devnet;
        #localnet;
        #custom: Text;
    };
    
    public type ConsensusType = {
        #ProofOfWork;
        #ProofOfStake;
        #DelegatedProofOfStake;
        #ProofOfAuthority;
        #ProofOfHistory;
        #Practical_Byzantine_Fault_Tolerance;
        #Delegated_Byzantine_Fault_Tolerance;
        #Avalanche_Consensus;
        #Other: Text;
    };
    
    public type VMType = {
        #EVM;
        #CosmWasm;
        #MoveVM;
        #SolanaVM;
        #WebAssembly;
        #NativeVM;
        #Michelson;
        #Plutus;
        #Other: Text;
    };
    
    public type RpcEndpoint = {
        url: Text;
        provider: Text;
        isPublic: Bool;
        isFree: Bool;
        reliability: Float; // 0.0-1.0 score
        rateLimitPerSecond: ?Nat;
        supportsWebsocket: Bool;
    };
    
    public type BlockchainProperties = {
        chainId: ChainId;
        name: Text;
        symbol: Text;
        blockTime: Nat; // Average block time in seconds
        finality: Nat; // Estimated time to finality in seconds
        networkType: NetworkType;
        consensusType: ConsensusType;
        vmType: VMType;
        isEVMCompatible: Bool;
        nativeToken: Text;
        gasToken: Text;
        maxTPS: ?Nat;
        isActive: Bool;
        decimals: Nat;
        logoUrl: ?Text;
        websiteUrl: ?Text;
        explorerUrls: [Text];
        docs: ?Text;
        primaryColor: ?Text;
        secondaryColor: ?Text;
        launchDate: ?Time.Time;
        isBridgeable: Bool;
        bridgePartners: [Text]; // Chain IDs of direct bridge partners
    };
    
    public type BlockchainRecord = {
        properties: BlockchainProperties;
        rpcEndpoints: [RpcEndpoint];
        supportedTokenStandards: [Text];
        supportedWallets: [Text];
        estimatedUserBase: ?Nat;
        tvl: ?Float; // Total value locked in USD
        dexCount: Nat; // Number of DEXes supported
        marketCap: ?Float; // In USD
        lastUpdated: Time.Time;
        description: Text;
        tags: [Text];
    };
    
    public class BlockchainRegistry() {
        private let blockchains = TrieMap.TrieMap<ChainId, BlockchainRecord>(Text.equal, Text.hash);
        private var lastUpdate = Time.now();
        
        // Add a blockchain to the registry
        public func addBlockchain(chain: BlockchainRecord) : () {
            blockchains.put(chain.properties.chainId, chain);
            lastUpdate := Time.now();
        };
        
        // Update an existing blockchain record
        public func updateBlockchain(chainId: ChainId, chain: BlockchainRecord) : () {
            blockchains.put(chainId, chain);
            lastUpdate := Time.now();
        };
        
        // Get a specific blockchain by ID
        public func getBlockchain(chainId: ChainId) : ?BlockchainRecord {
            blockchains.get(chainId)
        };
        
        // Get all blockchains
        public func getAllBlockchains() : [BlockchainRecord] {
            Iter.toArray(Iter.map(blockchains.vals(), func (r : BlockchainRecord) : BlockchainRecord { r }))
        };
        
        // Get blockchains by network type
        public func getBlockchainsByNetworkType(networkType: NetworkType) : [BlockchainRecord] {
            Iter.toArray(
                Iter.filter(
                    blockchains.vals(),
                    func (r: BlockchainRecord) : Bool {
                        // Compare network types
                        switch (networkType, r.properties.networkType) {
                            case (#mainnet, #mainnet) { true };
                            case (#testnet, #testnet) { true };
                            case (#devnet, #devnet) { true };
                            case (#localnet, #localnet) { true };
                            case (#custom(c1), #custom(c2)) { c1 == c2 };
                            case (_, _) { false };
                        }
                    }
                )
            )
        };
        
        // Get EVM compatible blockchains
        public func getEVMCompatibleBlockchains() : [BlockchainRecord] {
            Iter.toArray(
                Iter.filter(
                    blockchains.vals(),
                    func (r: BlockchainRecord) : Bool {
                        r.properties.isEVMCompatible
                    }
                )
            )
        };
        
        // Get blockchains by VM type
        public func getBlockchainsByVMType(vmType: VMType) : [BlockchainRecord] {
            Iter.toArray(
                Iter.filter(
                    blockchains.vals(),
                    func (r: BlockchainRecord) : Bool {
                        // Compare VM types
                        switch (vmType, r.properties.vmType) {
                            case (#EVM, #EVM) { true };
                            case (#CosmWasm, #CosmWasm) { true };
                            case (#MoveVM, #MoveVM) { true };
                            case (#SolanaVM, #SolanaVM) { true };
                            case (#WebAssembly, #WebAssembly) { true };
                            case (#NativeVM, #NativeVM) { true };
                            case (#Michelson, #Michelson) { true };
                            case (#Plutus, #Plutus) { true };
                            case (#Other(o1), #Other(o2)) { o1 == o2 };
                            case (_, _) { false };
                        }
                    }
                )
            )
        };
        
        // Get active blockchains
        public func getActiveBlockchains() : [BlockchainRecord] {
            Iter.toArray(
                Iter.filter(
                    blockchains.vals(),
                    func (r: BlockchainRecord) : Bool {
                        r.properties.isActive
                    }
                )
            )
        };
        
        // Get bridgeable blockchains
        public func getBridgeableBlockchains() : [BlockchainRecord] {
            Iter.toArray(
                Iter.filter(
                    blockchains.vals(),
                    func (r: BlockchainRecord) : Bool {
                        r.properties.isBridgeable
                    }
                )
            )
        };
        
        // Get blockchains bridgeable with a specific chain
        public func getBridgeableWithChain(chainId: ChainId) : [BlockchainRecord] {
            Iter.toArray(
                Iter.filter(
                    blockchains.vals(),
                    func (r: BlockchainRecord) : Bool {
                        r.properties.isBridgeable and
                        Array.find<Text>(
                            r.properties.bridgePartners,
                            func (id: Text) : Bool { id == chainId }
                        ) != null
                    }
                )
            )
        };
        
        // Get reliable RPC endpoint for a chain
        public func getBestRpcEndpoint(chainId: ChainId) : ?RpcEndpoint {
            switch (blockchains.get(chainId)) {
                case (null) { null };
                case (?record) {
                    if (record.rpcEndpoints.size() == 0) {
                        return null;
                    };
                    
                    // Find the most reliable endpoint
                    var bestEndpoint = record.rpcEndpoints[0];
                    var bestReliability = bestEndpoint.reliability;
                    
                    for (endpoint in record.rpcEndpoints.vals()) {
                        if (endpoint.reliability > bestReliability) {
                            bestEndpoint := endpoint;
                            bestReliability := endpoint.reliability;
                        }
                    };
                    
                    ?bestEndpoint
                };
            }
        };
        
        // Initialize with predefined blockchains
        public func initializePredefinedBlockchains() {
            // Add major blockchains
            addEthereumMainnet();
            addBinanceSmartChain();
            addPolygon();
            addAvalanche();
            addSolana();
            addInternetComputer();
            addArbitrum();
            addOptimism();
            addFantom();
            addNear();
        };
        
        // Get registry stats
        public func getRegistryStats() : { totalChains : Nat; activeChains : Nat; evmChains : Nat; lastUpdate : Time.Time } {
            let active = getActiveBlockchains().size();
            let evm = getEVMCompatibleBlockchains().size();
            
            {
                totalChains = blockchains.size();
                activeChains = active;
                evmChains = evm;
                lastUpdate = lastUpdate;
            }
        };
        
        // Helper functions to add specific blockchains
        
        private func addEthereumMainnet() {
            let record : BlockchainRecord = {
                properties = {
                    chainId = "1";
                    name = "Ethereum";
                    symbol = "ETH";
                    blockTime = 12;
                    finality = 360; // ~60 blocks
                    networkType = #mainnet;
                    consensusType = #ProofOfStake;
                    vmType = #EVM;
                    isEVMCompatible = true;
                    nativeToken = "ETH";
                    gasToken = "ETH";
                    maxTPS = ?15;
                    isActive = true;
                    decimals = 18;
                    logoUrl = ?"https://ethereum.org/eth-logo.svg";
                    websiteUrl = ?"https://ethereum.org";
                    explorerUrls = ["https://etherscan.io"];
                    docs = ?"https://ethereum.org/developers/docs";
                    primaryColor = ?"#627EEA";
                    secondaryColor = ?"#16181A";
                    launchDate = ?1438214400000000000; // July 30, 2015
                    isBridgeable = true;
                    bridgePartners = ["137", "43114", "42161", "10", "250", "56"];
                };
                rpcEndpoints = [
                    {
                        url = "https://eth-mainnet.alchemyapi.io/v2/";
                        provider = "Alchemy";
                        isPublic = false;
                        isFree = false;
                        reliability = 0.99;
                        rateLimitPerSecond = ?300;
                        supportsWebsocket = true;
                    },
                    {
                        url = "https://mainnet.infura.io/v3/";
                        provider = "Infura";
                        isPublic = false;
                        isFree = false;
                        reliability = 0.98;
                        rateLimitPerSecond = ?100;
                        supportsWebsocket = true;
                    },
                    {
                        url = "https://cloudflare-eth.com";
                        provider = "Cloudflare";
                        isPublic = true;
                        isFree = true;
                        reliability = 0.95;
                        rateLimitPerSecond = ?50;
                        supportsWebsocket = false;
                    }
                ];
                supportedTokenStandards = ["ERC-20", "ERC-721", "ERC-1155"];
                supportedWallets = ["MetaMask", "Coinbase Wallet", "Trust Wallet", "Ledger", "Trezor"];
                estimatedUserBase = ?100000000;
                tvl = ?50000000000.0;
                dexCount = 50;
                marketCap = ?350000000000.0;
                lastUpdated = Time.now();
                description = "Ethereum is a decentralized, open-source blockchain with smart contract functionality. Ether is the native cryptocurrency of the platform.";
                tags = ["Layer 1", "Smart Contracts", "DeFi", "NFT"];
            };
            
            blockchains.put("1", record);
        };
        
        private func addBinanceSmartChain() {
            let record : BlockchainRecord = {
                properties = {
                    chainId = "56";
                    name = "BNB Chain";
                    symbol = "BNB";
                    blockTime = 3;
                    finality = 45; // ~15 blocks
                    networkType = #mainnet;
                    consensusType = #ProofOfStaked_Authority;
                    vmType = #EVM;
                    isEVMCompatible = true;
                    nativeToken = "BNB";
                    gasToken = "BNB";
                    maxTPS = ?300;
                    isActive = true;
                    decimals = 18;
                    logoUrl = ?"https://cryptologos.cc/logos/bnb-bnb-logo.svg";
                    websiteUrl = ?"https://www.bnbchain.org";
                    explorerUrls = ["https://bscscan.com"];
                    docs = ?"https://docs.bnbchain.org/";
                    primaryColor = ?"#F3BA2F";
                    secondaryColor = ?"#000000";
                    launchDate = ?1599177600000000000; // Sept 4, 2020
                    isBridgeable = true;
                    bridgePartners = ["1", "137", "43114", "250", "42161"];
                };
                rpcEndpoints = [
                    {
                        url = "https://bsc-dataseed1.binance.org";
                        provider = "Binance";
                        isPublic = true;
                        isFree = true;
                        reliability = 0.97;
                        rateLimitPerSecond = ?100;
                        supportsWebsocket = false;
                    },
                    {
                        url = "https://bsc-dataseed2.binance.org";
                        provider = "Binance";
                        isPublic = true;
                        isFree = true;
                        reliability = 0.96;
                        rateLimitPerSecond = ?100;
                        supportsWebsocket = false;
                    }
                ];
                supportedTokenStandards = ["BEP-20", "BEP-721", "BEP-1155"];
                supportedWallets = ["MetaMask", "Trust Wallet", "Binance Chain Wallet", "SafePal"];
                estimatedUserBase = ?80000000;
                tvl = ?8000000000.0;
                dexCount = 30;
                marketCap = ?40000000000.0;
                lastUpdated = Time.now();
                description = "BNB Chain (formerly Binance Smart Chain) is a blockchain network built for running smart contract-based applications with high performance and low fees.";
                tags = ["Layer 1", "Smart Contracts", "DeFi", "CEX Chain"];
            };
            
            blockchains.put("56", record);
        };
        
        private func addPolygon() {
            let record : BlockchainRecord = {
                properties = {
                    chainId = "137";
                    name = "Polygon";
                    symbol = "MATIC";
                    blockTime = 2;
                    finality = 256; // ~128 blocks
                    networkType = #mainnet;
                    consensusType = #ProofOfStake;
                    vmType = #EVM;
                    isEVMCompatible = true;
                    nativeToken = "MATIC";
                    gasToken = "MATIC";
                    maxTPS = ?7000;
                    isActive = true;
                    decimals = 18;
                    logoUrl = ?"https://polygon.technology/logos/polygon-logo.svg";
                    websiteUrl = ?"https://polygon.technology";
                    explorerUrls = ["https://polygonscan.com"];
                    docs = ?"https://docs.polygon.technology";
                    primaryColor = ?"#8247E5";
                    secondaryColor = ?"#111111";
                    launchDate = ?1590969600000000000; // June 1, 2020
                    isBridgeable = true;
                    bridgePartners = ["1", "56", "43114", "250"];
                };
                rpcEndpoints = [
                    {
                        url = "https://polygon-mainnet.infura.io/v3/";
                        provider = "Infura";
                        isPublic = false;
                        isFree = false;
                        reliability = 0.98;
                        rateLimitPerSecond = ?100;
                        supportsWebsocket = true;
                    },
                    {
                        url = "https://polygon-rpc.com";
                        provider = "Polygon";
                        isPublic = true;
                        isFree = true;
                        reliability = 0.96;
                        rateLimitPerSecond = ?50;
                        supportsWebsocket = false;
                    }
                ];
                supportedTokenStandards = ["ERC-20", "ERC-721", "ERC-1155"];
                supportedWallets = ["MetaMask", "Trust Wallet", "Coinbase Wallet"];
                estimatedUserBase = ?60000000;
                tvl = ?3000000000.0;
                dexCount = 20;
                marketCap = ?12000000000.0;
                lastUpdated = Time.now();
                description = "Polygon is a protocol and a framework for building and connecting Ethereum-compatible blockchain networks.";
                tags = ["Layer 2", "Scaling", "DeFi", "NFT", "Gaming"];
            };
            
            blockchains.put("137", record);
        };
        
        private func addAvalanche() {
            let record : BlockchainRecord = {
                properties = {
                    chainId = "43114";
                    name = "Avalanche";
                    symbol = "AVAX";
                    blockTime = 3;
                    finality = 3; // Instant finality
                    networkType = #mainnet;
                    consensusType = #Avalanche_Consensus;
                    vmType = #EVM;
                    isEVMCompatible = true;
                    nativeToken = "AVAX";
                    gasToken = "AVAX";
                    maxTPS = ?4500;
                    isActive = true;
                    decimals = 18;
                    logoUrl = ?"https://www.avax.network/avax-logo.svg";
                    websiteUrl = ?"https://www.avax.network";
                    explorerUrls = ["https://snowtrace.io"];
                    docs = ?"https://docs.avax.network";
                    primaryColor = ?"#E84142";
                    secondaryColor = ?"#111111";
                    launchDate = ?1600732800000000000; // Sept 22, 2020
                    isBridgeable = true;
                    bridgePartners = ["1", "56", "137", "250"];
                };
                rpcEndpoints = [
                    {
                        url = "https://api.avax.network/ext/bc/C/rpc";
                        provider = "Avalanche";
                        isPublic = true;
                        isFree = true;
                        reliability = 0.97;
                        rateLimitPerSecond = ?50;
                        supportsWebsocket = false;
                    },
                    {
                        url = "https://avalanche-mainnet.infura.io/v3/";
                        provider = "Infura";
                        isPublic = false;
                        isFree = false;
                        reliability = 0.98;
                        rateLimitPerSecond = ?100;
                        supportsWebsocket = true;
                    }
                ];
                supportedTokenStandards = ["ERC-20", "ERC-721", "ERC-1155"];
                supportedWallets = ["MetaMask", "Core Wallet", "Ledger"];
                estimatedUserBase = ?40000000;
                tvl = ?2000000000.0;
                dexCount = 15;
                marketCap = ?8000000000.0;
                lastUpdated = Time.now();
                description = "Avalanche is a layer one blockchain that functions as a platform for decentralized applications and custom blockchain networks.";
                tags = ["Layer 1", "Smart Contracts", "DeFi", "Subnets"];
            };
            
            blockchains.put("43114", record);
        };
        
        private func addSolana() {
            let record : BlockchainRecord = {
                properties = {
                    chainId = "solana";
                    name = "Solana";
                    symbol = "SOL";
                    blockTime = 0; // < 1 second
                    finality = 2; // ~2 seconds
                    networkType = #mainnet;
                    consensusType = #ProofOfHistory;
                    vmType = #SolanaVM;
                    isEVMCompatible = false;
                    nativeToken = "SOL";
                    gasToken = "SOL";
                    maxTPS = ?65000;
                    isActive = true;
                    decimals = 9;
                    logoUrl = ?"https://solana.com/branding/logo.svg";
                    websiteUrl = ?"https://solana.com";
                    explorerUrls = ["https://explorer.solana.com"];
                    docs = ?"https://docs.solana.com";
                    primaryColor = ?"#14F195";
                    secondaryColor = ?"#000000";
                    launchDate = ?1584230400000000000; // March 15, 2020
                    isBridgeable = true;
                    bridgePartners = ["1", "56"];
                };
                rpcEndpoints = [
                    {
                        url = "https://api.mainnet-beta.solana.com";
                        provider = "Solana Foundation";
                        isPublic = true;
                        isFree = true;
                        reliability = 0.96;
                        rateLimitPerSecond = ?20;
                        supportsWebsocket = true;
                    },
                    {
                        url = "https://solana-api.projectserum.com";
                        provider = "Project Serum";
                        isPublic = true;
                        isFree = true;
                        reliability = 0.95;
                        rateLimitPerSecond = ?20;
                        supportsWebsocket = false;
                    }
                ];
                supportedTokenStandards = ["SPL", "NFT"];
                supportedWallets = ["Phantom", "Solflare", "Glow", "Sollet"];
                estimatedUserBase = ?70000000;
                tvl = ?2800000000.0;
                dexCount = 10;
                marketCap = ?25000000000.0;
                lastUpdated = Time.now();
                description = "Solana is a high-performance blockchain supporting builders around the world creating crypto apps that scale.";
                tags = ["Layer 1", "High Performance", "DeFi", "NFT", "Gaming"];
            };
            
            blockchains.put("solana", record);
        };
        
        private func addInternetComputer() {
            let record : BlockchainRecord = {
                properties = {
                    chainId = "icp";
                    name = "Internet Computer";
                    symbol = "ICP";
                    blockTime = 1;
                    finality = 2;
                    networkType = #mainnet;
                    consensusType = #Practical_Byzantine_Fault_Tolerance;
                    vmType = #WebAssembly;
                    isEVMCompatible = false;
                    nativeToken = "ICP";
                    gasToken = "Cycles";
                    maxTPS = ?250000;
                    isActive = true;
                    decimals = 8;
                    logoUrl = ?"https://internetcomputer.org/img/IC_logo.svg";
                    websiteUrl = ?"https://internetcomputer.org";
                    explorerUrls = ["https://dashboard.internetcomputer.org"];
                    docs = ?"https://internetcomputer.org/docs";
                    primaryColor = ?"#3B00B9";
                    secondaryColor = ?"#FFFFFF";
                    launchDate = ?1620691200000000000; // May 10, 2021
                    isBridgeable = true;
                    bridgePartners = ["1"];
                };
                rpcEndpoints = [
                    {
                        url = "https://ic0.app";
                        provider = "DFINITY Foundation";
                        isPublic = true;
                        isFree = true;
                        reliability = 0.99;
                        rateLimitPerSecond = ?100;
                        supportsWebsocket = false;
                    },
                    {
                        url = "https://icp-api.io";
                        provider = "Community",
                        isPublic = true;
                        isFree = true;
                        reliability = 0.97;
                        rateLimitPerSecond = ?50;
                        supportsWebsocket = false;
                    }
                ];
                supportedTokenStandards = ["ICRC-1", "ICRC-2", "EXT", "DIP-20"];
                supportedWallets = ["Plug", "Internet Identity", "NFID", "Stoic"];
                estimatedUserBase = ?10000000;
                tvl = ?500000000.0;
                dexCount = 5;
                marketCap = ?3000000000.0;
                lastUpdated = Time.now();
                description = "The Internet Computer is a decentralized global compute network, created by the DFINITY Foundation, that runs smart contracts at web speed with unlimited capacity.";
                tags = ["Layer 1", "Smart Contracts", "Web3", "DeFi", "Scaling", "Web Hosting"];
            };
            
            blockchains.put("icp", record);
        };
        
        private func addArbitrum() {
            let record : BlockchainRecord = {
                properties = {
                    chainId = "42161";
                    name = "Arbitrum One";
                    symbol = "ETH";
                    blockTime = 0; // < 1 second
                    finality = 360; // Inherits from Ethereum
                    networkType = #mainnet;
                    consensusType = #ProofOfStake; // Inherits from Ethereum
                    vmType = #EVM;
                    isEVMCompatible = true;
                    nativeToken = "ETH";
                    gasToken = "ETH";
                    maxTPS = ?40000;
                    isActive = true;
                    decimals = 18;
                    logoUrl = ?"https://arbitrum.io/arbitrum-logo.svg";
                    websiteUrl = ?"https://arbitrum.io";
                    explorerUrls = ["https://arbiscan.io"];
                    docs = ?"https://developer.arbitrum.io";
                    primaryColor = ?"#28A0F0";
                    secondaryColor = ?"#0C2237";
                    launchDate = ?1630454400000000000; // Sept 1, 2021
                    isBridgeable = true;
                    bridgePartners = ["1", "137", "43114"];
                };
                rpcEndpoints = [
                    {
                        url = "https://arb1.arbitrum.io/rpc";
                        provider = "Arbitrum";
                        isPublic = true;
                        isFree = true;
                        reliability = 0.97;
                        rateLimitPerSecond = ?50;
                        supportsWebsocket = false;
                    },
                    {
                        url = "https://arbitrum-mainnet.infura.io/v3/";
                        provider = "Infura";
                        isPublic = false;
                        isFree = false;
                        reliability = 0.98;
                        rateLimitPerSecond = ?100;
                        supportsWebsocket = true;
                    }
                ];
                supportedTokenStandards = ["ERC-20", "ERC-721", "ERC-1155"];
                supportedWallets = ["MetaMask", "Trust Wallet", "Coinbase Wallet"];
                estimatedUserBase = ?15000000;
                tvl = ?2000000000.0;
                dexCount = 15;
                marketCap = null;
                lastUpdated = Time.now();
                description = "Arbitrum is a Layer 2 cryptocurrency platform that makes smart contracts scalable, fast, and private.";
                tags = ["Layer 2", "Scaling", "DeFi", "Optimistic Rollup"];
            };
            
            blockchains.put("42161", record);
        };
        
        private func addOptimism() {
            let record : BlockchainRecord = {
                properties = {
                    chainId = "10";
                    name = "Optimism";
                    symbol = "ETH";
                    blockTime = 2;
                    finality = 360; // Inherits from Ethereum
                    networkType = #mainnet;
                    consensusType = #ProofOfStake; // Inherits from Ethereum
                    vmType = #EVM;
                    isEVMCompatible = true;
                    nativeToken = "ETH";
                    gasToken = "ETH";
                    maxTPS = ?2000;
                    isActive = true;
                    decimals = 18;
                    logoUrl = ?"https://optimism.io/images/optimism-logo.svg";
                    websiteUrl = ?"https://optimism.io";
                    explorerUrls = ["https://optimistic.etherscan.io"];
                    docs = ?"https://community.optimism.io";
                    primaryColor = ?"#FF0420";
                    secondaryColor = ?"#FFFFFF";
                    launchDate = ?1622505600000000000; // June 1, 2021
                    isBridgeable = true;
                    bridgePartners = ["1", "137"];
                };
                rpcEndpoints = [
                    {
                        url = "https://mainnet.optimism.io";
                        provider = "Optimism";
                        isPublic = true;
                        isFree = true;
                        reliability = 0.97;
                        rateLimitPerSecond = ?50;
                        supportsWebsocket = false;
                    },
                    {
                        url = "https://optimism-mainnet.infura.io/v3/";
                        provider = "Infura";
                        isPublic = false;
                        isFree = false;
                        reliability = 0.98;
                        rateLimitPerSecond = ?100;
                        supportsWebsocket = true;
                    }
                ];
                supportedTokenStandards = ["ERC-20", "ERC-721", "ERC-1155"];
                supportedWallets = ["MetaMask", "Trust Wallet", "Coinbase Wallet"];
                estimatedUserBase = ?10000000;
                tvl = ?1000000000.0;
                dexCount = 10;
                marketCap = null;
                lastUpdated = Time.now();
                description = "Optimism is a Layer 2 Ethereum scaling solution that uses optimistic rollups to achieve lower fees and latency.";
                tags = ["Layer 2", "Scaling", "DeFi", "Optimistic Rollup"];
            };
            
            blockchains.put("10", record);
        };
        
        private func addFantom() {
            let record : BlockchainRecord = {
                properties = {
                    chainId = "250";
                    name = "Fantom Opera";
                    symbol = "FTM";
                    blockTime = 1;
                    finality = 1; // Instant finality
                    networkType = #mainnet;
                    consensusType = #Practical_Byzantine_Fault_Tolerance;
                    vmType = #EVM;
                    isEVMCompatible = true;
                    nativeToken = "FTM";
                    gasToken = "FTM";
                    maxTPS = ?10000;
                    isActive = true;
                    decimals = 18;
                    logoUrl = ?"https://fantom.foundation/fantom-logo.svg";
                    websiteUrl = ?"https://fantom.foundation";
                    explorerUrls = ["https://ftmscan.com"];
                    docs = ?"https://docs.fantom.foundation";
                    primaryColor = ?"#1969FF";
                    secondaryColor = ?"#000000";
                    launchDate = ?1577836800000000000; // Jan 1, 2020
                    isBridgeable = true;
                    bridgePartners = ["1", "56", "137", "43114"];
                };
                rpcEndpoints = [
                    {
                        url = "https://rpc.ftm.tools";
                        provider = "Fantom Foundation";
                        isPublic = true;
                        isFree = true;
                        reliability = 0.96;
                        rateLimitPerSecond = ?50;
                        supportsWebsocket = false;
                    },
                    {
                        url = "https://rpcapi.fantom.network";
                        provider = "Fantom Foundation";
                        isPublic = true;
                        isFree = true;
                        reliability = 0.97;
                        rateLimitPerSecond = ?50;
                        supportsWebsocket = false;
                    }
                ];
                supportedTokenStandards = ["ERC-20", "ERC-721", "ERC-1155"];
                supportedWallets = ["MetaMask", "Trust Wallet", "Coinbase Wallet"];
                estimatedUserBase = ?5000000;
                tvl = ?600000000.0;
                dexCount = 10;
                marketCap = ?2000000000.0;
                lastUpdated = Time.now();
                description = "Fantom is a high-performance, scalable, and secure smart-contract platform with near-instant confirmation times and low fees.";
                tags = ["Layer 1", "Smart Contracts", "DeFi"];
            };
            
            blockchains.put("250", record);
        };
        
        private func addNear() {
            let record : BlockchainRecord = {
                properties = {
                    chainId = "near";
                    name = "NEAR Protocol";
                    symbol = "NEAR";
                    blockTime = 1;
                    finality = 2; // ~2 seconds
                    networkType = #mainnet;
                    consensusType = #DelegatedProofOfStake;
                    vmType = #WebAssembly;
                    isEVMCompatible = false;
                    nativeToken = "NEAR";
                    gasToken = "NEAR";
                    maxTPS = ?100000;
                    isActive = true;
                    decimals = 24;
                    logoUrl = ?"https://near.org/logo.svg";
                    websiteUrl = ?"https://near.org";
                    explorerUrls = ["https://explorer.near.org"];
                    docs = ?"https://docs.near.org";
                    primaryColor = ?"#000000";
                    secondaryColor = ?"#FFFFFF";
                    launchDate = ?1587513600000000000; // April 22, 2020
                    isBridgeable = true;
                    bridgePartners = ["1", "solana"];
                };
                rpcEndpoints = [
                    {
                        url = "https://rpc.mainnet.near.org";
                        provider = "NEAR Protocol";
                        isPublic = true;
                        isFree = true;
                        reliability = 0.97;
                        rateLimitPerSecond = ?50;
                        supportsWebsocket = false;
                    },
                    {
                        url = "https://public-rpc.blockpi.io/http/near";
                        provider = "BlockPI";
                        isPublic = true;
                        isFree = true;
                        reliability = 0.95;
                        rateLimitPerSecond = ?20;
                        supportsWebsocket = false;
                    }
                ];
                supportedTokenStandards = ["NEP-141", "NEP-171"];
                supportedWallets = ["NEAR Wallet", "Sender", "MyNearWallet"];
                estimatedUserBase = ?20000000;
                tvl = ?400000000.0;
                dexCount = 5;
                marketCap = ?3000000000.0;
                lastUpdated = Time.now();
                description = "NEAR is a developer-friendly, sharded, proof-of-stake blockchain that is designed to be secure enough to protect high value assets and fast enough to make them useful for everyday people.";
                tags = ["Layer 1", "Smart Contracts", "Web3", "Sharding"];
            };
            
            blockchains.put("near", record);
        };
    };
}

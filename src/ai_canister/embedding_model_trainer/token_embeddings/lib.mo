// =========================================================================
// File: src/ai_canister/token_embeddings.mo
//
// Vector-based Token Similarity Model
// This module implements vector embeddings for tokens to enable semantic
// similarity comparisons, clustering, and relationship mapping.
//
// =========================================================================

import Array "mo:base/Array";
import Debug "mo:base/Debug";
import Float "mo:base/Float";
import Int "mo:base/Int";
import Iter "mo:base/Iter";
import Nat "mo:base/Nat";
import Nat32 "mo:base/Nat32";
import Nat8 "mo:base/Nat8";
import Text "mo:base/Text";
import Buffer "mo:base/Buffer";
import HashMap "mo:base/HashMap";
import Time "mo:base/Time";
import Random "mo:base/Random";
import Char "mo:base/Char";
import Order "mo:base/Order";

// Import vector database module
import VectorDB "../../vector_database";

module {
  // =========================================================================
  // 📊 TOKEN EMBEDDING CORE FUNCTIONS
  // ========================================================================="
  
  // Token Embeddings class to store and manage embeddings  
  public class TokenEmbeddings() {
    // Store token embeddings
    private var embeddings : [(Text, [Float])] = [];
    
    // Helper function to find embedding index
    private func findEmbeddingIndex(tokenId: Text) : ?Nat {
      var i = 0;
      for ((id, _) in embeddings.vals()) {
        if (id == tokenId) { return ?i };
        i += 1;
      };
      null
    };
    
    // Add a token embedding
    public func addTokenEmbedding(tokenId: Text, embedding: [Float]) {
      switch (findEmbeddingIndex(tokenId)) {
        case (?index) {
          // Update existing
          let buffer = Buffer.Buffer<(Text, [Float])>(embeddings.size());
          var i = 0;
          for ((id, emb) in embeddings.vals()) {
            if (i == index) {
              buffer.add((tokenId, embedding));
            } else {
              buffer.add((id, emb));
            };
            i += 1;
          };
          embeddings := Buffer.toArray(buffer);
        };
        case (null) {
          // Add new
          let buffer = Buffer.Buffer<(Text, [Float])>(embeddings.size() + 1);
          for ((id, emb) in embeddings.vals()) {
            buffer.add((id, emb));
          };
          buffer.add((tokenId, embedding));
          embeddings := Buffer.toArray(buffer);
        };
      };
    };
    
    // Get a token embedding
    public func getTokenEmbedding(tokenId: Text) : ?[Float] {
      for ((id, embedding) in embeddings.vals()) {
        if (id == tokenId) { return ?embedding };
      };
      null
    };
    
    // Get all token embeddings
    public func getAllTokenEmbeddings() : [(Text, [Float])] {
      embeddings
    };
  };
  
  // Get the embedding system instance
  public func getEmbeddingSystem() : TokenEmbeddings {
    createTokenEmbeddings()
  };
  
  // Get the vector database instance
  public func getVectorDatabase() : VectorDB.VectorDatabase {
    let config : VectorDB.DatabaseConfig = {
      initialCapacity = 1000;
      indexType = #BruteForce;
      defaultSimilarityMeasure = #Cosine;
      maxResults = 100;
      minSimilarity = 0.5;
      enableCache = true;
      maxCacheSize = 100;
      distanceThreshold = 0.8;
    };
    VectorDB.VectorDatabase(config)
  };
  
  // Create a new TokenEmbeddings instance
  public func createTokenEmbeddings() : TokenEmbeddings {
    let embeddings = TokenEmbeddings();
    
    // Add some sample embeddings for testing
    embeddings.addTokenEmbedding("BTC", generateSampleEmbedding(256));
    embeddings.addTokenEmbedding("ETH", generateSampleEmbedding(256));
    embeddings.addTokenEmbedding("SOL", generateSampleEmbedding(256));
    embeddings.addTokenEmbedding("AVAX", generateSampleEmbedding(256));
    embeddings.addTokenEmbedding("ICP", generateSampleEmbedding(256));
    
    return embeddings;
  };
  
  // Helper to generate a random embedding for testing
  private func generateSampleEmbedding(dim: Nat) : [Float] {
    Array.tabulate<Float>(dim, func(i) {
      (Float.fromInt(i % 10) - 5.0) / 10.0
    });
  };
  
  // Initialize the embedding system
  public func initializeEmbeddingSystem() : (TokenEmbeddings, VectorDB.VectorDatabase) {
    // Create embedding system
    let embedSystem = createTokenEmbeddings();
    
    // Create vector database
    let config : VectorDB.DatabaseConfig = {
      initialCapacity = 1000;
      indexType = #BruteForce;
      defaultSimilarityMeasure = #Cosine;
      maxResults = 100;
      minSimilarity = 0.5;
      enableCache = true;
      maxCacheSize = 100;
      distanceThreshold = 0.8;
    };
    let db = VectorDB.VectorDatabase(config);
    
    // Add sample embeddings to vector database
    let allEmbeddings = embedSystem.getAllTokenEmbeddings();
    for ((tokenId, embedding) in allEmbeddings.vals()) {
      let metadata : VectorDB.VectorMetadata = {
        tokenId = tokenId;
        createdAt = Time.now();
        updatedAt = Time.now();
        version = 1;
        source = "sample_data";
        description = ?("Sample embedding for " # tokenId);
        tags = ["token", "sample"];
        properties = [];
      };
      ignore db.insert(embedding, metadata);
    };
    
    return (embedSystem, db);
  };
  
  public type TokenEmbedding = {
    token: TokenInfo;
    embedding: [Float];
    lastUpdated: Int;
    quality: Float; // 0-1 indicating embedding quality
  };
  
  public type TokenInfo = {
    symbol: Text;
    name: Text;
    chain: Chain;
    contractAddress: ?Text;
    decimals: Nat8;
    tokenType: TokenType;
  };
  
  public type Chain = {
    #Ethereum;
    #Bitcoin;
    #Solana;
    #Polygon;
    #InternetComputer;
    #BNBChain;
    #Avalanche;
    #Arbitrum;
    #Optimism;
    #Base;
    #zkSync;
    #Other: Text;
  };
  
  public type TokenType = {
    #Native;
    #ERC20;
    #ERC721;
    #SPL;
    #ICP;
    #BRC20;
    #Other: Text;
  };
  
  public type TokenRelation = {
    sourceToken: Text;
    targetToken: Text;
    relationStrength: Float; // 0-1 similarity score
    relationType: RelationType;
    confidence: Float;
  };
  
  public type RelationType = {
    #Similar;          // Similar tokens (e.g., USDC and USDT)
    #Wrapped;          // Wrapped version (e.g., BTC and WBTC)
    #CrossChain;       // Same token on different chains (e.g., ETH and WETH)
    #InversePrice;     // Inverse price correlation
    #PositivePrice;    // Positive price correlation
    #Ecosystem;        // Part of same ecosystem (e.g., UNI and ETH)
    #CompetingProject; // Competing projects (e.g., UNI and SUSHI)
  };
  
  public type EmbeddingModel = {
    dimensions: Nat;
    trainingTokens: Nat;
    lastTrainingTime: Int;
    version: Text;
    modelType: EmbeddingModelType;
    accuracy: Float;
  };
  
  public type EmbeddingModelType = {
    #TokenSimilarity;
    #PriceCorrelation;
    #MarketBehavior;
    #Hybrid;
  };
  
  public type TokenCluster = {
    id: Text;
    centroid: [Float];
    tokens: [Text];
    coherence: Float; // How closely related tokens in cluster are
    lastUpdated: Int;
    clusterLabel: Text;
  };
  
  // =========================================================================
  // 🧮 EMBEDDING GENERATION FUNCTIONS
  // =========================================================================

  // Generate token embedding based on multiple features
  public func generateTokenEmbedding(
    tokenInfo: TokenInfo,
    priceHistory: ?[Float],
    volumeHistory: ?[Float],
    marketCap: ?Float,
    tokenMetadata: ?[(Text, Text)]
  ) : TokenEmbedding {
    let embeddingDimension = 64; // 64-dimensional embeddings
    let embedding = Buffer.Buffer<Float>(embeddingDimension);
    
    // 1. Add token identifier features (first 16 dimensions)
    addTokenIdentifierFeatures(embedding, tokenInfo);
    
    // 2. Add price-based features if available (next 16 dimensions)
    addPriceFeatures(embedding, priceHistory);
    
    // 3. Add volume-based features if available (next 16 dimensions)
    addVolumeFeatures(embedding, volumeHistory, marketCap);
    
    // 4. Add metadata-based features (last 16 dimensions)
    addMetadataFeatures(embedding, tokenMetadata);
    
    // Ensure embedding is exactly the desired dimension
    while (embedding.size() < embeddingDimension) {
      embedding.add(0.0);
    };
    
    // Normalize embedding vector to unit length
    let normalizedEmbedding = normalizeVector(Buffer.toArray(embedding));
    
    {
      token = tokenInfo;
      embedding = normalizedEmbedding;
      lastUpdated = Time.now();
      quality = calculateEmbeddingQuality(
        priceHistory, volumeHistory, marketCap, tokenMetadata
      );
    }
  };
  
  // Add token identifier features to embedding
  private func addTokenIdentifierFeatures(
    embedding: Buffer.Buffer<Float>,
    tokenInfo: TokenInfo
  ) {
    // Convert token symbol to numeric values
    for (i in Iter.range(0, Nat.min(tokenInfo.symbol.size(), 5) - 1)) {
      if (embedding.size() < 16) {
        let chars = tokenInfo.symbol.chars();
        switch (chars.next()) {
          case (?char) {
            let charCode = Char.toNat32(char);
            embedding.add(Float.fromInt(Int.abs(Nat32.toNat(charCode) % 100)) / 100.0);
          };
          case (null) { /* skip */ };
        };
      };
    };
    
    // Add chain identifier
    let chainValue = switch (tokenInfo.chain) {
      case (#Ethereum) { 0.1 };
      case (#Bitcoin) { 0.2 };
      case (#Solana) { 0.3 };
      case (#Polygon) { 0.4 };
      case (#InternetComputer) { 0.5 };
      case (#BNBChain) { 0.6 };
      case (#Avalanche) { 0.7 };
      case (#Arbitrum) { 0.8 };
      case (#Optimism) { 0.9 };
      case (#Base) { 0.91 };
      case (#zkSync) { 0.92 };
      case (#Other(chain)) { 0.99 };
    };
    embedding.add(chainValue);
    
    // Add token type identifier
    let tokenTypeValue = switch (tokenInfo.tokenType) {
      case (#Native) { 0.1 };
      case (#ERC20) { 0.2 };
      case (#ERC721) { 0.3 };
      case (#SPL) { 0.4 };
      case (#ICP) { 0.5 };
      case (#BRC20) { 0.6 };
      case (#Other(type_)) { 0.9 };
    };
    embedding.add(tokenTypeValue);
    
    // Add token decimals as feature (assuming decimals is Nat8)
    embedding.add(Float.fromInt(Nat8.toNat(tokenInfo.decimals)) / 18.0);
    
    // Fill remaining identifier dimensions with placeholder values
    while (embedding.size() < 16) {
      embedding.add(0.0);
    };
  };
  
  // Add price history features to embedding
  private func addPriceFeatures(
    embedding: Buffer.Buffer<Float>,
    priceHistory: ?[Float]
  ) {
    let baseSize = embedding.size();
    let targetSize = baseSize + 16;
    
    switch (priceHistory) {
      case (?prices) {
        if (prices.size() > 0) {
          // Calculate price statistics
          let mean = calculateMean(prices);
          let volatility = calculateVolatility(prices);
          let trend = calculateTrend(prices);
          let maxPrice = findMax(prices);
          let minPrice = findMin(prices);
          
          // Add key price indicators
          embedding.add(normalizePrice(mean));
          embedding.add(volatility);
          embedding.add(trend);
          embedding.add((maxPrice - minPrice) / maxPrice);
          
          // Add recent price movements (last 10 relative changes or fewer)
          let changeCount = Nat.min(10, prices.size() - 1);
          for (i in Iter.range(0, changeCount - 1)) {
            let idx = prices.size() - changeCount + i;
            if (idx > 0 and idx < prices.size()) {
              let priceChange = (prices[idx] - prices[idx - 1]) / prices[idx - 1];
              embedding.add(Float.min(1.0, Float.max(-1.0, priceChange * 10.0))); // Scale and clamp
            };
          };
        };
      };
      case (null) {
        // Add default values for unknown price history
        embedding.add(0.5); // Default normalized price
        embedding.add(0.2); // Default volatility
        embedding.add(0.0); // Neutral trend
        embedding.add(0.1); // Default price range
      };
    };
    
    // Ensure we have exactly 16 price features
    while (embedding.size() < targetSize) {
      embedding.add(0.0);
    };
  };
  
  // Add volume-based features to embedding
  private func addVolumeFeatures(
    embedding: Buffer.Buffer<Float>,
    volumeHistory: ?[Float],
    marketCap: ?Float
  ) {
    let baseSize = embedding.size();
    let targetSize = baseSize + 16;
    
    // Add market cap if available
    switch (marketCap) {
      case (?cap) {
        embedding.add(normalizeMarketCap(cap));
      };
      case (null) {
        embedding.add(0.5); // Default mid-range market cap
      };
    };
    
    // Add volume features if available
    switch (volumeHistory) {
      case (?volumes) {
        if (volumes.size() > 0) {
          // Volume statistics
          let meanVolume = calculateMean(volumes);
          let volumeVolatility = calculateVolatility(volumes);
          let volumeTrend = calculateTrend(volumes);
          
          embedding.add(normalizeVolume(meanVolume));
          embedding.add(volumeVolatility);
          embedding.add(volumeTrend);
          
          // Volume-to-market cap ratio if available
          switch (marketCap) {
            case (?cap) {
              if (cap > 0) {
                embedding.add(Float.min(1.0, meanVolume / cap * 100.0));
              } else {
                embedding.add(0.0);
              };
            };
            case (null) {
              embedding.add(0.1); // Default volume/market cap ratio
            };
          };
          
          // Recent volume changes (up to 10)
          let changeCount = Nat.min(10, volumes.size() - 1);
          for (i in Iter.range(0, changeCount - 1)) {
            let idx = volumes.size() - changeCount + i;
            if (idx > 0 and idx < volumes.size()) {
              let volumeChange = (volumes[idx] - volumes[idx - 1]) / Float.max(1.0, volumes[idx - 1]);
              embedding.add(Float.min(1.0, Float.max(-1.0, volumeChange * 5.0))); // Scale and clamp
            };
          };
        };
      };
      case (null) {
        // Default volume features
        embedding.add(0.5); // Default normalized volume
        embedding.add(0.2); // Default volume volatility
        embedding.add(0.0); // Neutral volume trend
        embedding.add(0.1); // Default volume/market cap ratio
      };
    };
    
    // Ensure we have exactly 16 volume features
    while (embedding.size() < targetSize) {
      embedding.add(0.0);
    };
  };
  
  // Add metadata-based features to embedding
  private func addMetadataFeatures(
    embedding: Buffer.Buffer<Float>,
    tokenMetadata: ?[(Text, Text)]
  ) {
    let baseSize = embedding.size();
    let targetSize = baseSize + 16;
    
    switch (tokenMetadata) {
      case (?metadata) {
        // Process key metadata fields
        var hasWebsite : Bool = false;
        var hasSocialMedia : Bool = false;
        var isStablecoin : Bool = false;
        var isGovernance : Bool = false;
        var isUtility : Bool = false;
        var isPrivacy : Bool = false;
        var isDefi : Bool = false;
        var isGaming : Bool = false;
        
        for ((key, value) in metadata.vals()) {
          switch (Text.toLowercase(key)) {
            case ("website") { hasWebsite := true; };
            case ("twitter") { hasSocialMedia := true; };
            case ("discord") { hasSocialMedia := true; };
            case ("telegram") { hasSocialMedia := true; };
            case ("category") {
              let lowerValue = Text.toLowercase(value);
              isStablecoin := Text.contains(lowerValue, #text "stable");
              isGovernance := Text.contains(lowerValue, #text "governance");
              isUtility := Text.contains(lowerValue, #text "utility");
              isPrivacy := Text.contains(lowerValue, #text "privacy");
              isDefi := Text.contains(lowerValue, #text "defi") or Text.contains(lowerValue, #text "finance");
              isGaming := Text.contains(lowerValue, #text "game") or Text.contains(lowerValue, #text "metaverse");
            };
            case (_) {};
          };
        };
        
        // Add binary feature flags
        embedding.add(if (hasWebsite) { 1.0 } else { 0.0 });
        embedding.add(if (hasSocialMedia) { 1.0 } else { 0.0 });
        embedding.add(if (isStablecoin) { 1.0 } else { 0.0 });
        embedding.add(if (isGovernance) { 1.0 } else { 0.0 });
        embedding.add(if (isUtility) { 1.0 } else { 0.0 });
        embedding.add(if (isPrivacy) { 1.0 } else { 0.0 });
        embedding.add(if (isDefi) { 1.0 } else { 0.0 });
        embedding.add(if (isGaming) { 1.0 } else { 0.0 });
      };
      case (null) {
        // Default metadata features if none available
        for (_ in Iter.range(0, 7)) {
          embedding.add(0.0);
        };
      };
    };
    
    // Ensure we have exactly 16 metadata features
    while (embedding.size() < targetSize) {
      embedding.add(0.0);
    };
  };
  
  // Create embedding model for token similarity
  public func createEmbeddingModel(
    modelType: EmbeddingModelType,
    dimensions: Nat
  ) : EmbeddingModel {
    {
      dimensions = dimensions;
      trainingTokens = 0;
      lastTrainingTime = Time.now();
      version = "1.0";
      modelType = modelType;
      accuracy = 0.5; // Initial accuracy estimate
    }
  };
  
  // Train embedding model with token data
  public func trainEmbeddingModel(
    model: EmbeddingModel,
    tokenData: [(TokenInfo, ?[Float], ?[Float], ?Float, ?[(Text, Text)])],
    knownRelations: [TokenRelation]
  ) : EmbeddingModel {
    // In a real implementation, this would use the known relations to refine embeddings
    // For our demo, we'll just update the metadata
    
    {
      dimensions = model.dimensions;
      trainingTokens = tokenData.size();
      lastTrainingTime = Time.now();
      version = model.version # ".1"; // Increment version
      modelType = model.modelType;
      accuracy = Float.min(0.99, model.accuracy + 0.05); // Improve accuracy with more training
    }
  };
  
  // =========================================================================
  // 🔍 SIMILARITY AND RELATIONSHIP FUNCTIONS
  // =========================================================================

  // Calculate similarity between two token embeddings
  public func calculateSimilarity(embedding1: [Float], embedding2: [Float]) : Float {
    if (embedding1.size() != embedding2.size() or embedding1.size() == 0) {
      return 0.0;
    };
    
    // Compute cosine similarity
    var dotProduct : Float = 0.0;
    var norm1 : Float = 0.0;
    var norm2 : Float = 0.0;
    
    for (i in Iter.range(0, embedding1.size() - 1)) {
      dotProduct += embedding1[i] * embedding2[i];
      norm1 += embedding1[i] * embedding1[i];
      norm2 += embedding2[i] * embedding2[i];
    };
    
    if (norm1 <= 0.0 or norm2 <= 0.0) {
      return 0.0;
    };
    
    dotProduct / (Float.sqrt(norm1) * Float.sqrt(norm2))
  };
  
  // Find most similar tokens to a given token
  public func findSimilarTokens(
    targetEmbedding: [Float],
    allEmbeddings: [(Text, [Float])], // (token symbol, embedding)
    maxResults: Nat,
    minSimilarity: Float
  ) : [(Text, Float)] {
    let similarities = Buffer.Buffer<(Text, Float)>(allEmbeddings.size());
    
    // Calculate similarity for each token
    for ((symbol, embedding) in allEmbeddings.vals()) {
      let similarity = calculateSimilarity(targetEmbedding, embedding);
      if (similarity >= minSimilarity) {
        similarities.add((symbol, similarity));
      };
    };
    
    // Sort by similarity (descending)
    let similarities_array = Buffer.toArray(similarities);
    let sortedSimilarities = Array.sort(
      similarities_array,
      func(a: (Text, Float), b: (Text, Float)) : Order.Order {
        if (a.1 > b.1) { #less }
        else if (a.1 < b.1) { #greater }
        else { #equal }
      }
    );
    
    // Limit results
    let resultCount = Nat.min(maxResults, sortedSimilarities.size());
    Array.tabulate<(Text, Float)>(
      resultCount,
      func(i) { sortedSimilarities[i] }
    )
  };
  
  // Detect token relationships based on embeddings
  public func detectTokenRelations(
    tokenEmbeddings: [(Text, [Float], Chain)], // (symbol, embedding, chain)
    priceCorrelations: ?[(Text, Text, Float)] // (token1, token2, correlation)
  ) : [TokenRelation] {
    let relations = Buffer.Buffer<TokenRelation>(100);
    
    // Compare each token pair
    for (i in Iter.range(0, tokenEmbeddings.size() - 1)) {
      let (symbol1, embedding1, chain1) = tokenEmbeddings[i];
      
      for (j in Iter.range(i + 1, tokenEmbeddings.size() - 1)) {
        let (symbol2, embedding2, chain2) = tokenEmbeddings[j];
        
        // Calculate embedding similarity
        let similarity = calculateSimilarity(embedding1, embedding2);
        
        // Only process if similar enough for relationships
        if (similarity >= 0.5) {
          // Determine relation type based on similarity and other factors
          let relation = determineRelationType(
            symbol1, symbol2, chain1, chain2, similarity, priceCorrelations
          );
          
          // Add relation if valid
          switch (relation) {
            case (?(relType, confidence)) {
              relations.add({
                sourceToken = symbol1;
                targetToken = symbol2;
                relationStrength = similarity;
                relationType = relType;
                confidence = confidence;
              });
            };
            case (null) {};
          };
        };
      };
    };
    
    Buffer.toArray(relations)
  };
  
  // Determine type of relationship between tokens
  private func determineRelationType(
    symbol1: Text,
    symbol2: Text,
    chain1: Chain,
    chain2: Chain,
    similarity: Float,
    priceCorrelations: ?[(Text, Text, Float)]
  ) : ?(RelationType, Float) {
    // Check for cross-chain same token (e.g., ETH and WETH)
    if (isCrossChainPair(symbol1, symbol2, chain1, chain2)) {
      return ?(#CrossChain, 0.9);
    };
    
    // Check for wrapped tokens
    if (isWrappedPair(symbol1, symbol2)) {
      return ?(#Wrapped, 0.85);
    };
    
    // Check for stablecoins or similar tokens
    if (similarity > 0.8) {
      return ?(#Similar, similarity);
    };
    
    // Check price correlations if available
    switch (priceCorrelations) {
      case (?correlations) {
        for ((token1, token2, correlation) in correlations.vals()) {
          if ((token1 == symbol1 and token2 == symbol2) or 
              (token1 == symbol2 and token2 == symbol1)) {
            if (correlation > 0.7) {
              return ?(#PositivePrice, correlation);
            } else if (correlation < -0.7) {
              return ?(#InversePrice, Float.abs(correlation));
            };
          };
        };
      };
      case (null) {};
    };
    
    // Check for ecosystem relationships
    if (areInSameEcosystem(symbol1, symbol2)) {
      return ?(#Ecosystem, 0.7);
    };
    
    // Check for competing projects
    if (areCompetingProjects(symbol1, symbol2)) {
      return ?(#CompetingProject, 0.7);
    };
    
    // No strong relationship detected
    null
  };
  
  // Cluster tokens based on embeddings
  public func clusterTokens(
    tokenEmbeddings: [(Text, [Float])], // (symbol, embedding)
    numClusters: Nat
  ) : [TokenCluster] {
    if (tokenEmbeddings.size() == 0 or numClusters == 0) {
      return [];
    };
    
    if (tokenEmbeddings.size() <= numClusters) {
      // Each token gets its own cluster
      let clusters = Buffer.Buffer<TokenCluster>(tokenEmbeddings.size());
      for ((symbol, embedding) in tokenEmbeddings.vals()) {
        clusters.add({
          id = "cluster_" # symbol;
          centroid = embedding;
          tokens = [symbol];
          coherence = 1.0; // Perfect coherence for single-token clusters
          lastUpdated = Time.now();
          clusterLabel = "Cluster " # symbol;
        });
      };
      return Buffer.toArray(clusters);
    };
    
    // Simplified k-means clustering (for demonstration)
    // In a real system, this would be a more sophisticated implementation
    
    // 1. Initialize centroids with random tokens
    var centroids = Buffer.Buffer<[Float]>(numClusters);
    let centroidIndices = selectRandomIndices(numClusters, tokenEmbeddings.size());
    
    for (idx in centroidIndices.vals()) {
      centroids.add(tokenEmbeddings[idx].1);
    };
    
    // 2. Assign tokens to nearest centroid
    var clusterAssignments = Array.tabulate<Nat>(
      tokenEmbeddings.size(),
      func(_) { 0 } // Initialize all to cluster 0
    );
    
    for (_ in Iter.range(0, 4)) { // 5 iterations of k-means
      // Assign each token to nearest centroid
      clusterAssignments := Array.tabulate<Nat>(
        tokenEmbeddings.size(),
        func(i) {
          let (_, embedding) = tokenEmbeddings[i];
          findNearestCentroid(embedding, Buffer.toArray(centroids))
        }
      );
      
      // Recalculate centroids
      let newCentroids = Buffer.Buffer<[Float]>(numClusters);
      for (c in Iter.range(0, numClusters - 1)) {
        let clusterEmbeddings = Buffer.Buffer<[Float]>(tokenEmbeddings.size());
        
        // Collect all embeddings for this cluster
        for (i in Iter.range(0, tokenEmbeddings.size() - 1)) {
          if (clusterAssignments[i] == c) {
            clusterEmbeddings.add(tokenEmbeddings[i].1);
          };
        };
        
        // Calculate new centroid (average of all embeddings)
        if (clusterEmbeddings.size() > 0) {
          let dimensionCount = if (clusterEmbeddings.size() > 0) {
            clusterEmbeddings.get(0).size()
          } else if (centroids.size() > c) {
            centroids.get(c).size()
          } else {
            64 // Default dimension
          };
          
          let centroid = calculateCentroid(
            Buffer.toArray(clusterEmbeddings),
            dimensionCount
          );
          
          newCentroids.add(centroid);
        } else {
          // If no embeddings, keep old centroid
          if (c < centroids.size()) {
            newCentroids.add(centroids.get(c));
          } else {
            // Fallback to a random embedding
            let randomIdx = Int.abs(Time.now()) % tokenEmbeddings.size();
            newCentroids.add(tokenEmbeddings[randomIdx].1);
          };
        };
      };
      
      // Update centroids
      centroids := newCentroids;
    };
    
    // 3. Create final clusters
    let clusters = Buffer.Buffer<TokenCluster>(numClusters);
    
    for (c in Iter.range(0, numClusters - 1)) {
      // Collect tokens for this cluster
      let clusterTokens = Buffer.Buffer<Text>(tokenEmbeddings.size());
      let clusterEmbeddings = Buffer.Buffer<[Float]>(tokenEmbeddings.size());
      
      for (i in Iter.range(0, tokenEmbeddings.size() - 1)) {
        if (clusterAssignments[i] == c) {
          clusterTokens.add(tokenEmbeddings[i].0);
          clusterEmbeddings.add(tokenEmbeddings[i].1);
        };
      };
      
      // Process only non-empty clusters
      if (clusterTokens.size() > 0) {
        // Calculate cluster coherence (average similarity to centroid)
      let centroid = if (c < centroids.size()) {
        centroids.get(c)
      } else {
        calculateCentroid(Buffer.toArray(clusterEmbeddings), 64)
      };
      
      let coherence = calculateClusterCoherence(
        Buffer.toArray(clusterEmbeddings),
        centroid
      );
      
      // Generate cluster label based on most representative tokens
      let clusterLabel = generateClusterLabel(Buffer.toArray(clusterTokens));
      
      clusters.add({
        id = "cluster_" # Int.toText(c);
        centroid = centroid;
        tokens = Buffer.toArray(clusterTokens);
        coherence = coherence;
        lastUpdated = Time.now();
        clusterLabel = clusterLabel;
      });
      };
    };
    
    Buffer.toArray(clusters)
  };
  
  // =========================================================================
  // 🛠️ HELPER FUNCTIONS
  // =========================================================================
  
  // Calculate mean of array of floats
  private func calculateMean(values: [Float]) : Float {
    if (values.size() == 0) {
      return 0.0;
    };
    
    let sum = Array.foldLeft<Float, Float>(
      values, 0.0, 
      func(acc, val) { acc + val }
    );
    
    sum / Float.fromInt(values.size())
  };
  
  // Calculate volatility (standard deviation) of array of floats
  private func calculateVolatility(values: [Float]) : Float {
    if (values.size() < 2) {
      return 0.0;
    };
    
    let mean = calculateMean(values);
    
    let sumSquaredDiff = Array.foldLeft<Float, Float>(
      values, 0.0,
      func(acc, val) { acc + (val - mean) * (val - mean) }
    );
    
    Float.sqrt(sumSquaredDiff / Float.fromInt(values.size()))
  };
  
  // Calculate trend (normalized slope) from time series
  private func calculateTrend(values: [Float]) : Float {
    if (values.size() < 2) {
      return 0.0;
    };
    
    // Simple linear trend estimation
    var sumX : Float = 0.0;
    var sumY : Float = 0.0;
    var sumXY : Float = 0.0;
    var sumX2 : Float = 0.0;
    
    for (i in Iter.range(0, values.size() - 1)) {
      let x = Float.fromInt(i);
      let y = values[i];
      
      sumX += x;
      sumY += y;
      sumXY += x * y;
      sumX2 += x * x;
    };
    
    let n = Float.fromInt(values.size());
    let denominator = n * sumX2 - sumX * sumX;
    
    if (denominator == 0.0) {
      return 0.0;
    };
    
    let slope = (n * sumXY - sumX * sumY) / denominator;
    let meanY = sumY / n;
    
    // Normalize slope relative to mean price
    if (meanY != 0.0) {
      let normalizedSlope = slope / meanY;
      // Clamp between -1 and 1 and scale for visibility
      Float.min(1.0, Float.max(-1.0, normalizedSlope * 10.0))
    } else {
      0.0
    }
  };
  
  // Find maximum value in array
  private func findMax(values: [Float]) : Float {
    if (values.size() == 0) {
      return 0.0;
    };
    
    Array.foldLeft<Float, Float>(
      values, values[0],
      func(max, val) { Float.max(max, val) }
    )
  };
  
  // Find minimum value in array
  private func findMin(values: [Float]) : Float {
    if (values.size() == 0) {
      return 0.0;
    };
    
    Array.foldLeft<Float, Float>(
      values, values[0],
      func(min, val) { Float.min(min, val) }
    )
  };
  
  // Normalize price value (to 0-1 range, log-scaled)
  private func normalizePrice(price: Float) : Float {
    if (price <= 0.0) {
      return 0.0;
    };
    
    // Log-scale normalization suited for wide price ranges
    let logPrice = Float.log(1.0 + price);
    
    // Normalize to 0-1 range (assuming most prices fall between $0.001 and $100,000)
    let minLog = Float.log(1.0 + 0.001); // $0.001
    let maxLog = Float.log(1.0 + 100000.0); // $100,000
    
    Float.max(0.0, Float.min(1.0, (logPrice - minLog) / (maxLog - minLog)))
  };
  
  // Normalize market cap value
  private func normalizeMarketCap(marketCap: Float) : Float {
    if (marketCap <= 0.0) {
      return 0.0;
    };
    
    // Log-scale normalization
    let logMarketCap = Float.log(marketCap);
    
    // Normalize to 0-1 range (assuming market caps between $10K and $1T)
    let minLog = Float.log(10000.0); // $10K
    let maxLog = Float.log(1000000000000.0); // $1T
    
    Float.max(0.0, Float.min(1.0, (logMarketCap - minLog) / (maxLog - minLog)))
  };
  
  // Normalize volume value
  private func normalizeVolume(volume: Float) : Float {
    if (volume <= 0.0) {
      return 0.0;
    };
    
    // Log-scale normalization
    let logVolume = Float.log(volume);
    
    // Normalize to 0-1 range (assuming volumes between $1K and $10B)
    let minLog = Float.log(1000.0); // $1K
    let maxLog = Float.log(10000000000.0); // $10B
    
    Float.max(0.0, Float.min(1.0, (logVolume - minLog) / (maxLog - minLog)))
  };
  
  // Normalize vector to unit length
  private func normalizeVector(vector: [Float]) : [Float] {
    if (vector.size() == 0) {
      return [];
    };
    
    var sumSquares : Float = 0.0;
    for (value in vector.vals()) {
      sumSquares += value * value;
    };
    
    let magnitude = Float.sqrt(sumSquares);
    
    if (magnitude == 0.0) {
      return vector; // Can't normalize a zero vector
    };
    
    Array.map<Float, Float>(
      vector,
      func(value) { value / magnitude }
    )
  };
  
  // Calculate embedding quality based on available data
  private func calculateEmbeddingQuality(
    priceHistory: ?[Float],
    volumeHistory: ?[Float],
    marketCap: ?Float,
    tokenMetadata: ?[(Text, Text)]
  ) : Float {
    var quality : Float = 0.5; // Start with average quality
    
    // Price history improves quality
    switch (priceHistory) {
      case (?prices) {
        if (prices.size() > 30) {
          quality += 0.2;
        } else if (prices.size() > 0) {
          quality += 0.1;
        };
      };
      case (null) {};
    };
    
    // Volume history improves quality
    switch (volumeHistory) {
      case (?volumes) {
        if (volumes.size() > 30) {
          quality += 0.1;
        } else if (volumes.size() > 0) {
          quality += 0.05;
        };
      };
      case (null) {};
    };
    
    // Market cap improves quality
    switch (marketCap) {
      case (?_) { quality += 0.05; };
      case (null) {};
    };
    
    // Metadata improves quality
    switch (tokenMetadata) {
      case (?metadata) {
        if (metadata.size() > 5) {
          quality += 0.1;
        } else if (metadata.size() > 0) {
          quality += 0.05;
        };
      };
      case (null) {};
    };
    
    // Cap quality at 0.95
    Float.min(0.95, quality)
  };
  
  // Check if two tokens are cross-chain versions of each other
  private func isCrossChainPair(
    symbol1: Text, 
    symbol2: Text, 
    chain1: Chain, 
    chain2: Chain
  ) : Bool {
    if (chain1 == chain2) {
      return false; // Must be on different chains
    };
    
    // Common patterns for cross-chain tokens
    // ETH/WETH, BTC/WBTC, SOL/WSOL, etc.
    let s1 = Text.toLowercase(symbol1);
    let s2 = Text.toLowercase(symbol2);
    
    if (s1 == s2) {
      return true; // Same symbol on different chains
    };
    
    if (s1 == "w" # s2 or s2 == "w" # s1) {
      return true; // Wrapped token pattern
    };
    
    // Chain-specific prefixes/suffixes
    if (s1 == s2 # ".e" or s2 == s1 # ".e" or // Avalanche bridged
        s1 == "a" # s2 or s2 == "a" # s1 or // Arbitrum
        s1 == "c" # s2 or s2 == "c" # s1) { // Cross-chain
      return true;
    };
    
    false
  };
  
  // Check if one token is a wrapped version of the other
  private func isWrappedPair(symbol1: Text, symbol2: Text) : Bool {
    let s1 = Text.toLowercase(symbol1);
    let s2 = Text.toLowercase(symbol2);
    
    // Common wrapped token patterns
    if (s1 == "w" # s2 or s2 == "w" # s1) {
      return true;
    };
    
    // BTC-specific patterns
    if ((s1 == "btc" and (s2 == "wbtc" or s2 == "tbtc" or s2 == "renbtc" or s2 == "hbtc")) or
        (s2 == "btc" and (s1 == "wbtc" or s1 == "tbtc" or s1 == "renbtc" or s1 == "hbtc"))) {
      return true;
    };
    
    false
  };
  
  // Check if tokens are in the same ecosystem
  private func areInSameEcosystem(symbol1: Text, symbol2: Text) : Bool {
    let s1 = Text.toLowercase(symbol1);
    let s2 = Text.toLowercase(symbol2);
    
    // Ethereum ecosystem
    let ethTokens = ["eth", "dai", "uni", "comp", "aave", "mkr", "link", "snx"];
    let btcTokens = ["btc", "wbtc", "sats", "ordi", "brc20"];
    let solTokens = ["sol", "ray", "srm", "fida", "oxy", "maps"];
    let icpTokens = ["icp", "ckbtc", "cketh", "sonic", "ghost"];
    let polygonTokens = ["matic", "quick", "sushi", "ghst", "dquick"];
    
    func isInArray(s: Text, arr: [Text]) : Bool {
      for (t in arr.vals()) {
        if (s == t) return true;
      };
      return false;
    };
    
    // Check if both tokens are in the same ecosystem
    if (isInArray(s1, ethTokens) and isInArray(s2, ethTokens)) return true;
    if (isInArray(s1, btcTokens) and isInArray(s2, btcTokens)) return true;
    if (isInArray(s1, solTokens) and isInArray(s2, solTokens)) return true;
    if (isInArray(s1, icpTokens) and isInArray(s2, icpTokens)) return true;
    if (isInArray(s1, polygonTokens) and isInArray(s2, polygonTokens)) return true;
    
    // Protocol-specific tokens
    if ((Text.startsWith(s1, #text "uni") and Text.startsWith(s2, #text "uni")) or
        (Text.startsWith(s1, #text "sushi") and Text.startsWith(s2, #text "sushi")) or
        (Text.startsWith(s1, #text "cake") and Text.startsWith(s2, #text "cake")) or
        (Text.startsWith(s1, #text "bal") and Text.startsWith(s2, #text "bal"))) {
      return true;
    };
    
    false
  };
  
  // Check if tokens are competing projects
  private func areCompetingProjects(symbol1: Text, symbol2: Text) : Bool {
    let s1 = Text.toLowercase(symbol1);
    let s2 = Text.toLowercase(symbol2);
    
    // DEXes
    let dexTokens = ["uni", "sushi", "cake", "quick", "spooky", "spirit", "joe", "osmo"];
    // L1 blockchains
    let l1Tokens = ["eth", "sol", "avax", "atom", "dot", "ada", "near", "icp"];
    // Lending protocols
    let lendingTokens = ["aave", "comp", "cream", "venus", "geist", "benqi"];
    // Stablecoins
    let stableTokens = ["usdc", "usdt", "dai", "busd", "tusd", "usdd", "usdp"];
    
    func isInArray(s: Text, arr: [Text]) : Bool {
      for (t in arr.vals()) {
        if (s == t) return true;
      };
      return false;
    };
    
    // Check if tokens are in the same competitive category
    if (isInArray(s1, dexTokens) and isInArray(s2, dexTokens)) return true;
    if (isInArray(s1, l1Tokens) and isInArray(s2, l1Tokens)) return true;
    if (isInArray(s1, lendingTokens) and isInArray(s2, lendingTokens)) return true;
    if (isInArray(s1, stableTokens) and isInArray(s2, stableTokens)) return true;
    
    false
  };
  
  // Select random indices for initial centroids
  private func selectRandomIndices(count: Nat, maxVal: Nat) : [Nat] {
    if (count >= maxVal) {
      // Return all indices if count >= maxVal
      Array.tabulate<Nat>(maxVal, func(i) { i })
    } else {
      let indices = Buffer.Buffer<Nat>(count);
      
      // Simple selection without ensuring uniqueness
      // (for a production system, we would ensure unique indices)
      for (i in Iter.range(0, count - 1)) {
        let randomVal = Int.abs(Time.now() + i * 997) % maxVal; // Simple deterministic random
        indices.add(Int.abs(randomVal));
      };
      
      Buffer.toArray(indices)
    }
  };
  
  // Find index of nearest centroid to a point
  private func findNearestCentroid(point: [Float], centroids: [[Float]]) : Nat {
    if (centroids.size() == 0) {
      return 0;
    };
    
    var nearestIdx : Nat = 0;
    var minDistance : Float = 1e308; // Large float value instead of positiveInfinity
    
    for (i in Iter.range(0, centroids.size() - 1)) {
      let distance = calculateDistance(point, centroids[i]);
      if (distance < minDistance) {
        minDistance := distance;
        nearestIdx := i;
      };
    };
    
    nearestIdx
  };
  
  // Calculate Euclidean distance between two vectors
  private func calculateDistance(v1: [Float], v2: [Float]) : Float {
    let minSize = Nat.min(v1.size(), v2.size());
    if (minSize == 0) {
      return 1e308; // Large float value instead of Float.maxValue
    };
    
    var sumSquaredDiff : Float = 0.0;
    for (i in Iter.range(0, minSize - 1)) {
      let diff = v1[i] - v2[i];
      sumSquaredDiff += diff * diff;
    };
    
    Float.sqrt(sumSquaredDiff)
  };
  
  // Calculate centroid of a set of points
  private func calculateCentroid(points: [[Float]], dimensions: Nat) : [Float] {
    if (points.size() == 0) {
      // Return zero vector if no points
      return Array.tabulate<Float>(dimensions, func(_) { 0.0 });
    };
    
    // Sum up all coordinates
    let sums = Buffer.Buffer<Float>(dimensions);
    for (_ in Iter.range(0, dimensions - 1)) {
      sums.add(0.0);
    };
    
    for (point in points.vals()) {
      for (i in Iter.range(0, Nat.min(point.size(), dimensions) - 1)) {
        let currentSum = sums.get(i);
        sums.put(i, currentSum + point[i]);
      };
    };
    
    // Calculate averages
    let count = Float.fromInt(points.size());
    let centroid = Buffer.map<Float, Float>(
      sums, 
      func(sum) { sum / count }
    );
    
    Buffer.toArray(centroid)
  };
  
  // Calculate cluster coherence (average similarity to centroid)
  private func calculateClusterCoherence(
    embeddings: [[Float]],
    centroid: [Float]
  ) : Float {
    if (embeddings.size() == 0) {
      return 0.0;
    };
    
    var totalSimilarity : Float = 0.0;
    for (embedding in embeddings.vals()) {
      totalSimilarity += calculateSimilarity(embedding, centroid);
    };
    
    totalSimilarity / Float.fromInt(embeddings.size())
  };
  
  // Generate cluster label based on most representative tokens
  private func generateClusterLabel(tokens: [Text]) : Text {
    if (tokens.size() == 0) {
      return "Empty Cluster";
    } else if (tokens.size() == 1) {
      return tokens[0] # " Cluster";
    } else if (tokens.size() <= 3) {
      // Use all tokens for small clusters
      return Text.join("/", tokens.vals()) # " Cluster";
    } else {
      // Use first three tokens for larger clusters
      return tokens[0] # "/" # tokens[1] # "/" # tokens[2] # " Group";
    }
  };
};

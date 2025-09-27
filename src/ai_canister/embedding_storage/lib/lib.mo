/**
 * Embedding Storage Module
 * 
 * This module handles the persistent storage and efficient retrieval of token embeddings.
 * It includes caching mechanisms for frequently accessed embeddings and supports
 * various retrieval patterns like similarity search and nearest neighbor lookup.
 */

import Array "mo:base/Array";
import Buffer "mo:base/Buffer";
import Debug "mo:base/Debug";
import Float "mo:base/Float";
import HashMap "mo:base/HashMap";
import Hash "mo:base/Hash";
import Int "mo:base/Int";
import Iter "mo:base/Iter";
import Nat "mo:base/Nat";
import Option "mo:base/Option";
import Result "mo:base/Result";
import Text "mo:base/Text";
import Time "mo:base/Time";

module {
    // Type definitions
    public type TokenId = Text;
    public type EmbeddingId = Text;
    public type Vector = [Float];
    public type Dimension = Nat;
    public type Distance = Float;
    
    public type EmbeddingMetadata = {
        createdAt: Time.Time;
        modelId: Text;
        modelVersion: Nat;
        dimensions: Dimension;
        qualityScore: Float;
        sourceFeatures: [Text];
    };
    
    public type StoredEmbedding = {
        id: EmbeddingId;
        tokenId: TokenId;
        vector: Vector;
        metadata: EmbeddingMetadata;
        lastAccessed: Time.Time;
        accessCount: Nat;
    };
    
    public type EmbeddingWithDistance = {
        embedding: StoredEmbedding;
        distance: Distance;
    };
    
    public type SimilarityMeasure = {
        #Cosine;
        #Euclidean;
        #Manhattan;
        #DotProduct;
    };
    
    public type SearchParams = {
        maxResults: Nat;
        minSimilarity: Float;
        similarityMeasure: SimilarityMeasure;
    };
    
    public type StorageStats = {
        totalEmbeddings: Nat;
        totalTokens: Nat;
        averageEmbeddingsPerToken: Float;
        cacheHitRate: Float;
        averageAccessCount: Float;
    };
    
    public type StorageConfig = {
        maxCacheSize: Nat;
        defaultSimilarityMeasure: SimilarityMeasure;
        defaultSearchMaxResults: Nat;
        defaultMinSimilarity: Float;
    };
    
    public class EmbeddingStorage(config: StorageConfig) {
        // Storage for embeddings
        private var embeddings = HashMap.HashMap<EmbeddingId, StoredEmbedding>(100, Text.equal, Text.hash);
        
        // Index by token ID
        private var tokenIndex = HashMap.HashMap<TokenId, [EmbeddingId]>(100, Text.equal, Text.hash);
        
        // Cache statistics
        private var cacheHits : Nat = 0;
        private var cacheMisses : Nat = 0;
        
        // Store an embedding
        public func storeEmbedding(
            tokenId: TokenId,
            vector: Vector,
            metadata: EmbeddingMetadata
        ) : EmbeddingId {
            // Generate a unique ID for the embedding
            let embeddingId = generateEmbeddingId(tokenId, metadata.modelId, metadata.modelVersion);
            
            // Create the stored embedding
            let storedEmbedding : StoredEmbedding = {
                id = embeddingId;
                tokenId = tokenId;
                vector = vector;
                metadata = metadata;
                lastAccessed = Time.now();
                accessCount = 0;
            };
            
            // Store the embedding
            embeddings.put(embeddingId, storedEmbedding);
            
            // Update the token index
            switch (tokenIndex.get(tokenId)) {
                case (null) {
                    tokenIndex.put(tokenId, [embeddingId]);
                };
                case (?ids) {
                    let updatedIds = Array.append(ids, [embeddingId]);
                    tokenIndex.put(tokenId, updatedIds);
                };
            };
            
            // Enforce cache size limit if needed
            if (embeddings.size() > config.maxCacheSize) {
                evictLeastRecentlyUsed();
            };
            
            embeddingId
        };
        
        // Generate a unique embedding ID
        private func generateEmbeddingId(tokenId: TokenId, modelId: Text, modelVersion: Nat) : EmbeddingId {
            tokenId # "_" # modelId # "_" # Nat.toText(modelVersion) # "_" # Int.toText(Time.now())
        };
        
        // Get an embedding by ID
        public func getEmbedding(embeddingId: EmbeddingId) : ?StoredEmbedding {
            switch (embeddings.get(embeddingId)) {
                case (null) {
                    cacheMisses += 1;
                    null
                };
                case (?embedding) {
                    cacheHits += 1;
                    
                    // Update access statistics
                    let updatedEmbedding = {
                        embedding with
                        lastAccessed = Time.now();
                        accessCount = embedding.accessCount + 1;
                    };
                    
                    embeddings.put(embeddingId, updatedEmbedding);
                    ?updatedEmbedding
                };
            }
        };
        
        // Get the most recent embedding for a token
        public func getLatestEmbedding(tokenId: TokenId) : ?StoredEmbedding {
            switch (tokenIndex.get(tokenId)) {
                case (null) {
                    cacheMisses += 1;
                    null
                };
                case (?ids) {
                    if (ids.size() == 0) {
                        cacheMisses += 1;
                        return null;
                    };
                    
                    // Find the most recently created embedding
                    var latestEmbedding : ?StoredEmbedding = null;
                    var latestTime : Int = 0;
                    
                    for (id in ids.vals()) {
                        switch (embeddings.get(id)) {
                            case (null) {};
                            case (?embedding) {
                                if (embedding.metadata.createdAt > latestTime) {
                                    latestTime := embedding.metadata.createdAt;
                                    latestEmbedding := ?embedding;
                                };
                            };
                        };
                    };
                    
                    switch (latestEmbedding) {
                        case (null) {
                            cacheMisses += 1;
                            null
                        };
                        case (?embedding) {
                            cacheHits += 1;
                            
                            // Update access statistics
                            let updatedEmbedding = {
                                embedding with
                                lastAccessed = Time.now();
                                accessCount = embedding.accessCount + 1;
                            };
                            
                            embeddings.put(embedding.id, updatedEmbedding);
                            ?updatedEmbedding
                        };
                    }
                };
            }
        };
        
        // Get all embeddings for a token
        public func getAllEmbeddingsForToken(tokenId: TokenId) : [StoredEmbedding] {
            switch (tokenIndex.get(tokenId)) {
                case (null) {
                    cacheMisses += 1;
                    []
                };
                case (?ids) {
                    cacheHits += 1;
                    
                    let embeddings = Buffer.Buffer<StoredEmbedding>(ids.size());
                    
                    for (id in ids.vals()) {
                        switch (getEmbedding(id)) {
                            case (null) {};
                            case (?embedding) {
                                embeddings.add(embedding);
                            };
                        };
                    };
                    
                    Buffer.toArray(embeddings)
                };
            }
        };
        
        // Delete an embedding
        public func deleteEmbedding(embeddingId: EmbeddingId) : Bool {
            switch (embeddings.get(embeddingId)) {
                case (null) {
                    false
                };
                case (?embedding) {
                    // Remove from embeddings storage
                    embeddings.delete(embeddingId);
                    
                    // Update token index
                    switch (tokenIndex.get(embedding.tokenId)) {
                        case (null) {};
                        case (?ids) {
                            let updatedIds = Array.filter<EmbeddingId>(
                                ids,
                                func(id: EmbeddingId) : Bool { id != embeddingId }
                            );
                            
                            if (updatedIds.size() == 0) {
                                tokenIndex.delete(embedding.tokenId);
                            } else {
                                tokenIndex.put(embedding.tokenId, updatedIds);
                            };
                        };
                    };
                    
                    true
                };
            }
        };
        
        // Delete all embeddings for a token
        public func deleteAllEmbeddingsForToken(tokenId: TokenId) : Nat {
            switch (tokenIndex.get(tokenId)) {
                case (null) {
                    0
                };
                case (?ids) {
                    var deletedCount = 0;
                    
                    for (id in ids.vals()) {
                        if (embeddings.get(id) != null) {
                            embeddings.delete(id);
                            deletedCount += 1;
                        };
                    };
                    
                    // Remove token from index
                    tokenIndex.delete(tokenId);
                    
                    deletedCount
                };
            }
        };
        
        // Find similar tokens based on embedding similarity
        public func findSimilarTokens(
            queryVector: Vector,
            params: ?SearchParams
        ) : [EmbeddingWithDistance] {
            let searchParams = switch (params) {
                case (null) {
                    {
                        maxResults = config.defaultSearchMaxResults;
                        minSimilarity = config.defaultMinSimilarity;
                        similarityMeasure = config.defaultSimilarityMeasure;
                    }
                };
                case (?p) { p };
            };
            
            let results = Buffer.Buffer<EmbeddingWithDistance>(embeddings.size());
            
            // Calculate similarity with all embeddings
            for ((_, embedding) in embeddings.entries()) {
                let distance = calculateDistance(
                    queryVector,
                    embedding.vector,
                    searchParams.similarityMeasure
                );
                
                // Filter by minimum similarity
                let shouldInclude = switch (searchParams.similarityMeasure) {
                    case (#Cosine) { distance >= searchParams.minSimilarity };
                    case (#DotProduct) { distance >= searchParams.minSimilarity };
                    case (#Euclidean) { distance <= 1.0 - searchParams.minSimilarity };
                    case (#Manhattan) { distance <= 1.0 - searchParams.minSimilarity };
                };
                
                if (shouldInclude) {
                    results.add({
                        embedding = embedding;
                        distance = distance;
                    });
                };
            };
            
            // Sort results
            let sortedResults = Array.sort<EmbeddingWithDistance>(
                Buffer.toArray(results),
                func(a, b) {
                    switch (searchParams.similarityMeasure) {
                        case (#Cosine) { Float.compare(b.distance, a.distance) }; // Higher is better
                        case (#DotProduct) { Float.compare(b.distance, a.distance) }; // Higher is better
                        case (#Euclidean) { Float.compare(a.distance, b.distance) }; // Lower is better
                        case (#Manhattan) { Float.compare(a.distance, b.distance) }; // Lower is better
                    }
                }
            );
            
            // Limit results
            if (sortedResults.size() <= searchParams.maxResults) {
                sortedResults
            } else {
                Array.subArray(sortedResults, 0, searchParams.maxResults)
            }
        };
        
        // Find similar tokens by token ID
        public func findSimilarTokensByTokenId(
            tokenId: TokenId,
            params: ?SearchParams
        ) : Result.Result<[EmbeddingWithDistance], Text> {
            switch (getLatestEmbedding(tokenId)) {
                case (null) {
                    #err("No embedding found for token: " # tokenId)
                };
                case (?embedding) {
                    #ok(findSimilarTokens(embedding.vector, params))
                };
            }
        };
        
        // Calculate distance between two vectors based on similarity measure
        private func calculateDistance(v1: Vector, v2: Vector, measure: SimilarityMeasure) : Distance {
            if (v1.size() != v2.size()) {
                return switch (measure) {
                    case (#Cosine) { -1.0 }; // Lowest similarity
                    case (#DotProduct) { -1.0 }; // Lowest similarity
                    case (#Euclidean) { Float.infinity }; // Highest distance
                    case (#Manhattan) { Float.infinity }; // Highest distance
                };
            };
            
            switch (measure) {
                case (#Cosine) {
                    calculateCosineSimilarity(v1, v2)
                };
                case (#DotProduct) {
                    calculateDotProduct(v1, v2)
                };
                case (#Euclidean) {
                    calculateEuclideanDistance(v1, v2)
                };
                case (#Manhattan) {
                    calculateManhattanDistance(v1, v2)
                };
            }
        };
        
        // Calculate cosine similarity
        private func calculateCosineSimilarity(v1: Vector, v2: Vector) : Float {
            var dotProduct = 0.0;
            var norm1 = 0.0;
            var norm2 = 0.0;
            
            for (i in Iter.range(0, v1.size() - 1)) {
                dotProduct += v1[i] * v2[i];
                norm1 += v1[i] * v1[i];
                norm2 += v2[i] * v2[i];
            };
            
            if (norm1 == 0.0 or norm2 == 0.0) {
                return 0.0;
            };
            
            dotProduct / (Float.sqrt(norm1) * Float.sqrt(norm2))
        };
        
        // Calculate dot product
        private func calculateDotProduct(v1: Vector, v2: Vector) : Float {
            var dotProduct = 0.0;
            
            for (i in Iter.range(0, v1.size() - 1)) {
                dotProduct += v1[i] * v2[i];
            };
            
            dotProduct
        };
        
        // Calculate Euclidean distance
        private func calculateEuclideanDistance(v1: Vector, v2: Vector) : Float {
            var sumSquaredDiff = 0.0;
            
            for (i in Iter.range(0, v1.size() - 1)) {
                let diff = v1[i] - v2[i];
                sumSquaredDiff += diff * diff;
            };
            
            Float.sqrt(sumSquaredDiff)
        };
        
        // Calculate Manhattan distance
        private func calculateManhattanDistance(v1: Vector, v2: Vector) : Float {
            var sum = 0.0;
            
            for (i in Iter.range(0, v1.size() - 1)) {
                let diff = v1[i] - v2[i];
                sum += Float.abs(diff);
            };
            
            sum
        };
        
        // Evict least recently used embeddings when cache is full
        private func evictLeastRecentlyUsed() {
            if (embeddings.size() <= config.maxCacheSize) {
                return;
            };
            
            var oldestTime = Time.now();
            var oldestId : ?EmbeddingId = null;
            
            for ((id, embedding) in embeddings.entries()) {
                if (embedding.lastAccessed < oldestTime) {
                    oldestTime := embedding.lastAccessed;
                    oldestId := ?id;
                };
            };
            
            switch (oldestId) {
                case (null) {};
                case (?id) {
                    // Get the embedding before deleting it
                    switch (embeddings.get(id)) {
                        case (null) {};
                        case (?embedding) {
                            // Remove from embeddings storage
                            embeddings.delete(id);
                            
                            // Update token index
                            switch (tokenIndex.get(embedding.tokenId)) {
                                case (null) {};
                                case (?ids) {
                                    let updatedIds = Array.filter<EmbeddingId>(
                                        ids,
                                        func(embId: EmbeddingId) : Bool { embId != id }
                                    );
                                    
                                    if (updatedIds.size() == 0) {
                                        tokenIndex.delete(embedding.tokenId);
                                    } else {
                                        tokenIndex.put(embedding.tokenId, updatedIds);
                                    };
                                };
                            };
                        };
                    };
                };
            };
        };
        
        // Get storage statistics
        public func getStorageStats() : StorageStats {
            let totalEmbeddings = embeddings.size();
            let totalTokens = tokenIndex.size();
            
            let avgEmbeddingsPerToken = if (totalTokens == 0) {
                0.0
            } else {
                Float.fromInt(totalEmbeddings) / Float.fromInt(totalTokens)
            };
            
            let cacheHitRate = if (cacheHits + cacheMisses == 0) {
                0.0
            } else {
                Float.fromInt(cacheHits) / Float.fromInt(cacheHits + cacheMisses)
            };
            
            var totalAccessCount = 0;
            for ((_, embedding) in embeddings.entries()) {
                totalAccessCount += embedding.accessCount;
            };
            
            let avgAccessCount = if (totalEmbeddings == 0) {
                0.0
            } else {
                Float.fromInt(totalAccessCount) / Float.fromInt(totalEmbeddings)
            };
            
            {
                totalEmbeddings = totalEmbeddings;
                totalTokens = totalTokens;
                averageEmbeddingsPerToken = avgEmbeddingsPerToken;
                cacheHitRate = cacheHitRate;
                averageAccessCount = avgAccessCount;
            }
        };
        
        // Reset cache statistics
        public func resetCacheStats() {
            cacheHits := 0;
            cacheMisses := 0;
        };
        
        // Get all token IDs
        public func getAllTokenIds() : [TokenId] {
            Iter.toArray(tokenIndex.keys())
        };
        
        // Count embeddings
        public func countEmbeddings() : Nat {
            embeddings.size()
        };
        
        // Count tokens
        public func countTokens() : Nat {
            tokenIndex.size()
        };
    };
}

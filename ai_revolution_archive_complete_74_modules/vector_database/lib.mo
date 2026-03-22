/**
 * Vector Database Module
 * 
 * This module provides the core functionality for a vector database system
 * that efficiently stores, indexes, and retrieves token embeddings.
 * It enables similarity search and nearest neighbor queries for token embeddings.
 */

import Array "mo:base/Array";
import Buffer "mo:base/Buffer";
import Float "mo:base/Float";
import HashMap "mo:base/HashMap";
import Hash "mo:base/Hash";
import Int "mo:base/Int";
import Iter "mo:base/Iter";
import Nat "mo:base/Nat";
import Option "mo:base/Option";
import Order "mo:base/Order";
import Result "mo:base/Result";
import Text "mo:base/Text";
import Time "mo:base/Time";

module {
    // Type definitions
    public type VectorId = Text;
    public type Vector = [Float];
    public type Dimension = Nat;
    public type Distance = Float;
    
    public type VectorMetadata = {
        tokenId: Text;
        createdAt: Time.Time;
        updatedAt: Time.Time;
        version: Nat;
        source: Text;
        description: ?Text;
        tags: [Text];
        properties: [(Text, Text)];
    };
    
    public type StoredVector = {
        id: VectorId;
        vector: Vector;
        metadata: VectorMetadata;
        lastAccessed: Time.Time;
        accessCount: Nat;
    };
    
    public type VectorWithDistance = {
        vector: StoredVector;
        distance: Distance;
    };
    
    public type SimilarityMeasure = {
        #Cosine;
        #Euclidean;
        #Manhattan;
        #DotProduct;
    };
    
    public type IndexType = {
        #HNSW; // Hierarchical Navigable Small World
        #KDTree;
        #BruteForce;
        #ProductQuantization;
    };
    
    public type SearchParams = {
        maxResults: Nat;
        minSimilarity: Float;
        similarityMeasure: SimilarityMeasure;
        filters: ?[(Text, Text)]; // Property filters
        includeTags: ?[Text];
        excludeTags: ?[Text];
        maxDistance: ?Float;
    };
    
    public type BatchSearchParams = {
        queries: [Vector];
        maxResults: Nat;
        similarityMeasure: SimilarityMeasure;
        filters: ?[(Text, Text)];
    };
    
    public type SearchResult = {
        results: [VectorWithDistance];
        queryTimeNanos: Int;
        totalCandidates: Nat;
    };
    
    public type BatchSearchResult = {
        results: [[VectorWithDistance]];
        queryTimeNanos: Int;
    };
    
    public type DatabaseStats = {
        totalVectors: Nat;
        dimensionality: Nat;
        averageQueryTime: Float;
        indexType: Text;
        memoryUsage: Nat;
        cacheHitRate: Float;
        lastOptimized: Time.Time;
    };
    
    public type DatabaseConfig = {
        initialCapacity: Nat;
        indexType: IndexType;
        defaultSimilarityMeasure: SimilarityMeasure;
        maxResults: Nat;
        minSimilarity: Float;
        enableCache: Bool;
        maxCacheSize: Nat;
        distanceThreshold: Float;
    };
    
    // Vector Index Implementation
    public class VectorIndex(indexType: IndexType) {
        private var vectors = HashMap.HashMap<VectorId, Vector>(100, Text.equal, Text.hash);
        private let indexTypeName = switch (indexType) {
            case (#HNSW) { "HNSW" };
            case (#KDTree) { "KDTree" };
            case (#BruteForce) { "BruteForce" };
            case (#ProductQuantization) { "ProductQuantization" };
        };
        
        public func addVector(id: VectorId, vector: Vector) {
            vectors.put(id, vector);
        };
        
        public func removeVector(id: VectorId) {
            vectors.delete(id);
        };
        
        public func searchNearest(
            queryVector: Vector,
            maxResults: Nat,
            similarityMeasure: SimilarityMeasure
        ) : [VectorId] {
            // For now, implement brute force search
            // In production, this would use the specified index type
            let results = Buffer.Buffer<(VectorId, Float)>(vectors.size());
            
            for ((id, vector) in vectors.entries()) {
                let distance = calculateVectorDistance(queryVector, vector, similarityMeasure);
                results.add((id, distance));
            };
            
            // Sort by distance/similarity
            let sortedResults = Array.sort<(VectorId, Float)>(
                Buffer.toArray(results),
                func(a, b) {
                    switch (similarityMeasure) {
                        case (#Cosine) { Float.compare(b.1, a.1) }; // Higher is better
                        case (#DotProduct) { Float.compare(b.1, a.1) }; // Higher is better
                        case (#Euclidean) { Float.compare(a.1, b.1) }; // Lower is better
                        case (#Manhattan) { Float.compare(a.1, b.1) }; // Lower is better
                    }
                }
            );
            
            // Return top results
            let limit = Nat.min(maxResults, sortedResults.size());
            let topResults = Array.subArray(sortedResults, 0, limit);
            Array.map<(VectorId, Float), VectorId>(topResults, func((id, _)) = id)
        };
        
        public func optimize() : async () {
            // Placeholder for index optimization
            // In production, this would rebuild/optimize the index structure
        };
        
        public func getIndexTypeName() : Text {
            indexTypeName
        };
        
        public func getMemoryUsage() : Nat {
            vectors.size() * 100 // Rough estimate
        };
        
        private func calculateVectorDistance(
            v1: Vector,
            v2: Vector,
            measure: SimilarityMeasure
        ) : Float {
            if (v1.size() != v2.size()) {
                return switch (measure) {
                    case (#Cosine) { -1.0 };
                    case (#DotProduct) { -1.0 };
                    case (#Euclidean) { 1e308 }; // Large float value instead of infinity
                    case (#Manhattan) { 1e308 }; // Large float value instead of infinity
                };
            };
            
            switch (measure) {
                case (#Cosine) {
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
                case (#DotProduct) {
                    var dotProduct = 0.0;
                    for (i in Iter.range(0, v1.size() - 1)) {
                        dotProduct += v1[i] * v2[i];
                    };
                    dotProduct
                };
                case (#Euclidean) {
                    var sumSquaredDiff = 0.0;
                    for (i in Iter.range(0, v1.size() - 1)) {
                        let diff = v1[i] - v2[i];
                        sumSquaredDiff += diff * diff;
                    };
                    Float.sqrt(sumSquaredDiff)
                };
                case (#Manhattan) {
                    var sum = 0.0;
                    for (i in Iter.range(0, v1.size() - 1)) {
                        let diff = v1[i] - v2[i];
                        sum += Float.abs(diff);
                    };
                    sum
                };
            }
        };
    };
    
    public class VectorDatabase(config: DatabaseConfig) {
        // Main storage for vectors
        private var vectors = HashMap.HashMap<VectorId, StoredVector>(config.initialCapacity, Text.equal, Text.hash);
        
        // Index by token ID
        private var tokenIndex = HashMap.HashMap<Text, [VectorId]>(config.initialCapacity, Text.equal, Text.hash);
        
        // Tag index
        private var tagIndex = HashMap.HashMap<Text, [VectorId]>(config.initialCapacity, Text.equal, Text.hash);
        
        // Vector index (to be replaced with actual implementation)
        private var vectorIndex : VectorIndex = VectorIndex(config.indexType);
        
        // Cache for query results
        private var queryCache = HashMap.HashMap<Text, [VectorWithDistance]>(config.maxCacheSize, Text.equal, Text.hash);
        
        // Statistics
        private var totalQueries : Nat = 0;
        private var totalQueryTimeNanos : Int = 0;
        private var cacheHits : Nat = 0;
        private var cacheMisses : Nat = 0;
        private var lastOptimizedTime : Time.Time = Time.now();
        
        // Insert a vector into the database
        public func insert(
            vector: Vector,
            metadata: VectorMetadata
        ) : VectorId {
            // Generate a unique ID
            let vectorId = generateVectorId(metadata.tokenId, metadata.version);
            
            // Create stored vector
            let storedVector : StoredVector = {
                id = vectorId;
                vector = vector;
                metadata = metadata;
                lastAccessed = Time.now();
                accessCount = 0;
            };
            
            // Store the vector
            vectors.put(vectorId, storedVector);
            
            // Update token index
            switch (tokenIndex.get(metadata.tokenId)) {
                case (null) {
                    tokenIndex.put(metadata.tokenId, [vectorId]);
                };
                case (?ids) {
                    let updatedIds = Array.append(ids, [vectorId]);
                    tokenIndex.put(metadata.tokenId, updatedIds);
                };
            };
            
            // Update tag index
            for (tag in metadata.tags.vals()) {
                switch (tagIndex.get(tag)) {
                    case (null) {
                        tagIndex.put(tag, [vectorId]);
                    };
                    case (?ids) {
                        let updatedIds = Array.append(ids, [vectorId]);
                        tagIndex.put(tag, updatedIds);
                    };
                };
            };
            
            // Update vector index
            vectorIndex.addVector(vectorId, vector);
            
            // Invalidate cache entries containing this token
            invalidateCache(metadata.tokenId);
            
            vectorId
        };
        
        // Generate a unique vector ID
        private func generateVectorId(tokenId: Text, version: Nat) : VectorId {
            tokenId # "_v" # Nat.toText(version) # "_" # Int.toText(Time.now())
        };
        
        // Retrieve a vector by ID
        public func get(vectorId: VectorId) : ?StoredVector {
            switch (vectors.get(vectorId)) {
                case (null) {
                    null
                };
                case (?vector) {
                    // Update access statistics
                    let updatedVector = {
                        vector with
                        lastAccessed = Time.now();
                        accessCount = vector.accessCount + 1;
                    };
                    
                    vectors.put(vectorId, updatedVector);
                    ?updatedVector
                };
            }
        };
        
        // Get the latest version of a vector for a token
        public func getLatestForToken(tokenId: Text) : ?StoredVector {
            switch (tokenIndex.get(tokenId)) {
                case (null) {
                    null
                };
                case (?vectorIds) {
                    if (vectorIds.size() == 0) {
                        return null;
                    };
                    
                    // Find the vector with the highest version
                    var latestVector : ?StoredVector = null;
                    var highestVersion : Nat = 0;
                    
                    for (id in vectorIds.vals()) {
                        switch (vectors.get(id)) {
                            case (null) {};
                            case (?vector) {
                                if (vector.metadata.version >= highestVersion) {
                                    highestVersion := vector.metadata.version;
                                    latestVector := ?vector;
                                };
                            };
                        };
                    };
                    
                    // Update access statistics if found
                    switch (latestVector) {
                        case (null) {
                            null
                        };
                        case (?vector) {
                            let updatedVector = {
                                vector with
                                lastAccessed = Time.now();
                                accessCount = vector.accessCount + 1;
                            };
                            
                            vectors.put(vector.id, updatedVector);
                            ?updatedVector
                        };
                    }
                };
            }
        };
        
        // Delete a vector
        public func delete(vectorId: VectorId) : Bool {
            switch (vectors.get(vectorId)) {
                case (null) {
                    false
                };
                case (?vector) {
                    // Remove from main storage
                    vectors.delete(vectorId);
                    
                    // Remove from token index
                    switch (tokenIndex.get(vector.metadata.tokenId)) {
                        case (null) {};
                        case (?ids) {
                            let updatedIds = Array.filter<VectorId>(
                                ids,
                                func(id: VectorId) : Bool { id != vectorId }
                            );
                            
                            if (updatedIds.size() == 0) {
                                tokenIndex.delete(vector.metadata.tokenId);
                            } else {
                                tokenIndex.put(vector.metadata.tokenId, updatedIds);
                            };
                        };
                    };
                    
                    // Remove from tag index
                    for (tag in vector.metadata.tags.vals()) {
                        switch (tagIndex.get(tag)) {
                            case (null) {};
                            case (?ids) {
                                let updatedIds = Array.filter<VectorId>(
                                    ids,
                                    func(id: VectorId) : Bool { id != vectorId }
                                );
                                
                                if (updatedIds.size() == 0) {
                                    tagIndex.delete(tag);
                                } else {
                                    tagIndex.put(tag, updatedIds);
                                };
                            };
                        };
                    };
                    
                    // Remove from vector index
                    vectorIndex.removeVector(vectorId);
                    
                    // Invalidate cache entries
                    invalidateCache(vector.metadata.tokenId);
                    
                    true
                };
            }
        };
        
        // Search for similar vectors
        public func search(
            queryVector: Vector,
            params: ?SearchParams
        ) : SearchResult {
            let startTime = Time.now();
            totalQueries += 1;
            
            // Set default parameters if not provided
            let searchParams = switch (params) {
                case (null) {
                    {
                        maxResults = config.maxResults;
                        minSimilarity = config.minSimilarity;
                        similarityMeasure = config.defaultSimilarityMeasure;
                        filters = null;
                        includeTags = null;
                        excludeTags = null;
                        maxDistance = null;
                    }
                };
                case (?p) { p };
            };
            
            // Generate cache key if caching is enabled
            let cacheKey = if (config.enableCache) {
                generateCacheKey(queryVector, searchParams)
            } else { 
                "" 
            };
            
            // Check cache
            if (config.enableCache and cacheKey != "") {
                switch (queryCache.get(cacheKey)) {
                    case (?cachedResults) {
                        cacheHits += 1;
                        let endTime = Time.now();
                        let queryTime = endTime - startTime;
                        totalQueryTimeNanos += queryTime;
                        
                        return {
                            results = cachedResults;
                            queryTimeNanos = queryTime;
                            totalCandidates = cachedResults.size();
                        };
                    };
                    case (null) {
                        cacheMisses += 1;
                    };
                };
            };
            
            // Perform vector search using the index
            let vectorIds = vectorIndex.searchNearest(
                queryVector,
                searchParams.maxResults * 2, // Fetch more for filtering
                searchParams.similarityMeasure
            );
            
            let candidateCount = vectorIds.size();
            let results = Buffer.Buffer<VectorWithDistance>(candidateCount);
            
            // Calculate distances and filter results
            for (id in vectorIds.vals()) {
                switch (vectors.get(id)) {
                    case (null) {};
                    case (?vector) {
                        // Apply filters if specified
                        let passesFilters = switch (searchParams.filters) {
                            case (null) { true };
                            case (?filters) { matchesFilters(vector, filters) };
                        };
                        
                        let passesTagInclusion = switch (searchParams.includeTags) {
                            case (null) { true };
                            case (?includeTags) { hasAnyTag(vector, includeTags) };
                        };
                        
                        let passesTagExclusion = switch (searchParams.excludeTags) {
                            case (null) { true };
                            case (?excludeTags) { not hasAnyTag(vector, excludeTags) };
                        };
                        
                        if (passesFilters and passesTagInclusion and passesTagExclusion) {
                            let distance = calculateDistance(
                                queryVector,
                                vector.vector,
                                searchParams.similarityMeasure
                            );
                            
                            let passesDistanceThreshold = switch (searchParams.maxDistance) {
                                case (null) { true };
                                case (?maxDistance) {
                                    switch (searchParams.similarityMeasure) {
                                        case (#Cosine or #DotProduct) { distance >= searchParams.minSimilarity };
                                        case (#Euclidean or #Manhattan) { distance <= maxDistance };
                                    }
                                };
                            };
                            
                            if (passesDistanceThreshold) {
                                results.add({
                                    vector = vector;
                                    distance = distance;
                                });
                            };
                        };
                    };
                };
            };
            
            // Sort results
            let sortedResults = Array.sort<VectorWithDistance>(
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
            let limitedResults = if (sortedResults.size() <= searchParams.maxResults) {
                sortedResults
            } else {
                Array.subArray(sortedResults, 0, searchParams.maxResults)
            };
            
            // Cache results if enabled
            if (config.enableCache and cacheKey != "") {
                if (queryCache.size() >= config.maxCacheSize) {
                    // Evict a random entry if cache is full
                    // In a real implementation, we would use an LRU strategy
                    let keysIter = queryCache.keys();
                    switch (keysIter.next()) {
                        case (?key) { queryCache.delete(key) };
                        case (null) {};
                    };
                };
                
                queryCache.put(cacheKey, limitedResults);
            };
            
            let endTime = Time.now();
            let queryTime = endTime - startTime;
            totalQueryTimeNanos += queryTime;
            
            {
                results = limitedResults;
                queryTimeNanos = queryTime;
                totalCandidates = candidateCount;
            }
        };
        
        // Generate a cache key for a query
        private func generateCacheKey(
            queryVector: Vector,
            params: SearchParams
        ) : Text {
            // In a real implementation, we would use a more efficient encoding
            // For now, use a simple concatenation of key parts
            
            let similarityMeasure = switch (params.similarityMeasure) {
                case (#Cosine) { "cos" };
                case (#DotProduct) { "dot" };
                case (#Euclidean) { "euc" };
                case (#Manhattan) { "man" };
            };
            
            let vectorPart = Array.foldLeft<Float, Text>(
                queryVector,
                "",
                func(acc, val) { acc # Float.toText(val) # "," }
            );
            
            let filterPart = switch (params.filters) {
                case (null) { "" };
                case (?filters) {
                    Array.foldLeft<(Text, Text), Text>(
                        filters,
                        "",
                        func(acc, val) { acc # val.0 # ":" # val.1 # "," }
                    )
                };
            };
            
            let includePart = switch (params.includeTags) {
                case (null) { "" };
                case (?tags) {
                    Array.foldLeft<Text, Text>(
                        tags,
                        "inc:",
                        func(acc, val) { acc # val # "," }
                    )
                };
            };
            
            let excludePart = switch (params.excludeTags) {
                case (null) { "" };
                case (?tags) {
                    Array.foldLeft<Text, Text>(
                        tags,
                        "exc:",
                        func(acc, val) { acc # val # "," }
                    )
                };
            };
            
            vectorPart # "|" # similarityMeasure # "|" # 
            Nat.toText(params.maxResults) # "|" # Float.toText(params.minSimilarity) # "|" #
            filterPart # "|" # includePart # "|" # excludePart
        };
        
        // Batch search for multiple query vectors
        public func batchSearch(params: BatchSearchParams) : BatchSearchResult {
            let startTime = Time.now();
            
            let results = Buffer.Buffer<[VectorWithDistance]>(params.queries.size());
            
            // Perform searches for each query vector
            for (queryVector in params.queries.vals()) {
                let searchParams : SearchParams = {
                    maxResults = params.maxResults;
                    minSimilarity = config.minSimilarity;
                    similarityMeasure = params.similarityMeasure;
                    filters = params.filters;
                    includeTags = null;
                    excludeTags = null;
                    maxDistance = null;
                };
                
                let searchResult = search(queryVector, ?searchParams);
                results.add(searchResult.results);
            };
            
            let endTime = Time.now();
            
            {
                results = Buffer.toArray(results);
                queryTimeNanos = endTime - startTime;
            }
        };
        
        // Check if a vector matches filters
        private func matchesFilters(
            vector: StoredVector,
            filters: [(Text, Text)]
        ) : Bool {
            let properties = vector.metadata.properties;
            
            for ((filterKey, filterValue) in filters.vals()) {
                var found = false;
                
                for ((key, value) in properties.vals()) {
                    if (key == filterKey and value == filterValue) {
                        found := true;
                    };
                };
                
                if (not found) {
                    return false;
                };
            };
            
            true
        };
        
        // Check if a vector has any of the specified tags
        private func hasAnyTag(
            vector: StoredVector,
            tags: [Text]
        ) : Bool {
            let vectorTags = vector.metadata.tags;
            
            for (tag in tags.vals()) {
                for (vectorTag in vectorTags.vals()) {
                    if (vectorTag == tag) {
                        return true;
                    };
                };
            };
            
            false
        };
        
        // Calculate distance between two vectors
        private func calculateDistance(
            v1: Vector,
            v2: Vector,
            measure: SimilarityMeasure
        ) : Distance {
            if (v1.size() != v2.size()) {
                return switch (measure) {
                    case (#Cosine) { -1.0 }; // Lowest similarity
                    case (#DotProduct) { -1.0 }; // Lowest similarity
                    case (#Euclidean) { 1e308 }; // Highest distance (large float value)
                    case (#Manhattan) { 1e308 }; // Highest distance (large float value)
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
        
        // Invalidate cache entries containing a specific token ID
        private func invalidateCache(_tokenId: Text) {
            // In a production system, we would maintain a mapping from token ID to cache keys
            // For now, we'll just clear the entire cache when a token is modified
            if (config.enableCache) {
                queryCache := HashMap.HashMap<Text, [VectorWithDistance]>(config.maxCacheSize, Text.equal, Text.hash);
            };
        };
        
        // Optimize the database indexes
        public func optimize() : async () {
            // Rebuild vector indexes for optimal performance
            await vectorIndex.optimize();
            lastOptimizedTime := Time.now();
        };
        
        // Get database statistics
        public func getStats() : DatabaseStats {
            let averageQueryTime = if (totalQueries == 0) {
                0.0
            } else {
                Float.fromInt(totalQueryTimeNanos) / Float.fromInt(totalQueries)
            };
            
            let cacheHitRate = if (cacheHits + cacheMisses == 0) {
                0.0
            } else {
                Float.fromInt(cacheHits) / Float.fromInt(cacheHits + cacheMisses)
            };
            
            let dimensionality = if (vectors.size() == 0) {
                0
            } else {
                // Get dimension from first vector
                let valsIter = vectors.vals();
                switch (valsIter.next()) {
                    case (?vector) { vector.vector.size() };
                    case (null) { 0 };
                }
            };
            
            {
                totalVectors = vectors.size();
                dimensionality = dimensionality;
                averageQueryTime = averageQueryTime;
                indexType = vectorIndex.getIndexTypeName();
                memoryUsage = vectorIndex.getMemoryUsage();
                cacheHitRate = cacheHitRate;
                lastOptimized = lastOptimizedTime;
            }
        };
        
        // Reset statistics
        public func resetStats() {
            totalQueries := 0;
            totalQueryTimeNanos := 0;
            cacheHits := 0;
            cacheMisses := 0;
        };
        
        // Get all token IDs
        public func getAllTokenIds() : [Text] {
            Iter.toArray(tokenIndex.keys())
        };
        
        // Count vectors
        public func countVectors() : Nat {
            vectors.size()
        };
        
        // Count tokens
        public func countTokens() : Nat {
            tokenIndex.size()
        };
        
        // Count by tag
        public func countByTag(tag: Text) : Nat {
            switch (tagIndex.get(tag)) {
                case (null) { 0 };
                case (?ids) { ids.size() };
            }
        };
        
        // List all tags
        public func listTags() : [(Text, Nat)] {
            let result = Buffer.Buffer<(Text, Nat)>(tagIndex.size());
            
            for ((tag, ids) in tagIndex.entries()) {
                result.add((tag, ids.size()));
            };
            
            Buffer.toArray(result)
        };
    };
}

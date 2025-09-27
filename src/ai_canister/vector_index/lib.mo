/**
 * Vector Index Module
 * 
 * This module implements various vector indexing algorithms for efficient
 * similarity search and nearest neighbor queries. It focuses on the
 * Hierarchical Navigable Small World (HNSW) algorithm for approximate
 * nearest neighbor search with configurable accuracy/performance tradeoffs.
 */

import Array "mo:base/Array";
import Buffer "mo:base/Buffer";
import Float "mo:base/Float";
import HashMap "mo:base/HashMap";
import Hash "mo:base/Hash";
import Int "mo:base/Int";
import Iter "mo:base/Iter";
import List "mo:base/List";
import Nat "mo:base/Nat";
import Option "mo:base/Option";
import Order "mo:base/Order";
import Prim "mo:prim";
import Random "mo:base/Random";
import Result "mo:base/Result";
import Text "mo:base/Text";
import Time "mo:base/Time";

module {
    // Type definitions
    public type VectorId = Text;
    public type Vector = [Float];
    public type Dimension = Nat;
    public type Distance = Float;
    public type Level = Nat;
    
    public type SimilarityMeasure = {
        #Cosine;
        #Euclidean;
        #Manhattan;
        #DotProduct;
    };
    
    public type VectorWithDistance = {
        id: VectorId;
        distance: Distance;
    };
    
    public type HNSWConfig = {
        m: Nat;            // Maximum number of connections per element
        efConstruction: Nat; // Size of the dynamic candidate list for construction
        maxLevel: Nat;     // Maximum level in the graph
        similarityMeasure: SimilarityMeasure;
        seed: ?[Nat8];     // Seed for random level generation
    };
    
    // Node in the HNSW graph
    public type HNSWNode = {
        id: VectorId;
        vector: Vector;
        level: Level;
        connections: [Buffer.Buffer<VectorId>]; // Connections at each level
    };
    
    // Main HNSW Index class
    public class HNSWIndex(config: HNSWConfig, dimensions: Nat) {
        // State variables
        private var nodes = HashMap.HashMap<VectorId, HNSWNode>(100, Text.equal, Text.hash);
        private var vectors = HashMap.HashMap<VectorId, Vector>(100, Text.equal, Text.hash);
        private var entryPoint : ?VectorId = null;
        private var maxLevelReached : Level = 0;
        private var vectorCount : Nat = 0;
        private var dimension : Dimension = dimensions;
        
        // Add a vector to the index
        public func addVector(id: VectorId, vector: Vector) : Result.Result<(), Text> {
            if (vector.size() != dimension) {
                return #err("Vector dimension " # Nat.toText(vector.size()) # 
                           " doesn't match index dimension " # Nat.toText(dimension));
            };
            
            if (nodes.get(id) != null) {
                return #err("Vector with ID " # id # " already exists in the index");
            };
            
            // Generate random level for the new element
            let level = generateRandomLevel();
            
            // Create connections buffers for each level
            let connections = Array.tabulate<Buffer.Buffer<VectorId>>(
                level + 1,
                func(_) { Buffer.Buffer<VectorId>(config.m) }
            );
            
            // Create the new node
            let newNode : HNSWNode = {
                id = id;
                vector = vector;
                level = level;
                connections = connections;
            };
            
            // Store the node and vector
            nodes.put(id, newNode);
            vectors.put(id, vector);
            vectorCount += 1;
            
            // Update max level if needed
            if (level > maxLevelReached) {
                maxLevelReached := level;
            };
            
            // If this is the first element, set it as the entry point
            switch (entryPoint) {
                case (null) {
                    entryPoint := ?id;
                    return #ok(());
                };
                case (?ep) {
                    // Connect the new element to the graph
                    return insertIntoGraph(newNode, ep);
                };
            };
        };
        
        // Generate a random level according to the exponential distribution
        private func generateRandomLevel() : Level {
            // This is a simplification - in a real implementation we would
            // use proper random number generation with exponential distribution
            // For now, we'll use a simple approximation
            
            let maxLevel = config.maxLevel;
            let base = 1.0 / Float.fromInt(config.m);
            
            var r = Float.fromInt(vectorCount % 1000) / 1000.0;  // Simple pseudo-random between 0 and 1
            var level : Level = 0;
            
            while (r < base and level < maxLevel) {
                level += 1;
                r := r / base;
            };
            
            level
        };
        
        // Insert a new node into the HNSW graph
        private func insertIntoGraph(node: HNSWNode, entryPointId: VectorId) : Result.Result<(), Text> {
            let nodeVector = node.vector;
            let nodeId = node.id;
            let nodeLevel = node.level;
            
            // Get entry point node
            switch (nodes.get(entryPointId)) {
                case (null) {
                    return #err("Entry point " # entryPointId # " not found in the index");
                };
                case (?ep) {
                    var currObj = ep;
                    var currId = entryPointId;
                    
                    // Find the closest element to the new one at each level from maxLevel to nodeLevel+1
                    var level = Int.max(maxLevelReached, nodeLevel);
                    
                    while (level > nodeLevel) {
                        let closestId = searchBaseLayer(
                            currId, 
                            nodeVector, 
                            1, 
                            Nat.fromInt(level)
                        )[0].id;
                        
                        switch (nodes.get(closestId)) {
                            case (null) {
                                return #err("Node " # closestId # " not found during insertion");
                            };
                            case (?closest) {
                                currObj := closest;
                                currId := closestId;
                            };
                        };
                        
                        level -= 1;
                    };
                    
                    // For levels from min(nodeLevel, maxLevel) down to 0
                    level := Int.min(nodeLevel, maxLevelReached);
                    
                    while (level >= 0) {
                        // Find ef closest elements
                        let efSearch = if (level == 0) {
                            config.efConstruction
                        } else {
                            config.efConstruction / 2
                        };
                        
                        let neighbors = searchBaseLayer(
                            currId, 
                            nodeVector, 
                            efSearch, 
                            Nat.fromInt(level)
                        );
                        
                        // Select M closest elements as neighbors for the current level
                        let mNeighbors = selectNeighbors(nodeVector, neighbors, config.m);
                        
                        // Add bidirectional connections
                        for (neighborId in mNeighbors.vals()) {
                            // Add connection from new node to neighbor
                            switch (nodes.get(nodeId)) {
                                case (null) {
                                    return #err("New node " # nodeId # " not found during connection");
                                };
                                case (?node) {
                                    if (Nat.fromInt(level) < node.connections.size()) {
                                        node.connections[Nat.fromInt(level)].add(neighborId);
                                    };
                                };
                            };
                            
                            // Add connection from neighbor to new node
                            switch (nodes.get(neighborId)) {
                                case (null) {
                                    return #err("Neighbor " # neighborId # " not found during connection");
                                };
                                case (?neighbor) {
                                    if (Nat.fromInt(level) < neighbor.connections.size()) {
                                        neighbor.connections[Nat.fromInt(level)].add(nodeId);
                                    };
                                };
                            };
                        };
                        
                        // Update current entry point
                        if (level > 0) {
                            // Find closest among neighbors
                            var minDist = Float.infinity;
                            var closestId = currId;
                            
                            for (neighborId in mNeighbors.vals()) {
                                switch (vectors.get(neighborId)) {
                                    case (null) {
                                        return #err("Vector for " # neighborId # " not found during entry point update");
                                    };
                                    case (?vec) {
                                        let dist = calculateDistance(nodeVector, vec, config.similarityMeasure);
                                        if (dist < minDist) {
                                            minDist := dist;
                                            closestId := neighborId;
                                        };
                                    };
                                };
                            };
                            
                            currId := closestId;
                            switch (nodes.get(currId)) {
                                case (null) {
                                    return #err("Node " # currId # " not found during entry point update");
                                };
                                case (?closest) {
                                    currObj := closest;
                                };
                            };
                        };
                        
                        level -= 1;
                    };
                    
                    // Update global entry point if new node level is higher
                    if (nodeLevel > maxLevelReached) {
                        entryPoint := ?nodeId;
                        maxLevelReached := nodeLevel;
                    };
                    
                    #ok(())
                };
            };
        };
        
        // Search base layer for nearest neighbors
        private func searchBaseLayer(
            entryPointId: VectorId, 
            queryVector: Vector, 
            ef: Nat, 
            level: Level
        ) : [VectorWithDistance] {
            var visitedSet = HashMap.HashMap<VectorId, Bool>(100, Text.equal, Text.hash);
            var candidateSet = Buffer.Buffer<VectorWithDistance>(ef);
            var resultSet = Buffer.Buffer<VectorWithDistance>(ef);
            
            // Get entry point
            switch (vectors.get(entryPointId)) {
                case (null) {
                    return []; // Entry point not found
                };
                case (?entryPointVector) {
                    let distance = calculateDistance(queryVector, entryPointVector, config.similarityMeasure);
                    
                    candidateSet.add({
                        id = entryPointId;
                        distance = distance;
                    });
                    
                    resultSet.add({
                        id = entryPointId;
                        distance = distance;
                    });
                    
                    visitedSet.put(entryPointId, true);
                    
                    // Process candidates until candidate set is empty or no closer elements can be found
                    while (candidateSet.size() > 0) {
                        // Get closest candidate
                        let closestIdx = getClosestIndex(Buffer.toArray(candidateSet));
                        let closest = candidateSet.get(closestIdx);
                        
                        // If furthest in result is closer than closest in candidates, we're done
                        if (resultSet.size() >= ef) {
                            let furthestIdx = getFurthestIndex(Buffer.toArray(resultSet));
                            let furthest = resultSet.get(furthestIdx);
                            
                            if (closest.distance > furthest.distance) {
                                break;
                            };
                        };
                        
                        // Remove closest from candidates
                        let _ = candidateSet.remove(closestIdx);
                        
                        // Get connections of closest at current level
                        switch (nodes.get(closest.id)) {
                            case (null) {
                                continue; // Node not found, skip
                            };
                            case (?node) {
                                if (level >= node.connections.size()) {
                                    continue; // No connections at this level
                                };
                                
                                let connections = node.connections[level];
                                
                                // Process each connection
                                for (connId in connections.vals()) {
                                    if (Option.isSome(visitedSet.get(connId))) {
                                        continue; // Already visited
                                    };
                                    
                                    visitedSet.put(connId, true);
                                    
                                    // Calculate distance to query
                                    switch (vectors.get(connId)) {
                                        case (null) {
                                            continue; // Vector not found, skip
                                        };
                                        case (?connVector) {
                                            let connDist = calculateDistance(
                                                queryVector, 
                                                connVector, 
                                                config.similarityMeasure
                                            );
                                            
                                            // If resultSet not full or better than furthest in resultSet
                                            if (resultSet.size() < ef or connDist < resultSet.get(getFurthestIndex(Buffer.toArray(resultSet))).distance) {
                                                // Add to candidates
                                                candidateSet.add({
                                                    id = connId;
                                                    distance = connDist;
                                                });
                                                
                                                // Add to results
                                                resultSet.add({
                                                    id = connId;
                                                    distance = connDist;
                                                });
                                                
                                                // Trim resultSet if needed
                                                while (resultSet.size() > ef) {
                                                    let _ = resultSet.remove(getFurthestIndex(Buffer.toArray(resultSet)));
                                                };
                                            };
                                        };
                                    };
                                };
                            };
                        };
                    };
                };
            };
            
            // Sort results by distance
            let sorted = Array.sort<VectorWithDistance>(
                Buffer.toArray(resultSet),
                func(a, b) {
                    if (a.distance < b.distance) { #less }
                    else if (a.distance > b.distance) { #greater }
                    else { #equal }
                }
            );
            
            sorted
        };
        
        // Select m nearest neighbors from candidates
        private func selectNeighbors(
            queryVector: Vector,
            candidates: [VectorWithDistance],
            m: Nat
        ) : [VectorId] {
            // Simple approach: just take the m closest candidates
            let sorted = Array.sort<VectorWithDistance>(
                candidates,
                func(a, b) {
                    if (a.distance < b.distance) { #less }
                    else if (a.distance > b.distance) { #greater }
                    else { #equal }
                }
            );
            
            let result = Buffer.Buffer<VectorId>(m);
            let count = Int.min(sorted.size(), m);
            
            for (i in Iter.range(0, count - 1)) {
                result.add(sorted[i].id);
            };
            
            Buffer.toArray(result)
        };
        
        // Get the index of the closest element in an array
        private func getClosestIndex(candidates: [VectorWithDistance]) : Nat {
            var minDist = Float.infinity;
            var minIdx = 0;
            
            for (i in Iter.range(0, candidates.size() - 1)) {
                if (candidates[i].distance < minDist) {
                    minDist := candidates[i].distance;
                    minIdx := i;
                };
            };
            
            minIdx
        };
        
        // Get the index of the furthest element in an array
        private func getFurthestIndex(candidates: [VectorWithDistance]) : Nat {
            var maxDist = 0.0;
            var maxIdx = 0;
            
            for (i in Iter.range(0, candidates.size() - 1)) {
                if (candidates[i].distance > maxDist) {
                    maxDist := candidates[i].distance;
                    maxIdx := i;
                };
            };
            
            maxIdx
        };
        
        // Search for k nearest neighbors to the query vector
        public func searchKNN(
            queryVector: Vector,
            k: Nat,
            ef: ?Nat
        ) : Result.Result<[VectorWithDistance], Text> {
            if (queryVector.size() != dimension) {
                return #err("Query vector dimension " # Nat.toText(queryVector.size()) # 
                           " doesn't match index dimension " # Nat.toText(dimension));
            };
            
            if (vectorCount == 0) {
                return #ok([]);
            };
            
            let efSearch = Option.get(ef, k * 2);
            
            switch (entryPoint) {
                case (null) {
                    #err("Index is empty")
                };
                case (?ep) {
                    var currId = ep;
                    var level = maxLevelReached;
                    
                    // Traverse from top level down to level 1
                    while (level > 0) {
                        let neighbors = searchBaseLayer(currId, queryVector, 1, level);
                        if (neighbors.size() > 0) {
                            currId := neighbors[0].id;
                        };
                        level -= 1;
                    };
                    
                    // Search at level 0 with higher ef
                    let results = searchBaseLayer(currId, queryVector, efSearch, 0);
                    
                    // Return k nearest
                    let kNearest = if (results.size() <= k) {
                        results
                    } else {
                        Array.subArray(results, 0, k)
                    };
                    
                    #ok(kNearest)
                };
            };
        };
        
        // Search radius returns all vectors within a certain radius
        public func searchRadius(
            queryVector: Vector,
            radius: Float,
            maxResults: ?Nat
        ) : Result.Result<[VectorWithDistance], Text> {
            if (queryVector.size() != dimension) {
                return #err("Query vector dimension " # Nat.toText(queryVector.size()) # 
                           " doesn't match index dimension " # Nat.toText(dimension));
            };
            
            if (vectorCount == 0) {
                return #ok([]);
            };
            
            // First search with large ef to get many candidates
            let ef = Option.get(maxResults, 100);
            let knnResult = searchKNN(queryVector, ef, ?Nat.max(ef, 100));
            
            switch (knnResult) {
                case (#err(e)) {
                    return #err(e);
                };
                case (#ok(neighbors)) {
                    // Filter by radius
                    let inRadius = Array.filter<VectorWithDistance>(
                        neighbors,
                        func(n) { n.distance <= radius }
                    );
                    
                    // Limit results if maxResults is specified
                    switch (maxResults) {
                        case (null) {
                            return #ok(inRadius);
                        };
                        case (?max) {
                            if (inRadius.size() <= max) {
                                return #ok(inRadius);
                            } else {
                                return #ok(Array.subArray(inRadius, 0, max));
                            };
                        };
                    };
                };
            };
        };
        
        // Calculate distance between two vectors
        public func calculateDistance(v1: Vector, v2: Vector, measure: SimilarityMeasure) : Distance {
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
        
        // Get index stats
        public func getStats() : {
            vectorCount: Nat;
            dimension: Dimension;
            maxLevel: Level;
            entryPointId: ?VectorId;
        } {
            {
                vectorCount = vectorCount;
                dimension = dimension;
                maxLevel = maxLevelReached;
                entryPointId = entryPoint;
            }
        };
        
        // Get all vector IDs
        public func getAllVectorIds() : [VectorId] {
            Iter.toArray(vectors.keys())
        };
        
        // Get a vector by ID
        public func getVector(id: VectorId) : ?Vector {
            vectors.get(id)
        };
        
        // Remove a vector from the index
        public func removeVector(id: VectorId) : Bool {
            switch (nodes.get(id)) {
                case (null) {
                    false // Vector not found
                };
                case (?node) {
                    // Remove connections to this node
                    for (level in Iter.range(0, Int.min(node.level, maxLevelReached))) {
                        let connections = node.connections[level];
                        
                        for (connId in connections.vals()) {
                            switch (nodes.get(connId)) {
                                case (null) {
                                    // Connection not found, skip
                                };
                                case (?connNode) {
                                    if (level < connNode.connections.size()) {
                                        // Remove this node from connection's connections
                                        let connConnections = connNode.connections[level];
                                        let filtered = Buffer.Buffer<VectorId>(connConnections.size());
                                        
                                        for (cid in connConnections.vals()) {
                                            if (cid != id) {
                                                filtered.add(cid);
                                            };
                                        };
                                        
                                        // Replace connections
                                        connNode.connections[level] := filtered;
                                    };
                                };
                            };
                        };
                    };
                    
                    // Remove from nodes and vectors
                    nodes.delete(id);
                    vectors.delete(id);
                    vectorCount -= 1;
                    
                    // Update entry point if needed
                    if (entryPoint == ?id) {
                        // Find new entry point - use highest level node
                        var newEntryPoint : ?VectorId = null;
                        var highestLevel : Level = 0;
                        
                        for ((nid, n) in nodes.entries()) {
                            if (n.level > highestLevel) {
                                highestLevel := n.level;
                                newEntryPoint := ?nid;
                            };
                        };
                        
                        entryPoint := newEntryPoint;
                        maxLevelReached := highestLevel;
                    };
                    
                    true
                };
            }
        };
    };
    
    // KD-Tree Index
    public class KDTreeIndex(dimensions: Nat) {
        // KD-Tree implementation would go here
        // Simplified for this example
        
        public func addVector(id: VectorId, vector: Vector) : Result.Result<(), Text> {
            #err("KDTree index not implemented yet")
        };
        
        public func searchKNN(queryVector: Vector, k: Nat, ef: ?Nat) : Result.Result<[VectorWithDistance], Text> {
            #err("KDTree index not implemented yet")
        };
    };
    
    // Brute Force Index - useful for testing and small datasets
    public class BruteForceIndex(similarityMeasure: SimilarityMeasure, dimensions: Nat) {
        private var vectors = HashMap.HashMap<VectorId, Vector>(100, Text.equal, Text.hash);
        
        public func addVector(id: VectorId, vector: Vector) : Result.Result<(), Text> {
            if (vector.size() != dimensions) {
                return #err("Vector dimension " # Nat.toText(vector.size()) # 
                            " doesn't match index dimension " # Nat.toText(dimensions));
            };
            
            vectors.put(id, vector);
            #ok(())
        };
        
        public func searchKNN(queryVector: Vector, k: Nat, _ef: ?Nat) : Result.Result<[VectorWithDistance], Text> {
            if (queryVector.size() != dimensions) {
                return #err("Query vector dimension " # Nat.toText(queryVector.size()) # 
                            " doesn't match index dimension " # Nat.toText(dimensions));
            };
            
            let results = Buffer.Buffer<VectorWithDistance>(vectors.size());
            
            for ((id, vector) in vectors.entries()) {
                let distance = calculateDistance(queryVector, vector, similarityMeasure);
                results.add({
                    id = id;
                    distance = distance;
                });
            };
            
            // Sort by distance
            let sorted = Array.sort<VectorWithDistance>(
                Buffer.toArray(results),
                func(a, b) {
                    if (a.distance < b.distance) { #less }
                    else if (a.distance > b.distance) { #greater }
                    else { #equal }
                }
            );
            
            // Return k nearest
            let kNearest = if (sorted.size() <= k) {
                sorted
            } else {
                Array.subArray(sorted, 0, k)
            };
            
            #ok(kNearest)
        };
        
        public func removeVector(id: VectorId) : Bool {
            switch (vectors.get(id)) {
                case (null) { false };
                case (?_) {
                    vectors.delete(id);
                    true
                };
            }
        };
        
        public func getVector(id: VectorId) : ?Vector {
            vectors.get(id)
        };
        
        public func getAllVectorIds() : [VectorId] {
            Iter.toArray(vectors.keys())
        };
        
        public func getStats() : {
            vectorCount: Nat;
            dimension: Dimension;
        } {
            {
                vectorCount = vectors.size();
                dimension = dimensions;
            }
        };
        
        // Calculate distance between two vectors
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
    };
}

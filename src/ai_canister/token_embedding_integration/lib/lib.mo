/**
 * Token Embedding Integration Module
 * 
 * This module integrates the token embedding components and provides a unified API
 * for token embedding generation, storage, retrieval, and similarity search.
 */

import Array "mo:base/Array";
import Buffer "mo:base/Buffer";
import Debug "mo:base/Debug";
import Float "mo:base/Float";
import HashMap "mo:base/HashMap";
import Int "mo:base/Int";
import Iter "mo:base/Iter";
import Nat "mo:base/Nat";
import Option "mo:base/Option";
import Result "mo:base/Result";
import Text "mo:base/Text";
import Time "mo:base/Time";

import TokenEmbeddings "./token_embeddings";
import TokenFeatureExtraction "./token_feature_extraction";
import EmbeddingModelTrainer "./embedding_model_trainer";
import EmbeddingStorage "./embedding_storage";

module {
    // Type definitions
    public type TokenId = Text;
    public type EmbeddingId = Text;
    public type ModelId = Text;
    public type Vector = [Float];
    
    public type TokenInfo = TokenEmbeddings.TokenInfo;
    
    public type SimilarTokenResult = {
        tokenId: TokenId;
        similarity: Float;
        tokenInfo: ?TokenInfo;
        embeddingId: EmbeddingId;
    };
    
    public type TokenEmbeddingResult = {
        tokenId: TokenId;
        embeddingId: EmbeddingId;
        vector: Vector;
        modelId: ModelId;
        generatedAt: Time.Time;
        dimensions: Nat;
    };
    
    public type IntegrationError = {
        #FeatureExtractionError: Text;
        #ModelError: Text;
        #StorageError: Text;
        #NotFound: Text;
        #InvalidInput: Text;
        #InternalError: Text;
    };
    
    public type IntegrationConfig = {
        defaultModelId: ModelId;
        defaultEmbeddingDimension: Nat;
        maxResultsDefault: Nat;
        minSimilarityThreshold: Float;
        enableCaching: Bool;
    };
    
    public class TokenEmbeddingIntegration(
        featureExtractor: TokenFeatureExtraction.TokenFeatureExtractor,
        modelTrainer: EmbeddingModelTrainer.EmbeddingModelTrainer,
        embeddingStorage: EmbeddingStorage.EmbeddingStorage,
        config: IntegrationConfig
    ) {
        // Token info storage for lookup
        private var tokenInfoStorage = HashMap.HashMap<TokenId, TokenInfo>(100, Text.equal, Text.hash);
        
        // Generate embedding for a token
        public func generateEmbedding(
            token: TokenInfo
        ) : async Result.Result<TokenEmbeddingResult, IntegrationError> {
            try {
                // Store token info for future reference
                tokenInfoStorage.put(token.symbol, token);
                
                // Step 1: Extract features
                let featuresResult = await featureExtractor.extractFeatures(token);
                
                switch (featuresResult) {
                    case (#err(error)) {
                        return #err(#FeatureExtractionError(debug_show(error)));
                    };
                    case (#ok(tokenFeatures)) {
                        // Step 2: Apply model to get embedding vector
                        let modelResult = modelTrainer.getActiveModel();
                        
                        switch (modelResult) {
                            case (#err(error)) {
                                return #err(#ModelError(error));
                            };
                            case (#ok(model)) {
                                // Apply model to features
                                let embeddingResult = modelTrainer.applyModel(
                                    model.id,
                                    tokenFeatures.vector
                                );
                                
                                switch (embeddingResult) {
                                    case (#err(error)) {
                                        return #err(#ModelError(error));
                                    };
                                    case (#ok(embeddingVector)) {
                                        // Step 3: Store the embedding
                                        let metadata : EmbeddingStorage.EmbeddingMetadata = {
                                            createdAt = Time.now();
                                            modelId = model.id;
                                            modelVersion = model.version;
                                            dimensions = embeddingVector.size();
                                            qualityScore = calculateQualityScore(embeddingVector);
                                            sourceFeatures = Array.map<(TokenFeatureExtraction.FeatureName, TokenFeatureExtraction.Feature), Text>(
                                                tokenFeatures.features,
                                                func((name, _)) { name }
                                            );
                                        };
                                        
                                        let embeddingId = embeddingStorage.storeEmbedding(
                                            token.symbol,
                                            embeddingVector,
                                            metadata
                                        );
                                        
                                        #ok({
                                            tokenId = token.symbol;
                                            embeddingId = embeddingId;
                                            vector = embeddingVector;
                                            modelId = model.id;
                                            generatedAt = metadata.createdAt;
                                            dimensions = metadata.dimensions;
                                        })
                                    };
                                };
                            };
                        };
                    };
                };
            } catch (e) {
                #err(#InternalError(Error.message(e)))
            }
        };
        
        // Calculate quality score for an embedding vector
        private func calculateQualityScore(vector: Vector) : Float {
            // Check for NaN or infinity
            for (value in vector.vals()) {
                if (Float.isNaN(value) or Float.isInfinite(value)) {
                    return 0.0;
                }
            };
            
            // Check for zeros
            let zeroCount = Array.foldLeft<Float, Nat>(
                vector, 
                0, 
                func(acc, val) { if (val == 0.0) { acc + 1 } else { acc } }
            );
            
            let zeroRatio = Float.fromInt(zeroCount) / Float.fromInt(vector.size());
            
            // Check variance
            let mean = Array.foldLeft<Float, Float>(
                vector,
                0.0,
                func(acc, val) { acc + val }
            ) / Float.fromInt(vector.size());
            
            var variance = 0.0;
            for (val in vector.vals()) {
                variance += (val - mean) * (val - mean);
            };
            variance := variance / Float.fromInt(vector.size());
            
            // Higher variance and lower zero ratio is better
            // Scale between 0.0 and 1.0
            let varianceScore = Float.min(variance * 10.0, 1.0);
            let zeroScore = 1.0 - zeroRatio;
            
            (varianceScore * 0.7) + (zeroScore * 0.3)
        };
        
        // Get embedding for a token
        public func getEmbedding(
            tokenId: TokenId
        ) : Result.Result<TokenEmbeddingResult, IntegrationError> {
            // Retrieve embedding from storage
            switch (embeddingStorage.getLatestEmbedding(tokenId)) {
                case (null) {
                    #err(#NotFound("No embedding found for token: " # tokenId))
                };
                case (?storedEmbedding) {
                    #ok({
                        tokenId = storedEmbedding.tokenId;
                        embeddingId = storedEmbedding.id;
                        vector = storedEmbedding.vector;
                        modelId = storedEmbedding.metadata.modelId;
                        generatedAt = storedEmbedding.metadata.createdAt;
                        dimensions = storedEmbedding.metadata.dimensions;
                    })
                };
            }
        };
        
        // Find similar tokens
        public func findSimilarTokens(
            tokenId: TokenId,
            maxResults: ?Nat,
            minSimilarity: ?Float
        ) : Result.Result<[SimilarTokenResult], IntegrationError> {
            // Set search parameters
            let searchParams : EmbeddingStorage.SearchParams = {
                maxResults = Option.get(maxResults, config.maxResultsDefault);
                minSimilarity = Option.get(minSimilarity, config.minSimilarityThreshold);
                similarityMeasure = #Cosine;
            };
            
            // Find similar tokens
            let similarResult = embeddingStorage.findSimilarTokensByTokenId(tokenId, ?searchParams);
            
            switch (similarResult) {
                case (#err(error)) {
                    #err(#StorageError(error))
                };
                case (#ok(embeddings)) {
                    // Convert to SimilarTokenResult format
                    let results = Array.map<EmbeddingStorage.EmbeddingWithDistance, SimilarTokenResult>(
                        embeddings,
                        func(item) {
                            {
                                tokenId = item.embedding.tokenId;
                                similarity = item.distance;
                                tokenInfo = tokenInfoStorage.get(item.embedding.tokenId);
                                embeddingId = item.embedding.id;
                            }
                        }
                    );
                    
                    #ok(results)
                };
            }
        };
        
        // Find similar tokens by vector
        public func findSimilarTokensByVector(
            vector: Vector,
            maxResults: ?Nat,
            minSimilarity: ?Float
        ) : Result.Result<[SimilarTokenResult], IntegrationError> {
            if (vector.size() == 0) {
                return #err(#InvalidInput("Vector cannot be empty"));
            };
            
            // Set search parameters
            let searchParams : EmbeddingStorage.SearchParams = {
                maxResults = Option.get(maxResults, config.maxResultsDefault);
                minSimilarity = Option.get(minSimilarity, config.minSimilarityThreshold);
                similarityMeasure = #Cosine;
            };
            
            // Find similar tokens
            let embeddings = embeddingStorage.findSimilarTokens(vector, ?searchParams);
            
            // Convert to SimilarTokenResult format
            let results = Array.map<EmbeddingStorage.EmbeddingWithDistance, SimilarTokenResult>(
                embeddings,
                func(item) {
                    {
                        tokenId = item.embedding.tokenId;
                        similarity = item.distance;
                        tokenInfo = tokenInfoStorage.get(item.embedding.tokenId);
                        embeddingId = item.embedding.id;
                    }
                }
            );
            
            #ok(results)
        };
        
        // Get token info
        public func getTokenInfo(tokenId: TokenId) : ?TokenInfo {
            tokenInfoStorage.get(tokenId)
        };
        
        // Batch generate embeddings
        public func batchGenerateEmbeddings(
            tokens: [TokenInfo]
        ) : async [Result.Result<TokenEmbeddingResult, IntegrationError>] {
            let results = Buffer.Buffer<Result.Result<TokenEmbeddingResult, IntegrationError>>(tokens.size());
            
            for (token in tokens.vals()) {
                results.add(await generateEmbedding(token));
            };
            
            Buffer.toArray(results)
        };
        
        // Delete embedding
        public func deleteEmbedding(
            embeddingId: EmbeddingId
        ) : Bool {
            embeddingStorage.deleteEmbedding(embeddingId)
        };
        
        // Delete all embeddings for a token
        public func deleteAllEmbeddingsForToken(
            tokenId: TokenId
        ) : Nat {
            embeddingStorage.deleteAllEmbeddingsForToken(tokenId)
        };
        
        // Get system stats
        public func getSystemStats() : {
            totalTokens: Nat;
            totalEmbeddings: Nat;
            cacheHitRate: Float;
            featureCount: Nat;
        } {
            let storageStats = embeddingStorage.getStorageStats();
            
            {
                totalTokens = tokenInfoStorage.size();
                totalEmbeddings = storageStats.totalEmbeddings;
                cacheHitRate = storageStats.cacheHitRate;
                featureCount = featureExtractor.getFeatureCount();
            }
        };
        
        // Get all token IDs
        public func getAllTokenIds() : [TokenId] {
            Iter.toArray(tokenInfoStorage.keys())
        };
        
        // Train new embedding model
        public func trainNewModel(
            modelId: Text,
            dimension: Nat,
            modelType: EmbeddingModelTrainer.ModelType
        ) : async Result.Result<EmbeddingModelTrainer.EmbeddingModel, IntegrationError> {
            // Create model config
            let modelConfig : EmbeddingModelTrainer.ModelConfig = {
                modelType = modelType;
                embeddingDimension = dimension;
                learningRate = 0.01;
                trainingEpochs = 100;
                batchSize = 32;
                randomSeed = null;
            };
            
            // Create the model
            let createModelResult = modelTrainer.createModel(modelId, modelConfig);
            
            switch (createModelResult) {
                case (#err(error)) {
                    return #err(#ModelError(error));
                };
                case (#ok(model)) {
                    // We need token features for training
                    // In a real implementation, we would collect features for all tokens
                    // For now, just return the created model
                    
                    #ok(model)
                };
            }
        };
        
        // Set active model
        public func setActiveModel(
            modelId: ModelId
        ) : Result.Result<EmbeddingModelTrainer.EmbeddingModel, IntegrationError> {
            switch (modelTrainer.setActiveModel(modelId)) {
                case (#err(error)) {
                    #err(#ModelError(error))
                };
                case (#ok(model)) {
                    #ok(model)
                };
            }
        };
    };
}

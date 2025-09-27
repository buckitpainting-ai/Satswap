/**
 * Token Embedding System Test Module
 * 
 * This module contains test functions for the token embedding system components.
 * It includes tests for feature extraction, model training, embedding generation,
 * storage, retrieval, and similarity search.
 */

import Debug "mo:base/Debug";
import Float "mo:base/Float";
import Array "mo:base/Array";
import Iter "mo:base/Iter";
import Nat "mo:base/Nat";
import Int "mo:base/Int";
import Text "mo:base/Text";
import Time "mo:base/Time";
import Result "mo:base/Result";

import TokenEmbeddings "../ai_canister/token_embeddings";
import TokenFeatureExtraction "../ai_canister/token_feature_extraction";
import EmbeddingModelTrainer "../ai_canister/embedding_model_trainer";
import EmbeddingStorage "../ai_canister/embedding_storage";
import TokenEmbeddingIntegration "../ai_canister/token_embedding_integration";

actor {
    // Initialize components for testing
    private func setupTestEnvironment() : {
        featureExtractor: TokenFeatureExtraction.TokenFeatureExtractor;
        modelTrainer: EmbeddingModelTrainer.EmbeddingModelTrainer;
        embeddingStorage: EmbeddingStorage.EmbeddingStorage;
        integration: TokenEmbeddingIntegration.TokenEmbeddingIntegration;
    } {
        // Create feature extractor
        let featureConfig : TokenFeatureExtraction.FeatureConfig = {
            includeMarketData = true;
            includeOnChainData = true;
            includeMetadata = true;
            includeProtocolData = true;
            maxHistoricalDays = 30;
            featureImportanceThreshold = 0.3;
        };
        let featureExtractor = TokenFeatureExtraction.TokenFeatureExtractor(featureConfig);
        featureExtractor.init();
        
        // Create model trainer
        let modelTrainer = EmbeddingModelTrainer.EmbeddingModelTrainer();
        
        // Create embedding storage
        let storageConfig : EmbeddingStorage.StorageConfig = {
            maxCacheSize = 1000;
            defaultSimilarityMeasure = #Cosine;
            defaultSearchMaxResults = 10;
            defaultMinSimilarity = 0.7;
        };
        let embeddingStorage = EmbeddingStorage.EmbeddingStorage(storageConfig);
        
        // Create integration
        let integrationConfig : TokenEmbeddingIntegration.IntegrationConfig = {
            defaultModelId = "default_token_model";
            defaultEmbeddingDimension = 32;
            maxResultsDefault = 10;
            minSimilarityThreshold = 0.7;
            enableCaching = true;
        };
        let integration = TokenEmbeddingIntegration.TokenEmbeddingIntegration(
            featureExtractor,
            modelTrainer,
            embeddingStorage,
            integrationConfig
        );
        
        {
            featureExtractor;
            modelTrainer;
            embeddingStorage;
            integration;
        }
    };
    
    // Create test tokens for the embedding system
    private func createTestTokens() : [TokenEmbeddings.TokenInfo] {
        [
            {
                symbol = "BTC";
                name = "Bitcoin";
                chain = #Bitcoin;
                contractAddress = null;
                decimals = 8;
                tokenType = #Native;
            },
            {
                symbol = "ETH";
                name = "Ethereum";
                chain = #Ethereum;
                contractAddress = null;
                decimals = 18;
                tokenType = #Native;
            },
            {
                symbol = "USDC";
                name = "USD Coin";
                chain = #Ethereum;
                contractAddress = ?"0xA0b86991c6218b36c1d19D4a2e9Eb0cE3606eB48";
                decimals = 6;
                tokenType = #ERC20;
            },
            {
                symbol = "USDT";
                name = "Tether USD";
                chain = #Ethereum;
                contractAddress = ?"0xdAC17F958D2ee523a2206206994597C13D831ec7";
                decimals = 6;
                tokenType = #ERC20;
            },
            {
                symbol = "UNI";
                name = "Uniswap";
                chain = #Ethereum;
                contractAddress = ?"0x1f9840a85d5aF5bf1D1762F925BDADdC4201F984";
                decimals = 18;
                tokenType = #ERC20;
            },
            {
                symbol = "AAVE";
                name = "Aave";
                chain = #Ethereum;
                contractAddress = ?"0x7Fc66500c84A76Ad7e9c93437bFc5Ac33E2DDaE9";
                decimals = 18;
                tokenType = #ERC20;
            },
            {
                symbol = "WBTC";
                name = "Wrapped Bitcoin";
                chain = #Ethereum;
                contractAddress = ?"0x2260FAC5E5542a773Aa44fBCfeDf7C193bc2C599";
                decimals = 8;
                tokenType = #ERC20;
            },
            {
                symbol = "SOL";
                name = "Solana";
                chain = #Solana;
                contractAddress = null;
                decimals = 9;
                tokenType = #Native;
            },
            {
                symbol = "MATIC";
                name = "Polygon";
                chain = #Polygon;
                contractAddress = null;
                decimals = 18;
                tokenType = #Native;
            },
            {
                symbol = "ICP";
                name = "Internet Computer";
                chain = #InternetComputer;
                contractAddress = null;
                decimals = 8;
                tokenType = #ICP;
            }
        ]
    };
    
    // Test feature extraction
    public func testFeatureExtraction() : async Text {
        let env = setupTestEnvironment();
        let testTokens = createTestTokens();
        var passCount = 0;
        var totalTests = 0;
        
        Debug.print("Running feature extraction tests...");
        
        for (token in testTokens.vals()) {
            totalTests += 1;
            let result = await env.featureExtractor.extractFeatures(token);
            
            switch (result) {
                case (#ok(features)) {
                    if (features.vector.size() > 0) {
                        passCount += 1;
                        Debug.print("✅ Features extracted for " # token.symbol # ": " # 
                            Nat.toText(features.features.size()) # " features, vector dimension " # 
                            Nat.toText(features.vector.size()));
                    } else {
                        Debug.print("❌ Feature extraction for " # token.symbol # " produced empty vector");
                    }
                };
                case (#err(error)) {
                    Debug.print("❌ Feature extraction failed for " # token.symbol # ": " # debug_show(error));
                };
            };
        };
        
        let successRate = Float.fromInt(passCount) / Float.fromInt(totalTests) * 100.0;
        "Feature extraction tests completed: " # 
        Nat.toText(passCount) # "/" # Nat.toText(totalTests) # " passed (" # 
        Float.toText(successRate) # "% success rate)"
    };
    
    // Test model training
    public func testModelTraining() : async Text {
        let env = setupTestEnvironment();
        var passCount = 0;
        var totalTests = 0;
        
        Debug.print("Running model training tests...");
        
        // Test different model types
        let modelTypes : [EmbeddingModelTrainer.ModelType] = [
            #PCA,
            #SelfOrganizingMap,
            #Autoencoder,
            #ContrastiveLearning,
            #TokenSimilarity
        ];
        
        for (modelType in modelTypes.vals()) {
            totalTests += 1;
            let modelId = "test_model_" # debug_show(modelType);
            let modelConfig : EmbeddingModelTrainer.ModelConfig = {
                modelType = modelType;
                embeddingDimension = 32;
                learningRate = 0.01;
                trainingEpochs = 50;
                batchSize = 16;
                randomSeed = null;
            };
            
            // Create model
            let createResult = env.modelTrainer.createModel(modelId, modelConfig);
            
            switch (createResult) {
                case (#err(error)) {
                    Debug.print("❌ Failed to create model of type " # debug_show(modelType) # ": " # error);
                    continue;
                };
                case (#ok(_)) {
                    Debug.print("✓ Created model of type " # debug_show(modelType));
                };
            };
            
            // Create some sample feature vectors for training
            let sampleFeatures = [
                ("BTC", Array.tabulate<Float>(64, func(i) { Float.sin(Float.fromInt(i) / 10.0) })),
                ("ETH", Array.tabulate<Float>(64, func(i) { Float.cos(Float.fromInt(i) / 10.0) })),
                ("USDC", Array.tabulate<Float>(64, func(i) { Float.sin(Float.fromInt(i) / 5.0) })),
                ("UNI", Array.tabulate<Float>(64, func(i) { Float.cos(Float.fromInt(i) / 5.0) })),
                ("AAVE", Array.tabulate<Float>(64, func(i) { Float.sin(Float.fromInt(i) / 7.0) })),
            ];
            
            // Train model
            let trainResult = await env.modelTrainer.trainModel(modelId, sampleFeatures);
            
            switch (trainResult) {
                case (#err(error)) {
                    Debug.print("❌ Failed to train model of type " # debug_show(modelType) # ": " # error);
                };
                case (#ok(result)) {
                    passCount += 1;
                    Debug.print("✅ Trained model of type " # debug_show(modelType) # 
                        " with " # Nat.toText(result.tokensProcessed) # " tokens");
                    Debug.print("   - Variance explained: " # Float.toText(result.metrics.varianceExplained));
                    Debug.print("   - Silhouette score: " # Float.toText(result.metrics.silhouetteScore));
                };
            };
        };
        
        let successRate = Float.fromInt(passCount) / Float.fromInt(totalTests) * 100.0;
        "Model training tests completed: " # 
        Nat.toText(passCount) # "/" # Nat.toText(totalTests) # " passed (" # 
        Float.toText(successRate) # "% success rate)"
    };
    
    // Test embedding storage and retrieval
    public func testEmbeddingStorage() : async Text {
        let env = setupTestEnvironment();
        var passCount = 0;
        var totalTests = 0;
        
        Debug.print("Running embedding storage tests...");
        
        // Create test vectors
        let testEmbeddings = [
            ("BTC", Array.tabulate<Float>(32, func(i) { Float.sin(Float.fromInt(i) / 10.0) })),
            ("ETH", Array.tabulate<Float>(32, func(i) { Float.cos(Float.fromInt(i) / 10.0) })),
            ("USDC", Array.tabulate<Float>(32, func(i) { Float.sin(Float.fromInt(i) / 5.0) })),
            ("USDT", Array.tabulate<Float>(32, func(i) { Float.cos(Float.fromInt(i) / 5.0) })),
            ("UNI", Array.tabulate<Float>(32, func(i) { Float.sin(Float.fromInt(i) / 7.0) })),
        ];
        
        // Store embeddings
        var embeddingIds = Array.init<Text>(testEmbeddings.size(), "");
        
        for (i in Iter.range(0, testEmbeddings.size() - 1)) {
            totalTests += 1;
            let (tokenId, vector) = testEmbeddings[i];
            
            let metadata : EmbeddingStorage.EmbeddingMetadata = {
                createdAt = Time.now();
                modelId = "test_model";
                modelVersion = 1;
                dimensions = vector.size();
                qualityScore = 0.9;
                sourceFeatures = ["test_feature"];
            };
            
            let embeddingId = env.embeddingStorage.storeEmbedding(tokenId, vector, metadata);
            embeddingIds[i] := embeddingId;
            
            Debug.print("✓ Stored embedding for " # tokenId # " with ID " # embeddingId);
        };
        
        // Retrieve embeddings
        for (i in Iter.range(0, testEmbeddings.size() - 1)) {
            totalTests += 1;
            let (tokenId, _) = testEmbeddings[i];
            let embeddingId = embeddingIds[i];
            
            switch (env.embeddingStorage.getEmbedding(embeddingId)) {
                case (null) {
                    Debug.print("❌ Failed to retrieve embedding for " # tokenId # " with ID " # embeddingId);
                };
                case (?embedding) {
                    if (embedding.tokenId == tokenId) {
                        passCount += 1;
                        Debug.print("✅ Retrieved embedding for " # tokenId # " with ID " # embeddingId);
                    } else {
                        Debug.print("❌ Retrieved incorrect embedding for " # tokenId);
                    };
                };
            };
        };
        
        // Test retrieving latest embedding for token
        for (i in Iter.range(0, testEmbeddings.size() - 1)) {
            totalTests += 1;
            let (tokenId, _) = testEmbeddings[i];
            
            switch (env.embeddingStorage.getLatestEmbedding(tokenId)) {
                case (null) {
                    Debug.print("❌ Failed to retrieve latest embedding for " # tokenId);
                };
                case (?embedding) {
                    if (embedding.tokenId == tokenId) {
                        passCount += 1;
                        Debug.print("✅ Retrieved latest embedding for " # tokenId);
                    } else {
                        Debug.print("❌ Retrieved incorrect latest embedding for " # tokenId);
                    };
                };
            };
        };
        
        // Test similarity search
        totalTests += 1;
        let searchParams : EmbeddingStorage.SearchParams = {
            maxResults = 3;
            minSimilarity = 0.5;
            similarityMeasure = #Cosine;
        };
        
        let (queryTokenId, queryVector) = testEmbeddings[0];
        let similarResults = env.embeddingStorage.findSimilarTokens(queryVector, ?searchParams);
        
        if (similarResults.size() > 0) {
            passCount += 1;
            Debug.print("✅ Found " # Nat.toText(similarResults.size()) # " similar tokens to " # queryTokenId);
            
            for (i in Iter.range(0, Int.min(similarResults.size() - 1, 2))) {
                let result = similarResults[i];
                Debug.print("   - " # result.embedding.tokenId # " with similarity " # Float.toText(result.distance));
            };
        } else {
            Debug.print("❌ Found no similar tokens to " # queryTokenId);
        };
        
        // Test deletion
        totalTests += 1;
        let embeddingToDelete = embeddingIds[0];
        let deleteResult = env.embeddingStorage.deleteEmbedding(embeddingToDelete);
        
        if (deleteResult) {
            passCount += 1;
            Debug.print("✅ Successfully deleted embedding with ID " # embeddingToDelete);
        } else {
            Debug.print("❌ Failed to delete embedding with ID " # embeddingToDelete);
        };
        
        let successRate = Float.fromInt(passCount) / Float.fromInt(totalTests) * 100.0;
        "Embedding storage tests completed: " # 
        Nat.toText(passCount) # "/" # Nat.toText(totalTests) # " passed (" # 
        Float.toText(successRate) # "% success rate)"
    };
    
    // Test integration
    public func testIntegration() : async Text {
        let env = setupTestEnvironment();
        let testTokens = createTestTokens();
        var passCount = 0;
        var totalTests = 0;
        
        Debug.print("Running integration tests...");
        
        // Initialize a model
        totalTests += 1;
        let modelResult = await env.integration.trainNewModel(
            "integration_test_model",
            32,
            #TokenSimilarity
        );
        
        switch (modelResult) {
            case (#err(error)) {
                Debug.print("❌ Failed to create model: " # debug_show(error));
                return "Integration tests failed at model creation";
            };
            case (#ok(model)) {
                passCount += 1;
                Debug.print("✅ Created model with ID " # model.id);
                
                // Set as active model
                let activateResult = env.integration.setActiveModel(model.id);
                
                switch (activateResult) {
                    case (#err(error)) {
                        Debug.print("❌ Failed to set active model: " # debug_show(error));
                    };
                    case (#ok(_)) {
                        Debug.print("✓ Set active model to " # model.id);
                    };
                };
            };
        };
        
        // Generate embeddings for test tokens
        var embeddedTokens = 0;
        for (token in testTokens.vals()) {
            totalTests += 1;
            let embeddingResult = await env.integration.generateEmbedding(token);
            
            switch (embeddingResult) {
                case (#err(error)) {
                    Debug.print("❌ Failed to generate embedding for " # token.symbol # ": " # debug_show(error));
                };
                case (#ok(result)) {
                    passCount += 1;
                    embeddedTokens += 1;
                    Debug.print("✅ Generated embedding for " # token.symbol # 
                        " with dimension " # Nat.toText(result.dimensions));
                };
            };
        };
        
        if (embeddedTokens < 2) {
            return "Not enough tokens embedded to continue tests";
        };
        
        // Test similarity search
        totalTests += 1;
        let similarityResult = env.integration.findSimilarTokens(
            "BTC",
            ?3,
            ?0.5
        );
        
        switch (similarityResult) {
            case (#err(error)) {
                Debug.print("❌ Failed to find similar tokens for BTC: " # debug_show(error));
            };
            case (#ok(results)) {
                if (results.size() > 0) {
                    passCount += 1;
                    Debug.print("✅ Found " # Nat.toText(results.size()) # " similar tokens to BTC");
                    
                    for (result in results.vals()) {
                        Debug.print("   - " # result.tokenId # " with similarity " # Float.toText(result.similarity));
                    };
                } else {
                    Debug.print("❌ No similar tokens found for BTC");
                };
            };
        };
        
        // Test retrieval of embedding
        totalTests += 1;
        let retrievalResult = env.integration.getEmbedding("ETH");
        
        switch (retrievalResult) {
            case (#err(error)) {
                Debug.print("❌ Failed to retrieve embedding for ETH: " # debug_show(error));
            };
            case (#ok(result)) {
                passCount += 1;
                Debug.print("✅ Retrieved embedding for ETH with dimension " # Nat.toText(result.dimensions));
            };
        };
        
        // Test token info retrieval
        totalTests += 1;
        switch (env.integration.getTokenInfo("USDC")) {
            case (null) {
                Debug.print("❌ Failed to retrieve token info for USDC");
            };
            case (?info) {
                passCount += 1;
                Debug.print("✅ Retrieved token info for USDC: " # info.name);
            };
        };
        
        // Test system stats
        totalTests += 1;
        let stats = env.integration.getSystemStats();
        
        if (stats.totalTokens > 0 and stats.totalEmbeddings > 0) {
            passCount += 1;
            Debug.print("✅ System stats: " # Nat.toText(stats.totalTokens) # 
                " tokens, " # Nat.toText(stats.totalEmbeddings) # " embeddings");
        } else {
            Debug.print("❌ Invalid system stats");
        };
        
        let successRate = Float.fromInt(passCount) / Float.fromInt(totalTests) * 100.0;
        "Integration tests completed: " # 
        Nat.toText(passCount) # "/" # Nat.toText(totalTests) # " passed (" # 
        Float.toText(successRate) # "% success rate)"
    };
    
    // Run all tests
    public func runAllTests() : async Text {
        let featureResult = await testFeatureExtraction();
        let modelResult = await testModelTraining();
        let storageResult = await testEmbeddingStorage();
        let integrationResult = await testIntegration();
        
        "Token Embedding System Tests Summary:\n\n" #
        "1. " # featureResult # "\n" #
        "2. " # modelResult # "\n" #
        "3. " # storageResult # "\n" #
        "4. " # integrationResult # "\n\n" #
        "All tests completed."
    };
}

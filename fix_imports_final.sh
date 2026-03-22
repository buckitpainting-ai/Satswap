#!/bin/bash

# This script creates the necessary directory structure and copies files for the imports (Final Batch)

# Function to process a single import
fix_import() {
  local module_name=$1
  echo "Processing $module_name..."
  
  # Check if the .mo file exists
  if [ -f "/Polyglot.fi/src/ai_canister/$module_name.mo" ]; then
    # Create directory
    mkdir -p "/Polyglot.fi/src/ai_canister/$module_name"
    
    # Copy the file as lib.mo
    cp "/Polyglot.fi/src/ai_canister/$module_name.mo" "/Polyglot.fi/src/ai_canister/$module_name/lib.mo"
    
    echo "✓ Created directory and copied file for $module_name"
  else
    echo "⚠️ Warning: File /Polyglot.fi/src/ai_canister/$module_name.mo does not exist"
  fi
}

# Process the remaining modules
fix_import "ml_models"
fix_import "mobile_ai_app"
fix_import "multimodal_ai_integrator"
fix_import "nft_marketplace_ai"
fix_import "polyai_assistant"
fix_import "portfolio_analysis"
fix_import "portfolio_optimization"
fix_import "portfolio_visualization"
fix_import "predictive_dashboard"
fix_import "private_pools"
fix_import "quantum_ready_architecture"
fix_import "route_obfuscation"
fix_import "token_cluster_analysis"
fix_import "token_correlation_analysis"
fix_import "token_embedding_integration"
fix_import "token_feature_extraction"
fix_import "token_visualization"
fix_import "universal_language_processor"
fix_import "vector_database"
fix_import "vector_index"
fix_import "voice_to_blockchain_deployer"
fix_import "website_builder_ai"
fix_import "zenswap_trading_ai"

echo "Done processing remaining modules!"
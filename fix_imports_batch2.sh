#!/bin/bash

# This script creates the necessary directory structure and copies files for the imports (Batch 2)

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

# Fix autonomous_trading_bots to use a nested lib
if [ -f "/Polyglot.fi/src/ai_canister/autonomous_trading_bots/lib.mo" ]; then
  mkdir -p "/Polyglot.fi/src/ai_canister/autonomous_trading_bots/lib"
  cp "/Polyglot.fi/src/ai_canister/autonomous_trading_bots/lib.mo" "/Polyglot.fi/src/ai_canister/autonomous_trading_bots/lib/lib.mo"
  echo "✓ Fixed autonomous_trading_bots nested lib"
fi

# Fix cross_platform_voice_domain_system to use a nested lib
if [ -f "/Polyglot.fi/src/ai_canister/cross_platform_voice_domain_system/lib.mo" ]; then
  mkdir -p "/Polyglot.fi/src/ai_canister/cross_platform_voice_domain_system/lib"
  cp "/Polyglot.fi/src/ai_canister/cross_platform_voice_domain_system/lib.mo" "/Polyglot.fi/src/ai_canister/cross_platform_voice_domain_system/lib/lib.mo"
  echo "✓ Fixed cross_platform_voice_domain_system nested lib"
fi

# Process the next 10 modules
fix_import "cross_chain_orchestrator_fixed"
fix_import "cross_platform_voice_domain_system"
fix_import "dynamic_parameter_adjustment"
fix_import "embedding_model_trainer"
fix_import "embedding_storage"
fix_import "gaming_launchpad_ai"
fix_import "gas_price_prediction"
fix_import "image_to_contract_generator"
fix_import "mev_attack_detection"
fix_import "mev_protection"

echo "Done processing next 10 modules!"
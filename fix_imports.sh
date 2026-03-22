#!/bin/bash

# This script creates the necessary directory structure and copies files for the imports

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

# Process the next 10 modules
fix_import "token_correlation_system"
fix_import "bridge_performance_prediction"
fix_import "cross_chain_liquidity_monitoring"
fix_import "cross_chain_fee_optimization"
fix_import "portfolio_optimization_system"
fix_import "market_regime_detection"
fix_import "token_security_monitoring"
fix_import "advanced_anomaly_detection"
fix_import "anomaly_visualization"
fix_import "autonomous_trading_bots"

echo "Done processing 10 modules!"
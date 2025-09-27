#!/bin/bash

# Script to initialize the Mega DEX canister and add default chains
# September 21, 2025

echo "Initializing Mega DEX canister and adding default chains..."

# First, initialize the Mega DEX canister
echo "Step 1: Initializing the Mega DEX canister..."
dfx canister call mega_dex_canister initialize

# Check if initialization was successful
echo "Step 2: Checking if initialization was successful..."
SYSTEM_STATUS=$(dfx canister call mega_dex_canister getSystemStatus)
echo "System Status: $SYSTEM_STATUS"

# Get supported chains
echo "Step 3: Retrieving supported chains..."
CHAINS=$(dfx canister call mega_dex_canister getSupportedChains)
echo "Currently supported chains: $CHAINS"

echo "Mega DEX canister initialization process complete!"

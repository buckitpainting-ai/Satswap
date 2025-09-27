#!/bin/bash

# Script to initialize default chains in the Mega DEX canister
# September 21, 2025

echo "Initializing default chains in the Mega DEX canister..."

# Use dfx to call the initializeDefaultChains method on the canister
dfx canister call mega_dex_canister initializeDefaultChains

echo "Default chains initialization complete!"

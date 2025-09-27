#!/bin/bash
# Script to integrate wallet notification system with all HTML pages

# Set the path to the frontend dist directory
DIST_DIR="/Polyglot.fi/src/poly_frontend_canister/dist"

# The script to insert
SCRIPT_TAG='<script src="./assets/scripts/wallet-notification-system.js"></script>'

# Find all HTML files in the dist directory
echo "Finding HTML files..."
HTML_FILES=$(find $DIST_DIR -name "*.html")

# Process each HTML file
for file in $HTML_FILES; do
  echo "Processing $file..."
  
  # Check if the script is already included
  if grep -q "wallet-notification-system.js" "$file"; then
    echo "  Script already included in $file, skipping."
    continue
  fi
  
  # Insert the script before the closing body tag
  sed -i "s|</body>|  $SCRIPT_TAG\n</body>|" "$file"
  
  echo "  Script added to $file"
done

echo "Done! Wallet notification system integrated with all HTML pages."

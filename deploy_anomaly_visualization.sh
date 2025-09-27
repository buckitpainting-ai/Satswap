#!/bin/bash

echo "Building and deploying Anomaly Visualization component..."

# Ensure required dependencies are installed
echo "Checking dependencies..."
npm install --no-fund --save recharts react-force-graph-2d @mui/material @emotion/react @emotion/styled

# Build the React application
echo "Building React application..."
cd /Polyglot.fi/src/poly_frontend_canister
npm run build

# Copy the built files to the dist directory
echo "Deploying to dist directory..."
cp -r /Polyglot.fi/src/poly_frontend_canister/build/* /Polyglot.fi/src/poly_frontend_canister/dist/

echo "Starting local server for testing..."
cd /Polyglot.fi/src/poly_frontend_canister/dist && python3 -m http.server 5173

echo "Anomaly Visualization deployment complete!"
echo "Access the application at http://localhost:5173"

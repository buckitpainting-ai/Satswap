#!/bin/bash
# Quick setup and generation script for CanisterBear Collection

echo "🐻 CanisterBear Collection Generator"
echo "=================================="

# Check if Python 3 is available
if ! command -v python3 &> /dev/null; then
    echo "❌ Python 3 is required but not installed."
    exit 1
fi

# Install dependencies
echo "📦 Installing dependencies..."
pip3 install -r requirements.txt

# Check for original images
if [ ! "$(ls -A original-images 2>/dev/null)" ]; then
    echo "❌ No images found in original-images folder!"
    echo "👉 Please add your 6 bear images (PNG/JPG) to the original-images folder"
    echo "   Each bear should be holding a canister with blockchain tokens"
    exit 1
fi

echo "✅ Found images in original-images folder"
echo "🎨 Starting generation of 500 unique CanisterBear NFTs..."

# Run the generator
python3 generate_collection.py

if [ $? -eq 0 ]; then
    echo ""
    echo "🎉 SUCCESS! Your CanisterBear collection is ready!"
    echo "📁 Check the generated-variations folder for your 500 NFTs"
    echo "📝 Metadata files are in the metadata folder"
    echo ""
    echo "🔄 Next Steps:"
    echo "   1. Review the generated bears in generated-variations/"
    echo "   2. The collection will automatically load in your Polyglot.fi marketplace"
    echo "   3. Ready for Bitcoin Ordinal inscription!"
else
    echo "❌ Generation failed. Check the error messages above."
fi

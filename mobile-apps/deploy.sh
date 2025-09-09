#!/bin/bash

# 🚀 Revolutionary Internet - App Store Deployment Scripts

set -e  # Exit on any error

echo "🚀 Starting Revolutionary Internet App Store Deployment..."

# Color codes for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${GREEN}✅ $1${NC}"
}

print_info() {
    echo -e "${BLUE}ℹ️  $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠️  $1${NC}"
}

print_error() {
    echo -e "${RED}❌ $1${NC}"
}

# Check if we're in the right directory
if [ ! -f "app.json" ]; then
    print_error "Please run this script from the mobile-apps directory!"
    exit 1
fi

print_info "Checking prerequisites..."

# Check if Expo CLI is installed
if ! command -v npx eas &> /dev/null; then
    print_info "Installing Expo EAS CLI..."
    npm install -g @expo/cli
    npx eas --version
fi

# Check if logged in to Expo
print_info "Checking Expo login status..."
if ! npx eas whoami &> /dev/null; then
    print_warning "Not logged in to Expo. Please login:"
    npx eas login
else
    print_status "Already logged in to Expo as: $(npx eas whoami)"
fi

print_info "Setting up EAS configuration..."

# Initialize EAS if not already done
if [ ! -f "eas.json" ]; then
    print_info "Creating EAS configuration..."
    npx eas init --id $(uuidgen | tr '[:upper:]' '[:lower:]')
fi

print_status "EAS configuration ready!"

echo -e "\n${GREEN}🎉 Setup complete! Choose your deployment option:${NC}"
echo -e "${BLUE}1) Build iOS for App Store${NC}"
echo -e "${BLUE}2) Build Android for Google Play${NC}" 
echo -e "${BLUE}3) Build both platforms${NC}"
echo -e "${BLUE}4) Submit to stores (builds must exist)${NC}"
echo -e "${BLUE}5) Package browser extension${NC}"
echo -e "${BLUE}6) Deploy everything!${NC}"

read -p "Enter your choice (1-6): " choice

case $choice in
    1)
        print_info "Building iOS app for App Store..."
        npx eas build --platform ios --profile production
        print_status "iOS build complete! Check Expo dashboard for download link."
        ;;
    2)
        print_info "Building Android app for Google Play..."
        npx eas build --platform android --profile production
        print_status "Android build complete! Check Expo dashboard for download link."
        ;;
    3)
        print_info "Building both iOS and Android..."
        npx eas build --platform all --profile production
        print_status "Both builds complete! Check Expo dashboard for download links."
        ;;
    4)
        print_info "Submitting to app stores..."
        echo "Choose store:"
        echo "1) iOS App Store"
        echo "2) Google Play Store" 
        echo "3) Both stores"
        read -p "Enter choice (1-3): " store_choice
        
        case $store_choice in
            1)
                npx eas submit --platform ios
                ;;
            2)
                npx eas submit --platform android
                ;;
            3)
                npx eas submit --platform ios &
                npx eas submit --platform android &
                wait
                ;;
        esac
        print_status "App store submission complete!"
        ;;
    5)
        print_info "Packaging browser extension..."
        cd ../browser-extension
        
        # Create Chrome extension package
        zip -r revolutionary-internet-chrome.zip . -x "*.git*" "*.DS_Store*" "node_modules/*"
        
        # Create Firefox extension package (copy and modify manifest)
        mkdir -p ../dist/firefox-extension
        cp -r * ../dist/firefox-extension/
        cd ../dist/firefox-extension
        
        # Convert manifest v3 to v2 for Firefox compatibility
        node -e "
        const manifest = require('./manifest.json');
        manifest.manifest_version = 2;
        manifest.background = {
            scripts: ['background.js'],
            persistent: false
        };
        delete manifest.background.service_worker;
        require('fs').writeFileSync('manifest.json', JSON.stringify(manifest, null, 2));
        "
        
        zip -r ../revolutionary-internet-firefox.zip . -x "*.git*" "*.DS_Store*"
        
        cd ../../mobile-apps
        print_status "Browser extensions packaged in ../dist/ directory!"
        ;;
    6)
        print_info "🚀 DEPLOYING EVERYTHING! This will:"
        echo "  • Build iOS and Android apps"
        echo "  • Package browser extensions"
        echo "  • Create deployment packages"
        
        read -p "Continue with full deployment? (y/N): " confirm
        
        if [[ $confirm =~ ^[Yy]$ ]]; then
            # Build mobile apps
            print_info "Building mobile apps..."
            npx eas build --platform all --profile production
            
            # Package browser extensions
            print_info "Packaging browser extensions..."
            cd ../browser-extension
            zip -r ../dist/revolutionary-internet-chrome.zip . -x "*.git*" "*.DS_Store*"
            
            # Firefox version
            mkdir -p ../dist/firefox-extension
            cp -r * ../dist/firefox-extension/
            cd ../dist/firefox-extension
            
            # Convert manifest for Firefox
            node -e "
            const manifest = require('./manifest.json');
            manifest.manifest_version = 2;
            manifest.background = {
                scripts: ['background.js'],
                persistent: false
            };
            delete manifest.background.service_worker;
            require('fs').writeFileSync('manifest.json', JSON.stringify(manifest, null, 2));
            "
            
            zip -r ../revolutionary-internet-firefox.zip .
            cd ../../mobile-apps
            
            print_status "🎉 FULL DEPLOYMENT COMPLETE!"
            echo -e "${GREEN}"
            echo "📦 CREATED PACKAGES:"
            echo "  • iOS App: Check Expo dashboard"
            echo "  • Android App: Check Expo dashboard"  
            echo "  • Chrome Extension: ../dist/revolutionary-internet-chrome.zip"
            echo "  • Firefox Extension: ../dist/revolutionary-internet-firefox.zip"
            echo ""
            echo "🚀 NEXT STEPS:"
            echo "  1. Upload Chrome extension to Chrome Web Store"
            echo "  2. Upload Firefox extension to Mozilla Add-ons"
            echo "  3. Submit mobile apps to app stores via Expo dashboard"
            echo "  4. Update marketing materials"
            echo -e "${NC}"
        fi
        ;;
    *)
        print_error "Invalid choice! Please run the script again."
        exit 1
        ;;
esac

print_status "Revolutionary Internet deployment script completed! 🚀"

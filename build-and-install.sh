#!/bin/bash

###############################################################################
# Daily APOD - Build and Install Script
# 
# This script builds the Daily APOD app and installs it to /Applications
# Usage: ./build-and-install.sh
###############################################################################

set -e  # Exit on any error

# Configuration
PROJECT_NAME="Daily APOD"
SCHEME_NAME="Daily APOD"
CONFIGURATION="Release"
BUILD_DIR="./build"
INSTALL_DIR="/Applications"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Print colored message
print_message() {
    echo -e "${2}${1}${NC}"
}

# Print header
print_header() {
    echo ""
    print_message "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" "$BLUE"
    print_message "  $1" "$BLUE"
    print_message "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" "$BLUE"
    echo ""
}

# Check if Xcode is installed
check_xcode() {
    if ! command -v xcodebuild &> /dev/null; then
        print_message "❌ Xcode command line tools not found!" "$RED"
        print_message "Install Xcode from the Mac App Store, then run:" "$YELLOW"
        print_message "  xcode-select --install" "$YELLOW"
        exit 1
    fi
    print_message "✅ Xcode found: $(xcodebuild -version | head -n 1)" "$GREEN"
}

# Clean previous builds
clean_build() {
    print_message "🧹 Cleaning previous builds..." "$BLUE"
    rm -rf "$BUILD_DIR"
    xcodebuild clean \
        -project "${PROJECT_NAME}.xcodeproj" \
        -scheme "$SCHEME_NAME" \
        -configuration "$CONFIGURATION" \
        > /dev/null 2>&1
    print_message "✅ Clean complete" "$GREEN"
}

# Build the app
build_app() {
    print_message "🔨 Building ${PROJECT_NAME}..." "$BLUE"
    
    xcodebuild \
        -project "${PROJECT_NAME}.xcodeproj" \
        -scheme "$SCHEME_NAME" \
        -configuration "$CONFIGURATION" \
        -derivedDataPath "$BUILD_DIR" \
        build
    
    if [ $? -eq 0 ]; then
        print_message "✅ Build successful!" "$GREEN"
    else
        print_message "❌ Build failed!" "$RED"
        exit 1
    fi
}

# Find and verify the built app
find_app() {
    APP_PATH="$BUILD_DIR/Build/Products/$CONFIGURATION/$PROJECT_NAME.app"
    
    if [ ! -d "$APP_PATH" ]; then
        print_message "❌ App not found at expected location: $APP_PATH" "$RED"
        exit 1
    fi
    
    print_message "✅ App found at: $APP_PATH" "$GREEN"
    
    # Get app size
    APP_SIZE=$(du -sh "$APP_PATH" | cut -f1)
    print_message "📦 App size: $APP_SIZE" "$BLUE"
}

# Install the app
install_app() {
    print_message "📦 Installing to ${INSTALL_DIR}..." "$BLUE"
    
    # Remove old version if exists
    if [ -d "$INSTALL_DIR/$PROJECT_NAME.app" ]; then
        print_message "🗑️  Removing old version..." "$YELLOW"
        rm -rf "$INSTALL_DIR/$PROJECT_NAME.app"
    fi
    
    # Copy new version
    cp -r "$APP_PATH" "$INSTALL_DIR/"
    
    if [ -d "$INSTALL_DIR/$PROJECT_NAME.app" ]; then
        print_message "✅ Installation complete!" "$GREEN"
    else
        print_message "❌ Installation failed!" "$RED"
        exit 1
    fi
}

# Verify installation
verify_installation() {
    print_message "🔍 Verifying installation..." "$BLUE"
    
    INSTALLED_APP="$INSTALL_DIR/$PROJECT_NAME.app"
    
    if [ -d "$INSTALLED_APP" ]; then
        print_message "✅ App installed at: $INSTALLED_APP" "$GREEN"
        
        # Check code signature
        if command -v codesign &> /dev/null; then
            SIGNATURE=$(codesign -dv "$INSTALLED_APP" 2>&1 | grep "Identifier" | cut -d= -f2)
            if [ ! -z "$SIGNATURE" ]; then
                print_message "✅ Code signature:$SIGNATURE" "$GREEN"
            fi
        fi
    else
        print_message "❌ Verification failed!" "$RED"
        exit 1
    fi
}

# Launch the app
launch_app() {
    print_message "🚀 Launching ${PROJECT_NAME}..." "$BLUE"
    open "$INSTALL_DIR/$PROJECT_NAME.app"
    sleep 2
    
    # Check if app is running
    if pgrep -x "$PROJECT_NAME" > /dev/null; then
        print_message "✅ App launched successfully!" "$GREEN"
    else
        print_message "⚠️  App may not have launched. Check for errors." "$YELLOW"
    fi
}

# Main execution
main() {
    print_header "🌟 Daily APOD - Build & Install Script"
    
    print_message "Starting build process..." "$BLUE"
    echo ""
    
    check_xcode
    clean_build
    build_app
    find_app
    install_app
    verify_installation
    
    print_header "✨ Build Complete!"
    
    echo ""
    print_message "📱 Your app is ready to use!" "$GREEN"
    print_message "Location: $INSTALL_DIR/$PROJECT_NAME.app" "$BLUE"
    echo ""
    
    # Ask if user wants to launch
    read -p "Would you like to launch the app now? (y/n) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        launch_app
    fi
    
    echo ""
    print_message "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" "$BLUE"
    print_message "  Enjoy your Daily APOD! 🚀✨" "$GREEN"
    print_message "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" "$BLUE"
    echo ""
}

# Run main function
main

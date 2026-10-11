# 📦 Building Daily APOD for Installation on Your Mac

## Overview

This guide will help you build the Daily APOD app and install it on your Mac just like any other application.

## Prerequisites

✅ **macOS** 13.0 (Ventura) or later
✅ **Xcode** 15.0 or later ([Download from Mac App Store](https://apps.apple.com/app/xcode/id497799835))
✅ **Apple ID** (free - for code signing)

## Method 1: Xcode GUI (Recommended for Beginners)

### Step 1: Open Your Project

1. Launch **Xcode**
2. Choose **File → Open**
3. Navigate to your `Daily APOD` project folder
4. Select `Daily APOD.xcodeproj` (or `.xcworkspace` if you have one)
5. Click **Open**

### Step 2: Configure Code Signing

1. In Xcode, click on the project name in the left sidebar (blue icon)
2. Select the **Daily APOD** target
3. Click the **Signing & Capabilities** tab
4. Check **Automatically manage signing**
5. Select your **Team** (your Apple ID)
   - If you don't see a team, click "Add Account..." and sign in with your Apple ID

### Step 3: Build for Running (Quick Test)

1. At the top of Xcode, select **My Mac** as the destination
2. Click the **Play button** (▶) or press **⌘ + R**
3. The app will build and launch
4. Test that it works!

### Step 4: Build for Installation

#### Option A: Archive & Distribute (Official Method)

1. Select **Product → Archive** from the menu
   - Wait for the build to complete (1-2 minutes)
2. The **Organizer** window will open
3. Select your archive and click **Distribute App**
4. Choose **Custom**
5. Choose **Copy App**
6. Click **Next**, then **Next** again
7. Choose **Export**
8. Select your **Desktop** as the save location
9. Click **Export**

**Your app is now on your Desktop!** Drag it to `/Applications` to install.

#### Option B: Quick Export (Faster Method)

1. Press **⌘ + R** to build and run the app
2. Once running, go back to Xcode
3. In the **Project Navigator** (left sidebar), expand the **Products** folder
4. Right-click on **Daily APOD.app**
5. Choose **Show in Finder**
6. **Copy** the app from this location
7. **Paste** into your `/Applications` folder

### Step 5: First Launch

1. Go to `/Applications`
2. Double-click **Daily APOD**
3. If you see a security warning:
   - Go to **System Settings → Privacy & Security**
   - Scroll down to see "Daily APOD was blocked"
   - Click **Open Anyway**
4. The app will launch and fetch today's APOD!

---

## Method 2: Command Line (Advanced)

### Quick Build Script

Save this as `build.sh` in your project folder:

```bash
#!/bin/bash

# Build configuration
PROJECT_NAME="Daily APOD"
SCHEME_NAME="Daily APOD"
CONFIGURATION="Release"
BUILD_DIR="./build"

echo "🚀 Building Daily APOD for macOS..."

# Clean previous builds
echo "🧹 Cleaning previous builds..."
rm -rf "$BUILD_DIR"

# Build the app
echo "🔨 Building..."
xcodebuild \
  -project "${PROJECT_NAME}.xcodeproj" \
  -scheme "$SCHEME_NAME" \
  -configuration "$CONFIGURATION" \
  -derivedDataPath "$BUILD_DIR" \
  clean build

if [ $? -eq 0 ]; then
  echo "✅ Build successful!"
  
  # Find the app
  APP_PATH="$BUILD_DIR/Build/Products/$CONFIGURATION/$PROJECT_NAME.app"
  
  if [ -d "$APP_PATH" ]; then
    echo "📦 App built at: $APP_PATH"
    echo ""
    echo "To install, run:"
    echo "  cp -r \"$APP_PATH\" /Applications/"
    echo ""
    echo "Or run the app directly:"
    echo "  open \"$APP_PATH\""
  else
    echo "❌ App not found at expected location"
  fi
else
  echo "❌ Build failed!"
  exit 1
fi
```

### Run the Build Script

```bash
# Make executable
chmod +x build.sh

# Run the build
./build.sh

# Install to Applications
cp -r "./build/Build/Products/Release/Daily APOD.app" /Applications/

# Launch
open "/Applications/Daily APOD.app"
```

---

## Method 3: One-Line Build & Install

```bash
# Build and install in one command
xcodebuild -project "Daily APOD.xcodeproj" -scheme "Daily APOD" -configuration Release -derivedDataPath ./build clean build && cp -r "./build/Build/Products/Release/Daily APOD.app" /Applications/ && open "/Applications/Daily APOD.app"
```

---

## Troubleshooting

### ❌ "Code signing is required"

**Solution:**
1. Open project in Xcode
2. Select your target
3. Go to **Signing & Capabilities**
4. Enable **Automatically manage signing**
5. Select your Team (Apple ID)

### ❌ "No such file or directory: Daily APOD.xcodeproj"

**Solution:**
Make sure you're in the correct directory:
```bash
cd /path/to/your/project
ls -la  # You should see Daily APOD.xcodeproj
```

### ❌ "Daily APOD can't be opened because it is from an unidentified developer"

**Solution:**
1. Go to **System Settings → Privacy & Security**
2. Click **Open Anyway** next to the warning
3. Or right-click the app → **Open** → **Open**

### ❌ Build succeeds but app crashes on launch

**Solution:**
Check the console for errors:
```bash
# Run from terminal to see logs
open "/Applications/Daily APOD.app"
# Then check Console.app for crash logs
```

### ❌ "xcodebuild: command not found"

**Solution:**
```bash
# Install Xcode Command Line Tools
xcode-select --install

# Or set the path to Xcode
sudo xcode-select --switch /Applications/Xcode.app
```

---

## Verifying Your Build

After installation, verify everything works:

### ✅ Checklist

- [ ] App launches without errors
- [ ] Today's APOD loads automatically
- [ ] Menu bar icon appears
- [ ] Date picker works
- [ ] Random APOD button works
- [ ] Settings can be opened
- [ ] Wallpaper can be set
- [ ] App persists API key setting

### Testing Commands

```bash
# Check if app is properly installed
ls -lh "/Applications/Daily APOD.app"

# Check app signature
codesign -dv "/Applications/Daily APOD.app"

# Run and monitor logs
open "/Applications/Daily APOD.app"
log stream --predicate 'subsystem == "com.yourname.Daily-APOD"' --level debug
```

---

## Creating a Distributable Version

If you want to share the app with others:

### Option 1: Simple ZIP

```bash
# Create a ZIP of your app
cd /Applications
zip -r ~/Desktop/"Daily APOD.zip" "Daily APOD.app"
```

### Option 2: DMG Installer (Professional)

1. In Xcode, select **Product → Archive**
2. Click **Distribute App**
3. Choose **Developer ID** (requires paid Apple Developer account)
4. Follow the notarization process
5. Create a DMG using **Disk Utility**

### Option 3: Homebrew Cask (Advanced)

Create a formula to distribute via Homebrew:
```ruby
cask "daily-apod" do
  version "1.0.0"
  
  url "https://your-site.com/Daily-APOD-#{version}.zip"
  name "Daily APOD"
  desc "NASA Astronomy Picture of the Day for macOS"
  homepage "https://your-site.com"
  
  app "Daily APOD.app"
end
```

---

## Build Optimization

### Reduce App Size

Add to your build settings:
```bash
xcodebuild \
  -configuration Release \
  STRIP_INSTALLED_PRODUCT=YES \
  COPY_PHASE_STRIP=YES \
  DEAD_CODE_STRIPPING=YES
```

### Enable Hardened Runtime

For better security:
1. In Xcode → **Signing & Capabilities**
2. Click **+ Capability**
3. Add **Hardened Runtime**

---

## Automated Build Script (Advanced)

Save as `build-and-install.sh`:

```bash
#!/bin/bash

set -e  # Exit on error

PROJECT="Daily APOD"
SCHEME="Daily APOD"
CONFIG="Release"

echo "🚀 Building $PROJECT..."

# Clean build
xcodebuild clean \
  -project "$PROJECT.xcodeproj" \
  -scheme "$SCHEME" \
  -configuration "$CONFIG"

# Build
xcodebuild build \
  -project "$PROJECT.xcodeproj" \
  -scheme "$SCHEME" \
  -configuration "$CONFIG" \
  -derivedDataPath ./build \
  CODE_SIGN_IDENTITY="-" \
  CODE_SIGNING_REQUIRED=NO

# Find the app
APP=$(find ./build -name "*.app" -type d | head -n 1)

if [ -z "$APP" ]; then
  echo "❌ Build failed - app not found"
  exit 1
fi

echo "✅ Build successful: $APP"

# Install
echo "📦 Installing to /Applications..."
rm -rf "/Applications/$PROJECT.app"
cp -r "$APP" "/Applications/"

echo "✨ Installation complete!"
echo "🚀 Launching..."
open "/Applications/$PROJECT.app"
```

Run with:
```bash
chmod +x build-and-install.sh
./build-and-install.sh
```

---

## Summary

**Easiest Method:** 
1. Open in Xcode
2. Press ⌘ + R
3. Products → Show in Finder
4. Copy to Applications

**Fastest Method:**
```bash
xcodebuild -project "Daily APOD.xcodeproj" -scheme "Daily APOD" -configuration Release clean build && cp -r "$(find ./build -name '*.app' -type d | head -n 1)" /Applications/ && open "/Applications/Daily APOD.app"
```

**Most Professional:**
Product → Archive → Distribute App → Copy App

---

Need help? Check:
- [Xcode Documentation](https://developer.apple.com/documentation/xcode)
- [App Distribution Guide](https://developer.apple.com/distribute/)
- [Code Signing Guide](https://developer.apple.com/support/code-signing/)

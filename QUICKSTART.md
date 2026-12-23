# 🚀 Quick Start: Building Daily APOD

## TL;DR - Fastest Way to Build

```bash
# Make the script executable
chmod +x build-and-install.sh

# Run it!
./build-and-install.sh
```

That's it! The script will:
1. ✅ Build your app
2. ✅ Install it to `/Applications`
3. ✅ Ask if you want to launch it

---

## Alternative: Manual Build in Xcode

1. **Open Xcode**
   ```bash
   open "Daily APOD.xcodeproj"
   ```

2. **Press ⌘ + R** to build and run

3. **Find the app:**
   - In Xcode's Project Navigator (left sidebar)
   - Expand "Products" folder
   - Right-click "Daily APOD.app" → "Show in Finder"
   
4. **Install:**
   - Copy the app to `/Applications`
   - Double-click to launch!

---

## What You Need

- ✅ macOS 26.5 or later
- ✅ Xcode 15.0 or later ([Download here](https://apps.apple.com/app/xcode/id497799835))
- ✅ Apple ID (free - for code signing)

---

## First Launch

1. No API key is needed
2. Fetches today's astronomy picture

---

## Need More Help?

Check these detailed guides:
- 📖 **INSTALLATION_GUIDE.md** - Complete installation instructions
- 📖 **BUILD_GUIDE.md** - Detailed build process
- 📖 **APOD_API_REFERENCE.md** - API documentation

---

## Troubleshooting

**"xcodebuild: command not found"**
```bash
xcode-select --install
```

**"Code signing is required"**
- Open project in Xcode
- Go to Signing & Capabilities
- Enable "Automatically manage signing"
- Select your Apple ID as Team

**"App can't be opened"**
- Go to System Settings → Privacy & Security
- Click "Open Anyway"

---

## Quick Build Commands

**Build only:**
```bash
xcodebuild -project "Daily APOD.xcodeproj" -scheme "Daily APOD" build
```

**Build and install:**
```bash
./build-and-install.sh
```

**Build and run:**
```bash
open "Daily APOD.xcodeproj"
# Then press ⌘ + R in Xcode
```

---

**Enjoy your Daily APOD! 🌟**

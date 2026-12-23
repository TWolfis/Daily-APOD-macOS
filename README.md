# Daily APOD

A macOS app that shows NASA's [Astronomy Picture of the Day](https://science.nasa.gov/apod/) in a window
and in the menu bar, and can set it as your wallpaper. No API key needed.

## Install

Requires macOS 26.5 or later.

```bash
brew install --cask twolfis/tap/daily-apod
```

Or download the zip from the latest release and move the app to `/Applications`.

The app is not notarized by Apple, so macOS blocks it the first time you open it. To allow it, go to
**System Settings → Privacy & Security** and click **Open Anyway**.

## Build from source

Open `Daily APOD.xcodeproj` in Xcode and press ⌘R, or see [QUICKSTART.md](QUICKSTART.md).
API details are in [APOD_API_REFERENCE.md](APOD_API_REFERENCE.md).

This project is not affiliated with or endorsed by NASA. Images belong to their credited owners.

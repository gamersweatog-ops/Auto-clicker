# TurboClicker - iOS Browser with Built-in Auto Clicker

A full-featured iOS browser with a powerful built-in auto clicker capable of **30+ clicks per second** (configurable up to 100 CPS).

## Features

### Browser
- Full WKWebView-based browser with navigation controls
- URL bar with search support (Google)
- HTTPS indicator
- Back/forward navigation with swipe gestures
- Loading progress bar
- Supports all modern web content

### Auto Clicker
- **30+ CPS default** — adjustable from 1 to 100 CPS via slider
- **Three click modes:**
  - **Single Click** — standard left clicks with pointer events
  - **Double Click** — rapid double-click events
  - **Hold** — continuous mousedown events
- **Two targeting modes:**
  - **Follow Touch** — clicks wherever you hold your finger
  - **Fixed Point** — tap once to set a persistent click location
- **Live crosshair overlay** with pulsing animation
- **Real-time stats:** total clicks, peak CPS, click interval
- JavaScript-based click injection via `MouseEvent` and `PointerEvent` dispatch

## Requirements

- iOS 16.0+
- Xcode 15.0+
- Swift 5.0+

## Building

1. Clone this repository
2. Open `TurboClicker.xcodeproj` in Xcode
3. Select your development team under Signing & Capabilities
4. Build and run on your device or simulator

### Sideloading (IPA)

To create an IPA for sideloading:

1. Build the project in Xcode (Product → Archive)
2. Export the archive as an Ad Hoc or Development IPA
3. Install via AltStore, Sideloadly, or similar tools

## Architecture

```
TurboClicker/
├── TurboClickerApp.swift          # App entry point
├── BrowserView.swift              # Main browser UI
├── BrowserViewModel.swift         # Browser state management
├── AutoClickerViewModel.swift     # Auto clicker engine & state
├── WebViewRepresentable.swift     # WKWebView bridge + click injection
├── AutoClickerPanelView.swift     # Clicker control panel UI
├── ClickerOverlayView.swift       # Crosshair & touch overlay
├── Assets.xcassets/               # App icons & colors
└── Info.plist                     # App configuration
```

## How It Works

The auto clicker uses `DispatchSourceTimer` on a high-priority queue to fire at precise intervals. Each tick injects JavaScript `MouseEvent` and `PointerEvent` dispatches into the WKWebView at the target coordinates, simulating real mouse clicks that web pages respond to.

## Disclaimer

This tool is intended for accessibility, testing, and personal use. Use responsibly and in accordance with the terms of service of any websites you visit.

## License

MIT License

# ClipX

A lightweight, native macOS clipboard manager with a beautiful liquid glass design. ClipX lives in your menu bar and keeps track of everything you copy, making it easy to access your clipboard history.

![macOS](https://img.shields.io/badge/macOS-14.0+-blue?style=flat-square&logo=apple)
![Swift](https://img.shields.io/badge/Swift-5.9+-orange?style=flat-square&logo=swift)
![License](https://img.shields.io/badge/License-MIT-green?style=flat-square)

## Features

- **Menu Bar App** - Lives quietly in your menu bar, always accessible
- **Clipboard History** - Automatically saves everything you copy
- **Multi-Type Support** - Text, rich text, images, and files
- **Liquid Glass UI** - Beautiful translucent design that fits perfectly with macOS
- **Search** - Quickly find items in your clipboard history
- **Persistent Storage** - History survives app restarts
- **Lightweight** - Native SwiftUI app with minimal resource usage
- **Refresh** - Manual refresh button to reload clipboard history
- **Quit Confirmation** - Prevents accidental app closure

## Screenshots

<p align="center">
  <img src="screenshots/clipx-main.png" width="400" alt="ClipX Main Window">
</p>

## Installation

### Option 1: Download Release (Recommended)

1. Go to [Releases](https://github.com/techieasif/clipx/releases)
2. Download the latest `ClipX.zip`
3. Extract and drag `ClipX.app` to your Applications folder
4. Launch ClipX from Applications

> **Note:** On first launch, macOS may show a security warning because the app isn't notarized. See [Troubleshooting](#troubleshooting) for how to open it.

### Option 2: Build from Source

**Requirements:**
- macOS 14.0 (Sonoma) or later
- Xcode 15.0 or later

```bash
# Clone the repository
git clone https://github.com/techieasif/clipx.git
cd clipx

# Open in Xcode
open ClipX.xcodeproj

# Build and run (Cmd+R) or archive for release
```

### Option 3: Homebrew (Coming Soon)

```bash
brew install --cask clipx
```

## Usage

### Getting Started

1. **Launch ClipX** - The app appears as a clipboard icon in your menu bar
2. **Copy anything** - Text, images, files - ClipX captures it automatically
3. **Click the menu bar icon** - View your clipboard history
4. **Click any item** - Copies it back to your clipboard for pasting

### Keyboard Shortcuts

| Action | Shortcut |
|--------|----------|
| Open ClipX | Click menu bar icon |
| Paste | `Cmd + V` (standard) |

### Supported Content Types

| Type | Description |
|------|-------------|
| Plain Text | Any copied text |
| Rich Text | Formatted text (RTF) |
| Images | Screenshots, copied images |
| Files | File references |

## Configuration

Access settings via the menu bar icon > Settings (or `Cmd + ,`)

- **Max History Items** - Set limit (50, 100, 200, or 500 items)
- **Launch at Login** - Start ClipX automatically
- **Clear History** - Remove all clipboard history

## Building a Release

To create a distributable app:

```bash
# In Xcode: Product > Archive
# Then: Distribute App > Copy App
```

Or via command line:

```bash
# Build release version
xcodebuild -project ClipX.xcodeproj \
  -scheme ClipX \
  -configuration Release \
  -archivePath build/ClipX.xcarchive \
  archive

# Export app
xcodebuild -exportArchive \
  -archivePath build/ClipX.xcarchive \
  -exportPath build/release \
  -exportOptionsPlist ExportOptions.plist
```

## Project Structure

```
ClipX/
├── ClipXApp.swift              # App entry point, menu bar setup
├── Info.plist                  # App configuration
├── ClipX.entitlements          # Permissions
│
├── Models/
│   └── ClipboardItem.swift     # SwiftData model
│
├── Services/
│   ├── ClipboardMonitor.swift  # Pasteboard monitoring
│   └── HotkeyService.swift     # Global shortcuts
│
├── ViewModels/
│   └── ClipboardViewModel.swift
│
└── Views/
    ├── ContentView.swift       # Main popup view
    ├── ClipboardItemRow.swift  # Item display
    ├── SearchBar.swift
    └── SettingsView.swift
```

## Technical Details

- **Framework**: SwiftUI
- **Storage**: SwiftData (persistent)
- **Architecture**: MVVM
- **Minimum OS**: macOS 14.0 (Sonoma)
- **Clipboard Monitoring**: NSPasteboard polling (0.5s interval)

## Privacy

ClipX stores all clipboard data **locally on your Mac**. No data is sent to any server. Your clipboard history is stored in the app's container and can be cleared at any time from Settings.

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## Roadmap

- [ ] Global keyboard shortcut to open popup
- [ ] Pin favorite items
- [ ] iCloud sync
- [ ] Snippet templates
- [ ] Customizable themes

## Troubleshooting

### "ClipX can't be opened because Apple cannot check it for malicious software"

This happens because the app isn't notarized with Apple. To open it:

**Method 1: Right-click to open**
1. Right-click (or Control-click) on `ClipX.app`
2. Select **"Open"** from the context menu
3. Click **"Open"** in the dialog that appears

**Method 2: System Settings**
1. Try to open ClipX normally (it will be blocked)
2. Go to **System Settings > Privacy & Security**
3. Scroll down to find "ClipX was blocked"
4. Click **"Open Anyway"**

### ClipX doesn't appear in the menu bar

- Make sure you're looking at the **menu bar** (top of screen), not the Dock
- The app runs as a menu bar app only - it won't appear in the Dock
- Look for a clipboard icon in the menu bar

### Clipboard items aren't being captured

- Make sure the app is running (check for the clipboard icon in menu bar)
- Try copying something and then clicking the menu bar icon
- The app polls the clipboard every 0.5 seconds
- Click the **Refresh** button (↻) in the header to manually reload

### Clipboard items not captured after clearing history

- This issue has been fixed. If you still experience it, click the Refresh button
- The app now properly resets its content tracking when history is cleared

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Acknowledgments

- Built with SwiftUI and SwiftData
- Inspired by clipboard managers like Paste, Maccy, and Clipy

---

<p align="center">
  Made with care for the Mac
</p>

# WallLive

Animated desktop wallpapers for macOS. Video, Metal shaders, and web pages as your wallpaper. Built for Apple Silicon, optimized for battery life.

## Features

- **Video wallpapers** — MP4, MOV, any format AVFoundation supports. Hardware-decoded on M-series chips.
- **Metal shader wallpapers** — 6 built-in GPU shaders (Plasma, Starfield, Aurora, Waves, Nebula, Rain). Runs at native resolution via Metal.
- **Web wallpapers** — Any URL as a live wallpaper. Supports Three.js, CSS animations, interactive pages.
- **Energy aware** — Auto-pauses on battery, when fullscreen apps are active, or both. Separate FPS targets for plugged-in vs battery.
- **Menu bar app** — Lives in the menu bar, no Dock icon. Minimal footprint.
- **Multi-display** — One wallpaper window per connected screen.

## Requirements

- macOS 13.0 (Ventura) or later
- Apple Silicon (M1/M2/M3/M4) recommended
- Xcode 15+
- [XcodeGen](https://github.com/yonaskolb/XcodeGen) (`brew install xcodegen`)

## Build

```bash
# Install XcodeGen if you don't have it
brew install xcodegen

# Generate Xcode project and open it
cd WallLive
make setup

# Or manually:
xcodegen generate
open WallLive.xcodeproj
```

Then hit Cmd+R in Xcode to build and run.

## Build from command line

```bash
make build    # Release build
make run      # Debug build + launch
make clean    # Clean build artifacts
```

## Manual Xcode Setup (without XcodeGen)

1. Open Xcode, create a new macOS App project named "WallLive"
2. Set deployment target to macOS 13.0
3. Delete the generated ContentView.swift and WallLiveApp.swift
4. Drag all files from `WallLive/` into the project
5. Drag `Resources/Info.plist` and `Resources/WallLive.entitlements` into the project
6. In target settings:
   - Set Info.plist File to `Resources/Info.plist`
   - Set Code Signing Entitlements to `Resources/WallLive.entitlements`
   - Under Info, set "Application is agent (UIElement)" to YES
7. Build and run

## Usage

1. WallLive appears as a photo icon in the menu bar
2. Click it to see the popover with current status and quick actions
3. Open Gallery & Settings to browse built-in shaders or import videos/URLs
4. Click any wallpaper card to apply it
5. Right-click a card for more options

### Energy Settings

| Setting | Default | Effect |
|---------|---------|--------|
| Plugged-in FPS | 30 | Frame rate when charging |
| Battery FPS | 15 | Frame rate on battery |
| Pause on battery | On | Stops rendering entirely on battery |
| Pause on fullscreen | On | Stops when any app goes fullscreen |

## Architecture

```
WallLive/
  Core/
    AppState.swift          — Observable state, settings persistence
    WallpaperConfig.swift   — Data model for wallpaper entries
    WallpaperWindow.swift   — NSWindow placed below desktop icons
    WallpaperManager.swift  — Creates renderers, handles pause/resume
  Renderers/
    VideoRendererView.swift — AVPlayer with looping, hardware decode
    ShaderRendererView.swift — MTKView with runtime-compiled shaders
    ShaderLibrary.swift     — 6 built-in Metal fragment shaders
    WebRendererView.swift   — WKWebView for live web content
  UI/
    MenuBarView.swift       — Menu bar popover
    GalleryView.swift       — Wallpaper browser grid
    SettingsView.swift      — Tabbed preferences window
  System/
    SystemMonitor.swift     — Battery + fullscreen detection
```

## Adding Custom Shaders

Edit `ShaderLibrary.swift` and add an entry to the `shaders` dictionary. Each shader is a Metal fragment function named `fragment_main` that receives:

- `VertexOut in` — UV coordinates (0-1)
- `Uniforms u` — `time` (seconds) and `resolution` (pixels)

Then add a matching `WallpaperConfig.shader(...)` entry to `builtInShaders` in `WallpaperConfig.swift`.

## License

MIT

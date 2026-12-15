# Bezel Critter — Code Map

| Path | Responsibility |
| :--- | :--- |
| `Sources/BezelCritter/main.swift` | Entry point (`NSApplication.shared`, `.accessory` activation policy) |
| `Sources/BezelCritter/AppDelegate.swift` | Lifecycle, screen-change notifications, boop haptics, visit-end species rotation |
| `Sources/BezelCritter/Models/CritterSettings.swift` | Persistent `UserDefaults` settings (`CritterSpecies`, `CritterStyle`, `ActivityFrequency`, `VisitDuration`, `DropReach`, `CritterSize`, `ShynessLevel`, Snooze, Full-Screen Auto-Hide) |
| `Sources/BezelCritter/Geometry/NotchGeometry.swift` | Hardware notch detection via `NSScreen.auxiliaryTopLeftArea` / `safeAreaInsets` + non-notched fallback + zero-permission active window bounds |
| `Sources/BezelCritter/Engine/CritterStateMachine.swift` | Spring-damped physics, pendulum sway, elastic silk bounce, anticipation flinch, swipe startle, boop hitbox, and visit lifecycle |
| `Sources/BezelCritter/Rendering/Realistic*Renderer.swift` | Procedural CoreGraphics renderers (`Spider`, `Gecko`, `Bat`, `Moth`, `Frog`, `Robot`, `Deity`) with 5 dark/light-background palettes and cast shadows |
| `Sources/BezelCritter/Rendering/PixelArt.swift` | 18×18 adaptive template icons for the macOS menu bar |
| `Sources/BezelCritter/UI/CritterOverlayWindow.swift` | Borderless transparent `NSPanel` floating above the menu bar with dynamic hitbox-only click capture |
| `Sources/BezelCritter/UI/CritterCanvasView.swift` | 60fps render loop, silk Bezier curve, full-screen detection, boop ripples, and scale transforms |
| `Sources/BezelCritter/UI/StatusBarController.swift` | Menu bar status item and live-updating Snooze / personalization menus |
| `Tests/BezelCritterTests/CritterStateMachineTests.swift` | Unit tests for notch geometry, boops, startle swipes, species targets, reach, and visit callbacks |
| `Resources/` | `Info.plist` (version/bundle metadata) and `AppIcon.icns` |
| `branding/` | Brand guide (`BRAND.md`), master icons, adaptive README lockups, palette card, social card, and DMG art |
| `scripts/` | `render_brand.swift`, `build-dmg.sh`, `release.sh`, `build-app.sh` |

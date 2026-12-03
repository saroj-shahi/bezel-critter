# Contributing to Bezel Critter

Thanks for your interest in contributing to **Bezel Critter**!

## Getting Started

Requirements:
- macOS 13 Ventura or later
- Swift 6.0+ / Xcode Command Line Tools

```bash
# Run the test suite
swift test

# Build build/BezelCritter.app
./build.sh

# Build and copy to /Applications
./build.sh --install
```

## Adding a New Critter

1. Add a new case to `CritterSpecies` in `Sources/BezelCritter/Models/CritterSettings.swift` and choose its motion class (`isHovering`, `isNotchHanger`, `isGlassClimber`, or custom).
2. Create a new procedural renderer in `Sources/BezelCritter/Rendering/Realistic<Name>Renderer.swift` supporting all 5 `CritterStyle` palettes (`.natural`, `.ivory`, `.amber`, `.emerald`, `.bioluminescent`) so it stays legible on both dark and light backgrounds.
3. Add an 18×18 template silhouette in `PixelArt.makeMenuBarIcon(species:)` and wire the renderer in `CritterCanvasView.swift`.
4. Add unit test coverage in `Tests/BezelCritterTests/CritterStateMachineTests.swift`.

## Pull Requests

- Keep changes focused and well-tested (`swift test` must pass with zero warnings).
- Follow Swift 6 strict concurrency (`@MainActor` / `Sendable`).
- Never introduce network calls or require invasive macOS permissions.

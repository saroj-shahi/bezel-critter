<p align="center">
  <img src="Assets/HeroBanner.png" alt="Bezel Critter — Notch Spider and Gecko for macOS" width="840" />
</p>

# Bezel Critter (Notch Spider / Gecko)

A tiny realistic spider or gecko that lives hidden inside your MacBook's notch. Every so often it creeps out and drops down on a gossamer silk thread (or clings to the glass) to inspect your cursor or active window, scuttling rapidly back into the notch if you swipe your mouse near it — or letting you gently **boop** it for a crisp trackpad haptic tap.

## Features

- **Notch-aware positioning**: Uses `NSScreen.auxiliaryTopLeftArea` and `safeAreaInsets` to emerge directly from inside the hardware notch (with automatic fallback to the top-center bezel on non-notched displays).
- **Realistic procedural anatomy & cast shadows**:
  - **Notch Spider**: Articulated 8-legged jumping spider with 3-segment tapered chitin legs, twitching pedipalps, shaded cephalothorax & abdomen with dorsal chevrons, glossy black bead eyes with specular reflections, elastic curved gossamer silk with traveling light shimmer, and a soft floating drop shadow.
  - **Notch Gecko**: Articulated day/house gecko clinging to the glass with S-wave spine undulation, alternating diagonal lizard gait, fanned 5-toe adhesive pads, mottled sage-emerald skin, subtle breathing, golden slit-pupil eyes with realistic blinks, and a quick tongue flick when booped.
- **Zero-permission cursor & window awareness**: Watches cursor velocity to distinguish a fast startle swipe from a gentle boop, turns its head subtly toward your cursor, and peeks near your active window's title bar.
- **Trackpad haptic boop**: Gently click the critter for a crisp `NSHapticFeedbackManager` tap, subtle glass ripple, defensive crouch/bounce, and a lifetime boop counter.
- **Click-through menu-bar accessory**: Runs quietly in the menu bar (`LSUIElement = true`) without stealing focus or blocking clicks anywhere else on screen.

## Build & Run

```bash
# Run unit tests
swift test

# Build and bundle BezelCritter.app
chmod +x scripts/build-app.sh
./scripts/build-app.sh

# Launch the app
open build/BezelCritter.app
```

You can also run it directly during development:

```bash
swift run
```

## Controls (Menu Bar)

Click the critter icon in your menu bar to:
- **Summon Critter Now** or **Hide in Notch**
- Switch between **Notch Spider** and **Notch Gecko**
- Adjust **Curiosity** (`Rare`, `Occasional`, `Curious`)
- Adjust **Shyness** (`Chill`, `Normal`, `Jumpy`)
- Toggle **Trackpad Haptic Boop** or **Pause in Notch**

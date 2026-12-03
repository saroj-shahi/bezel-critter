# Privacy Policy

**Bezel Critter** is 100% local and offline.

- **No background network calls:** Bezel Critter has no analytics, no crash reporters, no telemetry, and no backend servers. The only network request happens if you manually click **Check for Updates…** in the menu bar, which checks the latest release tag on GitHub (`api.github.com/repos/saroj-shahi/bezel-critter/releases/latest`).
- **Zero special macOS permissions required:** Bezel Critter does **not** request Accessibility, Input Monitoring, Screen Recording, Camera, or Microphone permissions.
  - Cursor position is read locally via `NSEvent.mouseLocation` solely to turn the critter's gaze, detect a quick startle swipe, or allow gentle boops.
  - Frontmost window bounds are read locally via `CGWindowListCopyWindowInfo` solely to peek near the active window's top edge and auto-hide when a full-screen app is active.
- **Local preferences only:** Your chosen critter, style, frequency, duration, snooze timer, and boop count are stored exclusively on your Mac in standard `UserDefaults`.

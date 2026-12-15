<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="branding/png/lockup-dark.png">
    <img src="branding/png/lockup-light.png" alt="Bezel Critter" width="480">
  </picture>
</p>

<p align="center"><strong>Tiny realistic creatures living inside your MacBook notch</strong></p>

<p align="center">
  <img src="docs/screenshots/hero.png" alt="Bezel Critter hero: the wordmark, tagline and Homebrew install command beside a close-up of a MacBook Pro notch, where a golden-amber spider rappels on silk with a boop ripple and sparkle glints, an emerald gecko clings to the glass and a bat hangs from the notch lip; all 7 critters appear in a row below the tagline." width="100%">
</p>

<p align="center">
  <a href="#install">
    <img src="https://img.shields.io/badge/Install-with_Homebrew-F5A623?style=for-the-badge&logo=homebrew&logoColor=F5F7FF&labelColor=141824" alt="Install Bezel Critter with Homebrew" height="44">
  </a>
  <a href="#install-via-dmg">
    <img src="https://img.shields.io/badge/Download-.dmg-42C46F?style=for-the-badge&logo=apple&logoColor=F5F7FF&labelColor=141824" alt="Download Bezel Critter DMG installer" height="44">
  </a>
  <br>
  <sub>Free and open source (GPL-3.0) · macOS 13 Ventura or later · Zero permissions required ·
  <a href="https://github.com/saroj-shahi/bezel-critter/releases/latest">release notes</a></sub>
</p>

<p align="center">
  <a href="https://github.com/saroj-shahi/bezel-critter/releases/latest"><img src="https://img.shields.io/github/v/release/saroj-shahi/bezel-critter?style=flat-square&color=F5A623&labelColor=141824" alt="Latest release"></a>
  <a href="LICENSE"><img src="https://img.shields.io/github/license/saroj-shahi/bezel-critter?style=flat-square&color=42C46F&labelColor=141824" alt="License: GPL-3.0"></a>
  <img src="https://img.shields.io/badge/macOS-13%2B-44FAFF?style=flat-square&logo=apple&logoColor=F5F7FF&labelColor=141824" alt="macOS 13 or later">
  <a href="https://github.com/saroj-shahi/bezel-critter/actions/workflows/ci.yml"><img src="https://img.shields.io/github/actions/workflow/status/saroj-shahi/bezel-critter/ci.yml?branch=main&style=flat-square&label=tests&labelColor=141824" alt="Tests"></a>
  <a href="https://buymeacoffee.com/sarojshahi"><img src="https://img.shields.io/badge/Buy_me_a_coffee-support-FFDD00?style=flat-square&logo=buymeacoffee&logoColor=141824&labelColor=F5F7FF" alt="Buy me a coffee to support Bezel Critter"></a>
</p>

---

## Meet Bezel Critter

Your MacBook has a black cutout sitting at the top of the screen all day. **Bezel Critter** turns it into a tiny, quiet terrarium.

Every so often, a procedurally animated spider, gecko, bat, moth, frog, micro-drone, or pocket deity peeks out from inside the notch to inspect your cursor or active window—scuttling back inside if you swipe near it, or rewarding a gentle click with a crisp **trackpad haptic boop**.

<table>
  <tr>
    <td width="33%" valign="top">
      <strong>1. Peek</strong><br>
      Emerges directly from your MacBook's hardware notch using <code>NSScreen.safeAreaInsets</code> and <code>auxiliaryTopLeftArea</code> (with a dynamic virtual bezel lip on non-notched displays)—or lure a peek anytime by resting your cursor under the notch.
    </td>
    <td width="33%" valign="top">
      <strong>2. Inspect</strong><br>
      Spring-damped physics, emergence contact shadows, cursor-tracking eyes, and zero-permission active-window awareness—never steals focus or blocks clicks elsewhere.
    </td>
    <td width="33%" valign="top">
      <strong>3. Boop (or Swipe)</strong><br>
      Click for a tactile <code>NSHapticFeedbackManager</code> tap, glass ripple, and sparkle glints (double-boop for an extra bounce!), flick nearby to startle it back inside, or toggle anytime with <code>⌥⌘C</code>.
    </td>
  </tr>
</table>

<p align="center">
  <img src="docs/case-study/02-peek-inspect-boop.png" alt="Peek, Inspect, Boop: three panels under a MacBook notch. Peek shows a golden spider emerging while the cursor rests in a dashed hover zone; Inspect shows an emerald gecko watching the cursor along a dotted sight line; Boop shows the spider with a ripple, sparkles and a Haptic tap label." width="100%">
</p>

### See it in action

<p align="center">
  <img src="docs/screenshots/live-screen-demo.gif" alt="Live cropped Retina screen recording of Bezel Critter running on a MacBook Pro: resting the cursor beneath the hardware notch triggers a curiosity peek, live cursor eye-tracking, fast mouse swipe startle, and instant ⌥⌘C global toggle." width="100%">
  <br>
  <sub>
    14-second live Retina MacBook Pro screen recording (cropped to notch) · <a href="docs/screenshots/live-screen-demo.mp4">Watch full 1440×810 MP4 video</a>
  </sub>
</p>

### 7 Notch-Native Critters

<p align="center">
  <img src="docs/case-study/01-meet-the-cast.png" alt="Seven critters, one notch: cards for the Notch Spider on silk, Notch Gecko, Notch Bat hanging from the notch lip, Notch Moth, Notch Frog, Hovering Robot and Notch Deity, each with a one-line description." width="100%">
</p>

- **Notch Spider** — Rappels on a curved gossamer silk strand with elastic brake bounce, 8 articulated legs, and glossy obsidian eyes.
- **Notch Gecko** — Clings to the screen glass with S-wave spine undulation, alternating lizard gait, fanned 5-toe adhesive pads, and a tongue flick on boop.
- **Notch Bat** — Hangs upside-down from the notch lip by its claws, twitching radar ears and unfolding velvety scalloped wings as your cursor nears.
- **Notch Moth** — Flutters out toward your screen light with silky swallowtail Luna Moth wings, bursty wingbeats, and aerodynamic banking.
- **Notch Frog** — Tree/glass frog with round suction-cup toe pads, pulsing vocal throat sac, bulging eyes, and a snappy tongue flick on boop.
- **Hovering Robot** — Zero-G micro-drone with pulsing ion thruster plume, detached floating stabilizer fins, and glowing LED visor eyes.
- **Notch Deity** — Floating celestial pocket spirit with a rotating sacred geometric halo, orbiting light motes, and a gently billowing mantle.

### Built to Stay Out of Your Way

<p align="center">
  <img src="docs/case-study/03-styles.png" alt="Readable on any wallpaper: the five styles Natural, Ivory Pearl, Golden Amber, Emerald Jade and Bioluminescent, each shown as a spider on a dark wallpaper above a frog on a light desktop." width="100%">
</p>

- **5 Dark & Light Background Styles:** Switch between *Natural*, *Ivory Pearl (Dark BG)*, *Golden Amber*, *Emerald Jade*, and *Bioluminescent* so every critter stays legible on dark editors and light wallpapers alike.
- **Calm, Personalizable Timing:** Pick **Frequency** from *Very Rare (15–30 min)* up to *Playful (10–25 sec)*, **Visit Duration** (*Brief Glance*, *Normal*, *Lingering*), **Drop Reach** (*Peek Only* to *Deep*), and **Size** (*Tiny*, *Normal*, *Large*).
- **Focus, Multi-Monitor & Login Controls:** One-click **Snooze** (*15 min*, *1 hour*, *3 hours*), **Pause in Notch**, **Auto-Hide in Full Screen** (enabled by default), **Peek on Notch Hover**, **Global Shortcut (`⌥⌘C`)**, **Multi-Monitor Display Picker** (*Notch Display*, *Active Screen*, or any specific connected monitor), **Launch at Login**, and optional **Randomize Each Visit**.
- **Zero Idle CPU, Zero Permissions & 100% Offline:** Suspends its render loop completely while hidden (`0%` idle CPU), native Swift/AppKit, zero third-party dependencies, zero background network calls, and zero Accessibility or Screen Recording prompts.

---

## Install

### Install with Homebrew (Recommended)

```bash
brew install --cask saroj-shahi/tap/bezel-critter
```

Update or uninstall anytime:

```bash
brew upgrade --cask bezel-critter
brew uninstall --cask bezel-critter   # add --zap to remove preferences too
```

### Install via DMG

1. Download the latest `BezelCritter-<version>.dmg` from [GitHub Releases](https://github.com/saroj-shahi/bezel-critter/releases/latest).
2. Open the `.dmg` file and drag **Bezel Critter** into **Applications**.
3. Eject the disk image and launch **Bezel Critter** from `/Applications`.

> **First launch note:** If macOS Gatekeeper warns that the app is from an unidentified developer, right-click `BezelCritter.app` in `/Applications` and choose **Open** (or allow it in **System Settings → Privacy & Security**). A `.zip` archive (`BezelCritter-<version>.zip`) and `.sha256` checksums are also provided on the release page.

### Build & Install Locally

```bash
git clone https://github.com/saroj-shahi/bezel-critter.git
cd bezel-critter
./build.sh --install
open /Applications/BezelCritter.app
```

> Or run without copying to `/Applications`: `./build.sh && open build/BezelCritter.app` · Build a `.dmg` installer locally with `./build.sh --dmg` (outputs `build/release/BezelCritter-<version>.dmg`).

---

## Privacy

Everything stays on your Mac. Bezel Critter makes **zero background network calls**, collects zero analytics, and requests zero special macOS permissions. The only network request happens if you manually click **Check for Updates…** in the menu bar to check GitHub Releases. Full details in [PRIVACY.md](PRIVACY.md).

## Develop

```bash
./build.sh                                               # build build/BezelCritter.app (--install copies to /Applications)
./build.sh --dmg                                         # build release app and package build/release/BezelCritter-<version>.dmg
swift test                                               # run the full XCTest suite
swift run                                                # run directly from SwiftPM during development
build/BezelCritter.app/Contents/MacOS/BezelCritter --demo # run the 14-second choreographed notch showcase
```

<details>
<summary><strong>Project layout, scripts &amp; releasing</strong></summary>

| Folder | What's inside |
| :--- | :--- |
| `Sources/BezelCritter/Models/` | Persistent `UserDefaults` settings, species, styles, timing, focus options & `LaunchAtLoginManager` |
| `Sources/BezelCritter/Geometry/` | Exact hardware notch geometry (`NSScreen`), multi-monitor selection & active window bounds |
| `Sources/BezelCritter/Engine/` | Spring-damped state machine, pendulum silk physics, anticipation flinch, swipe & boop detection |
| `Sources/BezelCritter/Rendering/` | Procedural CoreGraphics renderers for all 7 critters + menu bar template icons |
| `Sources/BezelCritter/UI/` | Transparent floating `NSPanel`, 60fps canvas view, status bar menu & About/Updates controller |
| `Resources/` | `Info.plist` and compiled multi-resolution `AppIcon.icns` |
| `branding/` | Brand guide (`BRAND.md`), icons, adaptive lockups, palette & social card |
| `scripts/` | `render_brand.swift`, `render_media.swift`, `build-dmg.sh`, `release.sh`, `build-app.sh` |

**Making a release:** bump `CFBundleShortVersionString` in `Resources/Info.plist`, commit and push to `main`, then run `scripts/release.sh --publish` (supports optional `SIGN_IDENTITY` and `NOTARY_PROFILE` env vars for Developer ID signing and notarization) to build `build/release/BezelCritter-<version>.dmg`, `BezelCritter-<version>.zip`, and `.sha256` checksums and publish the GitHub release.

See [`docs/CODEMAP.md`](docs/CODEMAP.md) and [CONTRIBUTING.md](CONTRIBUTING.md).

</details>

## Brand

<img src="branding/png/icon-256.png" alt="Bezel Critter app icon" width="96" align="left">

The mark is **The Obsidian Peek**: a precision-milled matte **Space Black** camera notch framed by warm **Porcelain Ivory** ceramic, with glossy sapphire-amber jumping-spider eyes and four velvety paws resting over the lip. The wordmark is set in **Tomato Grotesk** with a **Champagne Gold → Optical Amber** gradient on *Critter*.

<br clear="left">

<img src="branding/png/palette.png" alt="Bezel Critter color palette" width="100%">

<p align="center"><img src="branding/png/social-card.png" alt="Bezel Critter social card" width="640"></p>

The full guide lives in [`branding/BRAND.md`](branding/BRAND.md). Regenerate derived brand assets with:

```bash
swift scripts/render_brand.swift
```

## Support

Bezel Critter is free, open source, and offline forever. If it brings a smile to your workday, you can [buy me a coffee](https://buymeacoffee.com/sarojshahi). Bug reports, new critter PRs, and GitHub stars help too.

## License

Bezel Critter is free software under the [GNU General Public License v3.0](LICENSE) or later.

The Bezel Critter name, *Obsidian Peek* icon, and brand artwork aren't covered by the code license; forks must use their own ([TRADEMARKS.md](TRADEMARKS.md)). Notices are in [NOTICE](NOTICE). Bezel Critter isn't affiliated with Apple.

Copyright © 2026 Saroj Shahi.

## Roadmap

Open-source launch checklist and upcoming features live in [`docs/ROADMAP.md`](docs/ROADMAP.md).

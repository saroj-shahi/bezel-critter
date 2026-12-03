# Bezel Critter — Roadmap & Open-Source Plan

## Open-Source Launch Checklist
- [x] Native Swift 6 / AppKit implementation with zero third-party dependencies
- [x] 7 realistic notch-native critters & 5 dark/light-background styles
- [x] Anti-annoyance controls (Snooze, Calm Frequency, Visit Duration, Drop Reach, Full-Screen Auto-Hide)
- [x] Brand kit (`branding/`), *Obsidian Peek* `.icns` icon, adaptive lockups, palette & social card
- [x] Open-source governance (`LICENSE` GPL-3.0, `PRIVACY.md`, `CONTRIBUTING.md`, `SECURITY.md`, `TRADEMARKS.md`, `CODE_OF_CONDUCT.md`)
- [x] GitHub Actions macOS CI workflow (`.github/workflows/ci.yml`) & issue/PR templates
- [x] Release packaging script (`scripts/release.sh`)
- [ ] Flip `saroj-shahi/bezel-critter` visibility from Private to Public on GitHub
- [ ] Upload `branding/png/social-card.png` as the GitHub repository Social Preview image
- [ ] Tag and publish `v1.0.0` via `scripts/release.sh --publish`
- [ ] Add Homebrew cask (`brew install --cask saroj-shahi/tap/bezel-critter`) to `saroj-shahi/homebrew-tap`

## Upcoming Ideas
- **Launch at Login** toggle (`SMAppService.mainApp`)
- **Multi-Monitor Display Picker** (choose built-in notch display vs. active external display)
- **Developer ID Signing & Notarization** in `scripts/release.sh`
- **Short Demo GIF / MP4** in `docs/screenshots/demo.gif`
- **Community Critter Contributions** (easy plug-in renderer architecture)

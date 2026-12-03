# Bezel Critter — Brand Guide

## Concept
**Hidden Curiosity.** A cold, precision-milled piece of Apple hardware secretly harboring tiny, realistic, mischievous creatures that peek out from the black cutout to inspect your cursor and active window.

## The Mark (*Obsidian Peek*)
- **Geometry:** Continuous-curvature macOS squircle with warm matte **Porcelain Ivory** ceramic curving cleanly around an oversized, recessed **Space Black** MacBook camera notch.
- **Focal Point:** Two prominent glossy obsidian jumping-spider eyes (flanked by two smaller lateral eyes) with sapphire-amber thin-film reflections, plus four velvety dark-espresso paws resting gently over the bottom lip of the notch.
- **Readability:** Recognizable at 16×16px in Finder and Spotlight, tactile and macro-detailed at 1024×1024px.

## Color Palette

| Role | Name | Hex | Finish & Usage |
| :--- | :--- | :--- | :--- |
| Surface Dark | Space Black | `#0E1014` | Matte anodized notch housing, dark studio hero backdrop |
| Surface Light | Porcelain Ivory | `#F4EFE6` | Warm satin ceramic base, high-contrast dark-BG critter coat |
| Primary Accent | Optical Amber | `#F5A623` | Eye iris/bounce glow, Golden Amber critter style |
| Secondary Accent | Emerald Jade | `#42C46F` | Day gecko, tree frog, Luna moth accents |
| Night Accent | Bioluminescent Cyan | `#44FAFF` | Luminous night-mode critter coat & silk shimmer |
| Text (Dark BG) | Crisp White | `#F5F7FA` | Headlines & dark-mode lockup |
| Text (Light BG) | Deep Ink | `#11141B` | Light-mode lockup & documentation |
| Text Muted | Cool Silver | `#94A3B8` | Subtitles & metadata |

## Typography
- **Wordmark & Display:** Tomato Grotesk Bold / Black (tight optical tracking `-0.03em`; fallback: Avenir Next / SF Pro Rounded)
- **UI & Subtitles:** Tomato Grotesk Regular (fallback: SF Pro Text)
- **Code & CLI:** SF Mono Regular

## Asset Inventory

| Asset | Path | Purpose |
| :--- | :--- | :--- |
| App Icon (`.icns`) | `Resources/AppIcon.icns` | Embedded in `BezelCritter.app/Contents/Resources/AppIcon.icns` |
| Master Icons | `branding/png/icon-{1024,512,256,128}.png` | Source artwork & README embeds |
| Adaptive Lockups | `branding/png/lockup-{dark,light}.png` | GitHub `<picture>` dark/light README header |
| Palette Card | `branding/png/palette.png` | Color system showcase in README |
| Social Card | `branding/png/social-card.png` | 1280×640 GitHub repository social preview |
| Hero Showcase | `docs/screenshots/hero.png` | 1600×900 README hero featuring the notch & critters |
| DMG Backdrop | `branding/dmg/release.png` | Minimalist drag-to-Applications DMG background |

Regenerate derived brand assets at any time with:

```bash
swift scripts/render_brand.swift
```

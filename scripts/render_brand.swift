#!/usr/bin/env swift
import AppKit
import CoreGraphics
import Foundation

// Renders Bezel Critter brand assets from branding/png/icon-1024.png:
// - branding/png/lockup-dark.png
// - branding/png/lockup-light.png
// - branding/png/palette.png
// - branding/png/social-card.png
// - docs/screenshots/hero.png

let rootDir = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
let pngDir = rootDir.appendingPathComponent("branding/png", isDirectory: true)
let shotsDir = rootDir.appendingPathComponent("docs/screenshots", isDirectory: true)
try? FileManager.default.createDirectory(at: pngDir, withIntermediateDirectories: true)
try? FileManager.default.createDirectory(at: shotsDir, withIntermediateDirectories: true)

let cs = CGColorSpaceCreateDeviceRGB()

guard let iconImg = NSImage(contentsOf: pngDir.appendingPathComponent("icon-1024.png")),
      let iconCG = iconImg.cgImage(forProposedRect: nil, context: nil, hints: nil) else {
    fatalError("Missing branding/png/icon-1024.png")
}

func renderPNG(width: Int, height: Int, to url: URL, draw: (CGContext, CGSize) -> Void) {
    guard let ctx = CGContext(
        data: nil,
        width: width,
        height: height,
        bitsPerComponent: 8,
        bytesPerRow: 0,
        space: cs,
        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
    ) else { fatalError("Failed to create CGContext") }

    ctx.setShouldAntialias(true)
    ctx.setAllowsAntialiasing(true)
    ctx.interpolationQuality = .high

    draw(ctx, CGSize(width: width, height: height))

    guard let cg = ctx.makeImage(),
          let data = NSBitmapImageRep(cgImage: cg).representation(using: .png, properties: [:]) else {
        fatalError("Failed to encode PNG")
    }
    try! data.write(to: url)
    print("Wrote \(url.path)")
}

func roundedFont(size: CGFloat, weight: NSFont.Weight) -> NSFont {
    let base = NSFont.systemFont(ofSize: size, weight: weight)
    if let desc = base.fontDescriptor.withDesign(.rounded),
       let rounded = NSFont(descriptor: desc, size: size) {
        return rounded
    }
    return base
}

// MARK: - 1. Adaptive README Lockups (lockup-dark.png & lockup-light.png)
func renderLockup(isDark: Bool, filename: String) {
    renderPNG(width: 920, height: 220, to: pngDir.appendingPathComponent(filename)) { ctx, size in
        let iconSize: CGFloat = 176
        let iconY = (size.height - iconSize) / 2
        let startX: CGFloat = 46

        ctx.draw(iconCG, in: CGRect(x: startX, y: iconY, width: iconSize, height: iconSize))

        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = NSGraphicsContext(cgContext: ctx, flipped: false)

        let titleColor = isDark
            ? NSColor(srgbRed: 0.96, green: 0.97, blue: 0.99, alpha: 1)
            : NSColor(srgbRed: 0.07, green: 0.08, blue: 0.11, alpha: 1)
        let accentColor = isDark
            ? NSColor(srgbRed: 0.96, green: 0.68, blue: 0.20, alpha: 1)
            : NSColor(srgbRed: 0.80, green: 0.48, blue: 0.06, alpha: 1)
        let subColor = isDark
            ? NSColor(srgbRed: 0.62, green: 0.68, blue: 0.77, alpha: 1)
            : NSColor(srgbRed: 0.36, green: 0.40, blue: 0.48, alpha: 1)

        let textX = startX + iconSize + 24

        let part1 = NSAttributedString(string: "Bezel ", attributes: [
            .font: roundedFont(size: 86, weight: .bold),
            .foregroundColor: titleColor,
            .kern: -2.0
        ])
        let part2 = NSAttributedString(string: "Critter", attributes: [
            .font: roundedFont(size: 86, weight: .bold),
            .foregroundColor: accentColor,
            .kern: -2.0
        ])
        let fullTitle = NSMutableAttributedString(attributedString: part1)
        fullTitle.append(part2)
        fullTitle.draw(at: CGPoint(x: textX, y: 74))

        let sub = NSAttributedString(
            string: "Tiny realistic creatures living inside your MacBook notch",
            attributes: [
                .font: NSFont.systemFont(ofSize: 22, weight: .medium),
                .foregroundColor: subColor
            ]
        )
        sub.draw(at: CGPoint(x: textX + 4, y: 40))

        NSGraphicsContext.restoreGraphicsState()
    }
}

renderLockup(isDark: true, filename: "lockup-dark.png")
renderLockup(isDark: false, filename: "lockup-light.png")

// MARK: - 2. Color Palette Card (branding/png/palette.png)
renderPNG(width: 1280, height: 240, to: pngDir.appendingPathComponent("palette.png")) { ctx, size in
    let cardRect = CGRect(x: 0, y: 0, width: size.width, height: size.height)
    let cardPath = CGPath(roundedRect: cardRect, cornerWidth: 24, cornerHeight: 24, transform: nil)
    ctx.saveGState()
    ctx.addPath(cardPath)
    ctx.clip()

    ctx.setFillColor(NSColor(srgbRed: 0.065, green: 0.075, blue: 0.10, alpha: 1).cgColor)
    ctx.fill(cardRect)

    struct Swatch {
        let name: String
        let hex: String
        let color: NSColor
        let lightText: Bool
    }

    let swatches: [Swatch] = [
        Swatch(name: "Space Black", hex: "#0E1014", color: NSColor(srgbRed: 0.055, green: 0.063, blue: 0.078, alpha: 1), lightText: true),
        Swatch(name: "Porcelain Ivory", hex: "#F4EFE6", color: NSColor(srgbRed: 0.957, green: 0.937, blue: 0.902, alpha: 1), lightText: false),
        Swatch(name: "Optical Amber", hex: "#F5A623", color: NSColor(srgbRed: 0.961, green: 0.651, blue: 0.137, alpha: 1), lightText: false),
        Swatch(name: "Emerald Jade", hex: "#42C46F", color: NSColor(srgbRed: 0.259, green: 0.769, blue: 0.435, alpha: 1), lightText: false),
        Swatch(name: "Bioluminescent", hex: "#44FAFF", color: NSColor(srgbRed: 0.267, green: 0.980, blue: 1.000, alpha: 1), lightText: false)
    ]

    let pad: CGFloat = 24
    let gap: CGFloat = 18
    let swWidth = (size.width - pad * 2 - gap * CGFloat(swatches.count - 1)) / CGFloat(swatches.count)
    let swHeight = size.height - pad * 2

    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(cgContext: ctx, flipped: false)

    for (idx, sw) in swatches.enumerated() {
        let x = pad + CGFloat(idx) * (swWidth + gap)
        let rect = CGRect(x: x, y: pad, width: swWidth, height: swHeight)
        let p = CGPath(roundedRect: rect, cornerWidth: 16, cornerHeight: 16, transform: nil)

        ctx.setFillColor(sw.color.cgColor)
        ctx.addPath(p)
        ctx.fillPath()

        ctx.setStrokeColor(NSColor(white: 1.0, alpha: 0.14).cgColor)
        ctx.setLineWidth(1.5)
        ctx.addPath(p)
        ctx.strokePath()

        let fg = sw.lightText ? NSColor(white: 0.96, alpha: 1) : NSColor(srgbRed: 0.08, green: 0.09, blue: 0.12, alpha: 1)
        let fgMuted = sw.lightText ? NSColor(white: 0.70, alpha: 1) : NSColor(srgbRed: 0.22, green: 0.25, blue: 0.30, alpha: 0.85)

        NSAttributedString(string: sw.name, attributes: [
            .font: NSFont.systemFont(ofSize: 20, weight: .bold),
            .foregroundColor: fg
        ]).draw(at: CGPoint(x: x + 16, y: pad + 44))

        NSAttributedString(string: sw.hex, attributes: [
            .font: NSFont.monospacedSystemFont(ofSize: 16, weight: .medium),
            .foregroundColor: fgMuted
        ]).draw(at: CGPoint(x: x + 16, y: pad + 18))
    }

    NSGraphicsContext.restoreGraphicsState()
    ctx.restoreGState()
}

// MARK: - 3. GitHub Social Preview Card (1280x640)
renderPNG(width: 1280, height: 640, to: pngDir.appendingPathComponent("social-card.png")) { ctx, size in
    let bgColors = [
        NSColor(srgbRed: 0.085, green: 0.10, blue: 0.14, alpha: 1).cgColor,
        NSColor(srgbRed: 0.045, green: 0.055, blue: 0.08, alpha: 1).cgColor
    ] as CFArray
    if let bg = CGGradient(colorsSpace: cs, colors: bgColors, locations: [0, 1]) {
        ctx.drawRadialGradient(bg, startCenter: CGPoint(x: 340, y: 360), startRadius: 40, endCenter: CGPoint(x: 640, y: 320), endRadius: 820, options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
    }

    // Subtle warm amber & emerald studio glow
    if let g1 = CGGradient(colorsSpace: cs, colors: [NSColor(srgbRed: 0.96, green: 0.65, blue: 0.14, alpha: 0.16).cgColor, NSColor.clear.cgColor] as CFArray, locations: [0, 1]) {
        ctx.drawRadialGradient(g1, startCenter: CGPoint(x: 260, y: 320), startRadius: 20, endCenter: CGPoint(x: 260, y: 320), endRadius: 340, options: [.drawsBeforeStartLocation])
    }
    if let g2 = CGGradient(colorsSpace: cs, colors: [NSColor(srgbRed: 0.26, green: 0.78, blue: 0.45, alpha: 0.12).cgColor, NSColor.clear.cgColor] as CFArray, locations: [0, 1]) {
        ctx.drawRadialGradient(g2, startCenter: CGPoint(x: 1020, y: 260), startRadius: 20, endCenter: CGPoint(x: 1020, y: 260), endRadius: 360, options: [.drawsBeforeStartLocation])
    }

    // Hero AppIcon on the left
    ctx.draw(iconCG, in: CGRect(x: 100, y: 150, width: 340, height: 340))

    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(cgContext: ctx, flipped: false)

    let tx: CGFloat = 475
    let title = NSMutableAttributedString(string: "Bezel ", attributes: [
        .font: roundedFont(size: 86, weight: .bold),
        .foregroundColor: NSColor(srgbRed: 0.96, green: 0.97, blue: 0.99, alpha: 1),
        .kern: -2.0
    ])
    title.append(NSAttributedString(string: "Critter", attributes: [
        .font: roundedFont(size: 86, weight: .bold),
        .foregroundColor: NSColor(srgbRed: 0.96, green: 0.68, blue: 0.20, alpha: 1),
        .kern: -2.0
    ]))
    title.draw(at: CGPoint(x: tx, y: 356))

    let sub = NSAttributedString(
        string: "Tiny realistic creatures living inside your MacBook notch.\nPeek, inspect, swipe to startle, or boop for a haptic tap.",
        attributes: [
            .font: NSFont.systemFont(ofSize: 25, weight: .regular),
            .foregroundColor: NSColor(srgbRed: 0.68, green: 0.74, blue: 0.83, alpha: 1)
        ]
    )
    sub.draw(at: CGPoint(x: tx + 2, y: 264))

    // Feature pills
    let pills = ["7 Notch Critters", "5 Dark/Light Styles", "Zero Permissions", "Open Source macOS"]
    var px = tx
    let py: CGFloat = 186
    for pill in pills {
        let attr = NSAttributedString(string: pill, attributes: [
            .font: NSFont.systemFont(ofSize: 16, weight: .semibold),
            .foregroundColor: NSColor(srgbRed: 0.94, green: 0.95, blue: 0.98, alpha: 1)
        ])
        let sz = attr.size()
        let pw = sz.width + 26
        let ph: CGFloat = 36
        let pr = CGRect(x: px, y: py, width: pw, height: ph)
        let pp = CGPath(roundedRect: pr, cornerWidth: 18, cornerHeight: 18, transform: nil)
        ctx.setFillColor(NSColor(white: 1.0, alpha: 0.08).cgColor)
        ctx.addPath(pp); ctx.fillPath()
        ctx.setStrokeColor(NSColor(white: 1.0, alpha: 0.16).cgColor)
        ctx.setLineWidth(1.2)
        ctx.addPath(pp); ctx.strokePath()
        attr.draw(at: CGPoint(x: px + 13, y: py + 8))
        px += pw + 12
    }

    NSGraphicsContext.restoreGraphicsState()
}

// MARK: - 4. README Hero Showcase (docs/screenshots/hero.png)
renderPNG(width: 1600, height: 900, to: shotsDir.appendingPathComponent("hero.png")) { ctx, size in
    let bgColors = [
        NSColor(srgbRed: 0.08, green: 0.095, blue: 0.135, alpha: 1).cgColor,
        NSColor(srgbRed: 0.04, green: 0.05, blue: 0.075, alpha: 1).cgColor
    ] as CFArray
    if let bg = CGGradient(colorsSpace: cs, colors: bgColors, locations: [0, 1]) {
        ctx.drawRadialGradient(bg, startCenter: CGPoint(x: 800, y: 740), startRadius: 60, endCenter: CGPoint(x: 800, y: 450), endRadius: 960, options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
    }

    // Subtle ambient glows
    if let aGlow = CGGradient(colorsSpace: cs, colors: [NSColor(srgbRed: 0.96, green: 0.65, blue: 0.16, alpha: 0.15).cgColor, NSColor.clear.cgColor] as CFArray, locations: [0, 1]) {
        ctx.drawRadialGradient(aGlow, startCenter: CGPoint(x: 620, y: 540), startRadius: 10, endCenter: CGPoint(x: 620, y: 540), endRadius: 340, options: [.drawsBeforeStartLocation])
    }
    if let cGlow = CGGradient(colorsSpace: cs, colors: [NSColor(srgbRed: 0.25, green: 0.88, blue: 0.96, alpha: 0.13).cgColor, NSColor.clear.cgColor] as CFArray, locations: [0, 1]) {
        ctx.drawRadialGradient(cGlow, startCenter: CGPoint(x: 980, y: 560), startRadius: 10, endCenter: CGPoint(x: 980, y: 560), endRadius: 340, options: [.drawsBeforeStartLocation])
    }

    // Sleek Space Black MacBook Pro top screen frame
    let screenRect = CGRect(x: 130, y: 295, width: 1340, height: 605)
    let screenPath = CGPath(roundedRect: screenRect, cornerWidth: 32, cornerHeight: 32, transform: nil)
    ctx.saveGState()
    ctx.addPath(screenPath)
    ctx.clip()

    ctx.setFillColor(NSColor(srgbRed: 0.09, green: 0.11, blue: 0.155, alpha: 1).cgColor)
    ctx.fill(screenRect)

    // Translucent menu bar
    ctx.setFillColor(NSColor(white: 1.0, alpha: 0.06).cgColor)
    ctx.fill(CGRect(x: screenRect.minX, y: screenRect.maxY - 64, width: screenRect.width, height: 64))

    // Hardware Notch Cutout
    let notchW: CGFloat = 390
    let notchH: CGFloat = 78
    let notchX = 800 - notchW / 2
    let notchBottom = screenRect.maxY - notchH
    let notchPath = CGPath(roundedRect: CGRect(x: notchX, y: notchBottom, width: notchW, height: notchH + 22), cornerWidth: 24, cornerHeight: 24, transform: nil)
    ctx.setFillColor(NSColor(srgbRed: 0.015, green: 0.018, blue: 0.024, alpha: 1).cgColor)
    ctx.addPath(notchPath)
    ctx.fillPath()

    // Camera lens glint
    ctx.setFillColor(NSColor(srgbRed: 0.12, green: 0.20, blue: 0.36, alpha: 1).cgColor)
    ctx.fillEllipse(in: CGRect(x: 790, y: notchBottom + 28, width: 20, height: 20))
    ctx.setFillColor(NSColor(srgbRed: 0.55, green: 0.82, blue: 1.0, alpha: 0.72).cgColor)
    ctx.fillEllipse(in: CGRect(x: 794, y: notchBottom + 38, width: 5, height: 5))

    // Delicate glistening silk thread + Golden Amber spider on left
    ctx.setStrokeColor(NSColor(white: 0.98, alpha: 0.78).cgColor)
    ctx.setLineWidth(2.4)
    ctx.move(to: CGPoint(x: 682, y: notchBottom + 2))
    ctx.addQuadCurve(to: CGPoint(x: 668, y: 560), control: CGPoint(x: 686, y: 690))
    ctx.strokePath()

    // Stylized realistic spider silhouette at end of silk
    ctx.saveGState()
    ctx.translateBy(x: 668, y: 515)
    ctx.scaleBy(x: 4.8, y: 4.8)
    ctx.setLineCap(.round)
    ctx.setShadow(offset: CGSize(width: 8, height: -14), blur: 18, color: NSColor(white: 0, alpha: 0.45).cgColor)
    let legC = NSColor(srgbRed: 0.80, green: 0.52, blue: 0.16, alpha: 1).cgColor
    let legSpecs: [(CGFloat, CGFloat, CGFloat, CGFloat, CGFloat, CGFloat)] = [
        (3.4, -4.2, 10.2, -10.4, 8.2, -18.5),
        (3.6, -2.4, 13.0, -5.0, 17.5, -10.5),
        (3.6,  0.5, 13.2,  1.8, 17.0,   8.2),
        (3.2,  2.8, 10.5,  9.2,  8.8,  16.5)
    ]
    for (x1, y1, x2, y2, x3, y3) in legSpecs {
        for s in [-1.0 as CGFloat, 1.0 as CGFloat] {
            ctx.setStrokeColor(legC); ctx.setLineWidth(1.8)
            ctx.move(to: CGPoint(x: s * x1, y: y1)); ctx.addLine(to: CGPoint(x: s * x2, y: y2)); ctx.strokePath()
            ctx.setLineWidth(1.2)
            ctx.move(to: CGPoint(x: s * x2, y: y2)); ctx.addLine(to: CGPoint(x: s * x3, y: y3)); ctx.strokePath()
        }
    }
    ctx.setFillColor(NSColor(srgbRed: 0.88, green: 0.58, blue: 0.18, alpha: 1).cgColor)
    ctx.fillEllipse(in: CGRect(x: -5.8, y: 1.0, width: 11.6, height: 12.8))
    ctx.fillEllipse(in: CGRect(x: -4.6, y: -7.8, width: 9.2, height: 9.6))
    ctx.setFillColor(NSColor(white: 0.03, alpha: 1).cgColor)
    ctx.fillEllipse(in: CGRect(x: -3.0, y: -8.0, width: 2.6, height: 2.6))
    ctx.fillEllipse(in: CGRect(x:  0.4, y: -8.0, width: 2.6, height: 2.6))
    ctx.setFillColor(NSColor(white: 1, alpha: 0.95).cgColor)
    ctx.fillEllipse(in: CGRect(x: -2.4, y: -6.8, width: 0.9, height: 0.9))
    ctx.fillEllipse(in: CGRect(x:  1.0, y: -6.8, width: 0.9, height: 0.9))
    ctx.restoreGState()

    // Hovering micro-robot drone on the right side of the notch!
    ctx.saveGState()
    ctx.translateBy(x: 940, y: 560)
    ctx.rotate(by: -0.08)
    ctx.scaleBy(x: 4.2, y: 4.2)
    // Thruster glow
    if let pGrad = CGGradient(colorsSpace: cs, colors: [NSColor(srgbRed: 0.34, green: 0.90, blue: 1.0, alpha: 0.90).cgColor, NSColor.clear.cgColor] as CFArray, locations: [0, 1]) {
        ctx.drawRadialGradient(pGrad, startCenter: CGPoint(x: 0, y: -15), startRadius: 1, endCenter: CGPoint(x: 0, y: -22), endRadius: 16, options: [.drawsBeforeStartLocation])
    }
    ctx.setShadow(offset: CGSize(width: 6, height: -12), blur: 16, color: NSColor(white: 0, alpha: 0.45).cgColor)
    let pod = CGPath(roundedRect: CGRect(x: -13.5, y: -13.5, width: 27, height: 26.5), cornerWidth: 11.5, cornerHeight: 11.5, transform: nil)
    ctx.setFillColor(NSColor(srgbRed: 0.84, green: 0.87, blue: 0.91, alpha: 1).cgColor)
    ctx.addPath(pod); ctx.fillPath()
    let visor = CGPath(roundedRect: CGRect(x: -10.2, y: -4.8, width: 20.4, height: 11.4), cornerWidth: 5.4, cornerHeight: 5.4, transform: nil)
    ctx.setFillColor(NSColor(srgbRed: 0.05, green: 0.07, blue: 0.10, alpha: 1).cgColor)
    ctx.addPath(visor); ctx.fillPath()
    ctx.setFillColor(NSColor(srgbRed: 0.36, green: 0.90, blue: 1.0, alpha: 1).cgColor)
    ctx.fillEllipse(in: CGRect(x: -6.7, y: -1.8, width: 4.6, height: 5.4))
    ctx.fillEllipse(in: CGRect(x:  2.1, y: -1.8, width: 4.6, height: 5.4))
    ctx.restoreGState()

    ctx.restoreGState()

    ctx.addPath(screenPath)
    ctx.setStrokeColor(NSColor(white: 1.0, alpha: 0.14).cgColor)
    ctx.setLineWidth(2.0)
    ctx.strokePath()

    // Bottom caption strip with Obsidian Peek AppIcon
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(cgContext: ctx, flipped: false)

    let title = NSMutableAttributedString(string: "Bezel ", attributes: [
        .font: roundedFont(size: 62, weight: .bold),
        .foregroundColor: NSColor(srgbRed: 0.96, green: 0.97, blue: 0.99, alpha: 1),
        .kern: -1.5
    ])
    title.append(NSAttributedString(string: "Critter", attributes: [
        .font: roundedFont(size: 62, weight: .bold),
        .foregroundColor: NSColor(srgbRed: 0.96, green: 0.68, blue: 0.20, alpha: 1),
        .kern: -1.5
    ]))
    let sub = NSAttributedString(
        string: "Spider · Gecko · Bat · Moth · Frog · Hovering Robot · Deity",
        attributes: [
            .font: NSFont.systemFont(ofSize: 24, weight: .medium),
            .foregroundColor: NSColor(srgbRed: 0.64, green: 0.70, blue: 0.79, alpha: 1)
        ]
    )

    let iconSz: CGFloat = 148
    let gap: CGFloat = 24
    let lockW = iconSz + gap + max(title.size().width, sub.size().width)
    let sx = (size.width - lockW) / 2

    ctx.draw(iconCG, in: CGRect(x: sx, y: 84, width: iconSz, height: iconSz))
    title.draw(at: CGPoint(x: sx + iconSz + gap, y: 152))
    sub.draw(at: CGPoint(x: sx + iconSz + gap + 2, y: 112))

    NSGraphicsContext.restoreGraphicsState()
}

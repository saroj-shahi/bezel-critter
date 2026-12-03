import AppKit
import CoreGraphics
import Foundation

// Renders docs/screenshots/hero.png (1600x960) and 330 frames (11s @ 30fps, 1280x720)
// into /tmp/bc_frames/ using Bezel Critter's actual production renderers.

let rootDir = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
let shotsDir = rootDir.appendingPathComponent("docs/screenshots", isDirectory: true)
let framesDir = URL(fileURLWithPath: "/tmp/bc_frames", isDirectory: true)
let cs = CGColorSpaceCreateDeviceRGB()

func brandFont(size: CGFloat, bold: Bool = false) -> NSFont {
    let names = bold
        ? ["TomatoGrotesk-Bold", "AvenirNext-Bold", "SFProDisplay-Bold"]
        : ["TomatoGrotesk-Regular", "AvenirNext-Medium", "SFProText-Regular"]
    for n in names {
        if let f = NSFont(name: n, size: size) { return f }
    }
    return NSFont.systemFont(ofSize: size, weight: bold ? .bold : .regular)
}

func makeCtx(width: Int, height: Int) -> CGContext {
    let ctx = CGContext(
        data: nil,
        width: width,
        height: height,
        bitsPerComponent: 8,
        bytesPerRow: 0,
        space: cs,
        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
    )!
    ctx.setShouldAntialias(true)
    ctx.setAllowsAntialiasing(true)
    ctx.interpolationQuality = .high
    return ctx
}

func savePNG(_ ctx: CGContext, to url: URL) {
    let img = ctx.makeImage()!
    let data = NSBitmapImageRep(cgImage: img).representation(using: .png, properties: [:])!
    try! data.write(to: url)
}

/// Draws a lush, authentic macOS Sequoia twilight wallpaper + translucent menu bar + MacBook notch + dark code window.
func drawDesktopScene(
    in ctx: CGContext,
    size: CGSize,
    activeSpecies: CritterSpecies,
    showMenuDropdown: Bool
) -> (notchBottomY: CGFloat, notchCenterX: CGFloat) {
    let w = size.width
    let h = size.height

    // 1. Rich macOS twilight aurora wallpaper
    let wallGrad = CGGradient(colorsSpace: cs, colors: [
        NSColor(srgbRed: 0.06, green: 0.09, blue: 0.17, alpha: 1).cgColor,
        NSColor(srgbRed: 0.09, green: 0.16, blue: 0.25, alpha: 1).cgColor,
        NSColor(srgbRed: 0.14, green: 0.12, blue: 0.22, alpha: 1).cgColor,
        NSColor(srgbRed: 0.05, green: 0.06, blue: 0.10, alpha: 1).cgColor
    ] as CFArray, locations: [0.0, 0.38, 0.72, 1.0])!
    ctx.drawLinearGradient(wallGrad, start: CGPoint(x: 0, y: h), end: CGPoint(x: w, y: 0), options: [])

    // Soft atmospheric aurora ribbons
    let glows: [(CGPoint, CGFloat, NSColor)] = [
        (CGPoint(x: w * 0.24, y: h * 0.74), w * 0.34, NSColor(srgbRed: 0.16, green: 0.56, blue: 0.68, alpha: 0.28)),
        (CGPoint(x: w * 0.72, y: h * 0.68), w * 0.36, NSColor(srgbRed: 0.92, green: 0.54, blue: 0.18, alpha: 0.20)),
        (CGPoint(x: w * 0.50, y: h * 0.35), w * 0.40, NSColor(srgbRed: 0.38, green: 0.24, blue: 0.62, alpha: 0.22))
    ]
    for (pt, rad, col) in glows {
        let g = CGGradient(colorsSpace: cs, colors: [col.cgColor, NSColor.clear.cgColor] as CFArray, locations: [0, 1])!
        ctx.drawRadialGradient(g, startCenter: pt, startRadius: 10, endCenter: pt, endRadius: rad, options: [.drawsBeforeStartLocation])
    }

    // 2. Realistic dark-mode macOS code editor window sitting below the notch
    let winW = w * 0.66
    let winH = h * 0.62
    let winX = showMenuDropdown ? w * 0.07 : (w - winW) / 2
    let winY = h * 0.10
    let winRect = CGRect(x: winX, y: winY, width: winW, height: winH)
    let winPath = CGPath(roundedRect: winRect, cornerWidth: 16, cornerHeight: 16, transform: nil)

    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: 0, height: -20), blur: 48, color: NSColor(white: 0, alpha: 0.55).cgColor)
    ctx.setFillColor(NSColor(srgbRed: 0.09, green: 0.105, blue: 0.135, alpha: 0.94).cgColor)
    ctx.addPath(winPath)
    ctx.fillPath()
    ctx.restoreGState()

    // Window title bar
    ctx.saveGState()
    ctx.addPath(winPath)
    ctx.clip()
    ctx.setFillColor(NSColor(srgbRed: 0.125, green: 0.14, blue: 0.175, alpha: 0.98).cgColor)
    ctx.fill(CGRect(x: winRect.minX, y: winRect.maxY - 38, width: winRect.width, height: 38))
    ctx.setFillColor(NSColor(white: 1, alpha: 0.06).cgColor)
    ctx.fill(CGRect(x: winRect.minX, y: winRect.maxY - 39, width: winRect.width, height: 1))

    // Traffic light window controls
    let lights: [NSColor] = [
        NSColor(srgbRed: 1.0, green: 0.37, blue: 0.34, alpha: 1),
        NSColor(srgbRed: 1.0, green: 0.74, blue: 0.18, alpha: 1),
        NSColor(srgbRed: 0.15, green: 0.79, blue: 0.25, alpha: 1)
    ]
    for (i, c) in lights.enumerated() {
        ctx.setFillColor(c.cgColor)
        ctx.fillEllipse(in: CGRect(x: winRect.minX + 16 + CGFloat(i) * 20, y: winRect.maxY - 25, width: 12, height: 12))
    }

    // Subtle syntax-highlighted Swift code lines inside the window
    let codeLines: [(CGFloat, NSColor)] = [
        (0.28, NSColor(srgbRed: 0.96, green: 0.65, blue: 0.24, alpha: 0.55)),
        (0.46, NSColor(srgbRed: 0.42, green: 0.78, blue: 0.96, alpha: 0.40)),
        (0.38, NSColor(srgbRed: 0.74, green: 0.80, blue: 0.90, alpha: 0.25)),
        (0.54, NSColor(srgbRed: 0.42, green: 0.86, blue: 0.56, alpha: 0.38)),
        (0.30, NSColor(srgbRed: 0.74, green: 0.80, blue: 0.90, alpha: 0.22)),
        (0.60, NSColor(srgbRed: 0.96, green: 0.65, blue: 0.24, alpha: 0.35)),
        (0.42, NSColor(srgbRed: 0.42, green: 0.78, blue: 0.96, alpha: 0.32)),
        (0.50, NSColor(srgbRed: 0.74, green: 0.80, blue: 0.90, alpha: 0.22)),
        (0.35, NSColor(srgbRed: 0.42, green: 0.86, blue: 0.56, alpha: 0.30)),
        (0.48, NSColor(srgbRed: 0.74, green: 0.80, blue: 0.90, alpha: 0.20))
    ]
    for (i, line) in codeLines.enumerated() {
        let ly = winRect.maxY - 76 - CGFloat(i) * 34
        let indent: CGFloat = (i % 3 == 0) ? 32 : 58
        let barW = (winRect.width - 100) * line.0
        let bar = CGPath(roundedRect: CGRect(x: winRect.minX + indent, y: ly, width: barW, height: 10), cornerWidth: 5, cornerHeight: 5, transform: nil)
        ctx.setFillColor(line.1.cgColor)
        ctx.addPath(bar); ctx.fillPath()
    }

    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(cgContext: ctx, flipped: false)
    NSAttributedString(string: "CritterStateMachine.swift — BezelCritter", attributes: [
        .font: NSFont.systemFont(ofSize: 13, weight: .medium),
        .foregroundColor: NSColor(white: 0.75, alpha: 0.85)
    ]).draw(at: CGPoint(x: winRect.midX - 120, y: winRect.maxY - 27))
    NSGraphicsContext.restoreGraphicsState()
    ctx.restoreGState()

    ctx.addPath(winPath)
    ctx.setStrokeColor(NSColor(white: 1, alpha: 0.14).cgColor)
    ctx.setLineWidth(1.2)
    ctx.strokePath()

    // 3. Translucent macOS Menu Bar
    let menuBarH: CGFloat = 42
    ctx.setFillColor(NSColor(srgbRed: 0.08, green: 0.09, blue: 0.13, alpha: 0.62).cgColor)
    ctx.fill(CGRect(x: 0, y: h - menuBarH, width: w, height: menuBarH))
    ctx.setFillColor(NSColor(white: 1, alpha: 0.10).cgColor)
    ctx.fill(CGRect(x: 0, y: h - menuBarH, width: w, height: 1))

    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(cgContext: ctx, flipped: false)
    let menuAttrs: [NSAttributedString.Key: Any] = [
        .font: NSFont.systemFont(ofSize: 15, weight: .semibold),
        .foregroundColor: NSColor(white: 0.95, alpha: 0.92)
    ]
    let menuLight: [NSAttributedString.Key: Any] = [
        .font: NSFont.systemFont(ofSize: 15, weight: .regular),
        .foregroundColor: NSColor(white: 0.92, alpha: 0.82)
    ]
    NSAttributedString(string: "   Bezel Critter", attributes: menuAttrs).draw(at: CGPoint(x: 24, y: h - 30))
    NSAttributedString(string: "File    Edit    View    Window", attributes: menuLight).draw(at: CGPoint(x: 175, y: h - 30))
    NSAttributedString(string: "Thu  9:41 AM", attributes: menuAttrs).draw(at: CGPoint(x: w - 122, y: h - 30))
    NSGraphicsContext.restoreGraphicsState()

    // Tiny active menu bar icon on the right
    let mbIcon = PixelArt.makeMenuBarIcon(species: activeSpecies)
    if let mbCG = mbIcon.cgImage(forProposedRect: nil, context: nil, hints: nil) {
        ctx.saveGState()
        let iconRect = CGRect(x: w - 166, y: h - 31, width: 20, height: 20)
        ctx.clip(to: iconRect, mask: mbCG)
        ctx.setFillColor(NSColor(white: 0.96, alpha: 0.95).cgColor)
        ctx.fill(iconRect)
        ctx.restoreGState()
    }

    // 4. Optional Authentic macOS Status Bar Dropdown Menu + Cascading Critter Submenu (for hero.png!)
    if showMenuDropdown {
        let mW: CGFloat = 296
        let mH: CGFloat = 556
        let mX = w - mW - 36
        let mY = h - menuBarH - mH - 8
        let mRect = CGRect(x: mX, y: mY, width: mW, height: mH)
        let mPath = CGPath(roundedRect: mRect, cornerWidth: 14, cornerHeight: 14, transform: nil)

        ctx.saveGState()
        ctx.setShadow(offset: CGSize(width: 0, height: -14), blur: 34, color: NSColor(white: 0, alpha: 0.58).cgColor)
        ctx.setFillColor(NSColor(srgbRed: 0.125, green: 0.14, blue: 0.18, alpha: 0.96).cgColor)
        ctx.addPath(mPath); ctx.fillPath()
        ctx.restoreGState()

        ctx.addPath(mPath)
        ctx.setStrokeColor(NSColor(white: 1, alpha: 0.16).cgColor)
        ctx.setLineWidth(1.2)
        ctx.strokePath()

        let items: [(String, Bool, Bool)] = [
            ("Bezel Critter (Notch Spider)", false, false),
            ("---", false, false),
            ("Summon Critter Now", true, false),
            ("Hide in Notch", true, false),
            ("Snooze  ▸   15m · 1h · 3h", true, false),
            ("Pause in Notch", true, false),
            ("---", false, false),
            ("Critter  ▸   Notch Spider", true, true),
            ("Style  ▸   Golden Amber", true, false),
            ("Size  ▸   Normal (1.0×)", true, false),
            ("Drop Reach  ▸   Normal", true, false),
            ("---", false, false),
            ("Frequency  ▸   Relaxed (2–4 min)", true, false),
            ("Visit Duration  ▸   Normal (5–10s)", true, false),
            ("Shyness  ▸   Normal", true, false),
            ("Display  ▸   Notch Display (Auto)", true, false),
            ("---", false, false),
            ("✓  Launch at Login", true, false),
            ("✓  Auto-Hide in Full Screen", true, false),
            ("✓  Trackpad Haptic Boop", true, false),
            ("---", false, false),
            ("Boops: 14", false, false),
            ("About Bezel Critter", true, false),
            ("Check for Updates…", true, false),
            ("Buy Me a Coffee", true, false)
        ]

        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = NSGraphicsContext(cgContext: ctx, flipped: false)
        var cy = mRect.maxY - 24
        var critterRowY: CGFloat = cy
        for (label, enabled, highlight) in items {
            if label == "---" {
                ctx.setFillColor(NSColor(white: 1, alpha: 0.10).cgColor)
                ctx.fill(CGRect(x: mX + 12, y: cy + 5, width: mW - 24, height: 1))
                cy -= 10
                continue
            }
            if highlight {
                critterRowY = cy
                let hi = CGPath(roundedRect: CGRect(x: mX + 6, y: cy - 4, width: mW - 12, height: 22), cornerWidth: 6, cornerHeight: 6, transform: nil)
                ctx.setFillColor(NSColor(srgbRed: 0.96, green: 0.65, blue: 0.14, alpha: 0.28).cgColor)
                ctx.addPath(hi); ctx.fillPath()
            }
            NSAttributedString(string: label, attributes: [
                .font: NSFont.systemFont(ofSize: 13, weight: highlight ? .semibold : .regular),
                .foregroundColor: enabled ? NSColor(white: 0.96, alpha: 0.95) : NSColor(white: 0.62, alpha: 0.85)
            ]).draw(at: CGPoint(x: mX + 14, y: cy))
            cy -= 22.0
        }

        // Cascading Critter Submenu opening to the left of the highlighted "Critter" row!
        let subW: CGFloat = 205
        let subH: CGFloat = 226
        let subX = mX - subW - 6
        let subY = critterRowY - subH + 22
        let subRect = CGRect(x: subX, y: subY, width: subW, height: subH)
        let subPath = CGPath(roundedRect: subRect, cornerWidth: 12, cornerHeight: 12, transform: nil)

        ctx.saveGState()
        ctx.setShadow(offset: CGSize(width: 0, height: -12), blur: 28, color: NSColor(white: 0, alpha: 0.52).cgColor)
        ctx.setFillColor(NSColor(srgbRed: 0.135, green: 0.15, blue: 0.195, alpha: 0.97).cgColor)
        ctx.addPath(subPath); ctx.fillPath()
        ctx.restoreGState()

        ctx.addPath(subPath)
        ctx.setStrokeColor(NSColor(white: 1, alpha: 0.18).cgColor)
        ctx.setLineWidth(1.2)
        ctx.strokePath()

        let subItems: [(String, Bool)] = [
            ("✓  Notch Spider", true),
            ("     Notch Gecko", false),
            ("     Notch Bat", false),
            ("     Notch Moth", false),
            ("     Notch Frog", false),
            ("     Hovering Robot", false),
            ("     Notch Deity", false),
            ("---", false),
            ("✓  Randomize Each Visit", false)
        ]
        var sy = subRect.maxY - 24
        for (sLabel, sHi) in subItems {
            if sLabel == "---" {
                ctx.setFillColor(NSColor(white: 1, alpha: 0.10).cgColor)
                ctx.fill(CGRect(x: subX + 10, y: sy + 5, width: subW - 20, height: 1))
                sy -= 10
                continue
            }
            if sHi {
                let hi = CGPath(roundedRect: CGRect(x: subX + 6, y: sy - 4, width: subW - 12, height: 22), cornerWidth: 6, cornerHeight: 6, transform: nil)
                ctx.setFillColor(NSColor(srgbRed: 0.96, green: 0.65, blue: 0.14, alpha: 0.24).cgColor)
                ctx.addPath(hi); ctx.fillPath()
            }
            NSAttributedString(string: sLabel, attributes: [
                .font: NSFont.systemFont(ofSize: 13, weight: sHi ? .semibold : .regular),
                .foregroundColor: NSColor(white: 0.96, alpha: 0.95)
            ]).draw(at: CGPoint(x: subX + 12, y: sy))
            sy -= 22.5
        }
        NSGraphicsContext.restoreGraphicsState()
    }

    // 5. Space Black MacBook Pro Camera Notch Cutout
    let notchW: CGFloat = 240
    let notchH: CGFloat = 46
    let notchX = (w - notchW) / 2
    let notchBot = h - notchH
    let notchPath = CGPath(roundedRect: CGRect(x: notchX, y: notchBot, width: notchW, height: notchH + 18), cornerWidth: 15, cornerHeight: 15, transform: nil)
    ctx.setFillColor(NSColor(srgbRed: 0.015, green: 0.018, blue: 0.022, alpha: 1).cgColor)
    ctx.addPath(notchPath)
    ctx.fillPath()

    // Subtle FaceTime camera lens glint
    ctx.setFillColor(NSColor(srgbRed: 0.12, green: 0.22, blue: 0.38, alpha: 1).cgColor)
    ctx.fillEllipse(in: CGRect(x: w / 2 - 6, y: notchBot + 15, width: 12, height: 12))
    ctx.setFillColor(NSColor(srgbRed: 0.56, green: 0.82, blue: 1.0, alpha: 0.78).cgColor)
    ctx.fillEllipse(in: CGRect(x: w / 2 - 3.5, y: notchBot + 21, width: 3.5, height: 3.5))

    return (notchBot, w / 2)
}

func drawMacCursor(in ctx: CGContext, tip: CGPoint) {
    ctx.saveGState()
    ctx.translateBy(x: tip.x, y: tip.y)
    ctx.setShadow(offset: CGSize(width: 1, height: -2), blur: 4, color: NSColor(white: 0, alpha: 0.45).cgColor)

    let p = CGMutablePath()
    p.move(to: .zero)
    p.addLine(to: CGPoint(x: 0, y: -22))
    p.addLine(to: CGPoint(x: 5.5, y: -17))
    p.addLine(to: CGPoint(x: 9.5, y: -25))
    p.addLine(to: CGPoint(x: 12.8, y: -23.5))
    p.addLine(to: CGPoint(x: 9.0, y: -15.5))
    p.addLine(to: CGPoint(x: 16.0, y: -15.5))
    p.closeSubpath()

    ctx.setFillColor(NSColor(white: 0.06, alpha: 1).cgColor)
    ctx.addPath(p); ctx.fillPath()
    ctx.setStrokeColor(NSColor.white.cgColor)
    ctx.setLineWidth(1.6)
    ctx.addPath(p); ctx.strokePath()
    ctx.restoreGState()
}

func drawSilk(in ctx: CGContext, from start: CGPoint, to end: CGPoint, swayVel: CGFloat, time: TimeInterval) {
    let ctrl = CGPoint(x: (start.x + end.x) * 0.5 - swayVel * 2.5, y: (start.y + end.y) * 0.5)
    ctx.saveGState()
    ctx.setStrokeColor(NSColor(white: 0, alpha: 0.22).cgColor)
    ctx.setLineWidth(2.4)
    ctx.move(to: start); ctx.addQuadCurve(to: end, control: ctrl); ctx.strokePath()
    ctx.setStrokeColor(NSColor(white: 0.98, alpha: 0.80).cgColor)
    ctx.setLineWidth(1.15)
    ctx.move(to: start); ctx.addQuadCurve(to: end, control: ctrl); ctx.strokePath()
    let t = CGFloat((sin(time * 1.4) + 1) * 0.5)
    let inv = 1 - t
    let gx = inv * inv * start.x + 2 * inv * t * ctrl.x + t * t * end.x
    let gy = inv * inv * start.y + 2 * inv * t * ctrl.y + t * t * end.y
    ctx.setFillColor(NSColor(white: 1, alpha: 0.85).cgColor)
    ctx.fillEllipse(in: CGRect(x: gx - 1.5, y: gy - 1.5, width: 3.0, height: 3.0))
    ctx.restoreGState()
}

func drawCaptionPill(in ctx: CGContext, text: String, accent: NSColor, centerX: CGFloat, y: CGFloat) {
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(cgContext: ctx, flipped: false)
    let attr = NSAttributedString(string: text, attributes: [
        .font: brandFont(size: 18, bold: true),
        .foregroundColor: NSColor(white: 0.97, alpha: 1)
    ])
    let sz = attr.size()
    let pw = sz.width + 44
    let ph: CGFloat = 40
    let rect = CGRect(x: centerX - pw / 2, y: y, width: pw, height: ph)
    let p = CGPath(roundedRect: rect, cornerWidth: ph / 2, cornerHeight: ph / 2, transform: nil)

    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: 0, height: -6), blur: 18, color: NSColor(white: 0, alpha: 0.45).cgColor)
    ctx.setFillColor(NSColor(srgbRed: 0.08, green: 0.10, blue: 0.14, alpha: 0.88).cgColor)
    ctx.addPath(p); ctx.fillPath()
    ctx.restoreGState()

    ctx.addPath(p)
    ctx.setStrokeColor(accent.withAlphaComponent(0.55).cgColor)
    ctx.setLineWidth(1.5)
    ctx.strokePath()

    ctx.setFillColor(accent.cgColor)
    ctx.fillEllipse(in: CGRect(x: rect.minX + 16, y: rect.midY - 4.5, width: 9, height: 9))

    attr.draw(at: CGPoint(x: rect.minX + 33, y: rect.minY + 9))
    NSGraphicsContext.restoreGraphicsState()
}

func easeOutCubic(_ x: CGFloat) -> CGFloat {
    let t = min(1, max(0, x))
    return 1 - pow(1 - t, 3)
}
func easeInOutSine(_ x: CGFloat) -> CGFloat {
    let t = min(1, max(0, x))
    return -(cos(.pi * t) - 1) / 2
}

@main
struct RenderMedia {
    static func main() {
        try? FileManager.default.createDirectory(at: shotsDir, withIntermediateDirectories: true)
        try? FileManager.default.removeItem(at: framesDir)
        try? FileManager.default.createDirectory(at: framesDir, withIntermediateDirectories: true)

        // MARK: - 1. Render docs/screenshots/hero.png (1600x960)
        do {
    let size = CGSize(width: 1600, height: 960)
    let ctx = makeCtx(width: 1600, height: 960)
    let (notchBot, notchCX) = drawDesktopScene(in: ctx, size: size, activeSpecies: .spider, showMenuDropdown: true)

    // Clip critters cleanly below the hardware notch
    ctx.saveGState()
    ctx.clip(to: CGRect(x: 0, y: 0, width: size.width, height: notchBot + 2))

    // Hero Spider (Golden Amber) rappelling on silk to inspect the active code editor!
    let spiderCenter = CGPoint(x: notchCX - 46, y: notchBot - 190)
    drawSilk(in: ctx, from: CGPoint(x: notchCX - 36, y: notchBot + 6), to: CGPoint(x: spiderCenter.x + 2, y: spiderCenter.y + 30), swayVel: 0.6, time: 1.2)

    ctx.saveGState()
    ctx.translateBy(x: spiderCenter.x, y: spiderCenter.y)
    ctx.scaleBy(x: 2.35, y: 2.35)
    ctx.rotate(by: 0.08)
    RealisticSpiderRenderer.draw(in: ctx, pose: .init(
        style: .amber,
        animationTime: 1.2,
        gaitPhase: 0.4,
        lookDirection: CGVector(dx: 0.6, dy: -0.8),
        headYaw: 0.25,
        boopCurlAmount: 0,
        isClimbingUp: false,
        isStartled: false
    ))
    ctx.restoreGState()

    // Subtle glass boop ripple around spider + macOS cursor gently approaching
    ctx.setStrokeColor(NSColor(white: 1, alpha: 0.35).cgColor)
    ctx.setLineWidth(1.8)
    ctx.strokeEllipse(in: CGRect(x: spiderCenter.x - 42, y: spiderCenter.y - 42, width: 84, height: 84))
    drawMacCursor(in: ctx, tip: CGPoint(x: spiderCenter.x + 48, y: spiderCenter.y - 26))

    // Secondary peeking Emerald Gecko clinging down the right edge of the notch!
    let geckoCenter = CGPoint(x: notchCX + 72, y: notchBot - 74)
    ctx.saveGState()
    ctx.translateBy(x: geckoCenter.x, y: geckoCenter.y)
    ctx.scaleBy(x: 1.9, y: 1.9)
    ctx.rotate(by: -0.14)
    RealisticGeckoRenderer.draw(in: ctx, pose: .init(
        style: .emerald,
        animationTime: 2.1,
        gaitPhase: 1.2,
        lookDirection: CGVector(dx: -0.7, dy: -0.7),
        headYaw: -0.25,
        isBlinking: false,
        isBooped: false,
        boopCurlAmount: 0,
        isMoving: false,
        isRetreating: false
    ))
    ctx.restoreGState()

    ctx.restoreGState()

    // Frosted glass 7-Critter Roster Dock along the bottom-left showing all 7 creatures at a glance!
    let dockRect = CGRect(x: 112, y: 24, width: 1056, height: 116)
    let dockPath = CGPath(roundedRect: dockRect, cornerWidth: 22, cornerHeight: 22, transform: nil)
    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: 0, height: -10), blur: 28, color: NSColor(white: 0, alpha: 0.48).cgColor)
    ctx.setFillColor(NSColor(srgbRed: 0.10, green: 0.12, blue: 0.16, alpha: 0.88).cgColor)
    ctx.addPath(dockPath); ctx.fillPath()
    ctx.restoreGState()
    ctx.addPath(dockPath)
    ctx.setStrokeColor(NSColor(white: 1, alpha: 0.16).cgColor)
    ctx.setLineWidth(1.2)
    ctx.strokePath()

    let roster: [(CritterSpecies, String, CritterStyle)] = [
        (.spider, "Spider", .amber),
        (.gecko,  "Gecko",  .emerald),
        (.bat,    "Bat",    .natural),
        (.moth,   "Moth",   .ivory),
        (.frog,   "Frog",   .emerald),
        (.robot,  "Robot",  .bioluminescent),
        (.deity,  "Deity",  .natural)
    ]
    let slotW = dockRect.width / CGFloat(roster.count)
    for (idx, item) in roster.enumerated() {
        let cx = dockRect.minX + slotW * (CGFloat(idx) + 0.5)
        let cy = dockRect.minY + 68

        ctx.saveGState()
        ctx.translateBy(x: cx, y: cy)
        ctx.scaleBy(x: 1.45, y: 1.45)
        switch item.0 {
        case .spider:
            RealisticSpiderRenderer.draw(in: ctx, pose: .init(style: item.2, animationTime: 1.0, gaitPhase: 0, lookDirection: CGVector(dx: 0, dy: -1), headYaw: 0, boopCurlAmount: 0, isClimbingUp: false, isStartled: false))
        case .gecko:
            RealisticGeckoRenderer.draw(in: ctx, pose: .init(style: item.2, animationTime: 1.0, gaitPhase: 0.6, lookDirection: CGVector(dx: 0, dy: -1), headYaw: 0, isBlinking: false, isBooped: false, boopCurlAmount: 0, isMoving: false, isRetreating: false))
        case .bat:
            RealisticBatRenderer.draw(in: ctx, pose: .init(style: item.2, animationTime: 1.0, lookDirection: CGVector(dx: 0, dy: -1), headYaw: 0, cursorCuriosity: 0.75, isBlinking: false, isBooped: false, isStartled: false))
        case .moth:
            RealisticMothRenderer.draw(in: ctx, pose: .init(style: item.2, animationTime: 0.2, lookDirection: CGVector(dx: 0, dy: -1), headYaw: 0, bankAngle: 0, isBooped: false, isRetreating: false, isStartled: false))
        case .frog:
            RealisticFrogRenderer.draw(in: ctx, pose: .init(style: item.2, animationTime: 1.0, gaitPhase: 0, lookDirection: CGVector(dx: 0, dy: -1), headYaw: 0, isBlinking: false, isBooped: false, boopCurlAmount: 0, isMoving: false))
        case .robot:
            RealisticRobotRenderer.draw(in: ctx, pose: .init(style: item.2, animationTime: 1.0, lookDirection: CGVector(dx: 0, dy: -1), headYaw: 0, bankAngle: 0, isBlinking: false, isBooped: false, isRetreating: false, isStartled: false))
        case .deity:
            RealisticDeityRenderer.draw(in: ctx, pose: .init(style: item.2, animationTime: 1.0, lookDirection: CGVector(dx: 0, dy: -1), headYaw: 0, bankAngle: 0, isBlinking: false, isBooped: false, boopCurlAmount: 0))
        }
        ctx.restoreGState()

        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = NSGraphicsContext(cgContext: ctx, flipped: false)
        let lbl = NSAttributedString(string: item.1, attributes: [
            .font: brandFont(size: 13.5, bold: true),
            .foregroundColor: NSColor(white: 0.88, alpha: 0.92)
        ])
        let lsz = lbl.size()
        lbl.draw(at: CGPoint(x: cx - lsz.width / 2, y: dockRect.minY + 11))
        NSGraphicsContext.restoreGraphicsState()
    }

    savePNG(ctx, to: shotsDir.appendingPathComponent("hero.png"))
    print("Wrote docs/screenshots/hero.png")
}

if CommandLine.arguments.contains("--hero-only") {
    return
}

// MARK: - 2. Render 11-second 30fps Demo Walkthrough Frames (1280x720)
let fps = 30
let totalFrames = 330 // 11.0 seconds
let demoSize = CGSize(width: 1280, height: 720)

for frame in 0..<totalFrames {
    let t = Double(frame) / Double(fps)
    let ctx = makeCtx(width: Int(demoSize.width), height: Int(demoSize.height))

    // Determine active act:
    // Act 1 (0.0 ..< 4.2): Notch Spider (rappel -> inspect -> boop ripple -> fast swipe startle!)
    // Act 2 (4.2 ..< 6.8): Notch Gecko (crawl down -> inspect -> tongue blep boop -> dart up)
    // Act 3 (6.8 ..< 9.1): Hovering Robot (descend -> hover bank -> happy LED boop -> rocket up)
    // Act 4 (9.1 ..< 11.0): Notch Moth (flutter out -> orbit -> return to notch)
    let activeSpecies: CritterSpecies
    if t < 4.2 { activeSpecies = .spider }
    else if t < 6.8 { activeSpecies = .gecko }
    else if t < 9.1 { activeSpecies = .robot }
    else { activeSpecies = .moth }

    let (notchBot, notchCX) = drawDesktopScene(in: ctx, size: demoSize, activeSpecies: activeSpecies, showMenuDropdown: false)

    ctx.saveGState()
    ctx.clip(to: CGRect(x: 0, y: 0, width: demoSize.width, height: notchBot + 2))

    var cursorPos = CGPoint(x: notchCX + 180, y: notchBot - 220)
    var pillText = ""
    var pillAccent = NSColor(srgbRed: 0.96, green: 0.65, blue: 0.14, alpha: 1)

    if t < 4.2 {
        // ACT 1: SPIDER
        pillAccent = NSColor(srgbRed: 0.96, green: 0.65, blue: 0.14, alpha: 1)
        let local = t
        var depth: CGFloat = 0
        var sway: CGFloat = 0
        var swayVel: CGFloat = 0
        var isBooped = false
        var boopCurl: CGFloat = 0
        var isClimbing = false
        var isStartled = false
        var rippleProgress: CGFloat? = nil

        if local < 1.2 {
            // Rappel down with brief mid-pause
            let p = CGFloat(local / 1.2)
            depth = 185 * easeOutCubic(p)
            sway = sin(CGFloat(local) * 2.4) * 0.04
            cursorPos = CGPoint(x: notchCX + 160, y: notchBot - 210)
            pillText = "Notch Spider · Rappelling on silk"
        } else if local < 2.2 {
            // Cursor glides gently onto spider
            let p = CGFloat((local - 1.2) / 1.0)
            depth = 185 + sin(CGFloat(local) * 8) * 3 * (1 - p)
            sway = sin(CGFloat(local) * 2.0) * 0.05
            cursorPos = CGPoint(
                x: notchCX + 160 * (1 - easeInOutSine(p)),
                y: (notchBot - 210) + 25 * easeInOutSine(p)
            )
            pillText = "Notch Spider · Watching cursor"
        } else if local < 3.1 {
            // Booped! Elastic silk bounce + glass ripple + haptic feedback
            let bt = CGFloat(local - 2.2)
            isBooped = bt < 0.75
            boopCurl = max(0, 1 - bt * 1.4)
            depth = 185 + sin(bt * 16) * 14 * exp(-bt * 4.5)
            sway = sin(bt * 7.5) * 0.18 * exp(-bt * 2.2)
            swayVel = cos(bt * 7.5) * 1.2 * exp(-bt * 2.2)
            cursorPos = CGPoint(x: notchCX + 10, y: notchBot - 185)
            if bt < 0.55 { rippleProgress = bt / 0.55 }
            pillText = "Boop! · Trackpad Haptic Tap"
        } else {
            // Fast swipe across -> startled scuttle back into notch!
            let st = CGFloat(local - 3.1)
            cursorPos = CGPoint(x: notchCX - 140 + min(1, st / 0.25) * 320, y: notchBot - 180)
            isClimbing = true
            isStartled = true
            let retreatP = max(0, min(1, (st - 0.07) / 0.62))
            depth = 185 * (1 - retreatP * retreatP)
            sway = 0.08 * (1 - retreatP)
            pillText = "Fast Swipe · Startled back into notch!"
        }

        if depth > 1 {
            let origin = CGPoint(x: notchCX, y: notchBot + 6)
            let center = CGPoint(x: origin.x + sin(sway) * depth, y: notchBot - cos(sway) * depth + 12)
            drawSilk(in: ctx, from: origin, to: CGPoint(x: center.x - sin(sway * 0.65) * 24, y: center.y + cos(sway * 0.65) * 24), swayVel: swayVel, time: t)

            if let rp = rippleProgress {
                let rr = 18 + rp * 44
                ctx.setStrokeColor(NSColor(white: 1, alpha: (1 - rp) * (1 - rp) * 0.55).cgColor)
                ctx.setLineWidth(2.2)
                ctx.strokeEllipse(in: CGRect(x: center.x - rr, y: center.y - rr, width: rr * 2, height: rr * 2))
            }

            let dx = cursorPos.x - center.x, dy = cursorPos.y - center.y
            let len = max(1, hypot(dx, dy))
            ctx.saveGState()
            ctx.translateBy(x: center.x, y: center.y)
            ctx.scaleBy(x: 2.0, y: 2.0)
            ctx.rotate(by: sway * 0.65)
            RealisticSpiderRenderer.draw(in: ctx, pose: .init(
                style: .amber,
                animationTime: t,
                gaitPhase: CGFloat(t) * (isStartled ? 24 : 7),
                lookDirection: CGVector(dx: dx / len, dy: dy / len),
                headYaw: min(max(atan2(dx, -dy) * 0.4, -0.4), 0.4),
                boopCurlAmount: boopCurl,
                isClimbingUp: isClimbing,
                isStartled: isStartled
            ))
            ctx.restoreGState()
        }
    } else if t < 6.8 {
        // ACT 2: EMERALD GECKO
        pillAccent = NSColor(srgbRed: 0.26, green: 0.77, blue: 0.44, alpha: 1)
        let local = t - 4.2
        var depth: CGFloat = 0
        var isMoving = false
        var isBooped = false
        var boopCurl: CGFloat = 0
        var rippleProgress: CGFloat? = nil

        if local < 0.9 {
            depth = 150 * easeOutCubic(CGFloat(local / 0.9))
            isMoving = true
            cursorPos = CGPoint(x: notchCX - 120, y: notchBot - 180)
            pillText = "Notch Gecko · Clinging to glass"
        } else if local < 1.9 {
            let bt = CGFloat(local - 0.9)
            depth = 150
            isBooped = bt > 0.25 && bt < 0.95
            boopCurl = isBooped ? max(0, 1 - (bt - 0.25) * 1.4) : 0
            if bt > 0.25 && bt < 0.75 { rippleProgress = (bt - 0.25) / 0.5 }
            cursorPos = CGPoint(x: notchCX - 120 * max(0, 1 - bt * 3.5), y: notchBot - 150)
            pillText = isBooped ? "Notch Gecko · Tongue blep boop!" : "Notch Gecko · Emerald Jade"
        } else {
            let rt = CGFloat((local - 1.9) / 0.65)
            depth = max(0, 150 * (1 - rt * rt))
            isMoving = true
            cursorPos = CGPoint(x: notchCX + 140, y: notchBot - 150)
            pillText = "Notch Gecko · Darting back up"
        }

        if depth > 1 {
            let center = CGPoint(x: notchCX + 10, y: notchBot - depth + 16)
            if let rp = rippleProgress {
                let rr = 18 + rp * 44
                ctx.setStrokeColor(NSColor(white: 1, alpha: (1 - rp) * (1 - rp) * 0.55).cgColor)
                ctx.setLineWidth(2.2)
                ctx.strokeEllipse(in: CGRect(x: center.x - rr, y: center.y - rr, width: rr * 2, height: rr * 2))
            }
            let dx = cursorPos.x - center.x, dy = cursorPos.y - center.y
            let len = max(1, hypot(dx, dy))
            ctx.saveGState()
            ctx.translateBy(x: center.x, y: center.y)
            ctx.scaleBy(x: 2.0, y: 2.0)
            RealisticGeckoRenderer.draw(in: ctx, pose: .init(
                style: .emerald,
                animationTime: t,
                gaitPhase: CGFloat(t) * 10,
                lookDirection: CGVector(dx: dx / len, dy: dy / len),
                headYaw: min(max(atan2(dx, -dy) * 0.4, -0.4), 0.4),
                isBlinking: local > 1.0 && local < 1.15,
                isBooped: isBooped,
                boopCurlAmount: boopCurl,
                isMoving: isMoving,
                isRetreating: local >= 1.9
            ))
            ctx.restoreGState()
        }
    } else if t < 9.1 {
        // ACT 3: HOVERING ROBOT (Bioluminescent)
        pillAccent = NSColor(srgbRed: 0.27, green: 0.96, blue: 1.0, alpha: 1)
        let local = t - 6.8
        var depth: CGFloat = 0
        var latX: CGFloat = 0
        var bank: CGFloat = 0
        var isBooped = false
        var isRetreat = false

        if local < 0.7 {
            depth = 155 * easeOutCubic(CGFloat(local / 0.7))
            cursorPos = CGPoint(x: notchCX + 150, y: notchBot - 165)
            pillText = "Hovering Robot · Bioluminescent"
        } else if local < 1.75 {
            let ht = CGFloat(local - 0.7)
            depth = 155 + sin(ht * 3.5) * 6
            latX = sin(ht * 2.4) * 46
            bank = cos(ht * 2.4) * 0.16
            isBooped = ht > 0.45 && ht < 1.0
            cursorPos = CGPoint(x: notchCX + latX + 18, y: notchBot - 155)
            pillText = isBooped ? "Hovering Robot · Happy LED boop!" : "Hovering Robot · Zero-G hover"
        } else {
            let rt = CGFloat((local - 1.75) / 0.50)
            depth = max(0, 155 * (1 - rt * rt))
            latX = 20 * (1 - rt)
            isRetreat = true
            pillText = "Hovering Robot · Thruster return"
        }

        if depth > 1 {
            let center = CGPoint(x: notchCX + latX, y: notchBot - depth + 12)
            let dx = cursorPos.x - center.x, dy = cursorPos.y - center.y
            let len = max(1, hypot(dx, dy))
            ctx.saveGState()
            ctx.translateBy(x: center.x, y: center.y)
            ctx.scaleBy(x: 2.0, y: 2.0)
            RealisticRobotRenderer.draw(in: ctx, pose: .init(
                style: .bioluminescent,
                animationTime: t,
                lookDirection: CGVector(dx: dx / len, dy: dy / len),
                headYaw: min(max(atan2(dx, -dy) * 0.35, -0.35), 0.35),
                bankAngle: bank,
                isBlinking: false,
                isBooped: isBooped,
                isRetreating: isRetreat,
                isStartled: isRetreat
            ))
            ctx.restoreGState()
        }
    } else {
        // ACT 4: NOTCH MOTH (Ivory Pearl)
        pillAccent = NSColor(srgbRed: 0.96, green: 0.94, blue: 0.90, alpha: 1)
        let local = t - 9.1
        var depth: CGFloat = 0
        var latX: CGFloat = 0
        var bank: CGFloat = 0
        if local < 0.65 {
            depth = 140 * easeOutCubic(CGFloat(local / 0.65))
            latX = -25 * easeOutCubic(CGFloat(local / 0.65))
            bank = -0.14
            pillText = "Notch Moth · Drawn to screen light"
        } else if local < 1.35 {
            let mt = CGFloat(local - 0.65)
            depth = 140 + sin(mt * 5.0) * 8
            latX = -25 + sin(mt * 3.6) * 42
            bank = cos(mt * 3.6) * 0.18
            pillText = "Notch Moth · Ivory Pearl (Dark BG)"
        } else {
            let rt = CGFloat((local - 1.35) / 0.50)
            depth = max(0, 140 * (1 - rt * rt))
            latX = 12 * (1 - rt)
            pillText = "7 Critters · 5 Styles · Snooze & Focus"
        }
        cursorPos = CGPoint(x: notchCX + latX + 55, y: notchBot - 170)

        if depth > 1 {
            let center = CGPoint(x: notchCX + latX, y: notchBot - depth + 12)
            let dx = cursorPos.x - center.x, dy = cursorPos.y - center.y
            let len = max(1, hypot(dx, dy))
            ctx.saveGState()
            ctx.translateBy(x: center.x, y: center.y)
            ctx.scaleBy(x: 2.0, y: 2.0)
            RealisticMothRenderer.draw(in: ctx, pose: .init(
                style: .ivory,
                animationTime: t,
                lookDirection: CGVector(dx: dx / len, dy: dy / len),
                headYaw: min(max(atan2(dx, -dy) * 0.35, -0.35), 0.35),
                bankAngle: bank,
                isBooped: false,
                isRetreating: local >= 1.35,
                isStartled: false
            ))
            ctx.restoreGState()
        }
    }

    drawMacCursor(in: ctx, tip: cursorPos)
    ctx.restoreGState()

    drawCaptionPill(in: ctx, text: pillText, accent: pillAccent, centerX: demoSize.width / 2, y: 30)

    let frameURL = framesDir.appendingPathComponent(String(format: "frame_%04d.png", frame))
    savePNG(ctx, to: frameURL)
}

        print("Rendered \(totalFrames) demo frames to \(framesDir.path)")
    }
}

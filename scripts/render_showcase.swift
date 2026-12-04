import AppKit
import CoreGraphics
import Foundation

// Run from the repo root:
//   swiftc -O -parse-as-library -o /tmp/render_showcase scripts/render_showcase.swift \
//     Sources/BezelCritter/Rendering/*.swift Sources/BezelCritter/Models/CritterSettings.swift
//   /tmp/render_showcase hero docs/screenshots/hero.png
//   /tmp/render_showcase app docs/screenshots/portfolio-16x9.png
//   /tmp/render_showcase <cast|flow|styles> docs/case-study/<name>.png
//   hero: 2560x1440 project hero (brand lockup + notch close-up)
//   app:  3840x2160 interface-only close-up (notch, critters, settings menu)

let cs = CGColorSpaceCreateDeviceRGB()

func rgb(_ hex: UInt32, _ a: CGFloat = 1) -> NSColor {
    NSColor(srgbRed: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255, blue: CGFloat(hex & 0xFF) / 255, alpha: a)
}
let amberC = rgb(0xF5A623), jade = rgb(0x42C46F), cyan = rgb(0x44FAFF), ivory = rgb(0xF4EFE6)
let crisp = rgb(0xF5F7FA), silver = rgb(0x94A3B8), spaceBlack = rgb(0x0E1014)

enum BrandWeight { case black, bold, regular, light }
func brand(_ size: CGFloat, _ w: BrandWeight) -> NSFont {
    let names: [String]
    switch w {
    case .black: names = ["TomatoGrotesk-Black", "AvenirNext-Heavy"]
    case .bold: names = ["TomatoGrotesk-Bold", "AvenirNext-Bold"]
    case .regular: names = ["TomatoGrotesk-Regular", "AvenirNext-Medium"]
    case .light: names = ["TomatoGrotesk-Light", "AvenirNext-Regular"]
    }
    for n in names { if let f = NSFont(name: n, size: size) { return f } }
    return NSFont.systemFont(ofSize: size, weight: .bold)
}

@discardableResult
func draw(_ ctx: CGContext, _ s: String, _ p: CGPoint, font: NSFont, color: NSColor, kern: CGFloat = 0, align: Int = 0) -> CGSize {
    let attr = NSAttributedString(string: s, attributes: [.font: font, .foregroundColor: color, .kern: kern])
    let sz = attr.size()
    var pt = p
    if align == 1 { pt.x -= sz.width / 2 }
    if align == 2 { pt.x -= sz.width }
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(cgContext: ctx, flipped: false)
    attr.draw(at: pt)
    NSGraphicsContext.restoreGraphicsState()
    return sz
}
func ui(_ size: CGFloat, _ w: NSFont.Weight = .regular) -> NSFont { NSFont.systemFont(ofSize: size, weight: w) }
func textWidth(_ s: String, _ f: NSFont, kern: CGFloat = 0) -> CGFloat {
    NSAttributedString(string: s, attributes: [.font: f, .kern: kern]).size().width
}

func symbol(_ ctx: CGContext, _ name: String, _ rect: CGRect, _ color: NSColor) {
    guard let img = NSImage(systemSymbolName: name, accessibilityDescription: nil)?
        .withSymbolConfiguration(.init(pointSize: rect.height, weight: .medium)) else { return }
    let tinted = NSImage(size: img.size, flipped: false) { r in
        img.draw(in: r); color.set(); r.fill(using: .sourceAtop); return true
    }
    let k = min(rect.width / img.size.width, rect.height / img.size.height)
    let r = CGRect(x: rect.midX - img.size.width * k / 2, y: rect.midY - img.size.height * k / 2, width: img.size.width * k, height: img.size.height * k)
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(cgContext: ctx, flipped: false)
    tinted.draw(in: r)
    NSGraphicsContext.restoreGraphicsState()
}

func radial(_ ctx: CGContext, _ c: CGPoint, _ r: CGFloat, _ col: NSColor) {
    let g = CGGradient(colorsSpace: cs, colors: [col.cgColor, col.withAlphaComponent(0).cgColor] as CFArray, locations: [0, 1])!
    ctx.drawRadialGradient(g, startCenter: c, startRadius: 0, endCenter: c, endRadius: r, options: [])
}

func rounded(_ r: CGRect, _ rad: CGFloat) -> CGPath { CGPath(roundedRect: r, cornerWidth: rad, cornerHeight: rad, transform: nil) }

func cursor(_ ctx: CGContext, tip: CGPoint, scale: CGFloat) {
    ctx.saveGState()
    ctx.translateBy(x: tip.x, y: tip.y); ctx.scaleBy(x: scale, y: scale)
    ctx.setShadow(offset: CGSize(width: 1, height: -2), blur: 5, color: NSColor(white: 0, alpha: 0.55).cgColor)
    let p = CGMutablePath()
    p.move(to: .zero)
    p.addLine(to: CGPoint(x: 0, y: -22)); p.addLine(to: CGPoint(x: 5.5, y: -17))
    p.addLine(to: CGPoint(x: 9.5, y: -25)); p.addLine(to: CGPoint(x: 12.8, y: -23.5))
    p.addLine(to: CGPoint(x: 9.0, y: -15.5)); p.addLine(to: CGPoint(x: 16.0, y: -15.5))
    p.closeSubpath()
    ctx.setFillColor(NSColor(white: 0.05, alpha: 1).cgColor); ctx.addPath(p); ctx.fillPath()
    ctx.setStrokeColor(NSColor.white.cgColor); ctx.setLineWidth(1.5); ctx.addPath(p); ctx.strokePath()
    ctx.restoreGState()
}

func glint(_ ctx: CGContext, _ pt: CGPoint, arm: CGFloat, alpha: CGFloat) {
    ctx.saveGState()
    ctx.translateBy(x: pt.x, y: pt.y)
    radial(ctx, .zero, arm * 1.6, NSColor(srgbRed: 1, green: 0.8, blue: 0.4, alpha: alpha * 0.35))
    ctx.setStrokeColor(NSColor(srgbRed: 1, green: 0.86, blue: 0.5, alpha: alpha).cgColor)
    ctx.setLineWidth(1.4); ctx.setLineCap(.round)
    // 4-point star with tapered arms
    let p = CGMutablePath()
    let t = arm * 0.16
    p.move(to: CGPoint(x: 0, y: arm))
    p.addQuadCurve(to: CGPoint(x: arm, y: 0), control: CGPoint(x: t, y: t))
    p.addQuadCurve(to: CGPoint(x: 0, y: -arm), control: CGPoint(x: t, y: -t))
    p.addQuadCurve(to: CGPoint(x: -arm, y: 0), control: CGPoint(x: -t, y: -t))
    p.addQuadCurve(to: CGPoint(x: 0, y: arm), control: CGPoint(x: -t, y: t))
    ctx.setFillColor(NSColor(srgbRed: 1, green: 0.9, blue: 0.62, alpha: alpha).cgColor)
    ctx.addPath(p); ctx.fillPath()
    ctx.restoreGState()
}

func critter(_ ctx: CGContext, _ sp: CritterSpecies, _ st: CritterStyle, look: CGVector = CGVector(dx: 0, dy: -1), yaw: CGFloat = 0, t: Double = 1.2, curl: CGFloat = 0, bank: CGFloat = 0, moving: Bool = false, gait: Double = 0) {
    switch sp {
    case .spider: RealisticSpiderRenderer.draw(in: ctx, pose: .init(style: st, animationTime: t, gaitPhase: gait, lookDirection: look, headYaw: yaw, boopCurlAmount: curl, isClimbingUp: false, isStartled: false))
    case .gecko: RealisticGeckoRenderer.draw(in: ctx, pose: .init(style: st, animationTime: t, gaitPhase: gait, lookDirection: look, headYaw: yaw, isBlinking: false, isBooped: false, boopCurlAmount: curl, isMoving: moving, isRetreating: false))
    case .bat: RealisticBatRenderer.draw(in: ctx, pose: .init(style: st, animationTime: t, lookDirection: look, headYaw: yaw, cursorCuriosity: 0.7, isBlinking: false, isBooped: false, isStartled: false))
    case .moth: RealisticMothRenderer.draw(in: ctx, pose: .init(style: st, animationTime: t, lookDirection: look, headYaw: yaw, bankAngle: bank, isBooped: false, isRetreating: false, isStartled: false))
    case .frog: RealisticFrogRenderer.draw(in: ctx, pose: .init(style: st, animationTime: t, gaitPhase: gait, lookDirection: look, headYaw: yaw, isBlinking: false, isBooped: false, boopCurlAmount: curl, isMoving: moving))
    case .robot: RealisticRobotRenderer.draw(in: ctx, pose: .init(style: st, animationTime: t, lookDirection: look, headYaw: yaw, bankAngle: bank, isBlinking: false, isBooped: false, isRetreating: false, isStartled: false))
    case .deity: RealisticDeityRenderer.draw(in: ctx, pose: .init(style: st, animationTime: t, lookDirection: look, headYaw: yaw, bankAngle: bank, isBlinking: false, isBooped: false, boopCurlAmount: curl))
    }
}

// MARK: - Shared screen scene (wallpaper, menu bar, notch, critters)

struct Scene {
    var rect: CGRect          // screen rect
    var menuBarH: CGFloat
    var notchW: CGFloat
    var critterScale: CGFloat
    var showStatusItems: Bool
    var spiderDrop: CGFloat
    var menuItems: [String] = ["File", "Edit", "View", "Go", "Window", "Help"]
    var batOnLeft = false
    var mothPos: CGPoint? = nil
}

func wallpaper(_ ctx: CGContext, _ r: CGRect) {
    let g = CGGradient(colorsSpace: cs, colors: [
        NSColor(srgbRed: 0.05, green: 0.09, blue: 0.18, alpha: 1).cgColor,
        NSColor(srgbRed: 0.07, green: 0.14, blue: 0.25, alpha: 1).cgColor,
        NSColor(srgbRed: 0.13, green: 0.10, blue: 0.22, alpha: 1).cgColor,
        NSColor(srgbRed: 0.04, green: 0.05, blue: 0.09, alpha: 1).cgColor
    ] as CFArray, locations: [0, 0.38, 0.72, 1])!
    ctx.drawLinearGradient(g, start: CGPoint(x: r.minX, y: r.maxY), end: CGPoint(x: r.maxX, y: r.minY), options: [])

    // Flowing light ribbons sweeping up from the lower left
    let bands: [(CGFloat, CGFloat, NSColor, NSColor)] = [
        (0.05, 0.22, rgb(0x1E6E9E, 0.55), rgb(0x3B2A78, 0.0)),
        (0.16, 0.16, rgb(0x6A3FA8, 0.45), rgb(0xF5A623, 0.0)),
        (0.30, 0.12, rgb(0xE0567A, 0.24), rgb(0xF5A623, 0.0)),
        (0.40, 0.08, rgb(0x44FAFF, 0.16), rgb(0x44FAFF, 0.0))
    ]
    for (off, thick, c0, c1) in bands {
        let w = r.width, h = r.height
        let p = CGMutablePath()
        let y0 = r.minY + h * (off - 0.10)
        p.move(to: CGPoint(x: r.minX - 40, y: y0))
        p.addCurve(to: CGPoint(x: r.maxX + 40, y: r.minY + h * (off + 0.42)),
                   control1: CGPoint(x: r.minX + w * 0.35, y: y0 + h * 0.02),
                   control2: CGPoint(x: r.minX + w * 0.55, y: r.minY + h * (off + 0.48)))
        p.addLine(to: CGPoint(x: r.maxX + 40, y: r.minY + h * (off + 0.42 - thick)))
        p.addCurve(to: CGPoint(x: r.minX - 40, y: y0 - h * thick),
                   control1: CGPoint(x: r.minX + w * 0.58, y: r.minY + h * (off + 0.40 - thick * 1.4)),
                   control2: CGPoint(x: r.minX + w * 0.30, y: y0 - h * thick * 0.6))
        p.closeSubpath()
        ctx.saveGState()
        ctx.addPath(p); ctx.clip()
        let bg = CGGradient(colorsSpace: cs, colors: [c0.cgColor, c0.withAlphaComponent(c0.alphaComponent * 0.6).cgColor, c1.cgColor] as CFArray, locations: [0, 0.5, 1])!
        ctx.drawLinearGradient(bg, start: CGPoint(x: r.minX, y: r.minY), end: CGPoint(x: r.maxX, y: r.maxY), options: [])
        ctx.restoreGState()
    }
    radial(ctx, CGPoint(x: r.minX + r.width * 0.2, y: r.minY + r.height * 0.75), r.width * 0.45, rgb(0x2A8FBF, 0.18))
    radial(ctx, CGPoint(x: r.midX, y: r.maxY), r.width * 0.35, rgb(0xF5A623, 0.07))
    let vig = CGGradient(colorsSpace: cs, colors: [NSColor.clear.cgColor, NSColor(white: 0, alpha: 0.40).cgColor] as CFArray, locations: [0.5, 1])!
    let c = CGPoint(x: r.midX, y: r.midY + r.height * 0.15)
    ctx.drawRadialGradient(vig, startCenter: c, startRadius: 0, endCenter: c, endRadius: r.width * 0.75, options: [.drawsAfterEndLocation])
}

/// Draws menu bar + notch. Returns (notch bottom y, status item rect).
func menuBarAndNotch(_ ctx: CGContext, _ s: Scene) -> (CGFloat, CGRect) {
    let r = s.rect, mb = s.menuBarH
    ctx.setFillColor(NSColor(srgbRed: 0.05, green: 0.06, blue: 0.09, alpha: 0.55).cgColor)
    ctx.fill(CGRect(x: r.minX, y: r.maxY - mb, width: r.width, height: mb))
    ctx.setFillColor(NSColor(white: 1, alpha: 0.07).cgColor)
    ctx.fill(CGRect(x: r.minX, y: r.maxY - mb, width: r.width, height: 0.8))
    let fs = mb * 0.40
    let ty = r.maxY - mb / 2 - fs * 0.62
    let white = NSColor(white: 0.97, alpha: 0.95)
    symbol(ctx, "apple.logo", CGRect(x: r.minX + fs * 1.4, y: r.maxY - mb / 2 - fs * 0.55, width: fs * 1.1, height: fs * 1.15), white)
    var x = r.minX + fs * 3.6
    x += draw(ctx, "Finder", CGPoint(x: x, y: ty), font: ui(fs, .bold), color: white).width + fs * 1.55
    for l in s.menuItems {
        x += draw(ctx, l, CGPoint(x: x, y: ty), font: ui(fs), color: NSColor(white: 0.93, alpha: 0.88)).width + fs * 1.55
    }
    var item = CGRect.zero
    if s.showStatusItems {
        let tw = draw(ctx, "Fri Dec 4   9:41 AM", CGPoint(x: r.maxX - fs * 1.4, y: ty), font: ui(fs, .medium), color: white, align: 2).width
        var sx = r.maxX - fs * 1.4 - tw - fs * 1.4
        for (name, w) in [("switch.2", 1.2), ("magnifyingglass", 1.1), ("wifi", 1.3), ("battery.75percent", 2.0)] as [(String, CGFloat)] {
            symbol(ctx, name, CGRect(x: sx - fs * w, y: r.maxY - mb / 2 - fs * 0.5, width: fs * w, height: fs), white)
            sx -= fs * w + fs * 1.15
        }
        item = CGRect(x: sx - fs * 2.3, y: r.maxY - mb + mb * 0.14, width: fs * 2.5, height: mb * 0.72)
        ctx.setFillColor(NSColor(white: 1, alpha: 0.20).cgColor)
        ctx.addPath(rounded(item, mb * 0.18)); ctx.fillPath()
        if let cg = PixelArt.makeMenuBarIcon(species: .spider).cgImage(forProposedRect: nil, context: nil, hints: nil) {
            ctx.saveGState()
            let ir = CGRect(x: item.midX - fs * 0.65, y: item.midY - fs * 0.65, width: fs * 1.3, height: fs * 1.3)
            ctx.clip(to: ir, mask: cg); ctx.setFillColor(white.cgColor); ctx.fill(ir)
            ctx.restoreGState()
        }
    }

    // Notch, fused to the top edge
    let nW = s.notchW, nH = mb
    let nX = r.midX - nW / 2, nB = r.maxY - nH, top = r.maxY
    let ear = nH * 0.2, br = nH * 0.36
    let np = CGMutablePath()
    np.move(to: CGPoint(x: nX - ear, y: top))
    np.addQuadCurve(to: CGPoint(x: nX, y: top - ear), control: CGPoint(x: nX, y: top))
    np.addLine(to: CGPoint(x: nX, y: nB + br))
    np.addCurve(to: CGPoint(x: nX + br, y: nB), control1: CGPoint(x: nX, y: nB + br * 0.3), control2: CGPoint(x: nX + br * 0.3, y: nB))
    np.addLine(to: CGPoint(x: nX + nW - br, y: nB))
    np.addCurve(to: CGPoint(x: nX + nW, y: nB + br), control1: CGPoint(x: nX + nW - br * 0.3, y: nB), control2: CGPoint(x: nX + nW, y: nB + br * 0.3))
    np.addLine(to: CGPoint(x: nX + nW, y: top - ear))
    np.addQuadCurve(to: CGPoint(x: nX + nW + ear, y: top), control: CGPoint(x: nX + nW, y: top))
    np.closeSubpath()
    ctx.setFillColor(NSColor(srgbRed: 0.006, green: 0.007, blue: 0.01, alpha: 1).cgColor)
    ctx.addPath(np); ctx.fillPath()
    let lens = nH * 0.26
    ctx.setFillColor(NSColor(srgbRed: 0.07, green: 0.13, blue: 0.24, alpha: 1).cgColor)
    ctx.fillEllipse(in: CGRect(x: r.midX - lens / 2, y: nB + nH * 0.5 - lens / 2, width: lens, height: lens))
    ctx.setFillColor(NSColor(srgbRed: 0.56, green: 0.84, blue: 1, alpha: 0.7).cgColor)
    ctx.fillEllipse(in: CGRect(x: r.midX - lens * 0.3, y: nB + nH * 0.5 + lens * 0.02, width: lens * 0.28, height: lens * 0.28))
    return (nB, item)
}

func critters(_ ctx: CGContext, _ s: Scene, notchBottom nB: CGFloat, withMoth: Bool) {
    let r = s.rect, k = s.critterScale, cx = r.midX
    ctx.saveGState()
    ctx.clip(to: CGRect(x: r.minX, y: r.minY, width: r.width, height: nB - r.minY + 0.5))

    // Spider on silk with double-boop ripple and glints
    let silkTop = CGPoint(x: cx - s.notchW * 0.12, y: nB + 2)
    let sp = CGPoint(x: cx - s.notchW * 0.18, y: nB - s.spiderDrop)
    let end = CGPoint(x: sp.x + 1 * k, y: sp.y + 14 * k)
    let ctrl = CGPoint(x: (silkTop.x + end.x) / 2 - 6 * k, y: (silkTop.y + end.y) / 2)
    for (c, w) in [(NSColor(white: 0, alpha: 0.22), 1.2 * k), (NSColor(white: 0.98, alpha: 0.85), 0.5 * k)] {
        ctx.setStrokeColor(c.cgColor); ctx.setLineWidth(w)
        ctx.move(to: silkTop); ctx.addQuadCurve(to: end, control: ctrl); ctx.strokePath()
    }
    ctx.saveGState()
    ctx.translateBy(x: silkTop.x, y: nB); ctx.scaleBy(x: 16 * k, y: 4 * k)
    radial(ctx, .zero, 1, NSColor(white: 0, alpha: 0.35))
    ctx.restoreGState()

    radial(ctx, sp, 52 * k, rgb(0xF5A623, 0.14))
    for (rad, a, lw) in [(24.0, 0.45, 0.7), (37.0, 0.22, 0.5)] as [(CGFloat, CGFloat, CGFloat)] {
        ctx.setStrokeColor(NSColor(white: 1, alpha: a).cgColor); ctx.setLineWidth(lw * k)
        ctx.strokeEllipse(in: CGRect(x: sp.x - rad * k, y: sp.y - rad * k, width: rad * 2 * k, height: rad * 2 * k))
    }
    for (dx, dy, arm, a) in [(-27, 12, 4.6, 0.95), (25, 16, 3.8, 0.85), (-20, -22, 3.2, 0.8), (22, -19, 4.2, 0.9), (2, 29, 2.8, 0.7), (33, -2, 2.4, 0.6)] as [(CGFloat, CGFloat, CGFloat, CGFloat)] {
        glint(ctx, CGPoint(x: sp.x + dx * k, y: sp.y + dy * k), arm: arm * k, alpha: a)
    }
    ctx.saveGState()
    ctx.translateBy(x: sp.x, y: sp.y); ctx.scaleBy(x: k, y: k); ctx.rotate(by: -0.06)
    critter(ctx, .spider, .amber, look: CGVector(dx: 0.42, dy: -0.9), yaw: 0.22, t: 1.6, curl: 0.22, gait: 2.1)
    ctx.restoreGState()

    // Gecko on the glass, left of the notch, eyeing the spider
    ctx.saveGState()
    ctx.translateBy(x: cx - s.notchW * (s.batOnLeft ? 1.45 : 0.95), y: nB - (s.batOnLeft ? 62 : 34) * k); ctx.scaleBy(x: k * 0.82, y: k * 0.82); ctx.rotate(by: -0.35)
    critter(ctx, .gecko, .emerald, look: CGVector(dx: 0.7, dy: -0.7), yaw: 0.26, t: 2.4, moving: true, gait: 4.0)
    ctx.restoreGState()

    // Bat hanging from the right lip of the notch
    ctx.saveGState()
    ctx.translateBy(x: cx + s.notchW * (s.batOnLeft ? -0.36 : 0.34), y: nB - 15 * k); ctx.scaleBy(x: k * 0.78, y: k * 0.78)
    critter(ctx, .bat, .natural, look: CGVector(dx: -0.6, dy: -0.8), yaw: -0.2, t: 1.9)
    ctx.restoreGState()

    if withMoth {
        let mp = s.mothPos ?? CGPoint(x: cx + s.notchW * 1.05, y: nB - s.spiderDrop * 1.25)
        radial(ctx, mp, 40 * k, rgb(0xF4EFE6, 0.07))
        ctx.saveGState()
        ctx.translateBy(x: mp.x, y: mp.y); ctx.scaleBy(x: k * 0.85, y: k * 0.85); ctx.rotate(by: 0.25)
        critter(ctx, .moth, .ivory, look: CGVector(dx: 0.6, dy: 0.6), yaw: 0.2, t: 0.4, bank: 0.25)
        ctx.restoreGState()
    }

    cursor(ctx, tip: CGPoint(x: sp.x + 12 * k, y: sp.y - 8 * k), scale: k * 0.5)
    ctx.restoreGState()
}

func settingsMenu(_ ctx: CGContext, topRight: CGPoint, width menuW: CGFloat, rowH: CGFloat) {
    let sepH = rowH * 0.42, fs = rowH * 0.52
    let entries: [(String, String?, Bool, Bool)] = [
        ("Bezel Critter (Notch Spider)", nil, false, true), ("---", nil, false, false),
        ("Summon Critter Now", "⌥⌘C", false, false), ("Hide in Notch", nil, false, false),
        ("Snooze", "›", false, false), ("Pause in Notch", nil, false, false), ("---", nil, false, false),
        ("Critter · Notch Spider", "›", true, false), ("Style · Golden Amber", "›", false, false),
        ("Frequency · Relaxed (2–4m)", "›", false, false), ("Display · Notch Display", "›", false, false),
        ("---", nil, false, false),
        ("Peek on Notch Hover", "✓", false, false), ("Global Shortcut (⌥⌘C)", "✓", false, false),
        ("Trackpad Haptic Boop", "✓", false, false), ("Auto-Hide in Full Screen", "✓", false, false),
        ("Launch at Login", "✓", false, false), ("---", nil, false, false),
        ("Boops: 42 · Zero Idle CPU", nil, false, true)
    ]
    let menuH = entries.reduce(rowH * 0.6) { $0 + ($1.0 == "---" ? sepH : rowH) }
    let mr = CGRect(x: topRight.x - menuW, y: topRight.y - menuH, width: menuW, height: menuH)
    let p = rounded(mr, rowH * 0.46)
    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: 0, height: -rowH * 0.6), blur: rowH * 1.6, color: NSColor(white: 0, alpha: 0.55).cgColor)
    ctx.setFillColor(NSColor(srgbRed: 0.11, green: 0.12, blue: 0.155, alpha: 0.93).cgColor)
    ctx.addPath(p); ctx.fillPath()
    ctx.restoreGState()
    ctx.addPath(p); ctx.setStrokeColor(NSColor(white: 1, alpha: 0.15).cgColor); ctx.setLineWidth(0.8); ctx.strokePath()
    var y = mr.maxY - rowH * 0.3
    let pad = rowH * 0.24
    for (label, tag, hi, dim) in entries {
        if label == "---" {
            ctx.setFillColor(NSColor(white: 1, alpha: 0.10).cgColor)
            ctx.fill(CGRect(x: mr.minX + rowH * 0.5, y: y - sepH / 2, width: menuW - rowH, height: 0.8))
            y -= sepH; continue
        }
        let row = CGRect(x: mr.minX + pad, y: y - rowH, width: menuW - pad * 2, height: rowH)
        if hi {
            ctx.setFillColor(rgb(0xE8961A, 0.92).cgColor)
            ctx.addPath(rounded(row, rowH * 0.24)); ctx.fillPath()
        }
        let col = hi ? NSColor.white : (dim ? NSColor(white: 0.6, alpha: 0.9) : NSColor(white: 0.95, alpha: 0.95))
        let ty = row.midY - fs * 0.62
        if tag == "✓" {
            draw(ctx, "✓", CGPoint(x: row.minX + rowH * 0.36, y: ty), font: ui(fs, .semibold), color: col)
            draw(ctx, label, CGPoint(x: row.minX + rowH * 1.1, y: ty), font: ui(fs), color: col)
        } else {
            draw(ctx, label, CGPoint(x: row.minX + rowH * (dim ? 0.46 : 1.1), y: ty), font: ui(fs, hi ? .semibold : .regular), color: col)
            if let tag { draw(ctx, tag, CGPoint(x: row.maxX - rowH * 0.46, y: ty - (tag == "›" ? fs * 0.08 : 0)), font: ui(tag == "›" ? fs * 1.15 : fs * 0.95, .medium), color: hi ? .white : NSColor(white: 0.62, alpha: 0.9), align: 2) }
        }
        y -= rowH
    }
}

// MARK: - App image (interface only)

func renderApp(_ ctx: CGContext, W: CGFloat, H: CGFloat) {
    let r = CGRect(x: 0, y: 0, width: W, height: H)
    wallpaper(ctx, r)
    var s = Scene(rect: r, menuBarH: 32, notchW: 196, critterScale: 3.3, showStatusItems: true, spiderDrop: 320)
    s.batOnLeft = true
    s.mothPos = CGPoint(x: W * 0.17, y: H * 0.34)
    let (nB, item) = menuBarAndNotch(ctx, s)
    critters(ctx, s, notchBottom: nB, withMoth: true)
    settingsMenu(ctx, topRight: CGPoint(x: item.maxX + 6, y: H - s.menuBarH - 5), width: 284, rowH: 23.5)
}

// MARK: - Project hero

func renderHero(_ ctx: CGContext, W: CGFloat, H: CGFloat) {
    // Studio backdrop
    let bg = CGGradient(colorsSpace: cs, colors: [rgb(0x121620).cgColor, rgb(0x0B0D13).cgColor, rgb(0x07080C).cgColor] as CFArray, locations: [0, 0.6, 1])!
    ctx.setFillColor(rgb(0x07080C).cgColor); ctx.fill(CGRect(x: 0, y: 0, width: W, height: H))
    ctx.drawLinearGradient(bg, start: CGPoint(x: 0, y: H), end: CGPoint(x: W * 0.4, y: 0), options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
    radial(ctx, CGPoint(x: W * 0.80, y: H * 0.62), 560, rgb(0xF5A623, 0.16))
    radial(ctx, CGPoint(x: W * 0.62, y: H * 0.20), 480, rgb(0x6A3FA8, 0.14))
    radial(ctx, CGPoint(x: W * 0.08, y: H * 0.95), 520, rgb(0x1E6E9E, 0.16))
    // fine dot grid on the left half, fading out
    ctx.saveGState()
    for gx in stride(from: CGFloat(24), to: W * 0.5, by: 24) {
        for gy in stride(from: CGFloat(24), to: H, by: 24) {
            let a = 0.05 * max(0, 1 - gx / (W * 0.5))
            ctx.setFillColor(NSColor(white: 1, alpha: a).cgColor)
            ctx.fillEllipse(in: CGRect(x: gx - 0.6, y: gy - 0.6, width: 1.2, height: 1.2))
        }
    }
    ctx.restoreGState()

    // Display close-up: a MacBook lid that runs off the right and bottom edges
    let lid = CGRect(x: 612, y: -60, width: 820, height: 712)
    let lidPath = rounded(lid, 30)
    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: 0, height: -24), blur: 70, color: NSColor(white: 0, alpha: 0.75).cgColor)
    ctx.setFillColor(rgb(0x1A1D23).cgColor)
    ctx.addPath(lidPath); ctx.fillPath()
    ctx.restoreGState()
    // anodized rim highlight
    ctx.saveGState()
    ctx.addPath(lidPath); ctx.clip()
    let rim = CGGradient(colorsSpace: cs, colors: [rgb(0x3A3F48).cgColor, rgb(0x1A1D23).cgColor] as CFArray, locations: [0, 1])!
    ctx.drawLinearGradient(rim, start: CGPoint(x: lid.minX, y: lid.maxY), end: CGPoint(x: lid.minX, y: lid.maxY - 30), options: [])
    ctx.restoreGState()
    ctx.addPath(lidPath); ctx.setStrokeColor(NSColor(white: 1, alpha: 0.16).cgColor); ctx.setLineWidth(1.2); ctx.strokePath()
    let bezel = lid.insetBy(dx: 4, dy: 4)
    ctx.setFillColor(rgb(0x030405).cgColor); ctx.addPath(rounded(bezel, 26)); ctx.fillPath()
    let screen = CGRect(x: lid.minX + 14, y: lid.minY + 14, width: lid.width - 28, height: lid.height - 28)
    let screenPath = rounded(screen, 14)
    ctx.saveGState()
    ctx.addPath(screenPath); ctx.clip()
    wallpaper(ctx, screen)
    var s = Scene(rect: screen, menuBarH: 30, notchW: 186, critterScale: 3.0, showStatusItems: true, spiderDrop: 268)
    s.menuItems = ["File", "Edit", "View"]
    let (nB, item) = menuBarAndNotch(ctx, s)
    critters(ctx, s, notchBottom: nB, withMoth: false)
    // the menu, partially visible at the screen's right edge
    _ = item
    // glass sheen
    let sheen = CGGradient(colorsSpace: cs, colors: [NSColor(white: 1, alpha: 0.05).cgColor, NSColor(white: 1, alpha: 0).cgColor] as CFArray, locations: [0, 1])!
    ctx.drawLinearGradient(sheen, start: CGPoint(x: screen.minX, y: screen.maxY), end: CGPoint(x: screen.minX + 300, y: screen.maxY - 400), options: [])
    ctx.restoreGState()
    // fade the bottom of the lid into the backdrop
    let fade = CGGradient(colorsSpace: cs, colors: [rgb(0x07080C, 0).cgColor, rgb(0x07080C, 0.92).cgColor] as CFArray, locations: [0, 1])!
    ctx.drawLinearGradient(fade, start: CGPoint(x: 0, y: 230), end: CGPoint(x: 0, y: 0), options: [])

    // Left column: lockup
    let x0: CGFloat = 76
    if let icon = NSImage(contentsOfFile: "branding/png/icon-512.png"), let cg = icon.cgImage(forProposedRect: nil, context: nil, hints: nil) {
        ctx.saveGState()
        ctx.setShadow(offset: CGSize(width: 0, height: -8), blur: 22, color: NSColor(white: 0, alpha: 0.6).cgColor)
        ctx.draw(cg, in: CGRect(x: x0 - 6, y: 540, width: 92, height: 92))
        ctx.restoreGState()
    }
    let titleFont = brand(70, .black)
    draw(ctx, "Bezel", CGPoint(x: x0, y: 438), font: titleFont, color: crisp, kern: -2.1)
    // "Critter" in an amber gradient
    let critterStr = NSAttributedString(string: "Critter", attributes: [.font: titleFont, .foregroundColor: NSColor.white, .kern: -2.1])
    let csz = critterStr.size()
    let crRect = CGRect(x: x0, y: 362, width: csz.width + 4, height: csz.height)
    let mask = CGContext(data: nil, width: Int(crRect.width * 4), height: Int(crRect.height * 4), bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGImageAlphaInfo.none.rawValue)!
    mask.scaleBy(x: 4, y: 4)
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(cgContext: mask, flipped: false)
    critterStr.draw(at: .zero)
    NSGraphicsContext.restoreGraphicsState()
    ctx.saveGState()
    ctx.clip(to: crRect, mask: mask.makeImage()!)
    let tg = CGGradient(colorsSpace: cs, colors: [rgb(0xFFD27A).cgColor, amberC.cgColor, rgb(0xE07A12).cgColor] as CFArray, locations: [0, 0.5, 1])!
    ctx.drawLinearGradient(tg, start: CGPoint(x: crRect.minX, y: crRect.maxY), end: CGPoint(x: crRect.maxX, y: crRect.minY), options: [])
    ctx.restoreGState()

    let tag = brand(22, .regular)
    draw(ctx, "Tiny realistic creatures living", CGPoint(x: x0, y: 318), font: tag, color: rgb(0xC7D0DD), kern: -0.2)
    draw(ctx, "inside your MacBook notch.", CGPoint(x: x0, y: 290), font: tag, color: rgb(0xC7D0DD), kern: -0.2)

    // Feature chips
    var cx = x0
    for (label, dot) in [("7 critters", amberC), ("Zero permissions", jade), ("Zero idle CPU", cyan), ("macOS 13+", ivory)] {
        let f = brand(13, .regular)
        let w = textWidth(label, f) + 34
        let chip = CGRect(x: cx, y: 238, width: w, height: 28)
        ctx.setFillColor(NSColor(white: 1, alpha: 0.05).cgColor); ctx.addPath(rounded(chip, 14)); ctx.fillPath()
        ctx.addPath(rounded(chip, 14)); ctx.setStrokeColor(NSColor(white: 1, alpha: 0.12).cgColor); ctx.setLineWidth(0.8); ctx.strokePath()
        ctx.setFillColor(dot.cgColor); ctx.fillEllipse(in: CGRect(x: chip.minX + 12, y: chip.midY - 3, width: 6, height: 6))
        draw(ctx, label, CGPoint(x: chip.minX + 24, y: chip.minY + 6.5), font: f, color: rgb(0xDDE3EC))
        cx += w + 8
    }

    // Install command
    let mono = NSFont.monospacedSystemFont(ofSize: 13, weight: .regular)
    let cmd = "brew install --cask saroj-shahi/tap/bezel-critter"
    let pill = CGRect(x: x0, y: 182, width: textWidth(cmd, mono) + 52, height: 38)
    ctx.setFillColor(rgb(0x0B0D12, 0.9).cgColor); ctx.addPath(rounded(pill, 10)); ctx.fillPath()
    ctx.addPath(rounded(pill, 10)); ctx.setStrokeColor(NSColor(white: 1, alpha: 0.12).cgColor); ctx.setLineWidth(0.8); ctx.strokePath()
    draw(ctx, "$", CGPoint(x: pill.minX + 16, y: pill.minY + 11), font: mono, color: amberC)
    draw(ctx, cmd, CGPoint(x: pill.minX + 34, y: pill.minY + 11), font: mono, color: rgb(0xE6EAF0))

    // The cast: seven critters
    draw(ctx, "MEET THE CAST", CGPoint(x: x0, y: 132), font: brand(11, .bold), color: silver, kern: 1.6)
    let cast: [(CritterSpecies, CritterStyle, NSColor)] = [
        (.spider, .amber, amberC), (.gecko, .emerald, jade), (.bat, .natural, rgb(0xB8A8DC)), (.moth, .ivory, ivory),
        (.frog, .emerald, jade), (.robot, .bioluminescent, cyan), (.deity, .amber, rgb(0xFFD15C))
    ]
    for (i, c) in cast.enumerated() {
        let tile = CGRect(x: x0 + CGFloat(i) * 66, y: 58, width: 58, height: 58)
        ctx.setFillColor(rgb(0x141824, 0.95).cgColor); ctx.addPath(rounded(tile, 15)); ctx.fillPath()
        ctx.saveGState()
        ctx.addPath(rounded(tile, 15)); ctx.clip()
        radial(ctx, CGPoint(x: tile.midX, y: tile.midY), 34, c.2.withAlphaComponent(0.20))
        ctx.translateBy(x: tile.midX, y: tile.midY + 2); ctx.scaleBy(x: 0.92, y: 0.92)
        critter(ctx, c.0, c.1)
        ctx.restoreGState()
        ctx.addPath(rounded(tile, 15)); ctx.setStrokeColor(NSColor(white: 1, alpha: 0.10).cgColor); ctx.setLineWidth(0.8); ctx.strokePath()
    }
}

// MARK: - Case study shared pieces

func studioBackdrop(_ ctx: CGContext, W: CGFloat, H: CGFloat) {
    ctx.setFillColor(rgb(0x07080C).cgColor); ctx.fill(CGRect(x: 0, y: 0, width: W, height: H))
    let bg = CGGradient(colorsSpace: cs, colors: [rgb(0x121620).cgColor, rgb(0x0B0D13).cgColor, rgb(0x07080C).cgColor] as CFArray, locations: [0, 0.6, 1])!
    ctx.drawLinearGradient(bg, start: CGPoint(x: 0, y: H), end: CGPoint(x: W * 0.5, y: 0), options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
    radial(ctx, CGPoint(x: W * 0.85, y: H * 0.85), 520, rgb(0xF5A623, 0.10))
    radial(ctx, CGPoint(x: W * 0.10, y: H * 0.90), 520, rgb(0x1E6E9E, 0.14))
    radial(ctx, CGPoint(x: W * 0.50, y: H * 0.05), 600, rgb(0x6A3FA8, 0.10))
}

/// Eyebrow + title + subtitle, top-left.
func header(_ ctx: CGContext, x: CGFloat, top: CGFloat, eyebrow: String, title: String, subtitle: String) {
    draw(ctx, eyebrow, CGPoint(x: x, y: top - 16), font: brand(12, .bold), color: amberC, kern: 1.8)
    draw(ctx, title, CGPoint(x: x, y: top - 66), font: brand(44, .black), color: crisp, kern: -1.2)
    draw(ctx, subtitle, CGPoint(x: x, y: top - 98), font: brand(18, .regular), color: rgb(0xAEB8C7), kern: -0.1)
}

func notchShape(_ ctx: CGContext, cx: CGFloat, top: CGFloat, w nW: CGFloat, h nH: CGFloat) {
    let nX = cx - nW / 2, nB = top - nH
    let ear = nH * 0.2, br = nH * 0.36
    let np = CGMutablePath()
    np.move(to: CGPoint(x: nX - ear, y: top))
    np.addQuadCurve(to: CGPoint(x: nX, y: top - ear), control: CGPoint(x: nX, y: top))
    np.addLine(to: CGPoint(x: nX, y: nB + br))
    np.addCurve(to: CGPoint(x: nX + br, y: nB), control1: CGPoint(x: nX, y: nB + br * 0.3), control2: CGPoint(x: nX + br * 0.3, y: nB))
    np.addLine(to: CGPoint(x: nX + nW - br, y: nB))
    np.addCurve(to: CGPoint(x: nX + nW, y: nB + br), control1: CGPoint(x: nX + nW - br * 0.3, y: nB), control2: CGPoint(x: nX + nW, y: nB + br * 0.3))
    np.addLine(to: CGPoint(x: nX + nW, y: top - ear))
    np.addQuadCurve(to: CGPoint(x: nX + nW + ear, y: top), control: CGPoint(x: nX + nW, y: top))
    np.closeSubpath()
    ctx.setFillColor(NSColor(srgbRed: 0.006, green: 0.007, blue: 0.01, alpha: 1).cgColor)
    ctx.addPath(np); ctx.fillPath()
    let lens = nH * 0.26
    ctx.setFillColor(NSColor(srgbRed: 0.07, green: 0.13, blue: 0.24, alpha: 1).cgColor)
    ctx.fillEllipse(in: CGRect(x: cx - lens / 2, y: nB + nH * 0.5 - lens / 2, width: lens, height: lens))
}

/// A card showing a slice of screen with the notch at its top. Clips to the card; caller must restoreGState.
func screenCard(_ ctx: CGContext, _ r: CGRect, radius: CGFloat, notchW: CGFloat, notchH: CGFloat, light: Bool = false) -> CGFloat {
    let p = rounded(r, radius)
    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: 0, height: -14), blur: 36, color: NSColor(white: 0, alpha: 0.6).cgColor)
    ctx.setFillColor(rgb(0x0B0D12).cgColor); ctx.addPath(p); ctx.fillPath()
    ctx.restoreGState()
    ctx.saveGState()
    ctx.addPath(p); ctx.clip()
    if light {
        let g = CGGradient(colorsSpace: cs, colors: [rgb(0xEEF1F6).cgColor, rgb(0xDCE4EE).cgColor, rgb(0xF3EBDD).cgColor] as CFArray, locations: [0, 0.6, 1])!
        ctx.drawLinearGradient(g, start: CGPoint(x: r.minX, y: r.maxY), end: CGPoint(x: r.maxX, y: r.minY), options: [])
    } else {
        wallpaper(ctx, r)
    }
    notchShape(ctx, cx: r.midX, top: r.maxY, w: notchW, h: notchH)
    return r.maxY - notchH
}

func strokeCard(_ ctx: CGContext, _ r: CGRect, radius: CGFloat) {
    ctx.addPath(rounded(r, radius)); ctx.setStrokeColor(NSColor(white: 1, alpha: 0.12).cgColor); ctx.setLineWidth(1); ctx.strokePath()
}

func silk(_ ctx: CGContext, from a: CGPoint, to b: CGPoint, k: CGFloat, light: Bool = false) {
    let ctrl = CGPoint(x: (a.x + b.x) / 2 - 4 * k, y: (a.y + b.y) / 2)
    let lines: [(NSColor, CGFloat)] = light
        ? [(NSColor(white: 1, alpha: 0.6), 1.0 * k), (NSColor(white: 0.35, alpha: 0.75), 0.45 * k)]
        : [(NSColor(white: 0, alpha: 0.22), 1.0 * k), (NSColor(white: 0.98, alpha: 0.85), 0.45 * k)]
    for (c, w) in lines {
        ctx.setStrokeColor(c.cgColor); ctx.setLineWidth(w)
        ctx.move(to: a); ctx.addQuadCurve(to: b, control: ctrl); ctx.strokePath()
    }
}

func wrapLines(_ s: String, font: NSFont, width: CGFloat) -> [String] {
    var lines: [String] = [], cur = ""
    for w in s.split(separator: " ") {
        let t = cur.isEmpty ? String(w) : cur + " " + w
        if textWidth(t, font) > width && !cur.isEmpty { lines.append(cur); cur = String(w) } else { cur = t }
    }
    if !cur.isEmpty { lines.append(cur) }
    return lines
}

// MARK: - 1. Meet the cast

func renderCast(_ ctx: CGContext, W: CGFloat, H: CGFloat) {
    studioBackdrop(ctx, W: W, H: H)
    header(ctx, x: 64, top: H - 56, eyebrow: "THE CAST", title: "Seven critters, one notch.",
           subtitle: "Each one is drawn live in CoreGraphics and moves in its own way.")
    let cast: [(CritterSpecies, CritterStyle, String, String, NSColor)] = [
        (.spider, .amber, "Notch Spider", "Rappels on silk with an elastic bounce.", amberC),
        (.gecko, .emerald, "Notch Gecko", "Clings to the glass with a lizard gait.", jade),
        (.bat, .natural, "Notch Bat", "Hangs upside-down from the notch lip.", rgb(0xB8A8DC)),
        (.moth, .ivory, "Notch Moth", "Flutters out toward your screen light.", ivory),
        (.frog, .emerald, "Notch Frog", "Sticky toe pads and a pulsing throat.", jade),
        (.robot, .bioluminescent, "Hovering Robot", "Micro-drone with an ion thruster.", cyan),
        (.deity, .amber, "Notch Deity", "A pocket spirit with a turning halo.", rgb(0xFFD15C))
    ]
    let margin: CGFloat = 64, gap: CGFloat = 14
    let cw = (W - margin * 2 - gap * 6) / 7
    let ch: CGFloat = 340, cy: CGFloat = 140
    for (i, c) in cast.enumerated() {
        let r = CGRect(x: margin + CGFloat(i) * (cw + gap), y: cy, width: cw, height: ch)
        let nB = screenCard(ctx, r, radius: 18, notchW: cw * 0.46, notchH: 14)
        radial(ctx, CGPoint(x: r.midX, y: r.midY - 4), cw * 0.75, c.4.withAlphaComponent(0.16))
        let k: CGFloat = 2.15
        var pos = CGPoint(x: r.midX, y: r.midY - 8)
        switch c.0 {
        case .spider:
            pos = CGPoint(x: r.midX, y: r.midY - 12)
            silk(ctx, from: CGPoint(x: r.midX, y: nB + 1), to: CGPoint(x: pos.x, y: pos.y + 14 * k), k: k)
        case .bat:
            pos = CGPoint(x: r.midX, y: nB - 17 * k)
        default: break
        }
        ctx.saveGState()
        ctx.translateBy(x: pos.x, y: pos.y); ctx.scaleBy(x: k, y: k)
        critter(ctx, c.0, c.1, t: c.0 == .moth ? 0.4 : 1.2)
        ctx.restoreGState()
        ctx.restoreGState()
        strokeCard(ctx, r, radius: 18)

        draw(ctx, c.2, CGPoint(x: r.minX + 2, y: cy - 34), font: brand(16, .bold), color: crisp, kern: -0.2)
        let f = brand(12.5, .regular)
        for (j, line) in wrapLines(c.3, font: f, width: cw - 4).enumerated() {
            draw(ctx, line, CGPoint(x: r.minX + 2, y: cy - 56 - CGFloat(j) * 17), font: f, color: rgb(0x9AA6B6))
        }
        ctx.setFillColor(c.4.cgColor)
        ctx.fillEllipse(in: CGRect(x: r.maxX - 12, y: cy - 26, width: 7, height: 7))
    }
}

// MARK: - 2. Peek, Inspect, Boop

func renderFlow(_ ctx: CGContext, W: CGFloat, H: CGFloat) {
    studioBackdrop(ctx, W: W, H: H)
    header(ctx, x: 64, top: H - 56, eyebrow: "HOW IT WORKS", title: "Peek. Inspect. Boop.",
           subtitle: "Every visit follows one gentle loop, and it never takes focus from your work.")
    let margin: CGFloat = 64, gap: CGFloat = 28
    let cw = (W - margin * 2 - gap * 2) / 3
    let ch: CGFloat = 364, cy: CGFloat = 126
    let steps: [(String, String, String)] = [
        ("01", "Peek", "Rest your cursor under the notch and a critter comes out to look."),
        ("02", "Inspect", "Its eyes follow your cursor. Clicks pass straight through to your apps."),
        ("03", "Boop", "Click for a haptic tap, a ripple and sparkles. Swipe fast and it hides.")
    ]
    for (i, s) in steps.enumerated() {
        let r = CGRect(x: margin + CGFloat(i) * (cw + gap), y: cy, width: cw, height: ch)
        let nW: CGFloat = 150, nH: CGFloat = 26
        let nB = screenCard(ctx, r, radius: 22, notchW: nW, notchH: nH)
        let k: CGFloat = 2.6
        ctx.saveGState()
        ctx.clip(to: CGRect(x: r.minX, y: r.minY, width: r.width, height: nB - r.minY))
        switch i {
        case 0:
            // Hover zone under the notch, spider just emerging
            let zone = CGRect(x: r.midX - nW * 0.62, y: nB - 86, width: nW * 1.24, height: 86)
            ctx.saveGState()
            ctx.setStrokeColor(rgb(0x44FAFF, 0.55).cgColor); ctx.setLineWidth(1.2)
            ctx.setLineDash(phase: 0, lengths: [5, 5])
            ctx.addPath(rounded(zone, 12)); ctx.strokePath()
            ctx.restoreGState()
            ctx.setFillColor(rgb(0x44FAFF, 0.06).cgColor); ctx.addPath(rounded(zone, 12)); ctx.fillPath()
            draw(ctx, "hover zone", CGPoint(x: zone.midX, y: zone.minY - 20), font: brand(12, .regular), color: rgb(0x8FF3F7, 0.9), align: 1)
            let sp = CGPoint(x: r.midX - 10, y: nB - 6 * k)
            silk(ctx, from: CGPoint(x: sp.x, y: nB + 2), to: CGPoint(x: sp.x, y: sp.y + 12 * k), k: k)
            ctx.saveGState()
            ctx.translateBy(x: sp.x, y: sp.y); ctx.scaleBy(x: k, y: k)
            critter(ctx, .spider, .amber, look: CGVector(dx: 0.3, dy: -0.95), yaw: 0.15, t: 0.8)
            ctx.restoreGState()
            cursor(ctx, tip: CGPoint(x: r.midX + 30, y: nB - 46), scale: 1.25)
        case 1:
            let gp = CGPoint(x: r.midX - 30, y: nB - 70)
            let tip = CGPoint(x: r.midX + 92, y: nB - 196)
            // sight line from the gecko's eyes to the cursor
            ctx.saveGState()
            ctx.setStrokeColor(rgb(0x42C46F, 0.6).cgColor); ctx.setLineWidth(1.2)
            ctx.setLineDash(phase: 0, lengths: [2, 6]); ctx.setLineCap(.round)
            ctx.move(to: CGPoint(x: gp.x + 10, y: gp.y - 40)); ctx.addLine(to: CGPoint(x: tip.x - 6, y: tip.y + 4)); ctx.strokePath()
            ctx.restoreGState()
            ctx.saveGState()
            ctx.translateBy(x: gp.x, y: gp.y); ctx.scaleBy(x: k, y: k); ctx.rotate(by: 0.35)
            critter(ctx, .gecko, .emerald, look: CGVector(dx: 0.75, dy: -0.66), yaw: 0.35, t: 2.4, moving: true, gait: 4.0)
            ctx.restoreGState()
            radial(ctx, tip, 26, rgb(0x42C46F, 0.18))
            cursor(ctx, tip: tip, scale: 1.25)
        default:
            let sp = CGPoint(x: r.midX - 4, y: nB - 150)
            silk(ctx, from: CGPoint(x: r.midX - 14, y: nB + 2), to: CGPoint(x: sp.x + 1 * k, y: sp.y + 14 * k), k: k)
            radial(ctx, sp, 52 * k, rgb(0xF5A623, 0.14))
            for (rad, a, lw) in [(24.0, 0.45, 0.7), (37.0, 0.22, 0.5)] as [(CGFloat, CGFloat, CGFloat)] {
                ctx.setStrokeColor(NSColor(white: 1, alpha: a).cgColor); ctx.setLineWidth(lw * k)
                ctx.strokeEllipse(in: CGRect(x: sp.x - rad * k, y: sp.y - rad * k, width: rad * 2 * k, height: rad * 2 * k))
            }
            for (dx, dy, arm, a) in [(-27, 12, 4.6, 0.95), (25, 16, 3.8, 0.85), (-20, -22, 3.2, 0.8), (22, -19, 4.2, 0.9), (2, 29, 2.8, 0.7)] as [(CGFloat, CGFloat, CGFloat, CGFloat)] {
                glint(ctx, CGPoint(x: sp.x + dx * k, y: sp.y + dy * k), arm: arm * k, alpha: a)
            }
            ctx.saveGState()
            ctx.translateBy(x: sp.x, y: sp.y); ctx.scaleBy(x: k, y: k); ctx.rotate(by: -0.06)
            critter(ctx, .spider, .amber, look: CGVector(dx: 0.42, dy: -0.9), yaw: 0.22, t: 1.6, curl: 0.22, gait: 2.1)
            ctx.restoreGState()
            cursor(ctx, tip: CGPoint(x: sp.x + 12 * k, y: sp.y - 8 * k), scale: 1.25)
            // haptic tap pill
            let pill = CGRect(x: r.minX + 18, y: r.minY + 18, width: 112, height: 28)
            ctx.setFillColor(NSColor(white: 0, alpha: 0.45).cgColor); ctx.addPath(rounded(pill, 14)); ctx.fillPath()
            ctx.addPath(rounded(pill, 14)); ctx.setStrokeColor(NSColor(white: 1, alpha: 0.16).cgColor); ctx.setLineWidth(0.8); ctx.strokePath()
            symbol(ctx, "hand.tap.fill", CGRect(x: pill.minX + 10, y: pill.minY + 7, width: 14, height: 14), amberC)
            draw(ctx, "Haptic tap", CGPoint(x: pill.minX + 30, y: pill.minY + 7), font: brand(12, .regular), color: crisp)
        }
        ctx.restoreGState()
        ctx.restoreGState()
        strokeCard(ctx, r, radius: 22)

        draw(ctx, s.0, CGPoint(x: r.minX + 2, y: cy - 36), font: brand(14, .bold), color: amberC, kern: 0.5)
        draw(ctx, s.1, CGPoint(x: r.minX + 32, y: cy - 38), font: brand(20, .bold), color: crisp, kern: -0.3)
        let f = brand(14, .regular)
        for (j, line) in wrapLines(s.2, font: f, width: cw - 8).enumerated() {
            draw(ctx, line, CGPoint(x: r.minX + 2, y: cy - 64 - CGFloat(j) * 20), font: f, color: rgb(0x9AA6B6))
        }
    }
}

// MARK: - 3. Styles on dark and light

func renderStyles(_ ctx: CGContext, W: CGFloat, H: CGFloat) {
    studioBackdrop(ctx, W: W, H: H)
    header(ctx, x: 64, top: H - 56, eyebrow: "STYLES", title: "Readable on any wallpaper.",
           subtitle: "Five coats keep every critter legible on dark editors and light desktops alike.")
    let styles: [(CritterStyle, String, NSColor)] = [
        (.natural, "Natural", rgb(0x8A6A4A)), (.ivory, "Ivory Pearl", ivory), (.amber, "Golden Amber", amberC),
        (.emerald, "Emerald Jade", jade), (.bioluminescent, "Bioluminescent", cyan)
    ]
    let margin: CGFloat = 64, gap: CGFloat = 18
    let cw = (W - margin * 2 - gap * 4) / 5
    let half: CGFloat = 196, cy: CGFloat = 88
    for (i, s) in styles.enumerated() {
        let x = margin + CGFloat(i) * (cw + gap)
        // Dark half: spider on silk from the notch
        let dark = CGRect(x: x, y: cy + half + 8, width: cw, height: half)
        let nB = screenCard(ctx, dark, radius: 18, notchW: cw * 0.5, notchH: 18)
        let k: CGFloat = 2.3
        let sp = CGPoint(x: dark.midX, y: dark.midY - 18)
        silk(ctx, from: CGPoint(x: dark.midX, y: nB + 1), to: CGPoint(x: sp.x, y: sp.y + 14 * k), k: k)
        ctx.saveGState()
        ctx.translateBy(x: sp.x, y: sp.y); ctx.scaleBy(x: k, y: k)
        critter(ctx, .spider, s.0, t: 1.2)
        ctx.restoreGState()
        ctx.restoreGState()
        strokeCard(ctx, dark, radius: 18)
        // Light half: frog on a bright desktop
        let light = CGRect(x: x, y: cy, width: cw, height: half)
        _ = screenCard(ctx, light, radius: 18, notchW: cw * 0.5, notchH: 18, light: true)
        ctx.saveGState()
        ctx.translateBy(x: light.midX, y: light.midY - 14); ctx.scaleBy(x: k, y: k)
        critter(ctx, .frog, s.0, t: 1.2)
        ctx.restoreGState()
        ctx.restoreGState()
        strokeCard(ctx, light, radius: 18)

        ctx.setFillColor(s.2.cgColor)
        ctx.fillEllipse(in: CGRect(x: x + 2, y: cy - 30, width: 10, height: 10))
        draw(ctx, s.1, CGPoint(x: x + 20, y: cy - 36), font: brand(16, .bold), color: crisp, kern: -0.2)
    }
    // Row labels
    draw(ctx, "DARK", CGPoint(x: W - margin + 14, y: cy + half + 8 + half / 2 - 6), font: brand(10, .bold), color: silver, kern: 1.6)
    draw(ctx, "LIGHT", CGPoint(x: W - margin + 14, y: cy + half / 2 - 6), font: brand(10, .bold), color: silver, kern: 1.6)
}

// MARK: - main

@main
struct RenderShowcase {
    static func main() {
        let mode = CommandLine.arguments[1], out = CommandLine.arguments[2]
        let (W, H, S): (CGFloat, CGFloat, CGFloat) = mode == "hero" ? (1280, 720, 2) : (1280, 720, 3)
        let ctx = CGContext(data: nil, width: Int(W * S), height: Int(H * S), bitsPerComponent: 8, bytesPerRow: 0, space: cs, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        ctx.interpolationQuality = .high
        ctx.scaleBy(x: S, y: S)
        switch mode {
        case "hero": renderHero(ctx, W: W, H: H)
        case "cast": renderCast(ctx, W: W, H: H)
        case "flow": renderFlow(ctx, W: W, H: H)
        case "styles": renderStyles(ctx, W: W, H: H)
        default: renderApp(ctx, W: W, H: H)
        }
        let img = ctx.makeImage()!
        let rep = NSBitmapImageRep(cgImage: img)
        rep.size = NSSize(width: W, height: H)
        try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: out))
        print("wrote \(out) \(img.width)x\(img.height)")
    }
}

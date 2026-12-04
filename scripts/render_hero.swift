import AppKit
import CoreGraphics
import Foundation

// Renders a studio-grade 2400x1440 Retina hero image (docs/screenshots/hero.png)
// using Bezel Critter's actual production CoreGraphics renderers.

let rootDir = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
let outURL = rootDir.appendingPathComponent("docs/screenshots/hero.png")
let cs = CGColorSpaceCreateDeviceRGB()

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

func drawText(
    in ctx: CGContext,
    _ text: String,
    at point: CGPoint,
    size: CGFloat,
    weight: NSFont.Weight = .regular,
    color: NSColor,
    mono: Bool = false
) {
    let font = mono
        ? NSFont.monospacedSystemFont(ofSize: size, weight: weight)
        : NSFont.systemFont(ofSize: size, weight: weight)
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(cgContext: ctx, flipped: false)
    NSAttributedString(string: text, attributes: [
        .font: font,
        .foregroundColor: color
    ]).draw(at: point)
    NSGraphicsContext.restoreGraphicsState()
}

func drawCenteredText(
    in ctx: CGContext,
    _ text: String,
    centerX: CGFloat,
    y: CGFloat,
    size: CGFloat,
    weight: NSFont.Weight = .medium,
    color: NSColor
) {
    let font = NSFont.systemFont(ofSize: size, weight: weight)
    let attr = NSAttributedString(string: text, attributes: [
        .font: font,
        .foregroundColor: color
    ])
    let sz = attr.size()
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(cgContext: ctx, flipped: false)
    attr.draw(at: CGPoint(x: centerX - sz.width * 0.5, y: y))
    NSGraphicsContext.restoreGraphicsState()
}

func drawMacCursor(in ctx: CGContext, tip: CGPoint, scale: CGFloat = 1.45) {
    ctx.saveGState()
    ctx.translateBy(x: tip.x, y: tip.y)
    ctx.scaleBy(x: scale, y: scale)
    ctx.setShadow(offset: CGSize(width: 1.5, height: -2.5), blur: 6, color: NSColor(white: 0, alpha: 0.55).cgColor)

    let p = CGMutablePath()
    p.move(to: .zero)
    p.addLine(to: CGPoint(x: 0, y: -22))
    p.addLine(to: CGPoint(x: 5.5, y: -17))
    p.addLine(to: CGPoint(x: 9.5, y: -25))
    p.addLine(to: CGPoint(x: 12.8, y: -23.5))
    p.addLine(to: CGPoint(x: 9.0, y: -15.5))
    p.addLine(to: CGPoint(x: 16.0, y: -15.5))
    p.closeSubpath()

    ctx.setFillColor(NSColor(white: 0.05, alpha: 1).cgColor)
    ctx.addPath(p); ctx.fillPath()
    ctx.setStrokeColor(NSColor.white.cgColor)
    ctx.setLineWidth(1.65)
    ctx.addPath(p); ctx.strokePath()
    ctx.restoreGState()
}

func drawSparkleGlint(in ctx: CGContext, at pt: CGPoint, arm: CGFloat, tint: NSColor, alpha: CGFloat) {
    ctx.saveGState()
    ctx.translateBy(x: pt.x, y: pt.y)
    ctx.setStrokeColor(tint.withAlphaComponent(alpha).cgColor)
    ctx.setLineWidth(2.0)
    ctx.setLineCap(.round)
    ctx.move(to: CGPoint(x: -arm, y: 0)); ctx.addLine(to: CGPoint(x: arm, y: 0))
    ctx.move(to: CGPoint(x: 0, y: -arm)); ctx.addLine(to: CGPoint(x: 0, y: arm))
    ctx.strokePath()
    ctx.setFillColor(NSColor(white: 1, alpha: alpha).cgColor)
    ctx.fillEllipse(in: CGRect(x: -2.0, y: -2.0, width: 4.0, height: 4.0))
    ctx.restoreGState()
}

@main
struct RenderHero {
    static func main() {
        let W: CGFloat = 2400
        let H: CGFloat = 1440
        let ctx = makeCtx(width: Int(W), height: Int(H))

        // MARK: 1. Refined Studio Backdrop
        let bgGrad = CGGradient(colorsSpace: cs, colors: [
            NSColor(srgbRed: 0.042, green: 0.052, blue: 0.082, alpha: 1).cgColor,
            NSColor(srgbRed: 0.028, green: 0.034, blue: 0.055, alpha: 1).cgColor,
            NSColor(srgbRed: 0.018, green: 0.022, blue: 0.036, alpha: 1).cgColor
        ] as CFArray, locations: [0.0, 0.55, 1.0])!
        ctx.drawLinearGradient(bgGrad, start: CGPoint(x: W * 0.5, y: H), end: CGPoint(x: W * 0.5, y: 0), options: [])

        // Subtle studio rim halos behind the MacBook display
        let studioGlows: [(CGPoint, CGFloat, NSColor)] = [
            (CGPoint(x: W * 0.30, y: H * 0.72), 680, NSColor(srgbRed: 0.14, green: 0.54, blue: 0.72, alpha: 0.16)),
            (CGPoint(x: W * 0.72, y: H * 0.68), 640, NSColor(srgbRed: 0.96, green: 0.58, blue: 0.16, alpha: 0.14)),
            (CGPoint(x: W * 0.50, y: H * 0.18), 760, NSColor(srgbRed: 0.34, green: 0.24, blue: 0.62, alpha: 0.12))
        ]
        for (pt, rad, col) in studioGlows {
            let g = CGGradient(colorsSpace: cs, colors: [col.cgColor, NSColor.clear.cgColor] as CFArray, locations: [0, 1])!
            ctx.drawRadialGradient(g, startCenter: pt, startRadius: 10, endCenter: pt, endRadius: rad, options: [.drawsBeforeStartLocation])
        }

        // MARK: 2. Space Black MacBook Pro Display Hardware Frame
        let frameW: CGFloat = 2160
        let frameH: CGFloat = 1136
        let frameX = (W - frameW) * 0.5
        let frameY: CGFloat = 232
        let outerRect = CGRect(x: frameX, y: frameY, width: frameW, height: frameH)
        let outerPath = CGPath(roundedRect: outerRect, cornerWidth: 34, cornerHeight: 34, transform: nil)

        // Deep studio elevation shadow
        ctx.saveGState()
        ctx.setShadow(offset: CGSize(width: 0, height: -34), blur: 84, color: NSColor(white: 0, alpha: 0.72).cgColor)
        ctx.setFillColor(NSColor(srgbRed: 0.08, green: 0.088, blue: 0.102, alpha: 1).cgColor)
        ctx.addPath(outerPath)
        ctx.fillPath()
        ctx.restoreGState()

        // Anodized Space Black aluminum rim
        ctx.saveGState()
        ctx.addPath(outerPath)
        ctx.setStrokeColor(NSColor(white: 1, alpha: 0.18).cgColor)
        ctx.setLineWidth(2.2)
        ctx.strokePath()
        ctx.restoreGState()

        // Inner black glass bezel
        let bezelRect = outerRect.insetBy(dx: 5, dy: 5)
        let bezelPath = CGPath(roundedRect: bezelRect, cornerWidth: 30, cornerHeight: 30, transform: nil)
        ctx.setFillColor(NSColor(srgbRed: 0.012, green: 0.014, blue: 0.018, alpha: 1).cgColor)
        ctx.addPath(bezelPath)
        ctx.fillPath()

        // Actual illuminated display area
        let screenRect = outerRect.insetBy(dx: 18, dy: 18)
        let screenPath = CGPath(roundedRect: screenRect, cornerWidth: 18, cornerHeight: 18, transform: nil)

        ctx.saveGState()
        ctx.addPath(screenPath)
        ctx.clip()

        // MARK: 3. Rich macOS Sequoia Twilight Wallpaper
        let wallGrad = CGGradient(colorsSpace: cs, colors: [
            NSColor(srgbRed: 0.055, green: 0.095, blue: 0.185, alpha: 1).cgColor,
            NSColor(srgbRed: 0.088, green: 0.165, blue: 0.275, alpha: 1).cgColor,
            NSColor(srgbRed: 0.145, green: 0.125, blue: 0.245, alpha: 1).cgColor,
            NSColor(srgbRed: 0.048, green: 0.062, blue: 0.110, alpha: 1).cgColor
        ] as CFArray, locations: [0.0, 0.36, 0.70, 1.0])!
        ctx.drawLinearGradient(
            wallGrad,
            start: CGPoint(x: screenRect.minX, y: screenRect.maxY),
            end: CGPoint(x: screenRect.maxX, y: screenRect.minY),
            options: []
        )

        let wallGlows: [(CGPoint, CGFloat, NSColor)] = [
            (CGPoint(x: screenRect.minX + screenRect.width * 0.24, y: screenRect.minY + screenRect.height * 0.72), 680, NSColor(srgbRed: 0.15, green: 0.60, blue: 0.76, alpha: 0.32)),
            (CGPoint(x: screenRect.minX + screenRect.width * 0.74, y: screenRect.minY + screenRect.height * 0.66), 620, NSColor(srgbRed: 0.96, green: 0.56, blue: 0.18, alpha: 0.24)),
            (CGPoint(x: screenRect.midX, y: screenRect.minY + screenRect.height * 0.24), 700, NSColor(srgbRed: 0.42, green: 0.26, blue: 0.68, alpha: 0.24))
        ]
        for (pt, rad, col) in wallGlows {
            let g = CGGradient(colorsSpace: cs, colors: [col.cgColor, NSColor.clear.cgColor] as CFArray, locations: [0, 1])!
            ctx.drawRadialGradient(g, startCenter: pt, startRadius: 12, endCenter: pt, endRadius: rad, options: [.drawsBeforeStartLocation])
        }

        // MARK: 4. Authentic Dark-Mode Swift Code Editor Window
        let winRect = CGRect(
            x: screenRect.minX + 128,
            y: screenRect.minY + 92,
            width: 1270,
            height: 750
        )
        let winPath = CGPath(roundedRect: winRect, cornerWidth: 18, cornerHeight: 18, transform: nil)

        ctx.saveGState()
        ctx.setShadow(offset: CGSize(width: 0, height: -24), blur: 64, color: NSColor(white: 0, alpha: 0.58).cgColor)
        ctx.setFillColor(NSColor(srgbRed: 0.082, green: 0.094, blue: 0.125, alpha: 0.94).cgColor)
        ctx.addPath(winPath)
        ctx.fillPath()
        ctx.restoreGState()

        ctx.saveGState()
        ctx.addPath(winPath)
        ctx.clip()

        // Title bar
        ctx.setFillColor(NSColor(srgbRed: 0.118, green: 0.132, blue: 0.168, alpha: 0.98).cgColor)
        ctx.fill(CGRect(x: winRect.minX, y: winRect.maxY - 46, width: winRect.width, height: 46))
        ctx.setFillColor(NSColor(white: 1, alpha: 0.07).cgColor)
        ctx.fill(CGRect(x: winRect.minX, y: winRect.maxY - 47, width: winRect.width, height: 1.2))

        // Sidebar gutter
        ctx.setFillColor(NSColor(srgbRed: 0.072, green: 0.082, blue: 0.110, alpha: 0.95).cgColor)
        ctx.fill(CGRect(x: winRect.minX, y: winRect.minY, width: 64, height: winRect.height - 47))
        ctx.setFillColor(NSColor(white: 1, alpha: 0.05).cgColor)
        ctx.fill(CGRect(x: winRect.minX + 64, y: winRect.minY, width: 1, height: winRect.height - 47))

        // Traffic lights
        let lights: [NSColor] = [
            NSColor(srgbRed: 1.0, green: 0.37, blue: 0.34, alpha: 1),
            NSColor(srgbRed: 1.0, green: 0.74, blue: 0.18, alpha: 1),
            NSColor(srgbRed: 0.15, green: 0.79, blue: 0.25, alpha: 1)
        ]
        for (i, c) in lights.enumerated() {
            ctx.setFillColor(c.cgColor)
            ctx.fillEllipse(in: CGRect(x: winRect.minX + 20 + CGFloat(i) * 24, y: winRect.maxY - 30, width: 14, height: 14))
        }
        drawCenteredText(
            in: ctx,
            "CritterStateMachine.swift — BezelCritter",
            centerX: winRect.midX,
            y: winRect.maxY - 32,
            size: 15,
            weight: .medium,
            color: NSColor(white: 0.78, alpha: 0.88)
        )

        // Real syntax-highlighted Swift lines!
        let kw = NSColor(srgbRed: 0.99, green: 0.45, blue: 0.65, alpha: 0.95)
        let ty = NSColor(srgbRed: 0.44, green: 0.84, blue: 0.98, alpha: 0.95)
        let fn = NSColor(srgbRed: 0.98, green: 0.72, blue: 0.28, alpha: 0.95)
        let pl = NSColor(srgbRed: 0.86, green: 0.90, blue: 0.96, alpha: 0.90)
        let cm = NSColor(srgbRed: 0.46, green: 0.54, blue: 0.66, alpha: 0.85)
        let nu = NSColor(srgbRed: 0.62, green: 0.88, blue: 0.54, alpha: 0.95)

        let codeLines: [[(String, NSColor)]] = [
            [("// Zero-idle spring physics & hardware notch symbiosis", cm)],
            [("@MainActor ", kw), ("public final class ", kw), ("CritterStateMachine", ty), (" {", pl)],
            [("    public var ", kw), ("isIdle", pl), (": ", pl), ("Bool", ty), (" { !isVisible && particles.isEmpty }", pl)],
            [("", pl)],
            [("    @discardableResult", kw)],
            [("    public func ", kw), ("boop", fn), ("() -> ", pl), ("Bool", ty), (" {", pl)],
            [("        guard ", kw), ("isVisible, boopCooldown <= ", pl), ("0", nu), (" else ", kw), ("{ return false }", pl)],
            [("        let ", kw), ("isDoubleBoop = (animationTime - lastBoopTimestamp) <= ", pl), ("1.6", nu)],
            [("        state = ", pl), (".booped", fn), ("(remaining: isDoubleBoop ? ", pl), ("1.45", nu), (" : ", pl), ("1.15", nu), (")", pl)],
            [("        silkBounceVelocity += ", pl), ("78", nu), (" * (isDoubleBoop ? ", pl), ("1.45", nu), (" : ", pl), ("1.0", nu), (")", pl)],
            [("        ", pl), ("spawnBoopRipple", fn), ("()", pl)],
            [("        ", pl), ("spawnBoopGlints", fn), ("(count: isDoubleBoop ? ", pl), ("5", nu), (" : ", pl), ("2", nu), (")", pl)],
            [("        ", pl), ("onBoopEvent", fn), ("?(isDoubleBoop)", pl)],
            [("        return true", kw)],
            [("    }", pl)],
            [("}", pl)]
        ]

        let lineH: CGFloat = 38
        let startY = winRect.maxY - 94
        // Active line highlight on line 8
        ctx.setFillColor(NSColor(srgbRed: 0.96, green: 0.65, blue: 0.18, alpha: 0.07).cgColor)
        ctx.fill(CGRect(x: winRect.minX + 65, y: startY - 7 * lineH - 7, width: winRect.width - 65, height: lineH))

        for (idx, tokens) in codeLines.enumerated() {
            let y = startY - CGFloat(idx) * lineH
            drawText(in: ctx, String(format: "%2d", idx + 1), at: CGPoint(x: winRect.minX + 24, y: y), size: 15, color: NSColor(white: 0.45, alpha: 0.72), mono: true)

            var curX = winRect.minX + 92
            for (str, col) in tokens {
                let font = NSFont.monospacedSystemFont(ofSize: 16.5, weight: .regular)
                let attr = NSAttributedString(string: str, attributes: [.font: font, .foregroundColor: col])
                NSGraphicsContext.saveGraphicsState()
                NSGraphicsContext.current = NSGraphicsContext(cgContext: ctx, flipped: false)
                attr.draw(at: CGPoint(x: curX, y: y))
                NSGraphicsContext.restoreGraphicsState()
                curX += attr.size().width
            }
        }
        ctx.restoreGState()

        ctx.addPath(winPath)
        ctx.setStrokeColor(NSColor(white: 1, alpha: 0.14).cgColor)
        ctx.setLineWidth(1.4)
        ctx.strokePath()

        // MARK: 5. Frosted macOS Menu Bar + Hardware Notch
        let menuBarH: CGFloat = 52
        ctx.setFillColor(NSColor(srgbRed: 0.06, green: 0.07, blue: 0.10, alpha: 0.64).cgColor)
        ctx.fill(CGRect(x: screenRect.minX, y: screenRect.maxY - menuBarH, width: screenRect.width, height: menuBarH))
        ctx.setFillColor(NSColor(white: 1, alpha: 0.10).cgColor)
        ctx.fill(CGRect(x: screenRect.minX, y: screenRect.maxY - menuBarH, width: screenRect.width, height: 1.2))

        let menuY = screenRect.maxY - 36
        drawText(in: ctx, "", at: CGPoint(x: screenRect.minX + 28, y: menuY), size: 19, weight: .semibold, color: NSColor(white: 0.96, alpha: 0.94))
        drawText(in: ctx, "Bezel Critter", at: CGPoint(x: screenRect.minX + 64, y: menuY), size: 18, weight: .semibold, color: NSColor(white: 0.96, alpha: 0.94))
        for (i, label) in ["File", "Edit", "View", "Window"].enumerated() {
            drawText(in: ctx, label, at: CGPoint(x: screenRect.minX + 204 + CGFloat(i) * 68, y: menuY), size: 18, weight: .regular, color: NSColor(white: 0.90, alpha: 0.80))
        }
        drawText(in: ctx, "Fri 9:41 AM", at: CGPoint(x: screenRect.maxX - 134, y: menuY), size: 18, weight: .medium, color: NSColor(white: 0.94, alpha: 0.90))

        // Tiny Bezel Critter spider icon in the right menu bar
        let iconImg = PixelArt.makeMenuBarIcon(species: .spider)
        if let cgIcon = iconImg.cgImage(forProposedRect: nil, context: nil, hints: nil) {
            ctx.saveGState()
            let iconRect = CGRect(x: screenRect.maxX - 178, y: screenRect.maxY - 37, width: 22, height: 22)
            ctx.clip(to: iconRect, mask: cgIcon)
            ctx.setFillColor(NSColor(white: 0.96, alpha: 0.94).cgColor)
            ctx.fill(iconRect)
            ctx.restoreGState()
        }

        // Space Black MacBook Pro Hardware Notch fused seamlessly to top edge
        let notchW: CGFloat = 310
        let notchH: CGFloat = 58
        let notchX = screenRect.midX - notchW * 0.5
        let notchBot = screenRect.maxY - notchH
        let earR: CGFloat = 10
        let botR: CGFloat = 18

        let notchPath = CGMutablePath()
        notchPath.move(to: CGPoint(x: notchX - earR, y: screenRect.maxY))
        notchPath.addQuadCurve(to: CGPoint(x: notchX, y: screenRect.maxY - earR), control: CGPoint(x: notchX, y: screenRect.maxY))
        notchPath.addLine(to: CGPoint(x: notchX, y: notchBot + botR))
        notchPath.addCurve(to: CGPoint(x: notchX + botR, y: notchBot), control1: CGPoint(x: notchX, y: notchBot + botR * 0.32), control2: CGPoint(x: notchX + botR * 0.32, y: notchBot))
        notchPath.addLine(to: CGPoint(x: notchX + notchW - botR, y: notchBot))
        notchPath.addCurve(to: CGPoint(x: notchX + notchW, y: notchBot + botR), control1: CGPoint(x: notchX + notchW - botR * 0.32, y: notchBot), control2: CGPoint(x: notchX + notchW, y: notchBot + botR * 0.32))
        notchPath.addLine(to: CGPoint(x: notchX + notchW, y: screenRect.maxY - earR))
        notchPath.addQuadCurve(to: CGPoint(x: notchX + notchW + earR, y: screenRect.maxY), control: CGPoint(x: notchX + notchW, y: screenRect.maxY))
        notchPath.closeSubpath()

        ctx.setFillColor(NSColor(srgbRed: 0.012, green: 0.014, blue: 0.018, alpha: 1).cgColor)
        ctx.addPath(notchPath)
        ctx.fillPath()

        // FaceTime lens glint
        ctx.setFillColor(NSColor(srgbRed: 0.10, green: 0.20, blue: 0.36, alpha: 1).cgColor)
        ctx.fillEllipse(in: CGRect(x: screenRect.midX - 7.5, y: notchBot + 19, width: 15, height: 15))
        ctx.setFillColor(NSColor(srgbRed: 0.56, green: 0.84, blue: 1.0, alpha: 0.80).cgColor)
        ctx.fillEllipse(in: CGRect(x: screenRect.midX - 4.5, y: notchBot + 26.5, width: 4.5, height: 4.5))

        // MARK: 6. Hero Critters Emerging from the Notch!
        ctx.saveGState()
        ctx.clip(to: CGRect(x: screenRect.minX, y: screenRect.minY, width: screenRect.width, height: notchBot - screenRect.minY + 2))

        // 6a. Golden Amber Spider rappelling on curved silk + boop ripple + 4-point sparkle glints
        let spiderOrigin = CGPoint(x: screenRect.midX - 28, y: notchBot + 6)
        let spiderPos = CGPoint(x: screenRect.midX - 44, y: notchBot - 228)
        let silkCtrl = CGPoint(x: (spiderOrigin.x + spiderPos.x) * 0.5 - 12, y: (spiderOrigin.y + spiderPos.y) * 0.5)

        ctx.saveGState()
        ctx.setStrokeColor(NSColor(white: 0, alpha: 0.26).cgColor)
        ctx.setLineWidth(3.2)
        ctx.move(to: spiderOrigin); ctx.addQuadCurve(to: CGPoint(x: spiderPos.x + 2, y: spiderPos.y + 30), control: silkCtrl); ctx.strokePath()
        ctx.setStrokeColor(NSColor(white: 0.98, alpha: 0.84).cgColor)
        ctx.setLineWidth(1.5)
        ctx.move(to: spiderOrigin); ctx.addQuadCurve(to: CGPoint(x: spiderPos.x + 2, y: spiderPos.y + 30), control: silkCtrl); ctx.strokePath()
        ctx.restoreGState()

        // Emergence contact shadow under notch lip
        ctx.saveGState()
        let shadowGrad = CGGradient(colorsSpace: cs, colors: [NSColor(white: 0, alpha: 0.34).cgColor, NSColor.clear.cgColor] as CFArray, locations: [0, 1])!
        ctx.translateBy(x: spiderOrigin.x, y: notchBot + 1)
        ctx.scaleBy(x: 42, y: 12)
        ctx.drawRadialGradient(shadowGrad, startCenter: .zero, startRadius: 0, endCenter: .zero, endRadius: 1, options: [.drawsAfterEndLocation])
        ctx.restoreGState()

        // Double-boop glass ripple + golden sparkles
        for (rad, alpha, lw) in [(54.0, 0.45, 2.2), (82.0, 0.22, 1.4)] as [(CGFloat, CGFloat, CGFloat)] {
            ctx.setStrokeColor(NSColor(white: 1, alpha: alpha).cgColor)
            ctx.setLineWidth(lw)
            ctx.strokeEllipse(in: CGRect(x: spiderPos.x - rad, y: spiderPos.y - rad, width: rad * 2, height: rad * 2))
        }
        let amberTint = NSColor(srgbRed: 1.0, green: 0.84, blue: 0.42, alpha: 1)
        for (dx, dy, arm, a) in [(-58, 28, 10, 0.92), (56, 36, 9, 0.85), (-44, -48, 8, 0.80), (48, -42, 11, 0.90), (4, 62, 7, 0.72)] as [(CGFloat, CGFloat, CGFloat, CGFloat)] {
            drawSparkleGlint(in: ctx, at: CGPoint(x: spiderPos.x + dx, y: spiderPos.y + dy), arm: arm, tint: amberTint, alpha: a)
        }

        ctx.saveGState()
        ctx.translateBy(x: spiderPos.x, y: spiderPos.y)
        ctx.scaleBy(x: 2.35, y: 2.35)
        ctx.rotate(by: -0.06)
        RealisticSpiderRenderer.draw(in: ctx, pose: .init(
            style: .amber,
            animationTime: 1.6,
            gaitPhase: 2.1,
            lookDirection: CGVector(dx: 0.42, dy: -0.90),
            headYaw: 0.22,
            boopCurlAmount: 0.22,
            isClimbingUp: false,
            isStartled: false
        ))
        ctx.restoreGState()

        // 6b. Emerald Gecko clinging playfully near the right side of the notch
        let geckoPos = CGPoint(x: screenRect.midX + 94, y: notchBot - 82)
        ctx.saveGState()
        ctx.translateBy(x: geckoPos.x, y: geckoPos.y)
        ctx.scaleBy(x: 1.85, y: 1.85)
        RealisticGeckoRenderer.draw(in: ctx, pose: .init(
            style: .emerald,
            animationTime: 2.4,
            gaitPhase: 4.0,
            lookDirection: CGVector(dx: -0.68, dy: -0.73),
            headYaw: -0.26,
            isBlinking: false,
            isBooped: false,
            boopCurlAmount: 0,
            isMoving: true,
            isRetreating: false
        ))
        ctx.restoreGState()

        // Crisp macOS pointer gently booping the spider
        drawMacCursor(in: ctx, tip: CGPoint(x: spiderPos.x + 28, y: spiderPos.y - 18), scale: 1.55)
        ctx.restoreGState()

        // MARK: 7. Authentic Frosted macOS Menu Bar Dropdown (Right Side)
        let menuW: CGFloat = 376
        let menuH: CGFloat = 626
        let menuRect = CGRect(x: screenRect.maxX - menuW - 44, y: screenRect.maxY - menuBarH - menuH - 14, width: menuW, height: menuH)
        let menuPath = CGPath(roundedRect: menuRect, cornerWidth: 16, cornerHeight: 16, transform: nil)

        ctx.saveGState()
        ctx.setShadow(offset: CGSize(width: 0, height: -20), blur: 48, color: NSColor(white: 0, alpha: 0.62).cgColor)
        ctx.setFillColor(NSColor(srgbRed: 0.115, green: 0.128, blue: 0.165, alpha: 0.94).cgColor)
        ctx.addPath(menuPath)
        ctx.fillPath()
        ctx.restoreGState()

        ctx.addPath(menuPath)
        ctx.setStrokeColor(NSColor(white: 1, alpha: 0.18).cgColor)
        ctx.setLineWidth(1.4)
        ctx.strokePath()

        let menuEntries: [(String, String?, Bool, Bool)] = [
            ("Bezel Critter (Notch Spider)", nil, false, true),
            ("---", nil, false, false),
            ("Summon Critter Now", "⌥⌘C", false, false),
            ("Hide in Notch", nil, false, false),
            ("Snooze", "▸", false, false),
            ("Pause in Notch", nil, false, false),
            ("---", nil, false, false),
            ("Critter · Notch Spider", "▸", true, false),
            ("Style · Golden Amber", "▸", false, false),
            ("Frequency · Relaxed (2–4m)", "▸", false, false),
            ("Display · Notch Display", "▸", false, false),
            ("---", nil, false, false),
            ("✓  Peek on Notch Hover", nil, false, false),
            ("✓  Global Shortcut (⌥⌘C)", nil, false, false),
            ("✓  Trackpad Haptic Boop", nil, false, false),
            ("✓  Auto-Hide in Full Screen", nil, false, false),
            ("✓  Launch at Login", nil, false, false),
            ("---", nil, false, false),
            ("Boops: 42 · Zero Idle CPU", nil, false, true)
        ]

        var rowY = menuRect.maxY - 36
        for (label, rightTag, highlighted, dimmed) in menuEntries {
            if label == "---" {
                ctx.setFillColor(NSColor(white: 1, alpha: 0.10).cgColor)
                ctx.fill(CGRect(x: menuRect.minX + 16, y: rowY + 8, width: menuW - 32, height: 1))
                rowY -= 14
                continue
            }
            if highlighted {
                let hi = CGPath(roundedRect: CGRect(x: menuRect.minX + 10, y: rowY - 6, width: menuW - 20, height: 30), cornerWidth: 8, cornerHeight: 8, transform: nil)
                ctx.setFillColor(NSColor(srgbRed: 0.96, green: 0.65, blue: 0.16, alpha: 0.24).cgColor)
                ctx.addPath(hi); ctx.fillPath()
            }
            let textColor = dimmed ? NSColor(white: 0.62, alpha: 0.85) : NSColor(white: 0.95, alpha: 0.95)
            drawText(in: ctx, label, at: CGPoint(x: menuRect.minX + 20, y: rowY), size: 15.5, weight: highlighted ? .semibold : .regular, color: textColor)
            if let rightTag {
                let attr = NSAttributedString(string: rightTag, attributes: [
                    .font: NSFont.systemFont(ofSize: 14, weight: .medium),
                    .foregroundColor: NSColor(white: 0.68, alpha: 0.85)
                ])
                NSGraphicsContext.saveGraphicsState()
                NSGraphicsContext.current = NSGraphicsContext(cgContext: ctx, flipped: false)
                attr.draw(at: CGPoint(x: menuRect.maxX - 20 - attr.size().width, y: rowY + 1))
                NSGraphicsContext.restoreGraphicsState()
            }
            rowY -= 31.5
        }

        // End screen clip
        ctx.restoreGState()

        // Subtle inner screen glass reflection rim
        ctx.addPath(screenPath)
        ctx.setStrokeColor(NSColor(white: 1, alpha: 0.08).cgColor)
        ctx.setLineWidth(1.2)
        ctx.strokePath()

        // MARK: 8. Studio Critter Showcase Strip (Cleanly Below the MacBook Frame!)
        let cardW: CGFloat = 280
        let cardH: CGFloat = 148
        let gap: CGFloat = 24
        let totalStripW = 7 * cardW + 6 * gap
        let stripStartX = (W - totalStripW) * 0.5
        let stripY: CGFloat = 46

        let showcase: [(String, CritterSpecies, CritterStyle, NSColor)] = [
            ("Notch Spider", .spider, .amber, NSColor(srgbRed: 0.96, green: 0.65, blue: 0.16, alpha: 1)),
            ("Notch Gecko", .gecko, .emerald, NSColor(srgbRed: 0.26, green: 0.82, blue: 0.46, alpha: 1)),
            ("Notch Bat", .bat, .natural, NSColor(srgbRed: 0.72, green: 0.66, blue: 0.86, alpha: 1)),
            ("Notch Moth", .moth, .ivory, NSColor(srgbRed: 0.96, green: 0.94, blue: 0.88, alpha: 1)),
            ("Notch Frog", .frog, .emerald, NSColor(srgbRed: 0.34, green: 0.88, blue: 0.54, alpha: 1)),
            ("Hovering Robot", .robot, .bioluminescent, NSColor(srgbRed: 0.28, green: 0.94, blue: 1.0, alpha: 1)),
            ("Notch Deity", .deity, .amber, NSColor(srgbRed: 1.0, green: 0.82, blue: 0.36, alpha: 1))
        ]

        for (i, item) in showcase.enumerated() {
            let cx = stripStartX + CGFloat(i) * (cardW + gap)
            let cardRect = CGRect(x: cx, y: stripY, width: cardW, height: cardH)
            let cardPath = CGPath(roundedRect: cardRect, cornerWidth: 20, cornerHeight: 20, transform: nil)

            ctx.saveGState()
            ctx.setShadow(offset: CGSize(width: 0, height: -10), blur: 24, color: NSColor(white: 0, alpha: 0.45).cgColor)
            ctx.setFillColor(NSColor(srgbRed: 0.068, green: 0.080, blue: 0.112, alpha: 0.92).cgColor)
            ctx.addPath(cardPath)
            ctx.fillPath()
            ctx.restoreGState()

            // Soft accent aura behind each critter
            ctx.saveGState()
            ctx.addPath(cardPath)
            ctx.clip()
            let auraCenter = CGPoint(x: cardRect.midX, y: cardRect.midY + 14)
            let aura = CGGradient(colorsSpace: cs, colors: [item.3.withAlphaComponent(0.18).cgColor, NSColor.clear.cgColor] as CFArray, locations: [0, 1])!
            ctx.drawRadialGradient(aura, startCenter: auraCenter, startRadius: 4, endCenter: auraCenter, endRadius: 72, options: [.drawsBeforeStartLocation])
            ctx.restoreGState()

            ctx.addPath(cardPath)
            ctx.setStrokeColor(NSColor(white: 1, alpha: 0.11).cgColor)
            ctx.setLineWidth(1.2)
            ctx.strokePath()

            // Render actual production critter
            ctx.saveGState()
            ctx.translateBy(x: cardRect.midX, y: cardRect.midY + 16)
            ctx.scaleBy(x: 1.55, y: 1.55)
            switch item.1 {
            case .spider:
                RealisticSpiderRenderer.draw(in: ctx, pose: .init(style: item.2, animationTime: 1.2, gaitPhase: 0, lookDirection: CGVector(dx: 0, dy: -1), headYaw: 0, boopCurlAmount: 0, isClimbingUp: false, isStartled: false))
            case .gecko:
                RealisticGeckoRenderer.draw(in: ctx, pose: .init(style: item.2, animationTime: 1.2, gaitPhase: 0, lookDirection: CGVector(dx: 0, dy: -1), headYaw: 0, isBlinking: false, isBooped: false, boopCurlAmount: 0, isMoving: false, isRetreating: false))
            case .bat:
                RealisticBatRenderer.draw(in: ctx, pose: .init(style: item.2, animationTime: 1.2, lookDirection: CGVector(dx: 0, dy: -1), headYaw: 0, cursorCuriosity: 0.55, isBlinking: false, isBooped: false, isStartled: false))
            case .moth:
                RealisticMothRenderer.draw(in: ctx, pose: .init(style: item.2, animationTime: 0.4, lookDirection: CGVector(dx: 0, dy: -1), headYaw: 0, bankAngle: 0, isBooped: false, isRetreating: false, isStartled: false))
            case .frog:
                RealisticFrogRenderer.draw(in: ctx, pose: .init(style: item.2, animationTime: 1.2, gaitPhase: 0, lookDirection: CGVector(dx: 0, dy: -1), headYaw: 0, isBlinking: false, isBooped: false, boopCurlAmount: 0, isMoving: false))
            case .robot:
                RealisticRobotRenderer.draw(in: ctx, pose: .init(style: item.2, animationTime: 1.2, lookDirection: CGVector(dx: 0, dy: -1), headYaw: 0, bankAngle: 0, isBlinking: false, isBooped: false, isRetreating: false, isStartled: false))
            case .deity:
                RealisticDeityRenderer.draw(in: ctx, pose: .init(style: item.2, animationTime: 1.2, lookDirection: CGVector(dx: 0, dy: -1), headYaw: 0, bankAngle: 0, isBlinking: false, isBooped: false, boopCurlAmount: 0))
            }
            ctx.restoreGState()

            drawCenteredText(
                in: ctx,
                item.0,
                centerX: cardRect.midX,
                y: cardRect.minY + 16,
                size: 16,
                weight: .semibold,
                color: NSColor(white: 0.90, alpha: 0.92)
            )
        }

        savePNG(ctx, to: outURL)
        print("Rendered studio hero image to \(outURL.path)")
    }
}

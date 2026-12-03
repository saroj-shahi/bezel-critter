#!/usr/bin/env swift
import AppKit
import CoreGraphics
import Foundation

// Renders studio-quality macOS brand assets for Bezel Critter using CoreGraphics:
// 1. Assets/HeroBanner.png (1600x900) — composites Assets/AppIcon.png alongside the notch showcase
// 2. Assets/DMGBackground.png (660x400)

let rootDir = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
let assetsDir = rootDir.appendingPathComponent("Assets", isDirectory: true)
try? FileManager.default.createDirectory(at: assetsDir, withIntermediateDirectories: true)

func renderPNG(width: Int, height: Int, to url: URL, draw: (CGContext, CGSize) -> Void) {
    let colorSpace = CGColorSpaceCreateDeviceRGB()
    guard let ctx = CGContext(
        data: nil,
        width: width,
        height: height,
        bitsPerComponent: 8,
        bytesPerRow: 0,
        space: colorSpace,
        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
    ) else {
        fatalError("Failed to create CGContext")
    }

    ctx.setShouldAntialias(true)
    ctx.setAllowsAntialiasing(true)
    ctx.interpolationQuality = .high

    draw(ctx, CGSize(width: width, height: height))

    guard let cgImage = ctx.makeImage() else {
        fatalError("Failed to create CGImage")
    }
    let rep = NSBitmapImageRep(cgImage: cgImage)
    guard let pngData = rep.representation(using: .png, properties: [:]) else {
        fatalError("Failed to encode PNG")
    }
    do {
        try pngData.write(to: url)
        print("Wrote \(url.path)")
    } catch {
        fatalError("Failed to write \(url.path): \(error)")
    }
}

func drawMacroSpider(in ctx: CGContext, scale: CGFloat) {
    ctx.saveGState()
    ctx.scaleBy(x: scale, y: scale)
    ctx.setLineCap(.round)
    ctx.setLineJoin(.round)

    // Cast shadow onto dark glass
    ctx.saveGState()
    ctx.setShadow(
        offset: CGSize(width: 4 * scale, height: -8 * scale),
        blur: 14 * scale,
        color: NSColor(white: 0.0, alpha: 0.55).cgColor
    )

    struct Leg {
        let attachY: CGFloat
        let femurAngle: CGFloat
        let femurLen: CGFloat
        let tibiaBend: CGFloat
        let tibiaLen: CGFloat
        let tarsusBend: CGFloat
        let tarsusLen: CGFloat
        let width: CGFloat
    }

    let legs: [Leg] = [
        Leg(attachY: -4.2, femurAngle: -0.68, femurLen: 9.2, tibiaBend: -0.58, tibiaLen: 8.6, tarsusBend: -0.25, tarsusLen: 4.8, width: 1.95),
        Leg(attachY: -2.6, femurAngle: -0.20, femurLen: 9.8, tibiaBend: -0.65, tibiaLen: 8.8, tarsusBend: -0.22, tarsusLen: 4.6, width: 1.85),
        Leg(attachY: -0.9, femurAngle:  0.30, femurLen: 8.6, tibiaBend: -0.55, tibiaLen: 7.8, tarsusBend: -0.20, tarsusLen: 4.0, width: 1.75),
        Leg(attachY:  0.9, femurAngle:  0.84, femurLen: 9.4, tibiaBend: -0.52, tibiaLen: 8.8, tarsusBend: -0.22, tarsusLen: 4.4, width: 1.85)
    ]

    let legBase = NSColor(srgbRed: 0.72, green: 0.44, blue: 0.12, alpha: 1).cgColor
    let legHighlight = NSColor(srgbRed: 0.99, green: 0.82, blue: 0.42, alpha: 0.95).cgColor
    let legTip = NSColor(srgbRed: 0.46, green: 0.25, blue: 0.06, alpha: 1).cgColor

    for leg in legs {
        for side in [-1.0 as CGFloat, 1.0 as CGFloat] {
            let coxa = CGPoint(x: side * 3.4, y: leg.attachY)
            let knee = CGPoint(
                x: coxa.x + side * cos(leg.femurAngle) * leg.femurLen,
                y: coxa.y + sin(leg.femurAngle) * leg.femurLen
            )
            let tibiaAngle = leg.femurAngle + leg.tibiaBend
            let ankle = CGPoint(
                x: knee.x + side * cos(tibiaAngle) * leg.tibiaLen,
                y: knee.y + sin(tibiaAngle) * leg.tibiaLen
            )
            let tarsusAngle = tibiaAngle + leg.tarsusBend
            let tip = CGPoint(
                x: ankle.x + side * cos(tarsusAngle) * leg.tarsusLen,
                y: ankle.y + sin(tarsusAngle) * leg.tarsusLen
            )

            ctx.setStrokeColor(legBase)
            ctx.setLineWidth(leg.width)
            ctx.move(to: coxa)
            ctx.addLine(to: knee)
            ctx.strokePath()

            ctx.setStrokeColor(legHighlight)
            ctx.setLineWidth(leg.width * 0.42)
            ctx.move(to: CGPoint(x: coxa.x, y: coxa.y + 0.35))
            ctx.addLine(to: CGPoint(x: knee.x, y: knee.y + 0.35))
            ctx.strokePath()

            ctx.setStrokeColor(legBase)
            ctx.setLineWidth(leg.width * 0.68)
            ctx.move(to: knee)
            ctx.addLine(to: ankle)
            ctx.strokePath()

            ctx.setStrokeColor(legHighlight)
            ctx.setLineWidth(leg.width * 0.24)
            ctx.move(to: knee)
            ctx.addLine(to: ankle)
            ctx.strokePath()

            ctx.setStrokeColor(legTip)
            ctx.setLineWidth(leg.width * 0.42)
            ctx.move(to: ankle)
            ctx.addLine(to: tip)
            ctx.strokePath()

            ctx.setFillColor(legBase)
            ctx.fillEllipse(in: CGRect(x: knee.x - 1.0, y: knee.y - 1.0, width: 2.0, height: 2.0))
        }
    }

    // Pedipalps
    ctx.setStrokeColor(NSColor(srgbRed: 0.80, green: 0.54, blue: 0.18, alpha: 1).cgColor)
    ctx.setLineWidth(1.4)
    for side in [-1.0 as CGFloat, 1.0 as CGFloat] {
        ctx.move(to: CGPoint(x: side * 2.1, y: -6.8))
        ctx.addQuadCurve(to: CGPoint(x: side * 2.3, y: -10.2), control: CGPoint(x: side * 3.3, y: -8.6))
        ctx.strokePath()
    }

    // Abdomen
    let abdRect = CGRect(x: -6.0, y: 1.0, width: 12.0, height: 13.2)
    ctx.saveGState()
    ctx.addPath(CGPath(ellipseIn: abdRect, transform: nil))
    ctx.clip()
    let abdColors = [
        NSColor(srgbRed: 1.00, green: 0.82, blue: 0.38, alpha: 1).cgColor,
        NSColor(srgbRed: 0.80, green: 0.49, blue: 0.13, alpha: 1).cgColor,
        NSColor(srgbRed: 0.36, green: 0.18, blue: 0.04, alpha: 1).cgColor
    ] as CFArray
    if let grad = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: abdColors, locations: [0.0, 0.55, 1.0]) {
        ctx.drawRadialGradient(
            grad,
            startCenter: CGPoint(x: -2.0, y: 9.2),
            startRadius: 0.6,
            endCenter: CGPoint(x: 0, y: 7.4),
            endRadius: 8.5,
            options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
        )
    }
    ctx.setStrokeColor(NSColor(srgbRed: 0.28, green: 0.13, blue: 0.03, alpha: 0.65).cgColor)
    ctx.setLineWidth(1.1)
    for i in 0..<3 {
        let y = 4.6 + CGFloat(i) * 2.5
        let w: CGFloat = 2.7 - CGFloat(i) * 0.45
        ctx.move(to: CGPoint(x: -w, y: y - 0.8))
        ctx.addLine(to: CGPoint(x: 0, y: y + 0.7))
        ctx.addLine(to: CGPoint(x: w, y: y - 0.8))
        ctx.strokePath()
    }
    ctx.restoreGState()
    ctx.setStrokeColor(NSColor(srgbRed: 1.0, green: 0.86, blue: 0.50, alpha: 0.6).cgColor)
    ctx.setLineWidth(0.7)
    ctx.strokeEllipse(in: abdRect)

    // Cephalothorax
    let cephRect = CGRect(x: -4.9, y: -7.9, width: 9.8, height: 10.0)
    ctx.saveGState()
    ctx.addPath(CGPath(ellipseIn: cephRect, transform: nil))
    ctx.clip()
    let cephColors = [
        NSColor(srgbRed: 0.96, green: 0.72, blue: 0.30, alpha: 1).cgColor,
        NSColor(srgbRed: 0.66, green: 0.38, blue: 0.10, alpha: 1).cgColor,
        NSColor(srgbRed: 0.30, green: 0.15, blue: 0.04, alpha: 1).cgColor
    ] as CFArray
    if let grad = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: cephColors, locations: [0.0, 0.52, 1.0]) {
        ctx.drawRadialGradient(
            grad,
            startCenter: CGPoint(x: -1.5, y: -1.6),
            startRadius: 0.5,
            endCenter: CGPoint(x: 0, y: -2.9),
            endRadius: 6.5,
            options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
        )
    }
    ctx.restoreGState()
    ctx.setStrokeColor(NSColor(srgbRed: 1.0, green: 0.86, blue: 0.50, alpha: 0.55).cgColor)
    ctx.setLineWidth(0.65)
    ctx.strokeEllipse(in: cephRect)

    // Glossy obsidian eyes
    let eyes: [(CGFloat, CGFloat, CGFloat)] = [
        (-1.6, -6.9, 1.45), (1.6, -6.9, 1.45),
        (-3.35, -6.1, 0.90), (3.35, -6.1, 0.90),
        (-3.8, -4.5, 0.58), (3.8, -4.5, 0.58)
    ]
    for (ex, ey, er) in eyes {
        ctx.setFillColor(NSColor(srgbRed: 0.03, green: 0.025, blue: 0.03, alpha: 1).cgColor)
        ctx.fillEllipse(in: CGRect(x: ex - er, y: ey - er, width: er * 2, height: er * 2))
        let gr = er * 0.35
        ctx.setFillColor(NSColor(white: 1.0, alpha: 0.95).cgColor)
        ctx.fillEllipse(in: CGRect(x: ex - er * 0.3 - gr, y: ey + er * 0.3 - gr, width: gr * 2, height: gr * 2))
    }

    ctx.restoreGState() // end shadow
    ctx.restoreGState()
}

func drawMacroGecko(in ctx: CGContext, scale: CGFloat) {
    ctx.saveGState()
    ctx.scaleBy(x: scale, y: scale)
    ctx.setLineCap(.round)
    ctx.setLineJoin(.round)

    ctx.saveGState()
    ctx.setShadow(
        offset: CGSize(width: 3 * scale, height: -5 * scale),
        blur: 10 * scale,
        color: NSColor(white: 0.0, alpha: 0.45).cgColor
    )

    let spine: [(CGPoint, CGFloat)] = [
        (CGPoint(x: -1.8, y: -16.5), 1.6),
        (CGPoint(x: -1.0, y: -12.6), 3.8),
        (CGPoint(x: -0.2, y:  -9.0), 2.5),
        (CGPoint(x:  0.6, y:  -5.2), 3.9),
        (CGPoint(x:  1.1, y:  -1.0), 4.5),
        (CGPoint(x:  0.5, y:   3.4), 4.2),
        (CGPoint(x: -0.6, y:   7.4), 3.3),
        (CGPoint(x: -1.6, y:  11.0), 2.4),
        (CGPoint(x: -1.9, y:  14.4), 1.9),
        (CGPoint(x: -1.0, y:  17.8), 1.45),
        (CGPoint(x:  0.8, y:  21.0), 1.05),
        (CGPoint(x:  2.4, y:  23.8), 0.70),
        (CGPoint(x:  3.6, y:  26.4), 0.35)
    ]

    let limbColor = NSColor(srgbRed: 0.22, green: 0.76, blue: 0.34, alpha: 1).cgColor
    let padColor = NSColor(srgbRed: 0.56, green: 0.96, blue: 0.58, alpha: 1).cgColor

    func drawFoot(attach: CGPoint, side: CGFloat, isFront: Bool) {
        let uAng: CGFloat = isFront ? -0.35 : 0.45
        let lAng: CGFloat = isFront ? -1.05 : -0.25
        let elbow = CGPoint(x: attach.x + side * cos(uAng) * 5.4, y: attach.y + sin(uAng) * 5.4)
        let foot = CGPoint(x: elbow.x + side * cos(lAng) * 4.6, y: elbow.y + sin(lAng) * 4.6)

        ctx.setStrokeColor(limbColor)
        ctx.setLineWidth(2.4)
        ctx.move(to: attach)
        ctx.addLine(to: elbow)
        ctx.strokePath()
        ctx.setLineWidth(1.9)
        ctx.move(to: elbow)
        ctx.addLine(to: foot)
        ctx.strokePath()

        let baseAng = atan2(foot.y - elbow.y, foot.x - elbow.x)
        let offsets: [CGFloat] = [-0.95, -0.45, 0, 0.45, 0.9]
        let lens: [CGFloat] = [2.2, 2.7, 3.0, 2.7, 2.1]
        for (i, off) in offsets.enumerated() {
            let a = baseAng + off
            let tip = CGPoint(x: foot.x + cos(a) * lens[i], y: foot.y + sin(a) * lens[i])
            ctx.setStrokeColor(limbColor)
            ctx.setLineWidth(0.95)
            ctx.move(to: foot)
            ctx.addLine(to: tip)
            ctx.strokePath()
            ctx.setFillColor(padColor)
            ctx.fillEllipse(in: CGRect(x: tip.x - 0.75, y: tip.y - 0.75, width: 1.5, height: 1.5))
        }
    }

    drawFoot(attach: spine[3].0, side: -1, isFront: true)
    drawFoot(attach: spine[3].0, side:  1, isFront: true)
    drawFoot(attach: spine[6].0, side: -1, isFront: false)
    drawFoot(attach: spine[6].0, side:  1, isFront: false)

    var leftEdge: [CGPoint] = []
    var rightEdge: [CGPoint] = []
    for i in 0..<spine.count {
        let curr = spine[i].0
        let prev = spine[max(0, i - 1)].0
        let next = spine[min(spine.count - 1, i + 1)].0
        let tx = next.x - prev.x
        let ty = next.y - prev.y
        let len = max(0.001, hypot(tx, ty))
        let nx = -ty / len
        let ny = tx / len
        let r = spine[i].1
        leftEdge.append(CGPoint(x: curr.x + nx * r, y: curr.y + ny * r))
        rightEdge.append(CGPoint(x: curr.x - nx * r, y: curr.y - ny * r))
    }

    let path = CGMutablePath()
    path.move(to: CGPoint(x: spine[0].0.x, y: spine[0].0.y - 1.4))
    for p in leftEdge { path.addLine(to: p) }
    path.addLine(to: CGPoint(x: spine.last!.0.x, y: spine.last!.0.y + 0.8))
    for p in rightEdge.reversed() { path.addLine(to: p) }
    path.closeSubpath()

    ctx.saveGState()
    ctx.addPath(path)
    ctx.clip()
    let bodyColors = [
        NSColor(srgbRed: 0.48, green: 0.96, blue: 0.44, alpha: 1).cgColor,
        NSColor(srgbRed: 0.20, green: 0.76, blue: 0.32, alpha: 1).cgColor,
        NSColor(srgbRed: 0.09, green: 0.42, blue: 0.18, alpha: 1).cgColor
    ] as CFArray
    if let grad = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: bodyColors, locations: [0.0, 0.55, 1.0]) {
        ctx.drawLinearGradient(grad, start: CGPoint(x: -7, y: -12), end: CGPoint(x: 8, y: 18), options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
    }
    ctx.restoreGState()

    ctx.addPath(path)
    ctx.setStrokeColor(NSColor(srgbRed: 0.58, green: 1.0, blue: 0.56, alpha: 0.65).cgColor)
    ctx.setLineWidth(0.75)
    ctx.strokePath()

    // Crimson-orange day-gecko dorsal spots
    for i in 3...8 {
        let p = spine[i].0
        let r = spine[i].1 * 0.28
        ctx.setFillColor(NSColor(srgbRed: 0.96, green: 0.34, blue: 0.18, alpha: 0.88).cgColor)
        ctx.fillEllipse(in: CGRect(x: p.x - r, y: p.y - r * 0.8, width: r * 2, height: r * 1.6))
    }

    // Golden slit eyes
    let head = spine[1].0
    for side in [-1.0 as CGFloat, 1.0 as CGFloat] {
        let ex = head.x + side * 2.55
        let ey = head.y
        ctx.setFillColor(NSColor(srgbRed: 0.98, green: 0.82, blue: 0.24, alpha: 1).cgColor)
        ctx.fillEllipse(in: CGRect(x: ex - 1.55, y: ey - 1.55, width: 3.1, height: 3.1))
        ctx.setFillColor(NSColor(white: 0.04, alpha: 1).cgColor)
        ctx.fillEllipse(in: CGRect(x: ex - 0.38, y: ey - 0.95, width: 0.76, height: 1.9))
        ctx.setFillColor(NSColor(white: 1.0, alpha: 0.92).cgColor)
        ctx.fillEllipse(in: CGRect(x: ex - 0.65, y: ey + 0.35, width: 0.65, height: 0.65))
    }

    ctx.restoreGState()
    ctx.restoreGState()
}

// MARK: - 1. GitHub README HeroBanner.png (1600x900)
renderPNG(width: 1600, height: 900, to: assetsDir.appendingPathComponent("HeroBanner.png")) { ctx, size in
    // Deep studio obsidian background
    let bgColors = [
        NSColor(srgbRed: 0.085, green: 0.10, blue: 0.135, alpha: 1).cgColor,
        NSColor(srgbRed: 0.045, green: 0.055, blue: 0.075, alpha: 1).cgColor
    ] as CFArray
    if let bgGrad = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: bgColors, locations: [0.0, 1.0]) {
        ctx.drawRadialGradient(
            bgGrad,
            startCenter: CGPoint(x: 800, y: 740),
            startRadius: 80,
            endCenter: CGPoint(x: 800, y: 450),
            endRadius: 960,
            options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
        )
    }

    // Subtle amber glow (left) and emerald glow (right)
    if let amberGlow = CGGradient(
        colorsSpace: CGColorSpaceCreateDeviceRGB(),
        colors: [NSColor(srgbRed: 0.95, green: 0.68, blue: 0.24, alpha: 0.14).cgColor, NSColor.clear.cgColor] as CFArray,
        locations: [0.0, 1.0]
    ) {
        ctx.drawRadialGradient(amberGlow, startCenter: CGPoint(x: 640, y: 540), startRadius: 10, endCenter: CGPoint(x: 640, y: 540), endRadius: 340, options: [])
    }
    if let emeraldGlow = CGGradient(
        colorsSpace: CGColorSpaceCreateDeviceRGB(),
        colors: [NSColor(srgbRed: 0.25, green: 0.85, blue: 0.45, alpha: 0.13).cgColor, NSColor.clear.cgColor] as CFArray,
        locations: [0.0, 1.0]
    ) {
        ctx.drawRadialGradient(emeraldGlow, startCenter: CGPoint(x: 960, y: 620), startRadius: 10, endCenter: CGPoint(x: 960, y: 620), endRadius: 320, options: [])
    }

    // MacBook Pro top screen bezel & notch frame
    let screenRect = CGRect(x: 150, y: 310, width: 1300, height: 590)
    let screenPath = CGPath(roundedRect: screenRect, cornerWidth: 32, cornerHeight: 32, transform: nil)
    ctx.saveGState()
    ctx.addPath(screenPath)
    ctx.clip()

    // Subtle dark desktop glass inside screen
    ctx.setFillColor(NSColor(srgbRed: 0.09, green: 0.11, blue: 0.15, alpha: 1).cgColor)
    ctx.fill(screenRect)

    // Translucent macOS menu bar strip
    ctx.setFillColor(NSColor(white: 1.0, alpha: 0.06).cgColor)
    ctx.fill(CGRect(x: screenRect.minX, y: screenRect.maxY - 64, width: screenRect.width, height: 64))

    // Hardware Notch Cutout
    let notchW: CGFloat = 380
    let notchH: CGFloat = 78
    let notchX = 800 - notchW / 2
    let notchBottom = screenRect.maxY - notchH
    let notchRect = CGRect(x: notchX, y: notchBottom, width: notchW, height: notchH + 20)
    let notchPath = CGPath(roundedRect: notchRect, cornerWidth: 24, cornerHeight: 24, transform: nil)
    ctx.setFillColor(NSColor(srgbRed: 0.015, green: 0.018, blue: 0.022, alpha: 1).cgColor)
    ctx.addPath(notchPath)
    ctx.fillPath()

    // Camera lens glint
    ctx.setFillColor(NSColor(srgbRed: 0.12, green: 0.20, blue: 0.34, alpha: 1).cgColor)
    ctx.fillEllipse(in: CGRect(x: 790, y: notchBottom + 28, width: 20, height: 20))
    ctx.setFillColor(NSColor(srgbRed: 0.55, green: 0.80, blue: 1.0, alpha: 0.7).cgColor)
    ctx.fillEllipse(in: CGRect(x: 794, y: notchBottom + 38, width: 5, height: 5))

    // Clip creatures emerging from below the notch
    ctx.saveGState()
    ctx.clip(to: CGRect(x: screenRect.minX, y: screenRect.minY, width: screenRect.width, height: notchBottom + 2 - screenRect.minY))

    // Spider silk thread (left side of notch)
    ctx.setStrokeColor(NSColor(white: 0.98, alpha: 0.72).cgColor)
    ctx.setLineWidth(2.2)
    ctx.move(to: CGPoint(x: 685, y: notchBottom + 4))
    ctx.addQuadCurve(to: CGPoint(x: 672, y: 590), control: CGPoint(x: 688, y: 695))
    ctx.strokePath()

    // Realistic Golden-Amber Spider
    ctx.saveGState()
    ctx.translateBy(x: 672, y: 545)
    ctx.rotate(by: 0.08)
    drawMacroSpider(in: ctx, scale: 5.4)
    ctx.restoreGState()

    // Realistic Emerald Gecko clinging down from right side of notch
    ctx.saveGState()
    ctx.translateBy(x: 920, y: 710)
    ctx.rotate(by: -0.10)
    drawMacroGecko(in: ctx, scale: 4.8)
    ctx.restoreGState()

    ctx.restoreGState() // end notch clip
    ctx.restoreGState() // end screen clip

    // Subtle bezel border stroke
    ctx.addPath(screenPath)
    ctx.setStrokeColor(NSColor(white: 1.0, alpha: 0.14).cgColor)
    ctx.setLineWidth(2.0)
    ctx.strokePath()

    // App Icon + Crisp Typography lockup below the MacBook bezel
    NSGraphicsContext.saveGraphicsState()
    let nsCtx = NSGraphicsContext(cgContext: ctx, flipped: false)
    NSGraphicsContext.current = nsCtx

    let titleAttrs: [NSAttributedString.Key: Any] = [
        .font: NSFont.systemFont(ofSize: 66, weight: .bold),
        .foregroundColor: NSColor(srgbRed: 0.96, green: 0.97, blue: 0.99, alpha: 1),
        .kern: -1.6
    ]
    let titleStr = NSAttributedString(string: "Bezel Critter", attributes: titleAttrs)
    let titleSize = titleStr.size()

    let subAttrs: [NSAttributedString.Key: Any] = [
        .font: NSFont.systemFont(ofSize: 25, weight: .regular),
        .foregroundColor: NSColor(srgbRed: 0.64, green: 0.70, blue: 0.79, alpha: 1)
    ]
    let subStr = NSAttributedString(
        string: "A tiny realistic spider or gecko living inside your MacBook notch.",
        attributes: subAttrs
    )
    let subSize = subStr.size()

    let iconSize: CGFloat = 148
    let gap: CGFloat = 24
    let textBlockWidth = max(titleSize.width, subSize.width)
    let lockupWidth = iconSize + gap + textBlockWidth
    let startX = (size.width - lockupWidth) / 2

    if let iconImg = NSImage(contentsOf: assetsDir.appendingPathComponent("AppIcon.png")),
       let iconCG = iconImg.cgImage(forProposedRect: nil, context: nil, hints: nil) {
        ctx.draw(iconCG, in: CGRect(x: startX, y: 92, width: iconSize, height: iconSize))
    }

    titleStr.draw(at: CGPoint(x: startX + iconSize + gap, y: 160))
    subStr.draw(at: CGPoint(x: startX + iconSize + gap + 2, y: 118))

    NSGraphicsContext.restoreGraphicsState()
}

// MARK: - 3. DMGBackground.png (660x400)
renderPNG(width: 660, height: 400, to: assetsDir.appendingPathComponent("DMGBackground.png")) { ctx, size in
    let bgColors = [
        NSColor(srgbRed: 0.10, green: 0.12, blue: 0.16, alpha: 1).cgColor,
        NSColor(srgbRed: 0.055, green: 0.065, blue: 0.09, alpha: 1).cgColor
    ] as CFArray
    if let grad = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: bgColors, locations: [0.0, 1.0]) {
        ctx.drawLinearGradient(grad, start: CGPoint(x: 0, y: size.height), end: CGPoint(x: 0, y: 0), options: [])
    }

    // Subtle centered arrow cue for drag-to-Applications
    ctx.setStrokeColor(NSColor(white: 1.0, alpha: 0.30).cgColor)
    ctx.setLineWidth(3.0)
    ctx.setLineCap(.round)
    ctx.setLineJoin(.round)
    ctx.move(to: CGPoint(x: 295, y: 205))
    ctx.addLine(to: CGPoint(x: 365, y: 205))
    ctx.move(to: CGPoint(x: 348, y: 221))
    ctx.addLine(to: CGPoint(x: 365, y: 205))
    ctx.addLine(to: CGPoint(x: 348, y: 189))
    ctx.strokePath()

    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(cgContext: ctx, flipped: false)
    let labelAttrs: [NSAttributedString.Key: Any] = [
        .font: NSFont.systemFont(ofSize: 15, weight: .medium),
        .foregroundColor: NSColor(white: 0.78, alpha: 0.85)
    ]
    let label = NSAttributedString(string: "Drag Bezel Critter to Applications", attributes: labelAttrs)
    let sz = label.size()
    label.draw(at: CGPoint(x: (size.width - sz.width) / 2, y: 42))
    NSGraphicsContext.restoreGraphicsState()
}

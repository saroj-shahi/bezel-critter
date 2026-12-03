import AppKit
import CoreGraphics

public enum RealisticFrogRenderer {
    public struct Pose {
        public let style: CritterStyle
        public let animationTime: TimeInterval
        public let gaitPhase: CGFloat
        public let lookDirection: CGVector
        public let headYaw: CGFloat
        public let isBlinking: Bool
        public let isBooped: Bool
        public let boopCurlAmount: CGFloat
        public let isMoving: Bool
    }

    private struct Palette {
        let skinGrad: [NSColor]
        let limbColor: NSColor
        let toePad: NSColor
        let throatSac: NSColor
        let iris: NSColor
        let rimStroke: NSColor
        let shadowColor: NSColor

        static func forStyle(_ style: CritterStyle) -> Palette {
            switch style {
            case .natural:
                // Red-eyed / Emerald glass tree frog
                return Palette(
                    skinGrad: [
                        NSColor(srgbRed: 0.44, green: 0.86, blue: 0.34, alpha: 1),
                        NSColor(srgbRed: 0.22, green: 0.64, blue: 0.24, alpha: 1),
                        NSColor(srgbRed: 0.10, green: 0.38, blue: 0.14, alpha: 1)
                    ],
                    limbColor: NSColor(srgbRed: 0.24, green: 0.66, blue: 0.26, alpha: 1),
                    toePad: NSColor(srgbRed: 0.98, green: 0.58, blue: 0.18, alpha: 0.98),
                    throatSac: NSColor(srgbRed: 0.84, green: 0.96, blue: 0.66, alpha: 0.85),
                    iris: NSColor(srgbRed: 0.96, green: 0.28, blue: 0.18, alpha: 1),
                    rimStroke: NSColor(srgbRed: 0.64, green: 0.98, blue: 0.52, alpha: 0.55),
                    shadowColor: NSColor(white: 0, alpha: 0.34)
                )
            case .ivory:
                // Translucent pearl glass frog — pops on dark screens
                return Palette(
                    skinGrad: [
                        NSColor(srgbRed: 0.98, green: 0.98, blue: 0.94, alpha: 1),
                        NSColor(srgbRed: 0.84, green: 0.88, blue: 0.82, alpha: 1),
                        NSColor(srgbRed: 0.64, green: 0.70, blue: 0.64, alpha: 1)
                    ],
                    limbColor: NSColor(srgbRed: 0.84, green: 0.88, blue: 0.82, alpha: 1),
                    toePad: NSColor(srgbRed: 0.98, green: 0.94, blue: 0.84, alpha: 0.98),
                    throatSac: NSColor(srgbRed: 1.00, green: 0.99, blue: 0.96, alpha: 0.90),
                    iris: NSColor(srgbRed: 0.94, green: 0.74, blue: 0.24, alpha: 1),
                    rimStroke: NSColor(srgbRed: 0.48, green: 0.52, blue: 0.48, alpha: 0.48),
                    shadowColor: NSColor(white: 0, alpha: 0.38)
                )
            case .amber:
                // Golden dart frog
                return Palette(
                    skinGrad: [
                        NSColor(srgbRed: 1.00, green: 0.84, blue: 0.24, alpha: 1),
                        NSColor(srgbRed: 0.90, green: 0.58, blue: 0.12, alpha: 1),
                        NSColor(srgbRed: 0.58, green: 0.32, blue: 0.06, alpha: 1)
                    ],
                    limbColor: NSColor(srgbRed: 0.86, green: 0.56, blue: 0.12, alpha: 1),
                    toePad: NSColor(srgbRed: 1.00, green: 0.88, blue: 0.44, alpha: 0.98),
                    throatSac: NSColor(srgbRed: 1.00, green: 0.92, blue: 0.56, alpha: 0.85),
                    iris: NSColor(srgbRed: 0.12, green: 0.08, blue: 0.06, alpha: 1),
                    rimStroke: NSColor(srgbRed: 1.00, green: 0.90, blue: 0.48, alpha: 0.60),
                    shadowColor: NSColor(white: 0, alpha: 0.36)
                )
            case .emerald:
                // Electric lime-jade rainforest tree frog
                return Palette(
                    skinGrad: [
                        NSColor(srgbRed: 0.46, green: 0.98, blue: 0.52, alpha: 1),
                        NSColor(srgbRed: 0.16, green: 0.78, blue: 0.36, alpha: 1),
                        NSColor(srgbRed: 0.06, green: 0.44, blue: 0.22, alpha: 1)
                    ],
                    limbColor: NSColor(srgbRed: 0.18, green: 0.78, blue: 0.38, alpha: 1),
                    toePad: NSColor(srgbRed: 0.58, green: 1.00, blue: 0.68, alpha: 0.98),
                    throatSac: NSColor(srgbRed: 0.76, green: 1.00, blue: 0.76, alpha: 0.88),
                    iris: NSColor(srgbRed: 1.00, green: 0.80, blue: 0.18, alpha: 1),
                    rimStroke: NSColor(srgbRed: 0.62, green: 1.00, blue: 0.68, alpha: 0.62),
                    shadowColor: NSColor(white: 0, alpha: 0.34)
                )
            case .bioluminescent:
                // Deep sapphire-cyan bio-frog with glowing suction pads
                return Palette(
                    skinGrad: [
                        NSColor(srgbRed: 0.24, green: 0.86, blue: 0.96, alpha: 1),
                        NSColor(srgbRed: 0.08, green: 0.34, blue: 0.48, alpha: 1),
                        NSColor(srgbRed: 0.03, green: 0.14, blue: 0.24, alpha: 1)
                    ],
                    limbColor: NSColor(srgbRed: 0.12, green: 0.46, blue: 0.58, alpha: 1),
                    toePad: NSColor(srgbRed: 0.50, green: 0.98, blue: 1.00, alpha: 0.98),
                    throatSac: NSColor(srgbRed: 0.48, green: 0.98, blue: 1.00, alpha: 0.78),
                    iris: NSColor(srgbRed: 0.64, green: 1.00, blue: 1.00, alpha: 1),
                    rimStroke: NSColor(srgbRed: 0.46, green: 0.98, blue: 1.00, alpha: 0.88),
                    shadowColor: NSColor(srgbRed: 0.24, green: 0.92, blue: 1.00, alpha: 0.44)
                )
            }
        }
    }

    /// Draws a realistic tree frog clinging head-down to the screen glass (+Y is hind legs, -Y is snout).
    public static func draw(in context: CGContext, pose: Pose) {
        let palette = Palette.forStyle(pose.style)
        let t = CGFloat(pose.animationTime)
        let throatPulse = 1.0 + sin(t * 3.4) * 0.08

        context.saveGState()
        context.setShouldAntialias(true)
        context.setLineCap(.round)
        context.setLineJoin(.round)

        context.rotate(by: pose.headYaw * 0.28)

        context.saveGState()
        context.setShadow(
            offset: pose.style == .bioluminescent ? .zero : CGSize(width: 2.0, height: -3.5),
            blur: pose.style == .bioluminescent ? 7.5 : 4.5,
            color: palette.shadowColor.cgColor
        )

        // 1. Folded muscular hind legs + front clinging legs with big suction-cup toe pads!
        for side in [-1.0 as CGFloat, 1.0 as CGFloat] {
            let phase = pose.gaitPhase + (side > 0 ? 0 : .pi)
            let stride = pose.isMoving ? sin(phase) : 0

            // Hind leg (thigh folded out & up, shin tucked, splayed 4-toe suction foot)
            let hip = CGPoint(x: side * 5.0, y: 7.5)
            let knee = CGPoint(x: side * 14.5, y: 11.5 + stride * 2.5)
            let ankle = CGPoint(x: side * 10.5, y: 3.5 + stride * 2.0)
            let hindFoot = CGPoint(x: side * 15.5, y: 1.5 + stride * 2.5)

            context.setStrokeColor(palette.limbColor.cgColor)
            context.setLineWidth(4.0)
            context.move(to: hip)
            context.addLine(to: knee)
            context.strokePath()
            context.setLineWidth(2.8)
            context.move(to: knee)
            context.addLine(to: ankle)
            context.strokePath()
            context.setLineWidth(2.2)
            context.move(to: ankle)
            context.addLine(to: hindFoot)
            context.strokePath()
            drawSuctionToes(in: context, from: hindFoot, baseAngle: atan2(hindFoot.y - ankle.y, hindFoot.x - ankle.x), palette: palette)

            // Front leg reaching downward-outward to grip the glass
            let shoulder = CGPoint(x: side * 6.0, y: -3.5)
            let elbow = CGPoint(x: side * 12.2, y: -6.5 - stride * 2.0)
            let frontFoot = CGPoint(x: side * 11.2, y: -12.5 - stride * 2.5)

            context.setStrokeColor(palette.limbColor.cgColor)
            context.setLineWidth(2.8)
            context.move(to: shoulder)
            context.addLine(to: elbow)
            context.strokePath()
            context.setLineWidth(2.2)
            context.move(to: elbow)
            context.addLine(to: frontFoot)
            context.strokePath()
            drawSuctionToes(in: context, from: frontFoot, baseAngle: atan2(frontFoot.y - elbow.y, frontFoot.x - elbow.x), palette: palette)
        }

        // 2. Quick snappy pink frog tongue on boop!
        if pose.isBooped && pose.boopCurlAmount > 0.35 {
            let ext = sin(((pose.boopCurlAmount - 0.35) / 0.65) * .pi) * 12.0
            let tip = CGPoint(x: sin(pose.headYaw) * ext, y: -12.5 - cos(pose.headYaw) * ext)
            context.setStrokeColor(NSColor(srgbRed: 0.96, green: 0.44, blue: 0.56, alpha: 0.96).cgColor)
            context.setLineWidth(2.1)
            context.move(to: CGPoint(x: 0, y: -12.0))
            context.addLine(to: tip)
            context.strokePath()
            context.setFillColor(NSColor(srgbRed: 0.98, green: 0.52, blue: 0.62, alpha: 1).cgColor)
            context.fillEllipse(in: CGRect(x: tip.x - 1.8, y: tip.y - 1.8, width: 3.6, height: 3.6))
        }

        // 3. Sleek sculpted amphibian torso + head
        let bodyRect = CGRect(x: -9.0, y: -11.5, width: 18.0, height: 22.5)
        context.saveGState()
        context.addEllipse(in: bodyRect)
        context.clip()

        let gradColors = palette.skinGrad.map(\.cgColor) as CFArray
        if let grad = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: gradColors, locations: [0.0, 0.55, 1.0]) {
            context.drawRadialGradient(
                grad,
                startCenter: CGPoint(x: -2.8, y: 2.0),
                startRadius: 1.0,
                endCenter: CGPoint(x: 0, y: 0),
                endRadius: 13.5,
                options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
            )
        }
        // Subtle glossy wet amphibian highlight along back
        context.setFillColor(NSColor(white: 1.0, alpha: 0.22).cgColor)
        context.fillEllipse(in: CGRect(x: -3.2, y: -3.0, width: 3.2, height: 9.0))
        context.restoreGState()

        context.setStrokeColor(palette.rimStroke.cgColor)
        context.setLineWidth(0.8)
        context.strokeEllipse(in: bodyRect)

        // Pulsing vocal throat sac visible near chin
        let throatW = 7.6 * throatPulse
        let throatH = 4.2 * throatPulse
        context.setFillColor(palette.throatSac.cgColor)
        context.fillEllipse(in: CGRect(x: -throatW / 2, y: -12.6, width: throatW, height: throatH))

        // 4. Big bulging tree-frog eyes
        for side in [-1.0 as CGFloat, 1.0 as CGFloat] {
            let ex = side * 5.8
            let ey: CGFloat = -7.8
            let r: CGFloat = 3.1

            context.setFillColor(palette.limbColor.cgColor)
            context.fillEllipse(in: CGRect(x: ex - r - 0.5, y: ey - r - 0.5, width: (r + 0.5) * 2, height: (r + 0.5) * 2))

            if pose.isBlinking {
                context.setFillColor(palette.skinGrad[1].cgColor)
                context.fillEllipse(in: CGRect(x: ex - r, y: ey - r, width: r * 2, height: r * 2))
            } else {
                context.setFillColor(palette.iris.cgColor)
                context.fillEllipse(in: CGRect(x: ex - r, y: ey - r, width: r * 2, height: r * 2))

                let px = ex + pose.lookDirection.dx * 0.7
                let py = ey + pose.lookDirection.dy * 0.6
                context.setFillColor(NSColor(white: 0.04, alpha: 0.96).cgColor)
                context.fillEllipse(in: CGRect(x: px - 1.1, y: py - 1.5, width: 2.2, height: 3.0))

                context.setFillColor(NSColor(white: 1.0, alpha: 0.94).cgColor)
                context.fillEllipse(in: CGRect(x: ex - 1.3, y: ey + 0.7, width: 1.3, height: 1.3))
            }
        }

        context.restoreGState()
        context.restoreGState()
    }

    private static func drawSuctionToes(in context: CGContext, from foot: CGPoint, baseAngle: CGFloat, palette: Palette) {
        let offsets: [CGFloat] = [-0.72, -0.24, 0.24, 0.72]
        for off in offsets {
            let a = baseAngle + off
            let tip = CGPoint(x: foot.x + cos(a) * 3.8, y: foot.y + sin(a) * 3.8)
            context.setStrokeColor(palette.limbColor.cgColor)
            context.setLineWidth(1.1)
            context.move(to: foot)
            context.addLine(to: tip)
            context.strokePath()

            // Round adhesive tree-frog suction cup pad
            context.setFillColor(palette.toePad.cgColor)
            context.fillEllipse(in: CGRect(x: tip.x - 1.15, y: tip.y - 1.15, width: 2.3, height: 2.3))
        }
    }
}

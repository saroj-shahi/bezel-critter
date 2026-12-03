import AppKit
import CoreGraphics

public enum RealisticMothRenderer {
    public struct Pose {
        public let style: CritterStyle
        public let animationTime: TimeInterval
        public let lookDirection: CGVector
        public let headYaw: CGFloat
        public let bankAngle: CGFloat
        public let isBooped: Bool
        public let isRetreating: Bool
        public let isStartled: Bool
    }

    private struct Palette {
        let wingGrad: [NSColor]
        let wingEdge: NSColor
        let eyeSpot: NSColor
        let bodyFur: NSColor
        let antenna: NSColor
        let shadowColor: NSColor

        static func forStyle(_ style: CritterStyle) -> Palette {
            switch style {
            case .natural:
                // Classic pale celadon-jade Luna Moth (Actias luna)
                return Palette(
                    wingGrad: [
                        NSColor(srgbRed: 0.78, green: 0.96, blue: 0.76, alpha: 0.94),
                        NSColor(srgbRed: 0.56, green: 0.86, blue: 0.62, alpha: 0.90),
                        NSColor(srgbRed: 0.36, green: 0.66, blue: 0.46, alpha: 0.88)
                    ],
                    wingEdge: NSColor(srgbRed: 0.62, green: 0.42, blue: 0.48, alpha: 0.78),
                    eyeSpot: NSColor(srgbRed: 0.98, green: 0.84, blue: 0.36, alpha: 0.90),
                    bodyFur: NSColor(srgbRed: 0.96, green: 0.95, blue: 0.90, alpha: 1),
                    antenna: NSColor(srgbRed: 0.86, green: 0.68, blue: 0.36, alpha: 0.95),
                    shadowColor: NSColor(white: 0, alpha: 0.28)
                )
            case .ivory:
                // Silky pearl-white Atlas/Silk moth — luminous on dark screens
                return Palette(
                    wingGrad: [
                        NSColor(srgbRed: 1.00, green: 0.99, blue: 0.96, alpha: 0.96),
                        NSColor(srgbRed: 0.92, green: 0.89, blue: 0.84, alpha: 0.92),
                        NSColor(srgbRed: 0.78, green: 0.74, blue: 0.68, alpha: 0.88)
                    ],
                    wingEdge: NSColor(srgbRed: 0.74, green: 0.64, blue: 0.52, alpha: 0.72),
                    eyeSpot: NSColor(srgbRed: 0.96, green: 0.76, blue: 0.36, alpha: 0.85),
                    bodyFur: NSColor(srgbRed: 0.98, green: 0.96, blue: 0.92, alpha: 1),
                    antenna: NSColor(srgbRed: 0.80, green: 0.64, blue: 0.42, alpha: 0.95),
                    shadowColor: NSColor(white: 0, alpha: 0.34)
                )
            case .amber:
                // Golden-amber Monarch / Rosy Maple moth
                return Palette(
                    wingGrad: [
                        NSColor(srgbRed: 1.00, green: 0.84, blue: 0.36, alpha: 0.95),
                        NSColor(srgbRed: 0.94, green: 0.58, blue: 0.22, alpha: 0.92),
                        NSColor(srgbRed: 0.72, green: 0.34, blue: 0.12, alpha: 0.90)
                    ],
                    wingEdge: NSColor(srgbRed: 0.32, green: 0.14, blue: 0.06, alpha: 0.85),
                    eyeSpot: NSColor(srgbRed: 1.00, green: 0.94, blue: 0.68, alpha: 0.92),
                    bodyFur: NSColor(srgbRed: 0.98, green: 0.82, blue: 0.42, alpha: 1),
                    antenna: NSColor(srgbRed: 0.98, green: 0.76, blue: 0.34, alpha: 0.95),
                    shadowColor: NSColor(white: 0, alpha: 0.32)
                )
            case .emerald:
                // Iridescent emerald-teal swallowtail moth
                return Palette(
                    wingGrad: [
                        NSColor(srgbRed: 0.48, green: 0.98, blue: 0.78, alpha: 0.95),
                        NSColor(srgbRed: 0.18, green: 0.74, blue: 0.56, alpha: 0.92),
                        NSColor(srgbRed: 0.08, green: 0.42, blue: 0.34, alpha: 0.90)
                    ],
                    wingEdge: NSColor(srgbRed: 0.74, green: 1.0, blue: 0.88, alpha: 0.78),
                    eyeSpot: NSColor(srgbRed: 0.98, green: 0.78, blue: 0.28, alpha: 0.92),
                    bodyFur: NSColor(srgbRed: 0.78, green: 0.98, blue: 0.88, alpha: 1),
                    antenna: NSColor(srgbRed: 0.64, green: 1.0, blue: 0.84, alpha: 0.95),
                    shadowColor: NSColor(white: 0, alpha: 0.32)
                )
            case .bioluminescent:
                // Luminous astral-cyan fairy moth
                return Palette(
                    wingGrad: [
                        NSColor(srgbRed: 0.56, green: 1.00, blue: 1.00, alpha: 0.94),
                        NSColor(srgbRed: 0.20, green: 0.72, blue: 0.88, alpha: 0.88),
                        NSColor(srgbRed: 0.08, green: 0.28, blue: 0.48, alpha: 0.85)
                    ],
                    wingEdge: NSColor(srgbRed: 0.68, green: 1.00, blue: 1.00, alpha: 0.95),
                    eyeSpot: NSColor(srgbRed: 0.92, green: 1.00, blue: 1.00, alpha: 0.98),
                    bodyFur: NSColor(srgbRed: 0.84, green: 0.98, blue: 1.00, alpha: 1),
                    antenna: NSColor(srgbRed: 0.52, green: 0.98, blue: 1.00, alpha: 0.98),
                    shadowColor: NSColor(srgbRed: 0.28, green: 0.94, blue: 1.0, alpha: 0.52)
                )
            }
        }
    }

    public static func draw(in context: CGContext, pose: Pose) {
        let palette = Palette.forStyle(pose.style)
        let t = CGFloat(pose.animationTime)

        context.saveGState()
        context.setShouldAntialias(true)
        context.setLineCap(.round)
        context.setLineJoin(.round)

        // Aerodynamic flutter banking toward drift direction + subtle nose orientation
        context.rotate(by: -pose.bankAngle * 1.1 + pose.headYaw * 0.22)

        // Realistic bursty wingbeat (fast flaps when startled/booped, graceful organic flutter with brief glides when hovering)
        let flapRate: CGFloat = pose.isStartled ? 28.0 : (pose.isBooped ? 22.0 : 11.5)
        let glideMod = (pose.isStartled || pose.isBooped) ? 1.0 : (0.55 + 0.45 * sin(t * 1.7))
        let wingScaleX = 0.42 + 0.58 * abs(cos(t * flapRate)) * glideMod + (1.0 - glideMod) * 0.45

        context.saveGState()
        context.setShadow(
            offset: pose.style == .bioluminescent ? .zero : CGSize(width: 2.5, height: -5.5),
            blur: pose.style == .bioluminescent ? 9.0 : 6.0,
            color: palette.shadowColor.cgColor
        )

        // 1. Silky Forewings + Tailed Luna Hindwings (horizontally foreshortened by wingbeat!)
        context.saveGState()
        context.scaleBy(x: wingScaleX, y: 1.0)

        for side in [-1.0 as CGFloat, 1.0 as CGFloat] {
            // Hindwing with graceful swallowtail tip
            let hind = CGMutablePath()
            hind.move(to: CGPoint(x: side * 2.5, y: 0))
            hind.addCurve(
                to: CGPoint(x: side * 14.5, y: -11.5),
                control1: CGPoint(x: side * 14.5, y: -1.5),
                control2: CGPoint(x: side * 17.0, y: -7.5)
            )
            // Swallowtail streamer
            hind.addQuadCurve(
                to: CGPoint(x: side * 11.5, y: -21.0),
                control: CGPoint(x: side * 14.5, y: -16.5)
            )
            hind.addQuadCurve(
                to: CGPoint(x: side * 7.8, y: -11.5),
                control: CGPoint(x: side * 9.2, y: -16.5)
            )
            hind.addQuadCurve(
                to: CGPoint(x: side * 2.2, y: -7.5),
                control: CGPoint(x: side * 5.0, y: -11.0)
            )
            hind.closeSubpath()

            drawWingPath(hind, in: context, side: side, palette: palette)

            // Forewing (swept gracefully outward & upward)
            let fore = CGMutablePath()
            fore.move(to: CGPoint(x: side * 2.5, y: 4.5))
            fore.addCurve(
                to: CGPoint(x: side * 24.5, y: 9.5),
                control1: CGPoint(x: side * 11.0, y: 12.0),
                control2: CGPoint(x: side * 20.0, y: 13.5)
            )
            fore.addCurve(
                to: CGPoint(x: side * 15.5, y: -5.5),
                control1: CGPoint(x: side * 24.0, y: 2.0),
                control2: CGPoint(x: side * 20.0, y: -3.5)
            )
            fore.addQuadCurve(
                to: CGPoint(x: side * 2.5, y: -2.0),
                control: CGPoint(x: side * 9.0, y: -5.5)
            )
            fore.closeSubpath()

            drawWingPath(fore, in: context, side: side, palette: palette)

            // Luminous eyespot on each forewing
            context.setFillColor(palette.eyeSpot.cgColor)
            context.fillEllipse(in: CGRect(x: side * 13.5 - 2.2, y: 2.5 - 2.2, width: 4.4, height: 4.4))
            context.setStrokeColor(palette.wingEdge.cgColor)
            context.setLineWidth(0.75)
            context.strokeEllipse(in: CGRect(x: side * 13.5 - 2.2, y: 2.5 - 2.2, width: 4.4, height: 4.4))
        }
        context.restoreGState()

        // 2. Feathered fern-like moth antennae
        let antSway = sin(t * 3.2) * 1.1
        context.setStrokeColor(palette.antenna.cgColor)
        context.setLineWidth(1.2)
        for side in [-1.0 as CGFloat, 1.0 as CGFloat] {
            context.move(to: CGPoint(x: side * 1.4, y: 8.5))
            context.addQuadCurve(
                to: CGPoint(x: side * 6.5 + antSway * 0.4, y: 14.5),
                control: CGPoint(x: side * 3.5, y: 13.2)
            )
            context.strokePath()
        }

        // 3. Soft fuzzy thorax & tapered abdomen
        let bodyRect = CGRect(x: -3.6, y: -9.0, width: 7.2, height: 17.5)
        context.setFillColor(palette.bodyFur.cgColor)
        context.fillEllipse(in: bodyRect)
        context.setStrokeColor(palette.wingEdge.withAlphaComponent(0.4).cgColor)
        context.setLineWidth(0.6)
        context.strokeEllipse(in: bodyRect)

        // Tiny dark glossy moth eyes
        context.setFillColor(NSColor(white: 0.06, alpha: 0.95).cgColor)
        context.fillEllipse(in: CGRect(x: -2.6, y: 6.2, width: 1.8, height: 1.8))
        context.fillEllipse(in: CGRect(x: 0.8, y: 6.2, width: 1.8, height: 1.8))

        context.restoreGState()
        context.restoreGState()
    }

    private static func drawWingPath(_ path: CGPath, in context: CGContext, side: CGFloat, palette: Palette) {
        context.saveGState()
        context.addPath(path)
        context.clip()
        let colors = palette.wingGrad.map(\.cgColor) as CFArray
        if let grad = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors, locations: [0.0, 0.55, 1.0]) {
            context.drawLinearGradient(
                grad,
                start: CGPoint(x: side * 2, y: 8),
                end: CGPoint(x: side * 24, y: -14),
                options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
            )
        }
        context.restoreGState()

        context.addPath(path)
        context.setStrokeColor(palette.wingEdge.cgColor)
        context.setLineWidth(0.95)
        context.strokePath()
    }
}

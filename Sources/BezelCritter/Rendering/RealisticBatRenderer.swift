import AppKit
import CoreGraphics

public enum RealisticBatRenderer {
    public struct Pose {
        public let style: CritterStyle
        public let animationTime: TimeInterval
        public let lookDirection: CGVector
        public let headYaw: CGFloat
        public let cursorCuriosity: CGFloat
        public let isBlinking: Bool
        public let isBooped: Bool
        public let isStartled: Bool
    }

    private struct Palette {
        let furGrad: [NSColor]
        let wingMembrane: NSColor
        let wingBone: NSColor
        let innerEar: NSColor
        let eyeGlow: NSColor
        let rimStroke: NSColor
        let shadowColor: NSColor

        static func forStyle(_ style: CritterStyle) -> Palette {
            switch style {
            case .natural:
                // Velvety dark-chocolate fruit bat
                return Palette(
                    furGrad: [
                        NSColor(srgbRed: 0.34, green: 0.25, blue: 0.22, alpha: 1),
                        NSColor(srgbRed: 0.18, green: 0.13, blue: 0.12, alpha: 1),
                        NSColor(srgbRed: 0.09, green: 0.07, blue: 0.07, alpha: 1)
                    ],
                    wingMembrane: NSColor(srgbRed: 0.15, green: 0.12, blue: 0.13, alpha: 0.90),
                    wingBone: NSColor(srgbRed: 0.36, green: 0.28, blue: 0.26, alpha: 1),
                    innerEar: NSColor(srgbRed: 0.72, green: 0.46, blue: 0.48, alpha: 0.85),
                    eyeGlow: NSColor(srgbRed: 0.96, green: 0.72, blue: 0.28, alpha: 1),
                    rimStroke: NSColor(srgbRed: 0.68, green: 0.56, blue: 0.52, alpha: 0.48),
                    shadowColor: NSColor(white: 0, alpha: 0.36)
                )
            case .ivory:
                // Honduran white tent-making bat (snow-white fur & warm golden ears!)
                return Palette(
                    furGrad: [
                        NSColor(srgbRed: 1.00, green: 0.99, blue: 0.96, alpha: 1),
                        NSColor(srgbRed: 0.91, green: 0.88, blue: 0.83, alpha: 1),
                        NSColor(srgbRed: 0.74, green: 0.70, blue: 0.65, alpha: 1)
                    ],
                    wingMembrane: NSColor(srgbRed: 0.86, green: 0.82, blue: 0.76, alpha: 0.92),
                    wingBone: NSColor(srgbRed: 0.96, green: 0.78, blue: 0.34, alpha: 1),
                    innerEar: NSColor(srgbRed: 0.98, green: 0.78, blue: 0.30, alpha: 0.92),
                    eyeGlow: NSColor(srgbRed: 0.10, green: 0.08, blue: 0.08, alpha: 1),
                    rimStroke: NSColor(srgbRed: 0.48, green: 0.44, blue: 0.40, alpha: 0.45),
                    shadowColor: NSColor(white: 0, alpha: 0.38)
                )
            case .amber:
                // Golden-mantled flying fox
                return Palette(
                    furGrad: [
                        NSColor(srgbRed: 0.96, green: 0.70, blue: 0.30, alpha: 1),
                        NSColor(srgbRed: 0.72, green: 0.42, blue: 0.14, alpha: 1),
                        NSColor(srgbRed: 0.38, green: 0.20, blue: 0.07, alpha: 1)
                    ],
                    wingMembrane: NSColor(srgbRed: 0.46, green: 0.26, blue: 0.10, alpha: 0.90),
                    wingBone: NSColor(srgbRed: 0.92, green: 0.68, blue: 0.28, alpha: 1),
                    innerEar: NSColor(srgbRed: 0.96, green: 0.66, blue: 0.48, alpha: 0.85),
                    eyeGlow: NSColor(srgbRed: 1.0, green: 0.84, blue: 0.30, alpha: 1),
                    rimStroke: NSColor(srgbRed: 1.0, green: 0.86, blue: 0.52, alpha: 0.56),
                    shadowColor: NSColor(white: 0, alpha: 0.36)
                )
            case .emerald:
                // Forest-jade twilight bat
                return Palette(
                    furGrad: [
                        NSColor(srgbRed: 0.34, green: 0.74, blue: 0.56, alpha: 1),
                        NSColor(srgbRed: 0.16, green: 0.48, blue: 0.36, alpha: 1),
                        NSColor(srgbRed: 0.07, green: 0.26, blue: 0.20, alpha: 1)
                    ],
                    wingMembrane: NSColor(srgbRed: 0.10, green: 0.34, blue: 0.26, alpha: 0.90),
                    wingBone: NSColor(srgbRed: 0.44, green: 0.92, blue: 0.68, alpha: 1),
                    innerEar: NSColor(srgbRed: 0.52, green: 0.96, blue: 0.72, alpha: 0.82),
                    eyeGlow: NSColor(srgbRed: 0.88, green: 1.0, blue: 0.46, alpha: 1),
                    rimStroke: NSColor(srgbRed: 0.58, green: 1.0, blue: 0.78, alpha: 0.58),
                    shadowColor: NSColor(white: 0, alpha: 0.35)
                )
            case .bioluminescent:
                // Midnight spectral bat with glowing cyan wing veins
                return Palette(
                    furGrad: [
                        NSColor(srgbRed: 0.18, green: 0.32, blue: 0.46, alpha: 1),
                        NSColor(srgbRed: 0.08, green: 0.14, blue: 0.24, alpha: 1),
                        NSColor(srgbRed: 0.03, green: 0.06, blue: 0.12, alpha: 1)
                    ],
                    wingMembrane: NSColor(srgbRed: 0.05, green: 0.14, blue: 0.24, alpha: 0.90),
                    wingBone: NSColor(srgbRed: 0.42, green: 0.98, blue: 1.0, alpha: 0.95),
                    innerEar: NSColor(srgbRed: 0.36, green: 0.92, blue: 1.0, alpha: 0.80),
                    eyeGlow: NSColor(srgbRed: 0.52, green: 1.0, blue: 1.0, alpha: 1),
                    rimStroke: NSColor(srgbRed: 0.44, green: 0.98, blue: 1.0, alpha: 0.88),
                    shadowColor: NSColor(srgbRed: 0.24, green: 0.92, blue: 1.0, alpha: 0.44)
                )
            }
        }
    }

    /// Draws a realistic upside-down bat hanging from the notch lip (+Y is feet gripping notch, -Y is head).
    public static func draw(in context: CGContext, pose: Pose) {
        let palette = Palette.forStyle(pose.style)
        let t = CGFloat(pose.animationTime)
        let breathe = 1.0 + sin(t * 2.3) * 0.025

        context.saveGState()
        context.setShouldAntialias(true)
        context.setLineCap(.round)
        context.setLineJoin(.round)

        // Subtle head/body tilt toward cursor
        context.rotate(by: pose.headYaw * 0.25)

        context.saveGState()
        context.setShadow(
            offset: pose.style == .bioluminescent ? .zero : CGSize(width: 2.0, height: -4.5),
            blur: pose.style == .bioluminescent ? 8.0 : 5.5,
            color: palette.shadowColor.cgColor
        )

        // 1. Tiny hind legs & feet gripping up into the notch (+Y)
        context.setStrokeColor(palette.wingBone.cgColor)
        context.setLineWidth(1.8)
        for side in [-1.0 as CGFloat, 1.0 as CGFloat] {
            context.move(to: CGPoint(x: side * 3.5, y: 12.0))
            context.addLine(to: CGPoint(x: side * 4.5, y: 21.0))
            context.strokePath()
            // Tiny gripping claws
            for dx in [-1.4 as CGFloat, 0, 1.4] {
                context.setLineWidth(0.95)
                context.move(to: CGPoint(x: side * 4.5, y: 21.0))
                context.addLine(to: CGPoint(x: side * 4.5 + dx, y: 23.2))
                context.strokePath()
            }
        }

        // 2. Articulated scalloped bat wings (unfold with curiosity or flutter happily on boop!)
        let boopFlap = pose.isBooped ? (0.55 + sin(t * 18.0) * 0.35) : 0.0
        let idleStretch = max(0, sin(t * 0.75) - 0.65) * 1.1
        let wingSpread: CGFloat = pose.isStartled
            ? 0.08
            : min(1.0, max(0.18 + idleStretch, pose.cursorCuriosity * 0.72 + boopFlap))

        for side in [-1.0 as CGFloat, 1.0 as CGFloat] {
            let spanX = 9.0 + wingSpread * 20.0
            let tipY = 6.0 - wingSpread * 10.0 + (pose.isBooped ? sin(t * 18.0) * 4.0 : 0)
            let midX = 7.0 + wingSpread * 11.0
            let midY = 11.5 - wingSpread * 3.0

            let wingPath = CGMutablePath()
            wingPath.move(to: CGPoint(x: side * 5.0, y: 9.0))
            wingPath.addQuadCurve(
                to: CGPoint(x: side * spanX, y: tipY),
                control: CGPoint(x: side * midX, y: midY + 3.0)
            )
            // Scalloped bottom wing edge
            wingPath.addQuadCurve(
                to: CGPoint(x: side * (spanX * 0.62), y: tipY - 6.0),
                control: CGPoint(x: side * (spanX * 0.78), y: tipY - 1.0)
            )
            wingPath.addQuadCurve(
                to: CGPoint(x: side * 6.5, y: -4.5),
                control: CGPoint(x: side * (spanX * 0.36), y: -1.5)
            )
            wingPath.closeSubpath()

            context.setFillColor(palette.wingMembrane.cgColor)
            context.addPath(wingPath)
            context.fillPath()

            context.setStrokeColor(palette.rimStroke.cgColor)
            context.setLineWidth(0.7)
            context.addPath(wingPath)
            context.strokePath()

            // Wing finger bones
            context.setStrokeColor(palette.wingBone.cgColor)
            context.setLineWidth(1.1)
            context.move(to: CGPoint(x: side * 5.0, y: 9.0))
            context.addLine(to: CGPoint(x: side * spanX, y: tipY))
            context.move(to: CGPoint(x: side * midX, y: midY))
            context.addLine(to: CGPoint(x: side * (spanX * 0.62), y: tipY - 6.0))
            context.strokePath()
        }

        // 3. Velvety hanging torso
        let bodyRect = CGRect(x: -8.5 * breathe, y: -4.0, width: 17.0 * breathe, height: 18.0 * breathe)
        context.saveGState()
        context.addEllipse(in: bodyRect)
        context.clip()
        let gradColors = palette.furGrad.map(\.cgColor) as CFArray
        if let grad = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: gradColors, locations: [0.0, 0.55, 1.0]) {
            context.drawRadialGradient(
                grad,
                startCenter: CGPoint(x: -2.5, y: 6.0),
                startRadius: 1.0,
                endCenter: CGPoint(x: 0, y: 4.0),
                endRadius: 11.5,
                options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
            )
        }
        context.restoreGState()

        // 4. Upside-down head (-Y) with big twitching radar ears
        context.saveGState()
        context.translateBy(x: 0, y: -7.5)
        context.rotate(by: pose.headYaw * 0.25)

        // Radar ears pointing downward-outward (since bat is upside down!)
        for side in [-1.0 as CGFloat, 1.0 as CGFloat] {
            let earTwitch = sin(t * (side > 0 ? 2.4 : 3.1) + side) > 0.90 ? 0.16 : 0.0
            context.saveGState()
            context.translateBy(x: side * 5.8, y: -5.2)
            context.rotate(by: side * (0.36 + earTwitch))

            let ear = CGMutablePath()
            ear.move(to: CGPoint(x: -3.4, y: 2.0))
            ear.addLine(to: CGPoint(x: 0, y: -9.5))
            ear.addLine(to: CGPoint(x: 3.4, y: 2.0))
            ear.closeSubpath()
            context.setFillColor(palette.furGrad[1].cgColor)
            context.addPath(ear)
            context.fillPath()
            context.setStrokeColor(palette.rimStroke.cgColor)
            context.setLineWidth(0.7)
            context.addPath(ear)
            context.strokePath()

            let inner = CGMutablePath()
            inner.move(to: CGPoint(x: -1.7, y: 1.0))
            inner.addLine(to: CGPoint(x: 0, y: -6.2))
            inner.addLine(to: CGPoint(x: 1.7, y: 1.0))
            inner.closeSubpath()
            context.setFillColor(palette.innerEar.cgColor)
            context.addPath(inner)
            context.fillPath()
            context.restoreGState()
        }

        // Head dome
        let headRect = CGRect(x: -7.6, y: -6.6, width: 15.2, height: 13.2)
        context.setFillColor(palette.furGrad[1].cgColor)
        context.fillEllipse(in: headRect)
        context.setStrokeColor(palette.rimStroke.cgColor)
        context.setLineWidth(0.75)
        context.strokeEllipse(in: headRect)

        // Glossy bat eyes
        for side in [-1.0 as CGFloat, 1.0 as CGFloat] {
            let ex = side * 3.1
            let ey: CGFloat = -1.2
            if pose.isBooped || pose.isBlinking {
                context.setStrokeColor(palette.eyeGlow.cgColor)
                context.setLineWidth(1.3)
                context.move(to: CGPoint(x: ex - 1.8, y: ey))
                context.addQuadCurve(to: CGPoint(x: ex + 1.8, y: ey), control: CGPoint(x: ex, y: ey - 1.8))
                context.strokePath()
            } else {
                let px = ex + pose.lookDirection.dx * 0.55
                let py = ey + pose.lookDirection.dy * 0.45
                context.setFillColor(palette.eyeGlow.cgColor)
                context.fillEllipse(in: CGRect(x: px - 1.75, y: py - 1.75, width: 3.5, height: 3.5))
                context.setFillColor(NSColor(white: 1.0, alpha: 0.92).cgColor)
                context.fillEllipse(in: CGRect(x: px - 0.9, y: py + 0.3, width: 1.0, height: 1.0))
            }
        }

        // Tiny cute nose + optional micro fangs on boop!
        context.setFillColor(palette.innerEar.cgColor)
        context.fillEllipse(in: CGRect(x: -1.5, y: 1.0, width: 3.0, height: 2.0))
        if pose.isBooped {
            context.setFillColor(NSColor(white: 0.98, alpha: 0.95).cgColor)
            context.fillEllipse(in: CGRect(x: -2.2, y: 2.6, width: 1.1, height: 1.6))
            context.fillEllipse(in: CGRect(x: 1.1, y: 2.6, width: 1.1, height: 1.6))
        }

        context.restoreGState()
        context.restoreGState()
        context.restoreGState()
    }
}

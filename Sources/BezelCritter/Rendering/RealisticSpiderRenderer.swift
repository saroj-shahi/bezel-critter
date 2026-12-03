import AppKit
import CoreGraphics

public enum RealisticSpiderRenderer {
    public struct Pose {
        public let style: CritterStyle
        public let animationTime: TimeInterval
        public let gaitPhase: CGFloat
        public let lookDirection: CGVector
        public let headYaw: CGFloat
        public let boopCurlAmount: CGFloat
        public let isClimbingUp: Bool
        public let isStartled: Bool
    }

    private struct Palette {
        let legBase: NSColor
        let legHighlight: NSColor
        let legTip: NSColor
        let palp: NSColor
        let abdomenGrad: [NSColor]
        let cephGrad: [NSColor]
        let chevron: NSColor
        let rimStroke: NSColor
        let shadowColor: NSColor
        let eyeBase: NSColor
        let eyeGlint: NSColor

        static func forStyle(_ style: CritterStyle) -> Palette {
            switch style {
            case .natural:
                return Palette(
                    legBase: NSColor(srgbRed: 0.14, green: 0.115, blue: 0.10, alpha: 1),
                    legHighlight: NSColor(srgbRed: 0.48, green: 0.39, blue: 0.32, alpha: 0.85),
                    legTip: NSColor(srgbRed: 0.22, green: 0.18, blue: 0.16, alpha: 0.95),
                    palp: NSColor(srgbRed: 0.22, green: 0.18, blue: 0.15, alpha: 1),
                    abdomenGrad: [
                        NSColor(srgbRed: 0.36, green: 0.29, blue: 0.23, alpha: 1),
                        NSColor(srgbRed: 0.18, green: 0.145, blue: 0.12, alpha: 1),
                        NSColor(srgbRed: 0.08, green: 0.065, blue: 0.055, alpha: 1)
                    ],
                    cephGrad: [
                        NSColor(srgbRed: 0.40, green: 0.33, blue: 0.28, alpha: 1),
                        NSColor(srgbRed: 0.17, green: 0.14, blue: 0.12, alpha: 1),
                        NSColor(srgbRed: 0.07, green: 0.06, blue: 0.05, alpha: 1)
                    ],
                    chevron: NSColor(srgbRed: 0.56, green: 0.45, blue: 0.35, alpha: 0.45),
                    rimStroke: NSColor(srgbRed: 0.65, green: 0.56, blue: 0.48, alpha: 0.45),
                    shadowColor: NSColor(white: 0.0, alpha: 0.36),
                    eyeBase: NSColor(srgbRed: 0.02, green: 0.02, blue: 0.03, alpha: 1),
                    eyeGlint: NSColor(white: 1.0, alpha: 0.94)
                )

            case .ivory:
                // Pale ivory/cream crab-spider — high contrast on dark backgrounds!
                return Palette(
                    legBase: NSColor(srgbRed: 0.85, green: 0.80, blue: 0.72, alpha: 1),
                    legHighlight: NSColor(srgbRed: 0.99, green: 0.97, blue: 0.93, alpha: 0.95),
                    legTip: NSColor(srgbRed: 0.70, green: 0.63, blue: 0.54, alpha: 0.95),
                    palp: NSColor(srgbRed: 0.82, green: 0.76, blue: 0.68, alpha: 1),
                    abdomenGrad: [
                        NSColor(srgbRed: 0.99, green: 0.97, blue: 0.93, alpha: 1),
                        NSColor(srgbRed: 0.88, green: 0.83, blue: 0.75, alpha: 1),
                        NSColor(srgbRed: 0.65, green: 0.59, blue: 0.51, alpha: 1)
                    ],
                    cephGrad: [
                        NSColor(srgbRed: 0.97, green: 0.94, blue: 0.88, alpha: 1),
                        NSColor(srgbRed: 0.84, green: 0.78, blue: 0.70, alpha: 1),
                        NSColor(srgbRed: 0.60, green: 0.54, blue: 0.46, alpha: 1)
                    ],
                    chevron: NSColor(srgbRed: 0.66, green: 0.55, blue: 0.44, alpha: 0.48),
                    rimStroke: NSColor(srgbRed: 0.38, green: 0.33, blue: 0.28, alpha: 0.52),
                    shadowColor: NSColor(white: 0.0, alpha: 0.42),
                    eyeBase: NSColor(srgbRed: 0.05, green: 0.04, blue: 0.05, alpha: 1),
                    eyeGlint: NSColor(white: 1.0, alpha: 0.96)
                )

            case .amber:
                // Golden honey-amber orb weaver
                return Palette(
                    legBase: NSColor(srgbRed: 0.76, green: 0.48, blue: 0.14, alpha: 1),
                    legHighlight: NSColor(srgbRed: 0.98, green: 0.80, blue: 0.40, alpha: 0.92),
                    legTip: NSColor(srgbRed: 0.52, green: 0.30, blue: 0.08, alpha: 0.95),
                    palp: NSColor(srgbRed: 0.80, green: 0.54, blue: 0.18, alpha: 1),
                    abdomenGrad: [
                        NSColor(srgbRed: 0.98, green: 0.78, blue: 0.34, alpha: 1),
                        NSColor(srgbRed: 0.80, green: 0.50, blue: 0.14, alpha: 1),
                        NSColor(srgbRed: 0.44, green: 0.24, blue: 0.06, alpha: 1)
                    ],
                    cephGrad: [
                        NSColor(srgbRed: 0.92, green: 0.68, blue: 0.28, alpha: 1),
                        NSColor(srgbRed: 0.68, green: 0.40, blue: 0.11, alpha: 1),
                        NSColor(srgbRed: 0.36, green: 0.19, blue: 0.05, alpha: 1)
                    ],
                    chevron: NSColor(srgbRed: 0.32, green: 0.16, blue: 0.04, alpha: 0.65),
                    rimStroke: NSColor(srgbRed: 1.0, green: 0.84, blue: 0.46, alpha: 0.55),
                    shadowColor: NSColor(white: 0.0, alpha: 0.38),
                    eyeBase: NSColor(srgbRed: 0.04, green: 0.03, blue: 0.02, alpha: 1),
                    eyeGlint: NSColor(white: 1.0, alpha: 0.96)
                )

            case .emerald:
                // Iridescent emerald-jade jumping spider
                return Palette(
                    legBase: NSColor(srgbRed: 0.14, green: 0.60, blue: 0.48, alpha: 1),
                    legHighlight: NSColor(srgbRed: 0.48, green: 0.96, blue: 0.80, alpha: 0.90),
                    legTip: NSColor(srgbRed: 0.10, green: 0.44, blue: 0.36, alpha: 0.95),
                    palp: NSColor(srgbRed: 0.28, green: 0.84, blue: 0.66, alpha: 1),
                    abdomenGrad: [
                        NSColor(srgbRed: 0.42, green: 0.94, blue: 0.74, alpha: 1),
                        NSColor(srgbRed: 0.14, green: 0.62, blue: 0.48, alpha: 1),
                        NSColor(srgbRed: 0.06, green: 0.30, blue: 0.24, alpha: 1)
                    ],
                    cephGrad: [
                        NSColor(srgbRed: 0.34, green: 0.88, blue: 0.72, alpha: 1),
                        NSColor(srgbRed: 0.12, green: 0.54, blue: 0.44, alpha: 1),
                        NSColor(srgbRed: 0.05, green: 0.26, blue: 0.22, alpha: 1)
                    ],
                    chevron: NSColor(srgbRed: 0.78, green: 1.0, blue: 0.90, alpha: 0.52),
                    rimStroke: NSColor(srgbRed: 0.58, green: 1.0, blue: 0.86, alpha: 0.58),
                    shadowColor: NSColor(white: 0.0, alpha: 0.36),
                    eyeBase: NSColor(srgbRed: 0.02, green: 0.04, blue: 0.05, alpha: 1),
                    eyeGlint: NSColor(white: 1.0, alpha: 0.96)
                )

            case .bioluminescent:
                // Midnight obsidian body with glowing cyan-mint rim & markings
                return Palette(
                    legBase: NSColor(srgbRed: 0.12, green: 0.30, blue: 0.40, alpha: 1),
                    legHighlight: NSColor(srgbRed: 0.40, green: 0.98, blue: 1.0, alpha: 0.95),
                    legTip: NSColor(srgbRed: 0.36, green: 0.95, blue: 1.0, alpha: 0.95),
                    palp: NSColor(srgbRed: 0.38, green: 0.96, blue: 1.0, alpha: 1),
                    abdomenGrad: [
                        NSColor(srgbRed: 0.22, green: 0.68, blue: 0.78, alpha: 1),
                        NSColor(srgbRed: 0.09, green: 0.24, blue: 0.34, alpha: 1),
                        NSColor(srgbRed: 0.04, green: 0.10, blue: 0.16, alpha: 1)
                    ],
                    cephGrad: [
                        NSColor(srgbRed: 0.24, green: 0.72, blue: 0.82, alpha: 1),
                        NSColor(srgbRed: 0.10, green: 0.26, blue: 0.36, alpha: 1),
                        NSColor(srgbRed: 0.04, green: 0.11, blue: 0.18, alpha: 1)
                    ],
                    chevron: NSColor(srgbRed: 0.48, green: 1.0, blue: 0.98, alpha: 0.85),
                    rimStroke: NSColor(srgbRed: 0.44, green: 0.98, blue: 1.0, alpha: 0.85),
                    shadowColor: NSColor(srgbRed: 0.25, green: 0.92, blue: 1.0, alpha: 0.42),
                    eyeBase: NSColor(srgbRed: 0.02, green: 0.08, blue: 0.12, alpha: 1),
                    eyeGlint: NSColor(srgbRed: 0.75, green: 1.0, blue: 1.0, alpha: 1)
                )
            }
        }
    }

    /// Draws a realistic, procedurally articulated spider centered at `(0, 0)` in the current context.
    /// In local coordinates, `+Y` is toward the notch (abdomen/spinnerets) and `-Y` is downward (head/eyes).
    public static func draw(in context: CGContext, pose: Pose) {
        let palette = Palette.forStyle(pose.style)

        context.saveGState()
        context.setShouldAntialias(true)
        context.setLineCap(.round)
        context.setLineJoin(.round)

        let climbTilt: CGFloat = pose.isClimbingUp ? sin(pose.gaitPhase * 1.4) * 0.08 : 0
        context.rotate(by: pose.headYaw * 0.45 + climbTilt)

        // Cast drop shadow (or soft cyan bioluminescent aura)
        context.saveGState()
        let shadowOffset = pose.style == .bioluminescent
            ? CGSize(width: 0, height: 0)
            : CGSize(width: 2.5, height: -5.0)
        let shadowBlur: CGFloat = pose.style == .bioluminescent ? 7.5 : 5.5
        context.setShadow(
            offset: shadowOffset,
            blur: shadowBlur,
            color: palette.shadowColor.cgColor
        )
        drawSpiderGeometry(in: context, pose: pose, palette: palette)
        context.restoreGState()

        context.restoreGState()
    }

    private static func drawSpiderGeometry(in context: CGContext, pose: Pose, palette: Palette) {
        drawLegs(in: context, pose: pose, palette: palette)
        drawPedipalps(in: context, pose: pose, palette: palette)
        drawAbdomen(in: context, pose: pose, palette: palette)
        drawCephalothorax(in: context, pose: pose, palette: palette)
        drawEyes(in: context, pose: pose, palette: palette)
    }

    private static func drawLegs(in context: CGContext, pose: Pose, palette: Palette) {
        struct LegSpec {
            let attachY: CGFloat
            let femurAngle: CGFloat
            let femurLen: CGFloat
            let tibiaBend: CGFloat
            let tibiaLen: CGFloat
            let tarsusBend: CGFloat
            let tarsusLen: CGFloat
            let femurWidth: CGFloat
        }

        let specs: [LegSpec] = [
            LegSpec(attachY: -4.2, femurAngle: -0.68, femurLen: 8.8, tibiaBend: -0.58, tibiaLen: 8.2, tarsusBend: -0.25, tarsusLen: 4.5, femurWidth: 1.85),
            LegSpec(attachY: -2.6, femurAngle: -0.22, femurLen: 9.2, tibiaBend: -0.65, tibiaLen: 8.4, tarsusBend: -0.22, tarsusLen: 4.4, femurWidth: 1.75),
            LegSpec(attachY: -1.0, femurAngle: 0.28, femurLen: 8.2, tibiaBend: -0.55, tibiaLen: 7.4, tarsusBend: -0.20, tarsusLen: 3.8, femurWidth: 1.65),
            LegSpec(attachY: 0.8, femurAngle: 0.82, femurLen: 9.0, tibiaBend: -0.52, tibiaLen: 8.6, tarsusBend: -0.22, tarsusLen: 4.2, femurWidth: 1.75)
        ]

        let curl = pose.boopCurlAmount
        let idleTime = CGFloat(pose.animationTime)

        for (index, spec) in specs.enumerated() {
            for side in [-1.0 as CGFloat, 1.0 as CGFloat] {
                let phaseOffset = (index % 2 == 0 ? 0.0 : CGFloat.pi) + (side > 0 ? 0.0 : CGFloat.pi)
                let strideWave = sin(pose.gaitPhase + phaseOffset)
                let microTwitch = sin(idleTime * (1.8 + CGFloat(index) * 0.45) + phaseOffset) * 0.045

                let climbSwing: CGFloat = pose.isClimbingUp
                    ? (strideWave * (pose.isStartled ? 0.38 : 0.24))
                    : (strideWave * 0.14 + microTwitch)

                let curlAngle = curl * 0.48
                let baseAngle = spec.femurAngle + climbSwing + (index < 2 ? -curlAngle * 0.4 : curlAngle * 0.4)

                let coxa = CGPoint(x: side * 3.4, y: spec.attachY)

                let knee = CGPoint(
                    x: coxa.x + side * cos(baseAngle) * spec.femurLen * (1 - curl * 0.18),
                    y: coxa.y + sin(baseAngle) * spec.femurLen * (1 - curl * 0.18)
                )

                let tibiaAngle = baseAngle + spec.tibiaBend - curl * 0.65 + (pose.isClimbingUp ? strideWave * 0.15 : 0)
                let ankle = CGPoint(
                    x: knee.x + side * cos(tibiaAngle) * spec.tibiaLen * (1 - curl * 0.15),
                    y: knee.y + sin(tibiaAngle) * spec.tibiaLen * (1 - curl * 0.15)
                )

                let tarsusAngle = tibiaAngle + spec.tarsusBend - curl * 0.5
                let tip = CGPoint(
                    x: ankle.x + side * cos(tarsusAngle) * spec.tarsusLen,
                    y: ankle.y + sin(tarsusAngle) * spec.tarsusLen
                )

                // Femur
                context.setStrokeColor(palette.legBase.cgColor)
                context.setLineWidth(spec.femurWidth)
                context.move(to: coxa)
                context.addLine(to: knee)
                context.strokePath()

                // Chitin sheen along femur (helps dark-background readability)
                context.setStrokeColor(palette.legHighlight.cgColor)
                context.setLineWidth(spec.femurWidth * 0.42)
                context.move(to: CGPoint(x: coxa.x, y: coxa.y + 0.35))
                context.addLine(to: CGPoint(x: knee.x, y: knee.y + 0.35))
                context.strokePath()

                // Tibia
                context.setStrokeColor(palette.legBase.cgColor)
                context.setLineWidth(spec.femurWidth * 0.68)
                context.move(to: knee)
                context.addLine(to: ankle)
                context.strokePath()

                // Subtle sheen on tibia too
                context.setStrokeColor(palette.legHighlight.withAlphaComponent(0.55).cgColor)
                context.setLineWidth(spec.femurWidth * 0.25)
                context.move(to: knee)
                context.addLine(to: ankle)
                context.strokePath()

                // Delicate Tarsus tip
                context.setStrokeColor(palette.legTip.cgColor)
                context.setLineWidth(max(0.75, spec.femurWidth * 0.42))
                context.move(to: ankle)
                context.addLine(to: tip)
                context.strokePath()

                // Knee joint bulb
                context.setFillColor(palette.legBase.cgColor)
                context.fillEllipse(in: CGRect(x: knee.x - 1.0, y: knee.y - 1.0, width: 2.0, height: 2.0))
            }
        }
    }

    private static func drawPedipalps(in context: CGContext, pose: Pose, palette: Palette) {
        let t = CGFloat(pose.animationTime)

        for side in [-1.0 as CGFloat, 1.0 as CGFloat] {
            let twitch = sin(t * (side > 0 ? 5.4 : 6.1) + (side > 0 ? 0.0 : 1.7)) * 0.45
            let base = CGPoint(x: side * 2.1, y: -6.8)
            let mid = CGPoint(x: side * (3.1 + twitch * 0.4), y: -8.6)
            let tip = CGPoint(x: side * (2.2 + twitch * 0.7), y: -10.1)

            context.setStrokeColor(palette.palp.cgColor)
            context.setLineWidth(1.35)
            context.move(to: base)
            context.addQuadCurve(to: tip, control: mid)
            context.strokePath()
        }
    }

    private static func drawAbdomen(in context: CGContext, pose: Pose, palette: Palette) {
        let breathe = 1.0 + sin(CGFloat(pose.animationTime) * 2.1) * 0.018
        let rect = CGRect(
            x: -5.8 * breathe,
            y: 1.0,
            width: 11.6 * breathe,
            height: 12.8 * breathe
        )

        context.saveGState()
        context.addPath(CGPath(ellipseIn: rect, transform: nil))
        context.clip()

        let colors = palette.abdomenGrad.map(\.cgColor) as CFArray
        let locations: [CGFloat] = [0.0, 0.52, 1.0]

        if let gradient = CGGradient(
            colorsSpace: CGColorSpaceCreateDeviceRGB(),
            colors: colors,
            locations: locations
        ) {
            let highlightCenter = CGPoint(x: rect.midX - 1.8, y: rect.midY + 1.8)
            context.drawRadialGradient(
                gradient,
                startCenter: highlightCenter,
                startRadius: 0.6,
                endCenter: CGPoint(x: rect.midX, y: rect.midY),
                endRadius: 8.2,
                options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
            )
        }

        // Natural dorsal chevron markings on abdomen
        context.setStrokeColor(palette.chevron.cgColor)
        context.setLineWidth(1.05)
        for idx in 0..<3 {
            let y = 4.6 + CGFloat(idx) * 2.4
            let w: CGFloat = 2.6 - CGFloat(idx) * 0.45
            context.move(to: CGPoint(x: -w, y: y - 0.8))
            context.addLine(to: CGPoint(x: 0, y: y + 0.6))
            context.addLine(to: CGPoint(x: w, y: y - 0.8))
            context.strokePath()
        }

        context.restoreGState()

        // Crisp rim highlight so the silhouette pops cleanly on dark backgrounds
        context.setStrokeColor(palette.rimStroke.cgColor)
        context.setLineWidth(0.75)
        context.strokeEllipse(in: rect)

        // Tiny spinnerets at the apex (+Y)
        context.setFillColor(palette.legBase.cgColor)
        context.fillEllipse(in: CGRect(x: -1.3, y: rect.maxY - 0.8, width: 1.1, height: 1.8))
        context.fillEllipse(in: CGRect(x: 0.2, y: rect.maxY - 0.8, width: 1.1, height: 1.8))
    }

    private static func drawCephalothorax(in context: CGContext, pose: Pose, palette: Palette) {
        let rect = CGRect(x: -4.8, y: -7.8, width: 9.6, height: 9.8)

        context.saveGState()
        context.addPath(CGPath(ellipseIn: rect, transform: nil))
        context.clip()

        let colors = palette.cephGrad.map(\.cgColor) as CFArray
        let locations: [CGFloat] = [0.0, 0.5, 1.0]

        if let gradient = CGGradient(
            colorsSpace: CGColorSpaceCreateDeviceRGB(),
            colors: colors,
            locations: locations
        ) {
            context.drawRadialGradient(
                gradient,
                startCenter: CGPoint(x: rect.midX - 1.4, y: rect.midY + 1.2),
                startRadius: 0.4,
                endCenter: CGPoint(x: rect.midX, y: rect.midY),
                endRadius: 6.2,
                options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
            )
        }
        context.restoreGState()

        context.setStrokeColor(palette.rimStroke.cgColor)
        context.setLineWidth(0.7)
        context.strokeEllipse(in: rect)
    }

    private static func drawEyes(in context: CGContext, pose: Pose, palette: Palette) {
        struct Eye {
            let x: CGFloat
            let y: CGFloat
            let r: CGFloat
        }

        let eyes: [Eye] = [
            Eye(x: -1.55, y: -6.9, r: 1.35),
            Eye(x:  1.55, y: -6.9, r: 1.35),
            Eye(x: -3.25, y: -6.2, r: 0.85),
            Eye(x:  3.25, y: -6.2, r: 0.85),
            Eye(x: -3.75, y: -4.6, r: 0.55),
            Eye(x:  3.75, y: -4.6, r: 0.55)
        ]

        let glintShiftX = pose.lookDirection.dx * 0.28
        let glintShiftY = pose.lookDirection.dy * 0.22

        for eye in eyes {
            let rect = CGRect(x: eye.x - eye.r, y: eye.y - eye.r, width: eye.r * 2, height: eye.r * 2)
            context.setFillColor(palette.eyeBase.cgColor)
            context.fillEllipse(in: rect)

            let glintR = max(0.28, eye.r * 0.34)
            let gx = eye.x - eye.r * 0.26 + glintShiftX
            let gy = eye.y + eye.r * 0.28 + glintShiftY
            context.setFillColor(palette.eyeGlint.cgColor)
            context.fillEllipse(in: CGRect(x: gx - glintR, y: gy - glintR, width: glintR * 2, height: glintR * 2))
        }
    }
}

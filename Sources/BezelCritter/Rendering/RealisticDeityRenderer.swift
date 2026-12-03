import AppKit
import CoreGraphics

public enum RealisticDeityRenderer {
    public struct Pose {
        public let style: CritterStyle
        public let animationTime: TimeInterval
        public let lookDirection: CGVector
        public let headYaw: CGFloat
        public let bankAngle: CGFloat
        public let isBlinking: Bool
        public let isBooped: Bool
        public let boopCurlAmount: CGFloat
    }

    private struct Palette {
        let robeGrad: [NSColor]
        let haloColor: NSColor
        let eyeGlow: NSColor
        let faceBg: NSColor
        let rimStroke: NSColor
        let auraColor: NSColor

        static func forStyle(_ style: CritterStyle) -> Palette {
            switch style {
            case .natural:
                // Classic celestial ivory-and-gold pocket deity
                return Palette(
                    robeGrad: [
                        NSColor(srgbRed: 0.99, green: 0.96, blue: 0.88, alpha: 1),
                        NSColor(srgbRed: 0.88, green: 0.82, blue: 0.70, alpha: 1),
                        NSColor(srgbRed: 0.68, green: 0.60, blue: 0.48, alpha: 0.92)
                    ],
                    haloColor: NSColor(srgbRed: 1.00, green: 0.80, blue: 0.28, alpha: 0.95),
                    eyeGlow: NSColor(srgbRed: 1.00, green: 0.88, blue: 0.46, alpha: 1),
                    faceBg: NSColor(srgbRed: 0.14, green: 0.12, blue: 0.16, alpha: 1),
                    rimStroke: NSColor(srgbRed: 1.00, green: 0.86, blue: 0.44, alpha: 0.75),
                    auraColor: NSColor(srgbRed: 1.00, green: 0.82, blue: 0.34, alpha: 0.48)
                )
            case .ivory:
                // Radiant moonlight silver-ivory spirit
                return Palette(
                    robeGrad: [
                        NSColor(srgbRed: 1.00, green: 0.99, blue: 0.97, alpha: 1),
                        NSColor(srgbRed: 0.90, green: 0.92, blue: 0.96, alpha: 1),
                        NSColor(srgbRed: 0.72, green: 0.76, blue: 0.84, alpha: 0.92)
                    ],
                    haloColor: NSColor(srgbRed: 0.96, green: 0.98, blue: 1.0, alpha: 0.95),
                    eyeGlow: NSColor(srgbRed: 0.84, green: 0.94, blue: 1.0, alpha: 1),
                    faceBg: NSColor(srgbRed: 0.10, green: 0.12, blue: 0.18, alpha: 1),
                    rimStroke: NSColor(white: 1.0, alpha: 0.78),
                    auraColor: NSColor(srgbRed: 0.80, green: 0.90, blue: 1.0, alpha: 0.48)
                )
            case .amber:
                // Solar golden-amber sun deity
                return Palette(
                    robeGrad: [
                        NSColor(srgbRed: 1.00, green: 0.84, blue: 0.42, alpha: 1),
                        NSColor(srgbRed: 0.88, green: 0.56, blue: 0.16, alpha: 1),
                        NSColor(srgbRed: 0.58, green: 0.30, blue: 0.08, alpha: 0.94)
                    ],
                    haloColor: NSColor(srgbRed: 1.00, green: 0.86, blue: 0.34, alpha: 0.98),
                    eyeGlow: NSColor(srgbRed: 1.00, green: 0.95, blue: 0.72, alpha: 1),
                    faceBg: NSColor(srgbRed: 0.18, green: 0.10, blue: 0.04, alpha: 1),
                    rimStroke: NSColor(srgbRed: 1.00, green: 0.90, blue: 0.52, alpha: 0.82),
                    auraColor: NSColor(srgbRed: 1.00, green: 0.72, blue: 0.22, alpha: 0.52)
                )
            case .emerald:
                // Forest jade spirit deity
                return Palette(
                    robeGrad: [
                        NSColor(srgbRed: 0.58, green: 0.94, blue: 0.72, alpha: 1),
                        NSColor(srgbRed: 0.22, green: 0.68, blue: 0.46, alpha: 1),
                        NSColor(srgbRed: 0.09, green: 0.38, blue: 0.26, alpha: 0.94)
                    ],
                    haloColor: NSColor(srgbRed: 0.64, green: 1.00, blue: 0.76, alpha: 0.95),
                    eyeGlow: NSColor(srgbRed: 0.84, green: 1.00, blue: 0.86, alpha: 1),
                    faceBg: NSColor(srgbRed: 0.05, green: 0.14, blue: 0.10, alpha: 1),
                    rimStroke: NSColor(srgbRed: 0.70, green: 1.00, blue: 0.82, alpha: 0.80),
                    auraColor: NSColor(srgbRed: 0.34, green: 0.96, blue: 0.62, alpha: 0.48)
                )
            case .bioluminescent:
                // Astral midnight-cyan cosmic deity
                return Palette(
                    robeGrad: [
                        NSColor(srgbRed: 0.20, green: 0.46, blue: 0.64, alpha: 1),
                        NSColor(srgbRed: 0.09, green: 0.18, blue: 0.32, alpha: 1),
                        NSColor(srgbRed: 0.04, green: 0.08, blue: 0.16, alpha: 0.95)
                    ],
                    haloColor: NSColor(srgbRed: 0.44, green: 0.98, blue: 1.00, alpha: 0.98),
                    eyeGlow: NSColor(srgbRed: 0.72, green: 1.00, blue: 1.00, alpha: 1),
                    faceBg: NSColor(srgbRed: 0.02, green: 0.05, blue: 0.10, alpha: 1),
                    rimStroke: NSColor(srgbRed: 0.48, green: 0.98, blue: 1.00, alpha: 0.90),
                    auraColor: NSColor(srgbRed: 0.28, green: 0.94, blue: 1.00, alpha: 0.56)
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

        // Serene drift lean + slight nod toward cursor
        context.rotate(by: -pose.bankAngle * 0.6 + pose.headYaw * 0.18)

        // 1. Soft divine radial aura behind the deity
        let haloExpand: CGFloat = 1.0 + pose.boopCurlAmount * 0.25
        let auraColors = [
            palette.auraColor.cgColor,
            palette.auraColor.withAlphaComponent(0.0).cgColor
        ] as CFArray
        if let aGrad = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: auraColors, locations: [0.0, 1.0]) {
            context.drawRadialGradient(
                aGrad,
                startCenter: CGPoint(x: 0, y: 4),
                startRadius: 2.0,
                endCenter: CGPoint(x: 0, y: 4),
                endRadius: 24.0 * haloExpand,
                options: [.drawsBeforeStartLocation]
            )
        }

        // 2. Slowly rotating sacred geometric halo ring + 8 delicate sun-rays
        context.saveGState()
        context.translateBy(x: 0, y: 6.5)
        context.rotate(by: t * 0.35)
        let haloR = 13.5 * haloExpand

        context.setShadow(offset: .zero, blur: 5.0, color: palette.haloColor.cgColor)
        context.setStrokeColor(palette.haloColor.cgColor)
        context.setLineWidth(1.35)
        context.strokeEllipse(in: CGRect(x: -haloR, y: -haloR, width: haloR * 2, height: haloR * 2))

        for i in 0..<8 {
            let ang = CGFloat(i) * (.pi / 4.0)
            let innerR = haloR + 1.4
            let outerR = haloR + (i % 2 == 0 ? 5.2 : 3.2)
            context.setLineWidth(i % 2 == 0 ? 1.2 : 0.85)
            context.move(to: CGPoint(x: cos(ang) * innerR, y: sin(ang) * innerR))
            context.addLine(to: CGPoint(x: cos(ang) * outerR, y: sin(ang) * outerR))
            context.strokePath()
        }
        context.restoreGState()

        // 3. Three tiny orbiting celestial motes
        for i in 0..<3 {
            let orbitAngle = t * 1.3 + CGFloat(i) * (2.0 * .pi / 3.0)
            let mx = cos(orbitAngle) * 18.0
            let my = sin(orbitAngle) * 5.0 - 2.0
            let moteR: CGFloat = 1.4
            context.setFillColor(palette.haloColor.withAlphaComponent(0.85).cgColor)
            context.fillEllipse(in: CGRect(x: mx - moteR, y: my - moteR, width: moteR * 2, height: moteR * 2))
        }

        // 4. Gently billowing celestial mantle / hooded robe
        let billow = sin(t * 2.6) * 2.0
        let robePath = CGMutablePath()
        robePath.move(to: CGPoint(x: 0, y: 15.5))
        robePath.addCurve(
            to: CGPoint(x: 11.0 + billow * 0.4, y: -12.5),
            control1: CGPoint(x: 10.5, y: 13.5),
            control2: CGPoint(x: 12.5, y: -2.0)
        )
        robePath.addQuadCurve(
            to: CGPoint(x: 0, y: -15.5 + billow * 0.3),
            control: CGPoint(x: 5.5, y: -11.0)
        )
        robePath.addQuadCurve(
            to: CGPoint(x: -11.0 + billow * 0.4, y: -12.5),
            control: CGPoint(x: -5.5, y: -11.0)
        )
        robePath.addCurve(
            to: CGPoint(x: 0, y: 15.5),
            control1: CGPoint(x: -12.5, y: -2.0),
            control2: CGPoint(x: -10.5, y: 13.5)
        )
        robePath.closeSubpath()

        context.saveGState()
        context.addPath(robePath)
        context.clip()
        let robeColors = palette.robeGrad.map(\.cgColor) as CFArray
        if let rGrad = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: robeColors, locations: [0.0, 0.55, 1.0]) {
            context.drawLinearGradient(
                rGrad,
                start: CGPoint(x: -6, y: 16),
                end: CGPoint(x: 8, y: -16),
                options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
            )
        }
        context.restoreGState()

        context.addPath(robePath)
        context.setStrokeColor(palette.rimStroke.cgColor)
        context.setLineWidth(0.95)
        context.strokePath()

        // 5. Recessed serene shadow-hood face opening
        let faceRect = CGRect(x: -6.2, y: 0.2, width: 12.4, height: 11.4)
        context.setFillColor(palette.faceBg.cgColor)
        context.fillEllipse(in: faceRect)

        // 6. Calm glowing celestial eyes + subtle forehead star
        context.saveGState()
        context.setShadow(offset: .zero, blur: 3.5, color: palette.eyeGlow.cgColor)
        let lookX = pose.lookDirection.dx * 1.0
        let lookY = pose.lookDirection.dy * 0.7

        // Tiny glowing third-eye / forehead diamond
        context.setFillColor(palette.haloColor.cgColor)
        context.fillEllipse(in: CGRect(x: -0.9 + lookX * 0.4, y: 8.4 + lookY * 0.3, width: 1.8, height: 1.8))

        for side in [-1.0 as CGFloat, 1.0 as CGFloat] {
            let ex = side * 2.8 + lookX
            let ey = 5.4 + lookY

            if pose.isBooped || pose.isBlinking {
                // Benevolent serene smiling eye arcs
                context.setStrokeColor(palette.eyeGlow.cgColor)
                context.setLineWidth(1.3)
                context.move(to: CGPoint(x: ex - 1.8, y: ey - 0.3))
                context.addQuadCurve(to: CGPoint(x: ex + 1.8, y: ey - 0.3), control: CGPoint(x: ex, y: ey + 1.6))
                context.strokePath()
            } else {
                context.setFillColor(palette.eyeGlow.cgColor)
                context.fillEllipse(in: CGRect(x: ex - 1.5, y: ey - 1.2, width: 3.0, height: 2.4))
            }
        }
        context.restoreGState()

        context.restoreGState()
    }
}

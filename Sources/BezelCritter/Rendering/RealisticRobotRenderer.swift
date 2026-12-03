import AppKit
import CoreGraphics

public enum RealisticRobotRenderer {
    public struct Pose {
        public let style: CritterStyle
        public let animationTime: TimeInterval
        public let lookDirection: CGVector
        public let headYaw: CGFloat
        public let bankAngle: CGFloat
        public let isBlinking: Bool
        public let isBooped: Bool
        public let isRetreating: Bool
        public let isStartled: Bool
    }

    private struct Palette {
        let shellGrad: [NSColor]
        let visorBg: NSColor
        let ledColor: NSColor
        let thrusterColor: NSColor
        let rimStroke: NSColor
        let shadowColor: NSColor

        static func forStyle(_ style: CritterStyle) -> Palette {
            switch style {
            case .natural:
                // Anodized brushed aluminum Apple-hardware micro-drone
                return Palette(
                    shellGrad: [
                        NSColor(srgbRed: 0.90, green: 0.92, blue: 0.95, alpha: 1),
                        NSColor(srgbRed: 0.68, green: 0.71, blue: 0.76, alpha: 1),
                        NSColor(srgbRed: 0.42, green: 0.45, blue: 0.50, alpha: 1)
                    ],
                    visorBg: NSColor(srgbRed: 0.06, green: 0.08, blue: 0.11, alpha: 1),
                    ledColor: NSColor(srgbRed: 0.36, green: 0.86, blue: 1.0, alpha: 1),
                    thrusterColor: NSColor(srgbRed: 0.34, green: 0.80, blue: 1.0, alpha: 0.85),
                    rimStroke: NSColor(white: 1.0, alpha: 0.65),
                    shadowColor: NSColor(white: 0, alpha: 0.34)
                )
            case .ivory:
                // Matte ceramic-white EVA-style pod
                return Palette(
                    shellGrad: [
                        NSColor(srgbRed: 1.00, green: 0.99, blue: 0.97, alpha: 1),
                        NSColor(srgbRed: 0.92, green: 0.90, blue: 0.87, alpha: 1),
                        NSColor(srgbRed: 0.76, green: 0.74, blue: 0.70, alpha: 1)
                    ],
                    visorBg: NSColor(srgbRed: 0.05, green: 0.06, blue: 0.09, alpha: 1),
                    ledColor: NSColor(srgbRed: 0.30, green: 0.92, blue: 1.0, alpha: 1),
                    thrusterColor: NSColor(srgbRed: 0.36, green: 0.88, blue: 1.0, alpha: 0.88),
                    rimStroke: NSColor(srgbRed: 0.48, green: 0.46, blue: 0.44, alpha: 0.45),
                    shadowColor: NSColor(white: 0, alpha: 0.36)
                )
            case .amber:
                // Brushed champagne-gold / brass automaton
                return Palette(
                    shellGrad: [
                        NSColor(srgbRed: 0.99, green: 0.84, blue: 0.48, alpha: 1),
                        NSColor(srgbRed: 0.82, green: 0.58, blue: 0.22, alpha: 1),
                        NSColor(srgbRed: 0.48, green: 0.31, blue: 0.10, alpha: 1)
                    ],
                    visorBg: NSColor(srgbRed: 0.08, green: 0.06, blue: 0.04, alpha: 1),
                    ledColor: NSColor(srgbRed: 1.0, green: 0.78, blue: 0.24, alpha: 1),
                    thrusterColor: NSColor(srgbRed: 1.0, green: 0.68, blue: 0.20, alpha: 0.88),
                    rimStroke: NSColor(srgbRed: 1.0, green: 0.90, blue: 0.60, alpha: 0.65),
                    shadowColor: NSColor(white: 0, alpha: 0.36)
                )
            case .emerald:
                // Matte emerald-titanium recon drone
                return Palette(
                    shellGrad: [
                        NSColor(srgbRed: 0.42, green: 0.84, blue: 0.68, alpha: 1),
                        NSColor(srgbRed: 0.18, green: 0.56, blue: 0.44, alpha: 1),
                        NSColor(srgbRed: 0.08, green: 0.30, blue: 0.24, alpha: 1)
                    ],
                    visorBg: NSColor(srgbRed: 0.04, green: 0.09, blue: 0.08, alpha: 1),
                    ledColor: NSColor(srgbRed: 0.52, green: 1.0, blue: 0.62, alpha: 1),
                    thrusterColor: NSColor(srgbRed: 0.34, green: 0.98, blue: 0.62, alpha: 0.88),
                    rimStroke: NSColor(srgbRed: 0.62, green: 1.0, blue: 0.82, alpha: 0.65),
                    shadowColor: NSColor(white: 0, alpha: 0.36)
                )
            case .bioluminescent:
                // Stealth Space Black obsidian drone with intense cyan plasma thrusters
                return Palette(
                    shellGrad: [
                        NSColor(srgbRed: 0.22, green: 0.26, blue: 0.34, alpha: 1),
                        NSColor(srgbRed: 0.10, green: 0.13, blue: 0.18, alpha: 1),
                        NSColor(srgbRed: 0.04, green: 0.06, blue: 0.09, alpha: 1)
                    ],
                    visorBg: NSColor(srgbRed: 0.02, green: 0.04, blue: 0.07, alpha: 1),
                    ledColor: NSColor(srgbRed: 0.44, green: 0.98, blue: 1.0, alpha: 1),
                    thrusterColor: NSColor(srgbRed: 0.38, green: 0.96, blue: 1.0, alpha: 0.95),
                    rimStroke: NSColor(srgbRed: 0.44, green: 0.98, blue: 1.0, alpha: 0.88),
                    shadowColor: NSColor(srgbRed: 0.24, green: 0.92, blue: 1.0, alpha: 0.45)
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

        // Velocity-driven aerodynamic hover banking + gentle curious tilt toward cursor
        context.rotate(by: -pose.bankAngle + pose.headYaw * 0.18)

        // 1. Pulsing anti-gravity ion thruster plume underneath the pod
        let pulse = 0.82 + sin(t * 24.0) * 0.18
        let thrustScale: CGFloat = pose.isStartled ? 1.55 : (pose.isRetreating ? 1.25 : 1.0)
        let plumeH = 12.0 * pulse * thrustScale
        let plumeW = 9.0 * (0.9 + pulse * 0.15)

        context.saveGState()
        let plumeGradColors = [
            palette.thrusterColor.cgColor,
            palette.thrusterColor.withAlphaComponent(0.0).cgColor
        ] as CFArray
        if let pGrad = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: plumeGradColors, locations: [0.0, 1.0]) {
            context.drawRadialGradient(
                pGrad,
                startCenter: CGPoint(x: 0, y: -14.5),
                startRadius: 1.0,
                endCenter: CGPoint(x: 0, y: -15.5 - plumeH * 0.4),
                endRadius: plumeH + 3.0,
                options: [.drawsBeforeStartLocation]
            )
        }
        // Crisp luminous plasma core cone
        let cone = CGMutablePath()
        cone.move(to: CGPoint(x: -plumeW * 0.42, y: -13.5))
        cone.addLine(to: CGPoint(x: plumeW * 0.42, y: -13.5))
        cone.addLine(to: CGPoint(x: 0, y: -13.5 - plumeH))
        cone.closeSubpath()
        context.setFillColor(NSColor(white: 1.0, alpha: 0.78).cgColor)
        context.addPath(cone)
        context.fillPath()
        context.restoreGState()

        // Cast shadow for chassis & fins
        context.saveGState()
        context.setShadow(
            offset: pose.style == .bioluminescent ? .zero : CGSize(width: 2.0, height: -4.5),
            blur: pose.style == .bioluminescent ? 8.0 : 5.5,
            color: palette.shadowColor.cgColor
        )

        // 2. Top micro-antenna with pulsing beacon LED
        context.setStrokeColor(palette.shellGrad[1].cgColor)
        context.setLineWidth(1.5)
        context.move(to: CGPoint(x: 0, y: 12.5))
        context.addLine(to: CGPoint(x: 0, y: 18.5))
        context.strokePath()

        let beaconAlpha = 0.55 + (sin(t * 4.5) + 1.0) * 0.22
        context.setFillColor(palette.ledColor.withAlphaComponent(beaconAlpha).cgColor)
        context.fillEllipse(in: CGRect(x: -2.2, y: 17.2, width: 4.4, height: 4.4))

        // 3. Detached magnetic hovering stabilizer arms/fins
        for side in [-1.0 as CGFloat, 1.0 as CGFloat] {
            let finBob = sin(t * 3.8 + side * 1.2) * 1.6
            let finRect = CGRect(x: side * 15.8 - 2.4, y: -5.5 + finBob, width: 4.8, height: 10.0)
            let finPath = CGPath(roundedRect: finRect, cornerWidth: 2.3, cornerHeight: 2.3, transform: nil)
            context.setFillColor(palette.shellGrad[1].cgColor)
            context.addPath(finPath)
            context.fillPath()
            context.setStrokeColor(palette.rimStroke.cgColor)
            context.setLineWidth(0.7)
            context.addPath(finPath)
            context.strokePath()
        }

        // 4. Sculpted aerodynamic pod chassis
        let bodyRect = CGRect(x: -13.5, y: -13.5, width: 27.0, height: 26.5)
        let bodyPath = CGPath(roundedRect: bodyRect, cornerWidth: 11.5, cornerHeight: 11.5, transform: nil)

        context.saveGState()
        context.addPath(bodyPath)
        context.clip()
        let shellColors = palette.shellGrad.map(\.cgColor) as CFArray
        if let grad = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: shellColors, locations: [0.0, 0.52, 1.0]) {
            context.drawRadialGradient(
                grad,
                startCenter: CGPoint(x: -4.5, y: 6.5),
                startRadius: 1.0,
                endCenter: CGPoint(x: 0, y: 0),
                endRadius: 17.5,
                options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
            )
        }
        context.restoreGState()

        context.addPath(bodyPath)
        context.setStrokeColor(palette.rimStroke.cgColor)
        context.setLineWidth(0.95)
        context.strokePath()

        // 5. Curved obsidian glass visor
        let visorRect = CGRect(x: -10.2, y: -4.8, width: 20.4, height: 11.4)
        let visorPath = CGPath(roundedRect: visorRect, cornerWidth: 5.4, cornerHeight: 5.4, transform: nil)
        context.setFillColor(palette.visorBg.cgColor)
        context.addPath(visorPath)
        context.fillPath()

        // Subtle glass specular reflection strip across top of visor
        context.saveGState()
        context.addPath(visorPath)
        context.clip()
        context.setFillColor(NSColor(white: 1.0, alpha: 0.16).cgColor)
        context.fill(CGRect(x: -10.2, y: 2.2, width: 20.4, height: 4.5))
        context.restoreGState()

        // 6. Expressive glowing LED eyes inside visor
        context.saveGState()
        context.setShadow(offset: .zero, blur: 4.5, color: palette.ledColor.withAlphaComponent(0.85).cgColor)

        let lookX = pose.lookDirection.dx * 1.8
        let lookY = pose.lookDirection.dy * 1.1

        for side in [-1.0 as CGFloat, 1.0 as CGFloat] {
            let ex = side * 4.4 + lookX
            let ey = 0.8 + lookY

            if pose.isBooped {
                // Happy glowing curved LED arcs!
                context.setStrokeColor(palette.ledColor.cgColor)
                context.setLineWidth(2.0)
                context.move(to: CGPoint(x: ex - 2.6, y: ey - 0.8))
                context.addQuadCurve(to: CGPoint(x: ex + 2.6, y: ey - 0.8), control: CGPoint(x: ex, y: ey + 3.0))
                context.strokePath()
            } else if pose.isBlinking {
                context.setStrokeColor(palette.ledColor.cgColor)
                context.setLineWidth(1.6)
                context.move(to: CGPoint(x: ex - 2.4, y: ey))
                context.addLine(to: CGPoint(x: ex + 2.4, y: ey))
                context.strokePath()
            } else {
                let eyeRect = CGRect(x: ex - 2.3, y: ey - 2.7, width: 4.6, height: 5.4)
                context.setFillColor(palette.ledColor.cgColor)
                context.fillEllipse(in: eyeRect)
                context.setFillColor(NSColor(white: 1.0, alpha: 0.72).cgColor)
                context.fillEllipse(in: CGRect(x: ex - 1.1, y: ey + 0.5, width: 1.3, height: 1.3))
            }
        }
        context.restoreGState()

        context.restoreGState()
        context.restoreGState()
    }
}

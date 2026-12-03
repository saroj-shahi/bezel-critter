import AppKit
import CoreGraphics

public enum RealisticGeckoRenderer {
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
        public let isRetreating: Bool
    }

    private struct SpineNode {
        let point: CGPoint
        let radius: CGFloat
    }

    private struct Palette {
        let limb: NSColor
        let toePad: NSColor
        let bodyGrad: [NSColor]
        let dorsalRidge: NSColor
        let outline: NSColor
        let darkMottle: NSColor
        let accentSpot: NSColor
        let eyelidRim: NSColor
        let eyelidClosed: NSColor
        let iris: NSColor
        let shadowColor: NSColor

        static func forStyle(_ style: CritterStyle) -> Palette {
            switch style {
            case .natural:
                return Palette(
                    limb: NSColor(srgbRed: 0.31, green: 0.54, blue: 0.26, alpha: 1),
                    toePad: NSColor(srgbRed: 0.48, green: 0.70, blue: 0.40, alpha: 0.96),
                    bodyGrad: [
                        NSColor(srgbRed: 0.48, green: 0.73, blue: 0.38, alpha: 1),
                        NSColor(srgbRed: 0.30, green: 0.54, blue: 0.25, alpha: 1),
                        NSColor(srgbRed: 0.18, green: 0.35, blue: 0.16, alpha: 1)
                    ],
                    dorsalRidge: NSColor(srgbRed: 0.72, green: 0.90, blue: 0.55, alpha: 0.45),
                    outline: NSColor(srgbRed: 0.56, green: 0.78, blue: 0.46, alpha: 0.55),
                    darkMottle: NSColor(srgbRed: 0.14, green: 0.28, blue: 0.12, alpha: 0.45),
                    accentSpot: NSColor(srgbRed: 0.80, green: 0.46, blue: 0.24, alpha: 0.50),
                    eyelidRim: NSColor(srgbRed: 0.18, green: 0.34, blue: 0.15, alpha: 1),
                    eyelidClosed: NSColor(srgbRed: 0.34, green: 0.56, blue: 0.28, alpha: 1),
                    iris: NSColor(srgbRed: 0.92, green: 0.76, blue: 0.26, alpha: 1),
                    shadowColor: NSColor(white: 0.0, alpha: 0.32)
                )

            case .ivory:
                // Translucent pearl-cream house gecko — pops vividly on dark backgrounds!
                return Palette(
                    limb: NSColor(srgbRed: 0.86, green: 0.82, blue: 0.74, alpha: 1),
                    toePad: NSColor(srgbRed: 0.98, green: 0.95, blue: 0.90, alpha: 0.98),
                    bodyGrad: [
                        NSColor(srgbRed: 0.98, green: 0.96, blue: 0.91, alpha: 1),
                        NSColor(srgbRed: 0.88, green: 0.83, blue: 0.75, alpha: 1),
                        NSColor(srgbRed: 0.68, green: 0.62, blue: 0.54, alpha: 1)
                    ],
                    dorsalRidge: NSColor(srgbRed: 1.0, green: 0.99, blue: 0.96, alpha: 0.65),
                    outline: NSColor(srgbRed: 0.48, green: 0.43, blue: 0.37, alpha: 0.58),
                    darkMottle: NSColor(srgbRed: 0.68, green: 0.60, blue: 0.50, alpha: 0.42),
                    accentSpot: NSColor(srgbRed: 0.82, green: 0.66, blue: 0.52, alpha: 0.48),
                    eyelidRim: NSColor(srgbRed: 0.64, green: 0.58, blue: 0.50, alpha: 1),
                    eyelidClosed: NSColor(srgbRed: 0.88, green: 0.84, blue: 0.76, alpha: 1),
                    iris: NSColor(srgbRed: 0.92, green: 0.68, blue: 0.24, alpha: 1),
                    shadowColor: NSColor(white: 0.0, alpha: 0.40)
                )

            case .amber:
                // Golden-tangerine leopard gecko
                return Palette(
                    limb: NSColor(srgbRed: 0.86, green: 0.60, blue: 0.18, alpha: 1),
                    toePad: NSColor(srgbRed: 0.98, green: 0.80, blue: 0.42, alpha: 0.96),
                    bodyGrad: [
                        NSColor(srgbRed: 0.99, green: 0.82, blue: 0.36, alpha: 1),
                        NSColor(srgbRed: 0.88, green: 0.58, blue: 0.16, alpha: 1),
                        NSColor(srgbRed: 0.58, green: 0.34, blue: 0.08, alpha: 1)
                    ],
                    dorsalRidge: NSColor(srgbRed: 1.0, green: 0.92, blue: 0.64, alpha: 0.55),
                    outline: NSColor(srgbRed: 1.0, green: 0.85, blue: 0.48, alpha: 0.55),
                    darkMottle: NSColor(srgbRed: 0.28, green: 0.15, blue: 0.05, alpha: 0.72),
                    accentSpot: NSColor(srgbRed: 0.34, green: 0.18, blue: 0.06, alpha: 0.75),
                    eyelidRim: NSColor(srgbRed: 0.58, green: 0.34, blue: 0.08, alpha: 1),
                    eyelidClosed: NSColor(srgbRed: 0.88, green: 0.62, blue: 0.20, alpha: 1),
                    iris: NSColor(srgbRed: 0.96, green: 0.84, blue: 0.36, alpha: 1),
                    shadowColor: NSColor(white: 0.0, alpha: 0.36)
                )

            case .emerald:
                // Vivid Madagascar day gecko with crimson-orange dorsal spots
                return Palette(
                    limb: NSColor(srgbRed: 0.24, green: 0.78, blue: 0.34, alpha: 1),
                    toePad: NSColor(srgbRed: 0.54, green: 0.96, blue: 0.58, alpha: 0.96),
                    bodyGrad: [
                        NSColor(srgbRed: 0.48, green: 0.96, blue: 0.44, alpha: 1),
                        NSColor(srgbRed: 0.20, green: 0.76, blue: 0.32, alpha: 1),
                        NSColor(srgbRed: 0.10, green: 0.46, blue: 0.20, alpha: 1)
                    ],
                    dorsalRidge: NSColor(srgbRed: 0.76, green: 1.0, blue: 0.68, alpha: 0.55),
                    outline: NSColor(srgbRed: 0.58, green: 1.0, blue: 0.56, alpha: 0.60),
                    darkMottle: NSColor(srgbRed: 0.12, green: 0.42, blue: 0.18, alpha: 0.42),
                    accentSpot: NSColor(srgbRed: 0.96, green: 0.34, blue: 0.18, alpha: 0.88),
                    eyelidRim: NSColor(srgbRed: 0.14, green: 0.50, blue: 0.22, alpha: 1),
                    eyelidClosed: NSColor(srgbRed: 0.30, green: 0.80, blue: 0.36, alpha: 1),
                    iris: NSColor(srgbRed: 0.98, green: 0.82, blue: 0.24, alpha: 1),
                    shadowColor: NSColor(white: 0.0, alpha: 0.34)
                )

            case .bioluminescent:
                // Midnight-teal gecko with glowing aqua-cyan ridge & toe pads
                return Palette(
                    limb: NSColor(srgbRed: 0.14, green: 0.42, blue: 0.52, alpha: 1),
                    toePad: NSColor(srgbRed: 0.46, green: 0.98, blue: 1.0, alpha: 0.98),
                    bodyGrad: [
                        NSColor(srgbRed: 0.28, green: 0.86, blue: 0.94, alpha: 1),
                        NSColor(srgbRed: 0.10, green: 0.34, blue: 0.46, alpha: 1),
                        NSColor(srgbRed: 0.04, green: 0.14, blue: 0.22, alpha: 1)
                    ],
                    dorsalRidge: NSColor(srgbRed: 0.58, green: 1.0, blue: 1.0, alpha: 0.88),
                    outline: NSColor(srgbRed: 0.44, green: 0.98, blue: 1.0, alpha: 0.85),
                    darkMottle: NSColor(srgbRed: 0.06, green: 0.22, blue: 0.32, alpha: 0.55),
                    accentSpot: NSColor(srgbRed: 0.54, green: 1.0, blue: 0.96, alpha: 0.90),
                    eyelidRim: NSColor(srgbRed: 0.26, green: 0.78, blue: 0.88, alpha: 1),
                    eyelidClosed: NSColor(srgbRed: 0.14, green: 0.44, blue: 0.56, alpha: 1),
                    iris: NSColor(srgbRed: 0.62, green: 1.0, blue: 0.96, alpha: 1),
                    shadowColor: NSColor(srgbRed: 0.25, green: 0.92, blue: 1.0, alpha: 0.42)
                )
            }
        }
    }

    /// Draws a realistic, procedurally articulated gecko clinging head-down to the glass.
    /// In local coordinates, `+Y` is toward the notch (tail) and `-Y` is downward (head/snout).
    public static func draw(in context: CGContext, pose: Pose) {
        let palette = Palette.forStyle(pose.style)

        context.saveGState()
        context.setShouldAntialias(true)
        context.setLineCap(.round)
        context.setLineJoin(.round)

        context.saveGState()
        let shadowOffset = pose.style == .bioluminescent
            ? CGSize(width: 0, height: 0)
            : CGSize(width: 2.0, height: -3.2)
        let shadowBlur: CGFloat = pose.style == .bioluminescent ? 7.0 : 4.2
        context.setShadow(
            offset: shadowOffset,
            blur: shadowBlur,
            color: palette.shadowColor.cgColor
        )
        drawGeckoGeometry(in: context, pose: pose, palette: palette)
        context.restoreGState()

        context.restoreGState()
    }

    private static func drawGeckoGeometry(in context: CGContext, pose: Pose, palette: Palette) {
        let spine = buildSpine(pose: pose)
        guard spine.count >= 12 else { return }

        let shoulderNode = spine[3]
        let hipNode = spine[6]
        let headNode = spine[1]
        let snoutNode = spine[0]

        drawLeg(in: context, attach: shoulderNode.point, side: -1, isFront: true, phase: pose.gaitPhase, isMoving: pose.isMoving, palette: palette)
        drawLeg(in: context, attach: shoulderNode.point, side: 1, isFront: true, phase: pose.gaitPhase + .pi, isMoving: pose.isMoving, palette: palette)
        drawLeg(in: context, attach: hipNode.point, side: -1, isFront: false, phase: pose.gaitPhase + .pi, isMoving: pose.isMoving, palette: palette)
        drawLeg(in: context, attach: hipNode.point, side: 1, isFront: false, phase: pose.gaitPhase, isMoving: pose.isMoving, palette: palette)

        if pose.isBooped && pose.boopCurlAmount > 0.35 {
            drawTongueFlick(in: context, snout: snoutNode.point, headYaw: pose.headYaw, amount: pose.boopCurlAmount)
        }

        drawBodyAndTail(in: context, spine: spine, palette: palette)
        drawDorsalMarkings(in: context, spine: spine, palette: palette)
        drawEyes(in: context, head: headNode.point, snout: snoutNode.point, pose: pose, palette: palette)
    }

    private static func buildSpine(pose: Pose) -> [SpineNode] {
        let t = CGFloat(pose.animationTime)
        let breathe = 1.0 + sin(t * 2.5) * 0.04
        let waveAmp: CGFloat = pose.isMoving ? 2.1 : 0.45
        let tailIdleSway = sin(t * 1.8) * (pose.isBooped ? 4.2 : 2.2)

        let profile: [(CGFloat, CGFloat)] = [
            (-16.5, 1.5),
            (-12.8, 3.7),
            (-9.2,  2.5),
            (-5.4,  3.8 * breathe),
            (-1.2,  4.4 * breathe),
            ( 3.2,  4.2 * breathe),
            ( 7.2,  3.3),
            (10.8,  2.4),
            (14.2,  1.9),
            (17.5,  1.45),
            (20.6,  1.05),
            (23.5,  0.70),
            (26.2,  0.35)
        ]

        return profile.enumerated().map { idx, item in
            let (y, radius) = item
            var x: CGFloat = 0

            if idx <= 1 {
                let headFactor: CGFloat = idx == 0 ? 5.2 : 2.6
                x = sin(pose.headYaw) * headFactor
            } else if idx <= 6 {
                let phase = pose.gaitPhase - CGFloat(idx) * 0.55
                x = sin(phase) * waveAmp
            } else {
                let tailProgress = CGFloat(idx - 6) / 6.0
                let phase = pose.gaitPhase - CGFloat(idx) * 0.58
                let crawlRipple = sin(phase) * (waveAmp * (1.0 + tailProgress * 0.9))
                let ambientCurl = tailIdleSway * tailProgress * tailProgress
                x = crawlRipple + ambientCurl
            }

            return SpineNode(point: CGPoint(x: x, y: y), radius: radius)
        }
    }

    private static func drawLeg(
        in context: CGContext,
        attach: CGPoint,
        side: CGFloat,
        isFront: Bool,
        phase: CGFloat,
        isMoving: Bool,
        palette: Palette
    ) {
        let stride = isMoving ? sin(phase) : 0
        let lift = isMoving ? max(0, cos(phase)) : 0

        let upperAngle: CGFloat = isFront
            ? (-0.35 + stride * 0.42)
            : (0.45 + stride * 0.42)
        let upperLen: CGFloat = isFront ? 5.2 : 5.8
        let lowerLen: CGFloat = isFront ? 4.4 : 4.8

        let elbow = CGPoint(
            x: attach.x + side * cos(upperAngle) * upperLen,
            y: attach.y + sin(upperAngle) * upperLen
        )

        let lowerAngle: CGFloat = isFront
            ? (-1.05 + stride * 0.25)
            : (-0.25 + stride * 0.30)
        let foot = CGPoint(
            x: elbow.x + side * cos(lowerAngle) * lowerLen,
            y: elbow.y + sin(lowerAngle) * lowerLen
        )

        context.setStrokeColor(palette.limb.cgColor)
        context.setLineWidth(2.4)
        context.move(to: attach)
        context.addLine(to: elbow)
        context.strokePath()

        context.setLineWidth(1.9)
        context.move(to: elbow)
        context.addLine(to: foot)
        context.strokePath()

        let baseFootAngle = atan2(foot.y - elbow.y, foot.x - elbow.x)
        let toeOffsets: [CGFloat] = [-0.95, -0.45, 0.0, 0.45, 0.90]
        let toeLengths: [CGFloat] = [2.2, 2.7, 3.0, 2.7, 2.1]
        let spreadScale: CGFloat = 1.0 - lift * 0.12

        for (i, angleOffset) in toeOffsets.enumerated() {
            let a = baseFootAngle + angleOffset * spreadScale
            let len = toeLengths[i]
            let toeTip = CGPoint(
                x: foot.x + cos(a) * len,
                y: foot.y + sin(a) * len
            )

            context.setStrokeColor(palette.limb.cgColor)
            context.setLineWidth(0.95)
            context.move(to: foot)
            context.addLine(to: toeTip)
            context.strokePath()

            context.setFillColor(palette.toePad.cgColor)
            context.fillEllipse(in: CGRect(x: toeTip.x - 0.72, y: toeTip.y - 0.72, width: 1.44, height: 1.44))
        }
    }

    private static func drawBodyAndTail(in context: CGContext, spine: [SpineNode], palette: Palette) {
        var leftEdge: [CGPoint] = []
        var rightEdge: [CGPoint] = []

        for i in 0..<spine.count {
            let curr = spine[i].point
            let prev = spine[max(0, i - 1)].point
            let next = spine[min(spine.count - 1, i + 1)].point

            let tx = next.x - prev.x
            let ty = next.y - prev.y
            let len = max(0.001, hypot(tx, ty))
            let nx = -ty / len
            let ny = tx / len

            let r = spine[i].radius
            leftEdge.append(CGPoint(x: curr.x + nx * r, y: curr.y + ny * r))
            rightEdge.append(CGPoint(x: curr.x - nx * r, y: curr.y - ny * r))
        }

        let path = CGMutablePath()
        let snout = spine[0].point
        path.move(to: CGPoint(x: snout.x, y: snout.y - 1.4))

        for pt in leftEdge {
            path.addLine(to: pt)
        }
        if let tailTip = spine.last?.point {
            path.addLine(to: CGPoint(x: tailTip.x, y: tailTip.y + 0.8))
        }
        for pt in rightEdge.reversed() {
            path.addLine(to: pt)
        }
        path.closeSubpath()

        context.saveGState()
        context.addPath(path)
        context.clip()

        let colors = palette.bodyGrad.map(\.cgColor) as CFArray
        let locations: [CGFloat] = [0.0, 0.55, 1.0]

        if let gradient = CGGradient(
            colorsSpace: CGColorSpaceCreateDeviceRGB(),
            colors: colors,
            locations: locations
        ) {
            context.drawLinearGradient(
                gradient,
                start: CGPoint(x: -7, y: -12),
                end: CGPoint(x: 8, y: 18),
                options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
            )
        }

        context.setStrokeColor(palette.dorsalRidge.cgColor)
        context.setLineWidth(1.6)
        context.move(to: spine[1].point)
        for i in 2..<(spine.count - 2) {
            context.addLine(to: spine[i].point)
        }
        context.strokePath()

        context.restoreGState()

        context.addPath(path)
        context.setStrokeColor(palette.outline.cgColor)
        context.setLineWidth(0.75)
        context.strokePath()
    }

    private static func drawDorsalMarkings(in context: CGContext, spine: [SpineNode], palette: Palette) {
        for idx in 3...9 {
            let p = spine[idx].point
            let r = spine[idx].radius * 0.28
            context.setFillColor((idx % 2 == 0 ? palette.accentSpot : palette.darkMottle).cgColor)
            context.fillEllipse(in: CGRect(x: p.x - r, y: p.y - r * 0.8, width: r * 2, height: r * 1.6))

            if idx >= 3 && idx <= 6 {
                context.setFillColor(palette.darkMottle.cgColor)
                let sideOff = spine[idx].radius * 0.48
                context.fillEllipse(in: CGRect(x: p.x - sideOff - 0.6, y: p.y - 0.5, width: 1.2, height: 1.0))
                context.fillEllipse(in: CGRect(x: p.x + sideOff - 0.6, y: p.y + 0.3, width: 1.2, height: 1.0))
            }
        }
    }

    private static func drawEyes(in context: CGContext, head: CGPoint, snout: CGPoint, pose: Pose, palette: Palette) {
        let headAngle = atan2(snout.y - head.y, snout.x - head.x)
        let perpX = -sin(headAngle)
        let perpY = cos(headAngle)

        for side in [-1.0 as CGFloat, 1.0 as CGFloat] {
            let ex = head.x + perpX * side * 2.55
            let ey = head.y + perpY * side * 2.55
            let eyeR: CGFloat = 1.55

            context.setFillColor(palette.eyelidRim.cgColor)
            context.fillEllipse(in: CGRect(x: ex - eyeR - 0.25, y: ey - eyeR - 0.25, width: (eyeR + 0.25) * 2, height: (eyeR + 0.25) * 2))

            if pose.isBlinking {
                context.setFillColor(palette.eyelidClosed.cgColor)
                context.fillEllipse(in: CGRect(x: ex - eyeR, y: ey - eyeR, width: eyeR * 2, height: eyeR * 2))
            } else {
                context.setFillColor(palette.iris.cgColor)
                context.fillEllipse(in: CGRect(x: ex - eyeR, y: ey - eyeR, width: eyeR * 2, height: eyeR * 2))

                let px = ex + pose.lookDirection.dx * 0.32
                let py = ey + pose.lookDirection.dy * 0.25
                context.setFillColor(NSColor(white: 0.04, alpha: 0.96).cgColor)
                context.fillEllipse(in: CGRect(x: px - 0.38, y: py - 0.95, width: 0.76, height: 1.9))

                context.setFillColor(NSColor(white: 1.0, alpha: 0.92).cgColor)
                context.fillEllipse(in: CGRect(x: ex - 0.65, y: ey + 0.35, width: 0.65, height: 0.65))
            }
        }
    }

    private static func drawTongueFlick(in context: CGContext, snout: CGPoint, headYaw: CGFloat, amount: CGFloat) {
        let len = 3.8 * min(1, (amount - 0.35) / 0.65)
        let tip = CGPoint(
            x: snout.x + sin(headYaw) * len,
            y: snout.y - 1.2 - cos(headYaw) * len
        )
        context.setStrokeColor(NSColor(srgbRed: 0.92, green: 0.44, blue: 0.50, alpha: 0.94).cgColor)
        context.setLineWidth(1.25)
        context.move(to: CGPoint(x: snout.x, y: snout.y - 1.0))
        context.addLine(to: tip)
        context.strokePath()
    }
}

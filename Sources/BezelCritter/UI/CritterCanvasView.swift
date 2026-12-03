import AppKit
import CoreGraphics

@MainActor
public final class CritterCanvasView: NSView {
    public let stateMachine: CritterStateMachine
    private let settings: CritterSettings

    private var timer: Timer?
    private var lastTickDate: Date?
    private var lastWindowPollDate: Date = .distantPast
    private var cachedActiveWindowTopInOverlay: CGFloat?
    private var cachedIsFullScreenApp: Bool = false
    private var hadVisibleContentLastFrame: Bool = false

    public init(frame: CGRect, stateMachine: CritterStateMachine, settings: CritterSettings) {
        self.stateMachine = stateMachine
        self.settings = settings
        super.init(frame: frame)
        wantsLayer = true
        layer?.backgroundColor = NSColor.clear.cgColor
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    public func startAnimationLoop() {
        stopAnimationLoop()
        lastTickDate = Date()

        let tickTimer = Timer(timeInterval: 1.0 / 60.0, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.tick()
            }
        }
        RunLoop.main.add(tickTimer, forMode: .common)
        timer = tickTimer
    }

    public func stopAnimationLoop() {
        timer?.invalidate()
        timer = nil
    }

    public override func mouseDown(with event: NSEvent) {
        let point = convert(event.locationInWindow, from: nil)
        if stateMachine.boopHitboxInOverlay.contains(point) {
            stateMachine.boop()
        }
    }

    private func tick() {
        let now = Date()
        let dt = lastTickDate.map { now.timeIntervalSince($0) } ?? (1.0 / 60.0)
        lastTickDate = now

        let mouseScreen = NSEvent.mouseLocation
        let overlayOrigin = stateMachine.anchor.overlayFrameInScreen.origin
        let cursorInOverlay = CGPoint(
            x: mouseScreen.x - overlayOrigin.x,
            y: mouseScreen.y - overlayOrigin.y
        )

        // Poll active window top edge & full-screen state at ~2Hz to keep CPU usage minimal.
        if now.timeIntervalSince(lastWindowPollDate) >= 0.5 {
            lastWindowPollDate = now
            let screenFrame = stateMachine.anchor.screenFrame
            if let winFrame = ActiveWindowInspector.frontmostWindowFrame(),
               winFrame.intersects(screenFrame) {
                cachedActiveWindowTopInOverlay = winFrame.maxY - overlayOrigin.y
                // Only treat as true native full-screen when the window covers the entire screen including the menu bar.
                cachedIsFullScreenApp = (winFrame.width >= screenFrame.width - 2)
                    && (winFrame.height >= screenFrame.height - 2)
            } else {
                cachedActiveWindowTopInOverlay = nil
                cachedIsFullScreenApp = false
            }
        }

        let effectivePaused = settings.isPaused
            || settings.isSnoozed
            || (settings.autoHideInFullScreen && cachedIsFullScreenApp)

        let context = CritterUpdateContext(
            deltaTime: dt,
            cursorInOverlay: cursorInOverlay,
            activeWindowTopInOverlay: cachedActiveWindowTopInOverlay,
            species: settings.species,
            frequency: settings.frequency,
            visitDuration: settings.visitDuration,
            dropReach: settings.dropReach,
            scaleFactor: settings.size.scaleFactor,
            shyness: settings.shyness,
            isPaused: effectivePaused
        )

        stateMachine.step(context: context)

        // Dynamically enable click capture ONLY when hovering gently over the critter to boop it.
        if let overlayWindow = window {
            let shouldCapture = stateMachine.shouldCaptureMouse(
                atOverlayPoint: cursorInOverlay,
                shyness: settings.shyness
            )
            if overlayWindow.ignoresMouseEvents == shouldCapture {
                overlayWindow.ignoresMouseEvents = !shouldCapture
            }
        }

        let hasVisibleContent = stateMachine.isVisible || !stateMachine.particles.isEmpty
        if hasVisibleContent || hadVisibleContentLastFrame {
            needsDisplay = true
            hadVisibleContentLastFrame = hasVisibleContent
        }
    }

    public override func draw(_ dirtyRect: NSRect) {
        guard let context = NSGraphicsContext.current?.cgContext else { return }
        context.clear(bounds)

        guard stateMachine.isVisible || !stateMachine.particles.isEmpty else { return }

        let anchor = stateMachine.anchor
        let species = settings.species

        // Clip strictly below the notch cutout (or screen top on non-notched displays)
        // so the critter smoothly emerges from inside the black bezel!
        let clipTopY: CGFloat = anchor.hasHardwareNotch
            ? anchor.notchBottomYInOverlay + 2
            : bounds.height

        context.saveGState()
        context.clip(to: CGRect(x: 0, y: 0, width: bounds.width, height: clipTopY))

        if stateMachine.isVisible {
            let center = stateMachine.critterCenterInOverlay
            let isRetreating: Bool
            let isStartled: Bool
            let isBooped: Bool
            let isMoving: Bool

            switch stateMachine.state {
            case .retreating(let startled, _):
                isRetreating = true
                isStartled = startled
                isBooped = false
                isMoving = true
            case .booped:
                isRetreating = false
                isStartled = false
                isBooped = true
                isMoving = false
            case .descending(_, let pause):
                isRetreating = false
                isStartled = false
                isBooped = false
                isMoving = pause <= 0
            case .peeking(let progress, _, _):
                isRetreating = false
                isStartled = false
                isBooped = false
                isMoving = progress < 1
            case .inspecting, .hidden:
                isRetreating = false
                isStartled = false
                isBooped = false
                isMoving = false
            }

            let scale = settings.size.scaleFactor

            // Draw realistic curved gossamer silk thread for the spider
            if species == .spider && stateMachine.depth > 2 {
                let spinneretOffset = CGPoint(
                    x: center.x - sin(stateMachine.swayAngle * 0.65) * 13.5 * scale,
                    y: center.y + cos(stateMachine.swayAngle * 0.65) * 13.5 * scale
                )
                drawRealisticSilkThread(
                    in: context,
                    from: stateMachine.threadOriginInOverlay,
                    to: spinneretOffset,
                    swayVelocity: stateMachine.swayVelocity,
                    animationTime: stateMachine.animationTime,
                    style: settings.style
                )
            }

            context.saveGState()
            context.translateBy(x: center.x, y: center.y)
            if scale != 1.0 {
                context.scaleBy(x: scale, y: scale)
            }

            switch species {
            case .spider:
                context.rotate(by: stateMachine.swayAngle * 0.65)
                RealisticSpiderRenderer.draw(
                    in: context,
                    pose: RealisticSpiderRenderer.Pose(
                        style: settings.style,
                        animationTime: stateMachine.animationTime,
                        gaitPhase: stateMachine.gaitPhase,
                        lookDirection: stateMachine.lookDirection,
                        headYaw: stateMachine.headYaw,
                        boopCurlAmount: stateMachine.boopCurlAmount,
                        isClimbingUp: isRetreating,
                        isStartled: isStartled
                    )
                )
            case .gecko:
                RealisticGeckoRenderer.draw(
                    in: context,
                    pose: RealisticGeckoRenderer.Pose(
                        style: settings.style,
                        animationTime: stateMachine.animationTime,
                        gaitPhase: stateMachine.gaitPhase,
                        lookDirection: stateMachine.lookDirection,
                        headYaw: stateMachine.headYaw,
                        isBlinking: stateMachine.isBlinking,
                        isBooped: isBooped,
                        boopCurlAmount: stateMachine.boopCurlAmount,
                        isMoving: isMoving,
                        isRetreating: isRetreating
                    )
                )
            case .bat:
                RealisticBatRenderer.draw(
                    in: context,
                    pose: RealisticBatRenderer.Pose(
                        style: settings.style,
                        animationTime: stateMachine.animationTime,
                        lookDirection: stateMachine.lookDirection,
                        headYaw: stateMachine.headYaw,
                        cursorCuriosity: stateMachine.cursorCuriosity,
                        isBlinking: stateMachine.isBlinking,
                        isBooped: isBooped,
                        isStartled: isStartled
                    )
                )
            case .moth:
                RealisticMothRenderer.draw(
                    in: context,
                    pose: RealisticMothRenderer.Pose(
                        style: settings.style,
                        animationTime: stateMachine.animationTime,
                        lookDirection: stateMachine.lookDirection,
                        headYaw: stateMachine.headYaw,
                        bankAngle: stateMachine.bankAngle,
                        isBooped: isBooped,
                        isRetreating: isRetreating,
                        isStartled: isStartled
                    )
                )
            case .frog:
                RealisticFrogRenderer.draw(
                    in: context,
                    pose: RealisticFrogRenderer.Pose(
                        style: settings.style,
                        animationTime: stateMachine.animationTime,
                        gaitPhase: stateMachine.gaitPhase,
                        lookDirection: stateMachine.lookDirection,
                        headYaw: stateMachine.headYaw,
                        isBlinking: stateMachine.isBlinking,
                        isBooped: isBooped,
                        boopCurlAmount: stateMachine.boopCurlAmount,
                        isMoving: isMoving
                    )
                )
            case .robot:
                RealisticRobotRenderer.draw(
                    in: context,
                    pose: RealisticRobotRenderer.Pose(
                        style: settings.style,
                        animationTime: stateMachine.animationTime,
                        lookDirection: stateMachine.lookDirection,
                        headYaw: stateMachine.headYaw,
                        bankAngle: stateMachine.bankAngle,
                        isBlinking: stateMachine.isBlinking,
                        isBooped: isBooped,
                        isRetreating: isRetreating,
                        isStartled: isStartled
                    )
                )
            case .deity:
                RealisticDeityRenderer.draw(
                    in: context,
                    pose: RealisticDeityRenderer.Pose(
                        style: settings.style,
                        animationTime: stateMachine.animationTime,
                        lookDirection: stateMachine.lookDirection,
                        headYaw: stateMachine.headYaw,
                        bankAngle: stateMachine.bankAngle,
                        isBlinking: stateMachine.isBlinking,
                        isBooped: isBooped,
                        boopCurlAmount: stateMachine.boopCurlAmount
                    )
                )
            }

            context.restoreGState()
        }

        // Draw subtle translucent boop ripples on the glass
        for particle in stateMachine.particles {
            switch particle.kind {
            case .boopRipple:
                let p = particle.progress
                let radius = 10 + p * 22
                let alpha = (1.0 - p) * (1.0 - p) * 0.42
                context.saveGState()
                context.setShouldAntialias(true)
                context.setStrokeColor(NSColor(white: 1.0, alpha: alpha).cgColor)
                context.setLineWidth(1.25 * (1.0 - p * 0.5))
                context.strokeEllipse(
                    in: CGRect(
                        x: particle.position.x - radius,
                        y: particle.position.y - radius,
                        width: radius * 2,
                        height: radius * 2
                    )
                )
                context.restoreGState()
            case .glint:
                break
            }
        }

        context.restoreGState()
    }

    private func drawRealisticSilkThread(
        in context: CGContext,
        from start: CGPoint,
        to end: CGPoint,
        swayVelocity: CGFloat,
        animationTime: TimeInterval,
        style: CritterStyle
    ) {
        // Subtle dynamic bow/lag in the silk strand as the spider swings
        let midX = (start.x + end.x) * 0.5 - swayVelocity * 2.2
        let midY = (start.y + end.y) * 0.5
        let control = CGPoint(x: midX, y: midY)

        context.saveGState()
        context.setShouldAntialias(true)

        let haloColor = style == .bioluminescent
            ? NSColor(srgbRed: 0.25, green: 0.92, blue: 1.0, alpha: 0.35).cgColor
            : NSColor(white: 0.0, alpha: 0.20).cgColor
        let coreColor = style == .bioluminescent
            ? NSColor(srgbRed: 0.68, green: 1.0, blue: 1.0, alpha: 0.88).cgColor
            : NSColor(white: 0.98, alpha: 0.72).cgColor
        let glintColor = style == .bioluminescent
            ? NSColor(srgbRed: 0.85, green: 1.0, blue: 1.0, alpha: 0.92).cgColor
            : NSColor(white: 1.0, alpha: 0.65).cgColor

        // Contrast edge / bioluminescent glow
        context.setStrokeColor(haloColor)
        context.setLineWidth(style == .bioluminescent ? 2.4 : 1.7)
        context.move(to: start)
        context.addQuadCurve(to: end, control: control)
        context.strokePath()

        // Delicate gossamer silk core
        context.setStrokeColor(coreColor)
        context.setLineWidth(0.85)
        context.move(to: start)
        context.addQuadCurve(to: end, control: control)
        context.strokePath()

        // Faint traveling specular shimmer spot catching ambient room light along the silk
        let t = CGFloat((sin(animationTime * 0.9) + 1.0) * 0.5)
        let invT = 1.0 - t
        let gx = invT * invT * start.x + 2 * invT * t * control.x + t * t * end.x
        let gy = invT * invT * start.y + 2 * invT * t * control.y + t * t * end.y
        context.setFillColor(glintColor)
        context.fillEllipse(in: CGRect(x: gx - 0.95, y: gy - 0.95, width: 1.9, height: 1.9))

        context.restoreGState()
    }
}

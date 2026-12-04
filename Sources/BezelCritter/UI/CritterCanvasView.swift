import AppKit
import CoreGraphics

@MainActor
public final class CritterCanvasView: NSView {
    public let stateMachine: CritterStateMachine
    private let settings: CritterSettings

    private var isRunning: Bool = false
    private var renderTimer: Timer?
    private var wakeTimer: Timer?
    private var lastTickDate: Date?
    private var idleSinceDate: Date?
    private var lastWindowPollDate: Date = .distantPast
    private var cachedActiveWindowTopInOverlay: CGFloat?
    private var cachedIsFullScreenApp: Bool = false
    private var hadVisibleContentLastFrame: Bool = false

    /// Called when an automatic snooze expiration wakes the scheduler so menu bar UI can refresh.
    public var onSnoozeExpired: (() -> Void)?

    /// Exposed for diagnostics/testing: true only while the 60 Hz render loop is actively ticking.
    public var isRenderLoopActive: Bool {
        renderTimer != nil
    }

    /// True when paused, snoozed, or auto-hidden behind a native full-screen app.
    public var isSuspended: Bool {
        isEffectivelySuspended
    }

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
        isRunning = true
        refreshFrontmostWindowState()

        if stateMachine.isIdle {
            enterIdleSleep()
        } else {
            startActiveRenderLoop()
        }
    }

    public func stopAnimationLoop() {
        isRunning = false
        renderTimer?.invalidate()
        renderTimer = nil
        wakeTimer?.invalidate()
        wakeTimer = nil
        lastTickDate = nil
        idleSinceDate = nil
    }

    /// Immediately wakes the 60 Hz render loop when an external action (e.g. summon) activates the critter.
    public func wakeForActivity() {
        guard isRunning else { return }
        guard renderTimer == nil else { return }
        wakeTimer?.invalidate()
        wakeTimer = nil
        idleSinceDate = nil
        refreshFrontmostWindowState()
        startActiveRenderLoop()
    }

    /// Re-evaluates scheduling after settings, active app, space, or display changes.
    public func handleEnvironmentOrSettingsChanged() {
        guard isRunning else { return }
        refreshFrontmostWindowState()

        if renderTimer != nil {
            needsDisplay = true
            return
        }

        // We are currently in idle sleep: account for elapsed unpaused idle time, then re-schedule.
        if let since = idleSinceDate {
            let elapsed = Date().timeIntervalSince(since)
            idleSinceDate = nil
            stateMachine.advanceHiddenWait(by: elapsed, frequency: settings.frequency)
        }

        if !stateMachine.isIdle && !isEffectivelySuspended {
            startActiveRenderLoop()
        } else {
            enterIdleSleep()
        }
    }

    /// Refreshes cached active window top edge and native full-screen detection on demand.
    public func refreshFrontmostWindowState() {
        lastWindowPollDate = Date()
        let overlayOrigin = stateMachine.anchor.overlayFrameInScreen.origin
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

    private var isEffectivelySuspended: Bool {
        settings.isPaused
            || settings.isSnoozed
            || (settings.autoHideInFullScreen && cachedIsFullScreenApp)
    }

    private func startActiveRenderLoop() {
        wakeTimer?.invalidate()
        wakeTimer = nil
        idleSinceDate = nil
        renderTimer?.invalidate()
        lastTickDate = Date()

        let tickTimer = Timer(timeInterval: 1.0 / 60.0, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated {
                self?.tick()
            }
        }
        RunLoop.main.add(tickTimer, forMode: .common)
        renderTimer = tickTimer
    }

    private func enterIdleSleep() {
        renderTimer?.invalidate()
        renderTimer = nil
        wakeTimer?.invalidate()
        wakeTimer = nil
        lastTickDate = nil

        if let overlayWindow = window, !overlayWindow.ignoresMouseEvents {
            overlayWindow.ignoresMouseEvents = true
        }

        guard isRunning else { return }

        // If paused or auto-hidden in full-screen, run zero timers until an event wakes us.
        if settings.isPaused || (settings.autoHideInFullScreen && cachedIsFullScreenApp) {
            idleSinceDate = nil
            return
        }

        // If snoozed, schedule a single low-power one-shot wake timer for when snooze ends.
        if let snoozeDate = settings.snoozeUntil {
            idleSinceDate = nil
            let delay = max(0.1, snoozeDate.timeIntervalSinceNow)
            scheduleWakeTimer(after: delay, isSnoozeWake: true)
            return
        }

        guard let waitRemaining = stateMachine.hiddenWaitRemaining else {
            startActiveRenderLoop()
            return
        }

        let clampedWait = min(waitRemaining, settings.frequency.hiddenDurationRange.upperBound)
        if clampedWait <= 0.01 {
            stateMachine.advanceHiddenWait(by: clampedWait + 0.01, frequency: settings.frequency)
            startActiveRenderLoop()
            return
        }

        idleSinceDate = Date()
        scheduleWakeTimer(after: clampedWait, isSnoozeWake: false)
    }

    private func scheduleWakeTimer(after delay: TimeInterval, isSnoozeWake: Bool) {
        let oneShot = Timer(timeInterval: delay, repeats: false) { [weak self] _ in
            MainActor.assumeIsolated {
                self?.handleWakeTimerFired(wasSnoozeWake: isSnoozeWake)
            }
        }
        oneShot.tolerance = isSnoozeWake ? min(5.0, delay * 0.1) : min(2.0, delay * 0.05)
        RunLoop.main.add(oneShot, forMode: .common)
        wakeTimer = oneShot
    }

    private func handleWakeTimerFired(wasSnoozeWake: Bool) {
        wakeTimer = nil
        guard isRunning else { return }

        refreshFrontmostWindowState()

        if wasSnoozeWake && !settings.isSnoozed {
            onSnoozeExpired?()
        }

        if isEffectivelySuspended {
            enterIdleSleep()
            return
        }

        if let since = idleSinceDate {
            let elapsed = Date().timeIntervalSince(since)
            idleSinceDate = nil
            stateMachine.advanceHiddenWait(by: elapsed, frequency: settings.frequency)
        }

        if !stateMachine.isIdle {
            startActiveRenderLoop()
        } else {
            enterIdleSleep()
        }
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

        // Poll active window top edge & full-screen state at ~2Hz ONLY while the critter is active.
        if now.timeIntervalSince(lastWindowPollDate) >= 0.5 {
            refreshFrontmostWindowState()
        }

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
            isPaused: isEffectivelySuspended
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

        let hasVisibleContent = !stateMachine.isIdle
        if hasVisibleContent || hadVisibleContentLastFrame {
            needsDisplay = true
            hadVisibleContentLastFrame = hasVisibleContent
        }

        // Suspend the 60 Hz render loop immediately once fully hidden and clear.
        if !hasVisibleContent {
            enterIdleSleep()
        }
    }

    public override func draw(_ dirtyRect: NSRect) {
        guard let context = NSGraphicsContext.current?.cgContext else { return }
        context.clear(bounds)

        guard stateMachine.isVisible || !stateMachine.particles.isEmpty else { return }

        let anchor = stateMachine.anchor
        let species = settings.species
        let virtualLipRect = stateMachine.isVisible
            ? anchor.virtualBezelLipRectInOverlay(forDepth: stateMachine.depth, overlayHeight: bounds.height)
            : nil

        // Clip strictly below the physical notch cutout (or dynamic virtual bezel lip on non-notched displays)
        // so the critter smoothly emerges from inside the black bezel rather than popping into mid-air.
        let clipTopY: CGFloat
        if anchor.hasHardwareNotch {
            clipTopY = anchor.notchBottomYInOverlay + 2
        } else if let virtualLipRect {
            clipTopY = virtualLipRect.minY + 1
        } else {
            clipTopY = bounds.height
        }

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

            // Subtle ambient-occlusion contact shadow right under the bezel lip as the critter emerges.
            drawEmergenceContactShadow(
                in: context,
                anchor: anchor,
                clipTopY: clipTopY,
                critterCenterX: center.x,
                depth: stateMachine.depth,
                scale: scale
            )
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
                let p = particle.progress
                // Crisp fade-in then smooth fade-out 4-point specular glint
                let envelope = sin(p * .pi)
                let alpha = envelope * 0.85
                let arm = (2.2 + envelope * 3.0) * settings.size.scaleFactor
                let tint: CGColor
                switch settings.style {
                case .bioluminescent:
                    tint = NSColor(srgbRed: 0.52, green: 0.98, blue: 1.0, alpha: alpha).cgColor
                case .amber:
                    tint = NSColor(srgbRed: 1.0, green: 0.86, blue: 0.45, alpha: alpha).cgColor
                case .emerald:
                    tint = NSColor(srgbRed: 0.56, green: 1.0, blue: 0.74, alpha: alpha).cgColor
                case .natural, .ivory:
                    tint = NSColor(white: 1.0, alpha: alpha).cgColor
                }

                context.saveGState()
                context.setShouldAntialias(true)
                context.translateBy(x: particle.position.x, y: particle.position.y)
                context.setStrokeColor(tint)
                context.setLineWidth(1.1)
                context.setLineCap(.round)
                context.move(to: CGPoint(x: -arm, y: 0))
                context.addLine(to: CGPoint(x: arm, y: 0))
                context.move(to: CGPoint(x: 0, y: -arm))
                context.addLine(to: CGPoint(x: 0, y: arm))
                context.strokePath()
                context.setFillColor(NSColor(white: 1.0, alpha: alpha).cgColor)
                context.fillEllipse(in: CGRect(x: -1.1, y: -1.1, width: 2.2, height: 2.2))
                context.restoreGState()
            }
        }

        context.restoreGState()

        // On non-notched displays, render the continuous-curved virtual bezel lip on top of the seam.
        if let virtualLipRect {
            drawVirtualBezelLip(in: context, rect: virtualLipRect)
        }
    }

    private func drawEmergenceContactShadow(
        in context: CGContext,
        anchor: NotchAnchor,
        clipTopY: CGFloat,
        critterCenterX: CGFloat,
        depth: CGFloat,
        scale: CGFloat
    ) {
        guard depth > 1 else { return }
        // Strongest right as the critter peeks out from the bezel, softening gently as it descends.
        let emergeIn = min(1.0, depth / 12.0)
        let distanceFade = max(0.22, 1.0 - max(0, depth - 24) / 140.0)
        let alpha = 0.28 * emergeIn * distanceFade

        let halfNotch = max(20, anchor.notchWidth * 0.44)
        let clampedX = min(
            max(critterCenterX, anchor.notchCenterXInOverlay - halfNotch),
            anchor.notchCenterXInOverlay + halfNotch
        )
        let shadowWidth = (34 + min(18, depth * 0.35)) * scale
        let shadowHeight: CGFloat = 10

        context.saveGState()
        context.setShouldAntialias(true)
        let colors = [
            NSColor(white: 0.0, alpha: alpha).cgColor,
            NSColor(white: 0.0, alpha: 0.0).cgColor
        ] as CFArray
        let locations: [CGFloat] = [0.0, 1.0]
        if let gradient = CGGradient(
            colorsSpace: CGColorSpaceCreateDeviceRGB(),
            colors: colors,
            locations: locations
        ) {
            context.translateBy(x: clampedX, y: clipTopY)
            context.scaleBy(x: shadowWidth * 0.5, y: shadowHeight)
            context.drawRadialGradient(
                gradient,
                startCenter: .zero,
                startRadius: 0,
                endCenter: .zero,
                endRadius: 1.0,
                options: [.drawsAfterEndLocation]
            )
        }
        context.restoreGState()
    }

    /// Draws an Apple-style continuous-curved obsidian notch housing flush with the top display edge
    /// on external / non-notched screens, including subtle concave top ears and a crisp rim highlight.
    private func drawVirtualBezelLip(in context: CGContext, rect: CGRect) {
        let earRadius = min(7.0, rect.height * 0.36)
        let bottomRadius = min(10.0, rect.height * 0.46)
        let topY = rect.maxY
        let bottomY = rect.minY
        let leftX = rect.minX
        let rightX = rect.maxX

        let path = CGMutablePath()
        // Start outside left concave ear at screen top edge
        path.move(to: CGPoint(x: leftX - earRadius, y: topY))
        // Concave top-left ear flaring smoothly down into the vertical side wall
        path.addQuadCurve(
            to: CGPoint(x: leftX, y: topY - earRadius),
            control: CGPoint(x: leftX, y: topY)
        )
        // Left vertical edge down to bottom-left continuous corner
        path.addLine(to: CGPoint(x: leftX, y: bottomY + bottomRadius))
        // Superellipse-inspired bottom-left curve
        path.addCurve(
            to: CGPoint(x: leftX + bottomRadius, y: bottomY),
            control1: CGPoint(x: leftX, y: bottomY + bottomRadius * 0.32),
            control2: CGPoint(x: leftX + bottomRadius * 0.32, y: bottomY)
        )
        // Flat bottom lip
        path.addLine(to: CGPoint(x: rightX - bottomRadius, y: bottomY))
        // Superellipse-inspired bottom-right curve
        path.addCurve(
            to: CGPoint(x: rightX, y: bottomY + bottomRadius),
            control1: CGPoint(x: rightX - bottomRadius * 0.32, y: bottomY),
            control2: CGPoint(x: rightX, y: bottomY + bottomRadius * 0.32)
        )
        // Right vertical edge up to top-right concave ear
        path.addLine(to: CGPoint(x: rightX, y: topY - earRadius))
        path.addQuadCurve(
            to: CGPoint(x: rightX + earRadius, y: topY),
            control: CGPoint(x: rightX, y: topY)
        )
        path.closeSubpath()

        context.saveGState()
        context.setShouldAntialias(true)
        context.addPath(path)
        context.setFillColor(NSColor(srgbRed: 0.03, green: 0.03, blue: 0.035, alpha: 0.98).cgColor)
        context.fillPath()

        // Razor-thin inner specular hairline along the bottom rim so it reads cleanly over dark wallpapers
        let rimPath = CGMutablePath()
        rimPath.move(to: CGPoint(x: leftX + bottomRadius * 0.85, y: bottomY + 0.5))
        rimPath.addLine(to: CGPoint(x: rightX - bottomRadius * 0.85, y: bottomY + 0.5))
        context.addPath(rimPath)
        context.setStrokeColor(NSColor(white: 1.0, alpha: 0.10).cgColor)
        context.setLineWidth(0.75)
        context.strokePath()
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

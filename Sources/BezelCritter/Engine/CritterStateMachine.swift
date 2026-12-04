import Foundation
import CoreGraphics

public enum CritterState: Equatable, Sendable {
    case hidden(waitRemaining: TimeInterval)
    case peeking(progress: CGFloat, holdRemaining: TimeInterval, willDescend: Bool)
    case descending(targetDepth: CGFloat, pauseRemaining: TimeInterval)
    case inspecting(holdRemaining: TimeInterval)
    case booped(remaining: TimeInterval)
    case retreating(startled: Bool, anticipation: TimeInterval)
}

public enum ParticleKind: Sendable {
    /// Subtle translucent ripple ring where the user booped the glass/critter.
    case boopRipple
    /// Tiny gossamer shimmer glint on the silk or glass.
    case glint
}

public struct FloatingParticle: Sendable {
    public var kind: ParticleKind
    public var position: CGPoint
    public var velocity: CGVector
    public var age: TimeInterval
    public var lifetime: TimeInterval

    public var progress: CGFloat {
        guard lifetime > 0 else { return 1 }
        return min(1, max(0, CGFloat(age / lifetime)))
    }
}

public struct CritterUpdateContext: Sendable {
    public let deltaTime: TimeInterval
    public let cursorInOverlay: CGPoint
    public let activeWindowTopInOverlay: CGFloat?
    public let species: CritterSpecies
    public let frequency: ActivityFrequency
    public let visitDuration: VisitDuration
    public let dropReach: DropReach
    public let scaleFactor: CGFloat
    public let shyness: ShynessLevel
    public let isPaused: Bool

    public init(
        deltaTime: TimeInterval,
        cursorInOverlay: CGPoint,
        activeWindowTopInOverlay: CGFloat?,
        species: CritterSpecies,
        frequency: ActivityFrequency,
        visitDuration: VisitDuration = .normal,
        dropReach: DropReach = .normal,
        scaleFactor: CGFloat = 1.0,
        shyness: ShynessLevel,
        isPaused: Bool
    ) {
        self.deltaTime = deltaTime
        self.cursorInOverlay = cursorInOverlay
        self.activeWindowTopInOverlay = activeWindowTopInOverlay
        self.species = species
        self.frequency = frequency
        self.visitDuration = visitDuration
        self.dropReach = dropReach
        self.scaleFactor = scaleFactor
        self.shyness = shyness
        self.isPaused = isPaused
    }
}

public final class CritterStateMachine {
    public private(set) var anchor: NotchAnchor
    public private(set) var state: CritterState

    /// Horizontal offset from `notchCenterXInOverlay` where the thread/critter emerges.
    public private(set) var anchorXOffset: CGFloat = 0

    /// Vertical distance (points) below the notch bottom edge. 0 = tucked inside notch.
    public private(set) var depth: CGFloat = 0

    /// Vertical speed (points/sec) used for spring settling, elastic silk bounce, and stride advancement.
    public private(set) var verticalVelocity: CGFloat = 0

    /// Elastic silk stretch offset (points) when spider brakes suddenly or gets booped.
    public private(set) var silkBounceOffset: CGFloat = 0
    private var silkBounceVelocity: CGFloat = 0

    /// Pendulum sway angle (radians) for the spider's silk thread.
    public private(set) var swayAngle: CGFloat = 0
    public private(set) var swayVelocity: CGFloat = 0

    /// Spring-damped horizontal drift and velocity for gecko crawl & robot/deity hovering.
    public private(set) var lateralOffset: CGFloat = 0
    public private(set) var lateralVelocity: CGFloat = 0

    /// Aerodynamic/organic body tilt driven by lateral acceleration & velocity.
    public private(set) var bankAngle: CGFloat = 0

    /// Continuous gait phase driven by actual distance traveled.
    public private(set) var gaitPhase: CGFloat = 0

    /// Spring-damped head/body yaw angle (radians) turning naturally toward the cursor.
    public private(set) var headYaw: CGFloat = 0
    private var headYawVelocity: CGFloat = 0

    /// Normalized vector pointing from the critter toward the cursor.
    public private(set) var lookDirection: CGVector = CGVector(dx: 0, dy: -1)

    /// 0...1 proximity curiosity factor (rises smoothly when the cursor approaches gently).
    public private(set) var cursorCuriosity: CGFloat = 0

    /// Continuous animation clock for breathing, ear twitches, and organic motion.
    public private(set) var animationTime: TimeInterval = 0

    /// True while eyes are mid-blink.
    public private(set) var isBlinking: Bool = false

    /// 0...1 progress of subtle defensive crouch/curl on boop or startle anticipation.
    public private(set) var boopCurlAmount: CGFloat = 0

    /// Active subtle visual feedback effects (e.g. faint glass ripple on boop).
    public private(set) var particles: [FloatingParticle] = []

    /// Latest measured cursor speed (points/sec).
    public private(set) var cursorSpeed: CGFloat = 0

    /// Triggered when the user boops the critter.
    public var onBoop: (() -> Void)?

    /// Triggered with `true` when the user lands a rapid playful double-boop, or `false` for a single boop.
    public var onBoopEvent: ((Bool) -> Void)?

    /// Triggered when a visit ends and the critter returns to `.hidden`.
    public var onVisitEnded: (() -> Void)?

    /// Triggered when an external action (e.g. `summonNow` or `boop`) requires the render loop to wake from idle sleep.
    public var onWakeRequested: (() -> Void)?

    private var previousCursor: CGPoint?
    private var blinkCooldown: TimeInterval = 3.2
    private var blinkDurationRemaining: TimeInterval = 0
    private var boopCooldown: TimeInterval = 0
    private var lastBoopTimestamp: TimeInterval = -100
    public private(set) var lastBoopWasDouble: Bool = false
    private var lastSpecies: CritterSpecies = .spider
    private var lastScaleFactor: CGFloat = 1.0
    private var geckoDriftDirection: CGFloat = 1
    private var settledDepth: CGFloat = 0

    public static let critterSpriteSize: CGFloat = 44
    public static let boopHitboxPadding: CGFloat = 10

    public init(anchor: NotchAnchor, initialWait: TimeInterval = 2.0) {
        self.anchor = anchor
        self.state = .hidden(waitRemaining: initialWait)
    }

    public func updateAnchor(_ newAnchor: NotchAnchor) {
        self.anchor = newAnchor
        let maxHalfWidth = max(12, newAnchor.notchWidth * 0.34)
        anchorXOffset = min(max(anchorXOffset, -maxHalfWidth), maxHalfWidth)
    }

    public var isVisible: Bool {
        if case .hidden = state { return false }
        return true
    }

    /// True when the critter is fully tucked inside the notch and no visual particles remain,
    /// allowing the host view to suspend its 60 Hz render loop for 0% idle CPU.
    public var isIdle: Bool {
        !isVisible && particles.isEmpty
    }

    /// Remaining sleep duration while hidden, or `nil` when visible.
    public var hiddenWaitRemaining: TimeInterval? {
        if case .hidden(let waitRemaining) = state {
            return waitRemaining
        }
        return nil
    }

    /// Advances the hidden countdown by `elapsed` wall-clock seconds without running per-frame physics.
    /// Transitions into `.peeking` if the countdown expires.
    @discardableResult
    public func advanceHiddenWait(by elapsed: TimeInterval, frequency: ActivityFrequency) -> Bool {
        guard case .hidden(let waitRemaining) = state else { return false }
        let clampedWait = min(waitRemaining, frequency.hiddenDurationRange.upperBound)
        let nextWait = clampedWait - max(0, elapsed)
        if nextWait <= 0 {
            beginPeeking()
            return true
        } else {
            state = .hidden(waitRemaining: nextWait)
            return false
        }
    }

    /// Top anchor point tucked slightly inside the black notch cutout.
    public var threadOriginInOverlay: CGPoint {
        CGPoint(
            x: anchor.notchCenterXInOverlay + anchorXOffset,
            y: anchor.notchBottomYInOverlay + 8
        )
    }

    /// Current center of the critter in overlay local coordinates.
    public var critterCenterInOverlay: CGPoint {
        let origin = threadOriginInOverlay
        let effectiveLength = max(0, depth + silkBounceOffset)
        let t = CGFloat(animationTime)

        switch lastSpecies {
        case .spider:
            let x = origin.x + sin(swayAngle) * effectiveLength
            let y = anchor.notchBottomYInOverlay - cos(swayAngle) * effectiveLength + 10
            return CGPoint(x: x, y: y)
        case .gecko, .frog:
            let x = origin.x + lateralOffset
            let y = anchor.notchBottomYInOverlay - max(0, depth) + 12
            return CGPoint(x: x, y: y)
        case .bat:
            // Hangs upside-down from the notch lip with gentle pendulum sway
            let x = origin.x + sin(swayAngle) * 10
            let y = anchor.notchBottomYInOverlay - max(0, depth) + 14
            return CGPoint(x: x, y: y)
        case .moth, .robot, .deity:
            // Multi-harmonic buoyancy / flutter bobbing
            let hoverScale = min(1, max(0, (depth - 8) / 28))
            let primaryFreq: CGFloat = (lastSpecies == .moth) ? 4.2 : ((lastSpecies == .robot) ? 2.4 : 1.55)
            let secondaryFreq: CGFloat = (lastSpecies == .moth) ? 7.3 : ((lastSpecies == .robot) ? 4.1 : 2.75)
            let amp: CGFloat = (lastSpecies == .moth) ? 5.2 : 4.2
            let bob = hoverScale * (sin(t * primaryFreq) * amp + sin(t * secondaryFreq + 1.3) * 1.6)
            let x = origin.x + lateralOffset
            let y = anchor.notchBottomYInOverlay - max(0, depth) + 10 + bob
            return CGPoint(x: x, y: y)
        }
    }

    /// Hitbox for gentle boops (overlay local coordinates).
    public var boopHitboxInOverlay: CGRect {
        let center = critterCenterInOverlay
        let size = Self.critterSpriteSize * lastScaleFactor + Self.boopHitboxPadding * 2
        return CGRect(
            x: center.x - size / 2,
            y: center.y - size / 2,
            width: size,
            height: size
        )
    }

    /// Returns true when the overlay should intercept mouse clicks so the user can boop the critter
    /// without clicking through to the window behind it.
    public func shouldCaptureMouse(atOverlayPoint point: CGPoint, shyness: ShynessLevel) -> Bool {
        guard isVisible else { return false }
        if case .retreating = state { return false }
        guard cursorSpeed < shyness.swipeSpeedThreshold * 0.85 else { return false }
        return boopHitboxInOverlay.contains(point)
    }

    /// Manually summon the critter right away from the menu bar.
    public func summonNow(species: CritterSpecies? = nil, dropReach: DropReach = .normal) {
        if let species {
            lastSpecies = species
        }
        pickNewAnchorOffset()
        let target = computeTargetDepth(cursorY: nil, activeWindowTopY: nil, dropReach: dropReach)
        settledDepth = target
        swayAngle = 0
        swayVelocity = CGFloat.random(in: -0.28...0.28)
        silkBounceOffset = 0
        silkBounceVelocity = 0
        lateralOffset = 0
        lateralVelocity = 0
        verticalVelocity = 0
        previousCursor = nil
        cursorSpeed = 0
        geckoDriftDirection = Bool.random() ? 1 : -1
        if depth < 6 {
            depth = 4
        }
        state = .descending(targetDepth: target, pauseRemaining: 0)
        onWakeRequested?()
    }

    /// Manually send the critter back into the notch.
    public func hideNow() {
        if case .hidden = state { return }
        state = .retreating(startled: false, anticipation: 0)
    }

    /// Gently lures a hidden critter into a curious peek when the user rests their cursor beneath the notch.
    @discardableResult
    public func peekFromHover(species: CritterSpecies? = nil) -> Bool {
        guard case .hidden = state else { return false }
        if let species {
            lastSpecies = species
        }
        beginPeeking(willDescend: Double.random(in: 0...1) < 0.65)
        onWakeRequested?()
        return true
    }

    /// Trigger a "boop" interaction (haptic tap + lifelike startled/curious reaction + sparkle glints).
    @discardableResult
    public func boop() -> Bool {
        guard isVisible, boopCooldown <= 0 else { return false }
        if case .retreating = state { return false }

        let isDoubleBoop = (animationTime - lastBoopTimestamp) <= 1.6
        lastBoopTimestamp = animationTime
        lastBoopWasDouble = isDoubleBoop

        boopCooldown = 0.22
        state = .booped(remaining: isDoubleBoop ? 1.45 : 1.15)
        boopCurlAmount = 1.0

        // Organic physical response to a gentle tap (with extra joyful energy on rapid double-boop)
        let multiplier: CGFloat = isDoubleBoop ? 1.45 : 1.0
        let impulse: CGFloat = (Bool.random() ? 2.1 : -2.1) * multiplier
        swayVelocity += impulse
        if lastSpecies == .spider {
            silkBounceVelocity += 78 * multiplier
        } else if lastSpecies.isHovering {
            verticalVelocity -= 68 * multiplier
            lateralVelocity += (Bool.random() ? 1 : -1) * (isDoubleBoop ? 54 : 22)
        } else if lastSpecies.isNotchHanger {
            verticalVelocity -= 28 * multiplier
        }

        spawnBoopRipple()
        spawnBoopGlints(count: isDoubleBoop ? 5 : 2)
        onBoop?()
        onBoopEvent?(isDoubleBoop)
        onWakeRequested?()
        return true
    }

    /// Trigger a startled scuttle back into the notch with a brief natural anticipation flinch.
    public func startle() {
        switch state {
        case .hidden, .retreating:
            return
        default:
            boopCurlAmount = 0.65
            silkBounceVelocity = -35
            verticalVelocity = 0
            // 65ms anticipation flinch before darting back into the notch
            state = .retreating(startled: true, anticipation: 0.065)
        }
    }

    public func step(context: CritterUpdateContext) {
        let dt = min(max(context.deltaTime, 0.001), 0.1)
        lastSpecies = context.species
        lastScaleFactor = context.scaleFactor
        animationTime += dt
        if boopCooldown > 0 {
            boopCooldown = max(0, boopCooldown - dt)
        }

        updateBlink(dt: dt)
        updateParticles(dt: dt)
        updateCursorMetrics(cursor: context.cursorInOverlay, dt: dt)
        updateLookAndHeadYaw(cursor: context.cursorInOverlay, dt: dt)

        // Smoothly decay boop curl
        if case .booped = state {
            boopCurlAmount = max(0, boopCurlAmount - CGFloat(dt * 0.95))
        } else {
            boopCurlAmount = max(0, boopCurlAmount - CGFloat(dt * 3.8))
        }

        // If paused, gently tuck back into the notch and stay hidden.
        if context.isPaused {
            switch state {
            case .hidden:
                return
            case .retreating:
                break
            default:
                state = .retreating(startled: false, anticipation: 0)
            }
        }

        // Check if a fast mouse swipe startled the critter.
        if !context.isPaused {
            checkForMouseSwipe(cursor: context.cursorInOverlay, shyness: context.shyness, dt: dt)
        }

        // Advance pendulum & elastic silk spring physics.
        updatePendulumAndSilkPhysics(dt: dt)

        // Smooth velocity-driven aerodynamic banking
        let targetBank = min(max(lateralVelocity * 0.0042, -0.26), 0.26)
        bankAngle += (targetBank - bankAngle) * min(1, CGFloat(dt * 8.5))

        // Advance state machine.
        switch state {
        case .hidden(let waitRemaining):
            depth = 0
            verticalVelocity = 0
            swayAngle = 0
            swayVelocity = 0
            silkBounceOffset = 0
            silkBounceVelocity = 0
            lateralOffset = 0
            lateralVelocity = 0
            bankAngle = 0
            if !context.isPaused {
                // Clamp waitRemaining immediately if the user switched to a faster frequency!
                let clampedWait = min(waitRemaining, context.frequency.hiddenDurationRange.upperBound)
                let nextWait = clampedWait - dt
                if nextWait <= 0 {
                    beginPeeking()
                } else {
                    state = .hidden(waitRemaining: nextWait)
                }
            }

        case .peeking(let progress, let holdRemaining, let willDescend):
            let peekDepth: CGFloat
            switch context.species {
            case .spider: peekDepth = 16
            case .gecko, .frog: peekDepth = 22
            case .bat: peekDepth = 18
            case .moth, .robot, .deity: peekDepth = 24
            }
            let nextProgress = min(1, progress + CGFloat(dt * 1.45))
            depth = peekDepth * easeInOutSine(nextProgress)

            if nextProgress < 1 {
                gaitPhase += CGFloat(dt) * 5.0
            }

            if nextProgress >= 1 {
                let nextHold = holdRemaining - dt
                if nextHold <= 0 {
                    if willDescend {
                        let target = computeTargetDepth(
                            cursorY: context.cursorInOverlay.y,
                            activeWindowTopY: context.activeWindowTopInOverlay,
                            dropReach: context.dropReach
                        )
                        settledDepth = target
                        state = .descending(targetDepth: target, pauseRemaining: 0)
                    } else {
                        state = .retreating(startled: false, anticipation: 0)
                    }
                } else {
                    state = .peeking(progress: 1, holdRemaining: nextHold, willDescend: willDescend)
                }
            } else {
                state = .peeking(progress: nextProgress, holdRemaining: holdRemaining, willDescend: willDescend)
            }

        case .descending(let targetDepth, let pauseRemaining):
            if pauseRemaining > 0 {
                verticalVelocity *= CGFloat(max(0, 1 - dt * 10))
                depth += verticalVelocity * CGFloat(dt)
                state = .descending(targetDepth: targetDepth, pauseRemaining: pauseRemaining - dt)
                break
            }

            let remaining = targetDepth - depth
            let prevDepth = depth

            if context.species.isNotchHanger || context.species.isHovering {
                // Smooth critically/lightly damped spring arrival
                let stiffness: CGFloat = context.species.isNotchHanger ? 26.0 : 18.0
                let damping: CGFloat = context.species.isNotchHanger ? 7.8 : 6.2
                let springAccel = remaining * stiffness - verticalVelocity * damping
                verticalVelocity += springAccel * CGFloat(dt)
                depth = max(0, depth + verticalVelocity * CGFloat(dt))

                if abs(remaining) < 1.2 && abs(verticalVelocity) < 6.0 {
                    depth = targetDepth
                    verticalVelocity = 0
                    settledDepth = targetDepth
                    state = .inspecting(holdRemaining: Double.random(in: context.visitDuration.inspectingDurationRange))
                }
            } else {
                // Spider, Gecko & Frog: natural bursty locomotion with smooth ease-out deceleration
                let maxSpeed: CGFloat = (context.species == .spider) ? 130 : 94
                let brakeZone: CGFloat = 28
                let desiredSpeed = maxSpeed * min(1.0, max(0.18, remaining / brakeZone))
                verticalVelocity += (desiredSpeed - verticalVelocity) * min(1, CGFloat(dt * 7.5))

                let nextDepth = min(targetDepth, depth + verticalVelocity * CGFloat(dt))
                let deltaDepth = nextDepth - depth
                depth = nextDepth

                gaitPhase += deltaDepth * (context.species == .spider ? 0.24 : 0.28)

                if context.species.isGlassClimber {
                    let targetLat = min(max(lateralOffset + geckoDriftDirection * deltaDepth * 0.14, -28), 28)
                    lateralVelocity = (targetLat - lateralOffset) / CGFloat(dt)
                    lateralOffset = targetLat
                }

                if nextDepth >= targetDepth - 0.6 {
                    depth = targetDepth
                    if context.species == .spider {
                        silkBounceVelocity += min(52, verticalVelocity * 0.35)
                    }
                    verticalVelocity = 0
                    settledDepth = targetDepth
                    state = .inspecting(holdRemaining: Double.random(in: context.visitDuration.inspectingDurationRange))
                } else if remaining > 24 && Double.random(in: 0...1) < dt * 0.78 {
                    if context.species == .spider {
                        silkBounceVelocity += min(36, verticalVelocity * 0.28)
                    }
                    state = .descending(
                        targetDepth: targetDepth,
                        pauseRemaining: Double.random(in: 0.30...0.78)
                    )
                }
            }

            if context.species.isNotchHanger {
                gaitPhase += abs(depth - prevDepth) * 0.18
            }

        case .inspecting(let holdRemaining):
            let nextHold = holdRemaining - dt

            // Soft spring holds settledDepth
            if context.species.isHovering || context.species.isNotchHanger {
                let springAccel = (settledDepth - depth) * 24.0 - verticalVelocity * 7.2
                verticalVelocity += springAccel * CGFloat(dt)
                depth = max(0, depth + verticalVelocity * CGFloat(dt))
            } else {
                verticalVelocity = 0
            }

            // Ambient air current on spider silk / hanging bat
            if context.species == .spider || context.species.isNotchHanger {
                let breeze = sin(CGFloat(animationTime) * 1.15) * 0.06 + sin(CGFloat(animationTime) * 2.4 + 0.8) * 0.03
                swayVelocity += breeze * CGFloat(dt)
            }

            // Spring-damped lateral drift toward cursor for hovering characters
            if context.species.isHovering {
                let desiredX = min(max((context.cursorInOverlay.x - threadOriginInOverlay.x) * 0.45, -52), 52)
                let latAccel = (desiredX - lateralOffset) * 10.5 - lateralVelocity * 4.8
                lateralVelocity += latAccel * CGFloat(dt)
                lateralOffset += lateralVelocity * CGFloat(dt)
            }

            if nextHold <= 0 {
                state = .retreating(startled: false, anticipation: 0)
            } else {
                state = .inspecting(holdRemaining: nextHold)
            }

        case .booped(let remaining):
            if context.species.isHovering || context.species.isNotchHanger {
                let springAccel = (settledDepth - depth) * 28.0 - verticalVelocity * 6.5
                verticalVelocity += springAccel * CGFloat(dt)
                depth = max(0, depth + verticalVelocity * CGFloat(dt))
            }

            let nextRemaining = remaining - dt
            if nextRemaining <= 0 {
                state = .inspecting(holdRemaining: Double.random(in: 3.0...5.5))
            } else {
                state = .booped(remaining: nextRemaining)
            }

        case .retreating(let startled, let anticipation):
            if anticipation > 0 {
                // Brief organic recoil flinch before darting back up!
                let flinchSpeed: CGFloat = startled ? 22 : 0
                depth += flinchSpeed * CGFloat(dt)
                state = .retreating(startled: startled, anticipation: max(0, anticipation - dt))
                break
            }

            let maxSpeed: CGFloat = startled ? 440 : 145
            let accel: CGFloat = startled ? 1900 : 420
            verticalVelocity = min(maxSpeed, verticalVelocity + accel * CGFloat(dt))

            let nextDepth = max(0, depth - verticalVelocity * CGFloat(dt))
            let deltaDepth = depth - nextDepth
            depth = nextDepth

            gaitPhase += deltaDepth * (startled ? 0.34 : 0.24)
            swayAngle *= CGFloat(max(0, 1 - dt * 7.5))

            // Return smoothly toward notch center horizontally while retreating
            let returnAccel = -lateralOffset * 26.0 - lateralVelocity * 9.0
            lateralVelocity += returnAccel * CGFloat(dt)
            lateralOffset += lateralVelocity * CGFloat(dt)

            if depth <= 0.5 {
                depth = 0
                verticalVelocity = 0
                lateralOffset = 0
                lateralVelocity = 0
                let range = context.frequency.hiddenDurationRange
                let wait = Double.random(in: range)
                state = .hidden(waitRemaining: wait)
                onVisitEnded?()
            }
        }
    }

    // MARK: - Private helpers

    private func beginPeeking(willDescend: Bool? = nil) {
        pickNewAnchorOffset()
        previousCursor = nil
        cursorSpeed = 0
        geckoDriftDirection = Bool.random() ? 1 : -1
        let shouldDescend = willDescend ?? (Double.random(in: 0...1) < 0.84)
        state = .peeking(
            progress: 0,
            holdRemaining: Double.random(in: 1.0...2.2),
            willDescend: shouldDescend
        )
    }

    private func pickNewAnchorOffset() {
        let halfSpan = max(16, anchor.notchWidth * 0.30)
        anchorXOffset = CGFloat.random(in: -halfSpan...halfSpan)
    }

    private func computeTargetDepth(
        cursorY: CGFloat?,
        activeWindowTopY: CGFloat?,
        dropReach: DropReach = .normal
    ) -> CGFloat {
        // Bats hang upside-down right beneath the notch lip.
        if lastSpecies.isNotchHanger {
            return dropReach == .peekOnly ? CGFloat.random(in: 24...32) : CGFloat.random(in: 36...46)
        }

        let reachRange = dropReach.depthRange
        let maxAllowed = min(reachRange.upperBound, max(60, anchor.notchBottomYInOverlay - 54))
        let minAllowed = min(reachRange.lowerBound, maxAllowed)

        if dropReach == .peekOnly {
            return CGFloat.random(in: minAllowed...maxAllowed)
        }

        var candidates: [CGFloat] = [CGFloat.random(in: minAllowed...maxAllowed)]

        if let cursorY {
            let cursorDepth = anchor.notchBottomYInOverlay - cursorY
            if cursorDepth >= minAllowed && cursorDepth <= maxAllowed {
                candidates.append(max(minAllowed, cursorDepth - 28))
            }
        }

        if let activeWindowTopY {
            let windowDepth = anchor.notchBottomYInOverlay - activeWindowTopY
            if windowDepth >= minAllowed && windowDepth <= maxAllowed {
                candidates.append(min(maxAllowed, windowDepth + 16))
            }
        }

        let chosen = candidates.randomElement() ?? minAllowed
        return min(max(minAllowed, chosen), maxAllowed)
    }

    private func updateCursorMetrics(cursor: CGPoint, dt: TimeInterval) {
        if let prev = previousCursor {
            let dx = cursor.x - prev.x
            let dy = cursor.y - prev.y
            let dist = hypot(dx, dy)
            let instantSpeed = dist / CGFloat(dt)
            cursorSpeed = cursorSpeed * 0.45 + instantSpeed * 0.55
        }
        previousCursor = cursor
    }

    private func updateLookAndHeadYaw(cursor: CGPoint, dt: TimeInterval) {
        let center = critterCenterInOverlay
        let dx = cursor.x - center.x
        let dy = cursor.y - center.y
        let len = hypot(dx, dy)
        if len > 1 {
            // Smooth eye tracking so pupils glide naturally instead of jittering
            let targetDx = dx / len
            let targetDy = dy / len
            let smooth = min(1, CGFloat(dt * 14.0))
            lookDirection = CGVector(
                dx: lookDirection.dx + (targetDx - lookDirection.dx) * smooth,
                dy: lookDirection.dy + (targetDy - lookDirection.dy) * smooth
            )

            // Spring-damped head yaw for weighty, lifelike head turns
            let rawAngle = atan2(dx, -dy)
            let targetYaw = min(max(rawAngle * 0.45, -0.42), 0.42)
            let yawAccel = (targetYaw - headYaw) * 42.0 - headYawVelocity * 10.5
            headYawVelocity += yawAccel * CGFloat(dt)
            headYaw += headYawVelocity * CGFloat(dt)

            // Smooth curiosity factor when cursor lingers gently nearby (45..180pt)
            let targetCuriosity: CGFloat = (len < 165 && cursorSpeed < 360) ? max(0, 1.0 - len / 165.0) : 0
            cursorCuriosity += (targetCuriosity - cursorCuriosity) * min(1, CGFloat(dt * 4.5))
        }
    }

    private func checkForMouseSwipe(cursor: CGPoint, shyness: ShynessLevel, dt: TimeInterval) {
        switch state {
        case .peeking, .descending, .inspecting:
            break
        case .hidden, .booped, .retreating:
            return
        }

        let center = critterCenterInOverlay
        let dx = cursor.x - center.x
        let dy = cursor.y - center.y
        let distance = hypot(dx, dy)

        if distance <= shyness.startleRadius && cursorSpeed >= shyness.swipeSpeedThreshold {
            startle()
            return
        }

        // Subtle air-current sway if cursor glides near the dangling spider
        if lastSpecies == .spider && distance <= shyness.startleRadius * 1.2 && cursorSpeed > 110 {
            let directionSign: CGFloat = dx >= 0 ? -1 : 1
            swayVelocity += directionSign * min(1.2, cursorSpeed / 750) * CGFloat(dt) * 3.6
        }
    }

    private func updatePendulumAndSilkPhysics(dt: TimeInterval) {
        let effectiveLen = max(38, depth)
        let gravityFactor: CGFloat = 295 / effectiveLen
        let angularAccel = -gravityFactor * sin(swayAngle) - 2.4 * swayVelocity
        swayVelocity += angularAccel * CGFloat(dt)
        swayAngle += swayVelocity * CGFloat(dt)
        swayAngle = min(max(swayAngle, -0.52), 0.52)

        let springK: CGFloat = 190
        let damping: CGFloat = 14
        let springAccel = -springK * silkBounceOffset - damping * silkBounceVelocity
        silkBounceVelocity += springAccel * CGFloat(dt)
        silkBounceOffset += silkBounceVelocity * CGFloat(dt)
        silkBounceOffset = min(max(silkBounceOffset, -14), 18)
    }

    private func updateBlink(dt: TimeInterval) {
        if blinkDurationRemaining > 0 {
            blinkDurationRemaining -= dt
            isBlinking = blinkDurationRemaining > 0
        } else {
            blinkCooldown -= dt
            if blinkCooldown <= 0 {
                isBlinking = true
                blinkDurationRemaining = 0.14
                blinkCooldown = Double.random(in: 2.8...6.8)
            }
        }
    }

    private func updateParticles(dt: TimeInterval) {
        for index in particles.indices {
            particles[index].age += dt
            particles[index].position.x += particles[index].velocity.dx * CGFloat(dt)
            particles[index].position.y += particles[index].velocity.dy * CGFloat(dt)
        }
        particles.removeAll { $0.age >= $0.lifetime }
    }

    private func spawnBoopRipple() {
        let center = critterCenterInOverlay
        particles.append(
            FloatingParticle(
                kind: .boopRipple,
                position: center,
                velocity: .zero,
                age: 0,
                lifetime: 0.55
            )
        )
    }

    private func spawnBoopGlints(count: Int) {
        let center = critterCenterInOverlay
        guard count > 0 else { return }
        for idx in 0..<count {
            let baseAngle = (CGFloat(idx) / CGFloat(count)) * (.pi * 2)
            let angle = baseAngle + CGFloat.random(in: -0.35...0.35)
            let speed = CGFloat.random(in: 24...54)
            let startOffset = CGFloat.random(in: 6...12)
            particles.append(
                FloatingParticle(
                    kind: .glint,
                    position: CGPoint(
                        x: center.x + cos(angle) * startOffset,
                        y: center.y + sin(angle) * startOffset
                    ),
                    velocity: CGVector(dx: cos(angle) * speed, dy: sin(angle) * speed),
                    age: 0,
                    lifetime: Double.random(in: 0.42...0.68)
                )
            )
        }
    }

    private func easeInOutSine(_ t: CGFloat) -> CGFloat {
        return -(cos(.pi * t) - 1) / 2
    }
}

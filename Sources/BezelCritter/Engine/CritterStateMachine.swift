import Foundation
import CoreGraphics

public enum CritterState: Equatable, Sendable {
    case hidden(waitRemaining: TimeInterval)
    case peeking(progress: CGFloat, holdRemaining: TimeInterval, willDescend: Bool)
    case descending(targetDepth: CGFloat, pauseRemaining: TimeInterval)
    case inspecting(holdRemaining: TimeInterval)
    case booped(remaining: TimeInterval)
    case retreating(startled: Bool)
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
    public let shyness: ShynessLevel
    public let isPaused: Bool

    public init(
        deltaTime: TimeInterval,
        cursorInOverlay: CGPoint,
        activeWindowTopInOverlay: CGFloat?,
        species: CritterSpecies,
        frequency: ActivityFrequency,
        shyness: ShynessLevel,
        isPaused: Bool
    ) {
        self.deltaTime = deltaTime
        self.cursorInOverlay = cursorInOverlay
        self.activeWindowTopInOverlay = activeWindowTopInOverlay
        self.species = species
        self.frequency = frequency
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

    /// Vertical speed (points/sec) used for elastic silk bounce and stride advancement.
    public private(set) var verticalVelocity: CGFloat = 0

    /// Elastic silk stretch offset (points) when spider brakes suddenly or gets booped.
    public private(set) var silkBounceOffset: CGFloat = 0
    private var silkBounceVelocity: CGFloat = 0

    /// Pendulum sway angle (radians) for the spider's silk thread.
    public private(set) var swayAngle: CGFloat = 0
    public private(set) var swayVelocity: CGFloat = 0

    /// Smoothed horizontal crawl drift and gait phase for realistic limb stepping.
    public private(set) var geckoLateralOffset: CGFloat = 0
    public private(set) var gaitPhase: CGFloat = 0

    /// Smoothed head/body yaw angle (radians) turning subtly toward the cursor.
    public private(set) var headYaw: CGFloat = 0

    /// Normalized vector pointing from the critter toward the cursor.
    public private(set) var lookDirection: CGVector = CGVector(dx: 0, dy: -1)

    /// Continuous animation clock for breathing, pedipalp twitches, and tail sway.
    public private(set) var animationTime: TimeInterval = 0

    /// True while eyes are mid-blink.
    public private(set) var isBlinking: Bool = false

    /// 0...1 progress of subtle defensive crouch/curl on boop.
    public private(set) var boopCurlAmount: CGFloat = 0

    /// Active subtle visual feedback effects (e.g. faint glass ripple on boop).
    public private(set) var particles: [FloatingParticle] = []

    /// Latest measured cursor speed (points/sec).
    public private(set) var cursorSpeed: CGFloat = 0

    /// Triggered when the user boops the critter.
    public var onBoop: (() -> Void)?

    private var previousCursor: CGPoint?
    private var blinkCooldown: TimeInterval = 3.2
    private var blinkDurationRemaining: TimeInterval = 0
    private var boopCooldown: TimeInterval = 0
    private var lastSpecies: CritterSpecies = .spider
    private var geckoDriftDirection: CGFloat = 1

    public static let critterSpriteSize: CGFloat = 42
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

        switch lastSpecies {
        case .spider:
            let x = origin.x + sin(swayAngle) * effectiveLength
            let y = anchor.notchBottomYInOverlay - cos(swayAngle) * effectiveLength + 10
            return CGPoint(x: x, y: y)
        case .gecko:
            let x = origin.x + geckoLateralOffset
            let y = anchor.notchBottomYInOverlay - max(0, depth) + 12
            return CGPoint(x: x, y: y)
        }
    }

    /// Hitbox for gentle boops (overlay local coordinates).
    public var boopHitboxInOverlay: CGRect {
        let center = critterCenterInOverlay
        let size = Self.critterSpriteSize + Self.boopHitboxPadding * 2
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
    public func summonNow() {
        pickNewAnchorOffset()
        let target = computeTargetDepth(cursorY: nil, activeWindowTopY: nil)
        swayAngle = 0
        swayVelocity = CGFloat.random(in: -0.35...0.35)
        silkBounceOffset = 0
        silkBounceVelocity = 0
        geckoLateralOffset = 0
        geckoDriftDirection = Bool.random() ? 1 : -1
        if depth < 8 {
            depth = 6
        }
        state = .descending(targetDepth: target, pauseRemaining: 0)
    }

    /// Manually send the critter back into the notch.
    public func hideNow() {
        if case .hidden = state { return }
        state = .retreating(startled: false)
    }

    /// Trigger a "boop" interaction (haptic tap + lifelike startled/curious reaction).
    @discardableResult
    public func boop() -> Bool {
        guard isVisible, boopCooldown <= 0 else { return false }
        if case .retreating = state { return false }

        boopCooldown = 0.4
        state = .booped(remaining: 1.15)
        boopCurlAmount = 1.0

        // Elastic silk jolt + natural pendulum impulse
        let impulse: CGFloat = Bool.random() ? 2.4 : -2.4
        swayVelocity += impulse
        silkBounceVelocity += 85

        spawnBoopRipple()
        onBoop?()
        return true
    }

    /// Trigger a startled scuttle back into the notch.
    public func startle() {
        switch state {
        case .hidden, .retreating:
            return
        default:
            state = .retreating(startled: true)
            silkBounceVelocity = -40
        }
    }

    public func step(context: CritterUpdateContext) {
        let dt = min(max(context.deltaTime, 0.001), 0.1)
        lastSpecies = context.species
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
            boopCurlAmount = max(0, boopCurlAmount - CGFloat(dt * 1.1))
        } else {
            boopCurlAmount = max(0, boopCurlAmount - CGFloat(dt * 4.0))
        }

        // If paused, gently tuck back into the notch and stay hidden.
        if context.isPaused {
            switch state {
            case .hidden:
                return
            case .retreating:
                break
            default:
                state = .retreating(startled: false)
            }
        }

        // Check if a fast mouse swipe startled the critter.
        if !context.isPaused {
            checkForMouseSwipe(cursor: context.cursorInOverlay, shyness: context.shyness, dt: dt)
        }

        // Advance pendulum & elastic silk spring physics.
        updatePendulumAndSilkPhysics(dt: dt)

        let previousDepth = depth

        // Advance state machine.
        switch state {
        case .hidden(let waitRemaining):
            depth = 0
            verticalVelocity = 0
            swayAngle = 0
            swayVelocity = 0
            silkBounceOffset = 0
            silkBounceVelocity = 0
            geckoLateralOffset = 0
            if !context.isPaused {
                let nextWait = waitRemaining - dt
                if nextWait <= 0 {
                    pickNewAnchorOffset()
                    geckoDriftDirection = Bool.random() ? 1 : -1
                    let willDescend = Double.random(in: 0...1) < 0.84
                    state = .peeking(
                        progress: 0,
                        holdRemaining: Double.random(in: 1.0...2.2),
                        willDescend: willDescend
                    )
                } else {
                    state = .hidden(waitRemaining: nextWait)
                }
            }

        case .peeking(let progress, let holdRemaining, let willDescend):
            // Creep out slowly so front legs/snout test the air before committing
            let peekDepth: CGFloat = (context.species == .spider) ? 16 : 22
            let nextProgress = min(1, progress + CGFloat(dt * 1.65))
            depth = peekDepth * easeOutCubic(nextProgress)

            if nextProgress < 1 {
                gaitPhase += CGFloat(dt) * 5.5
            }

            if nextProgress >= 1 {
                let nextHold = holdRemaining - dt
                if nextHold <= 0 {
                    if willDescend {
                        let target = computeTargetDepth(
                            cursorY: context.cursorInOverlay.y,
                            activeWindowTopY: context.activeWindowTopInOverlay
                        )
                        state = .descending(targetDepth: target, pauseRemaining: 0)
                    } else {
                        state = .retreating(startled: false)
                    }
                } else {
                    state = .peeking(progress: 1, holdRemaining: nextHold, willDescend: willDescend)
                }
            } else {
                state = .peeking(progress: nextProgress, holdRemaining: holdRemaining, willDescend: willDescend)
            }

        case .descending(let targetDepth, let pauseRemaining):
            if pauseRemaining > 0 {
                verticalVelocity = 0
                state = .descending(targetDepth: targetDepth, pauseRemaining: pauseRemaining - dt)
                break
            }

            // Realistic bursty descent: spider rappels smoothly with gravity acceleration;
            // gecko scurries in quick darting strides!
            let maxSpeed: CGFloat = (context.species == .spider) ? 135 : 98
            let accel: CGFloat = (context.species == .spider) ? 340 : 420
            verticalVelocity = min(maxSpeed, verticalVelocity + accel * CGFloat(dt))

            let nextDepth = min(targetDepth, depth + verticalVelocity * CGFloat(dt))
            let deltaDepth = nextDepth - depth
            depth = nextDepth

            gaitPhase += deltaDepth * (context.species == .spider ? 0.24 : 0.28)

            if context.species == .gecko {
                // Subtle natural diagonal wander on the glass
                geckoLateralOffset += geckoDriftDirection * deltaDepth * 0.14
                geckoLateralOffset = min(max(geckoLateralOffset, -28), 28)
            }

            if nextDepth >= targetDepth - 0.5 {
                depth = targetDepth
                if context.species == .spider {
                    // Elastic silk brake bounce when stopping!
                    silkBounceVelocity += min(70, verticalVelocity * 0.45)
                }
                verticalVelocity = 0
                state = .inspecting(holdRemaining: Double.random(in: 5.0...10.5))
            } else if Double.random(in: 0...1) < dt * 0.85 {
                // Natural freeze/brake mid-descent (like real spiders and geckos!)
                if context.species == .spider {
                    silkBounceVelocity += min(48, verticalVelocity * 0.35)
                }
                verticalVelocity = 0
                state = .descending(
                    targetDepth: targetDepth,
                    pauseRemaining: Double.random(in: 0.28...0.72)
                )
            }

        case .inspecting(let holdRemaining):
            verticalVelocity = 0
            let nextHold = holdRemaining - dt
            // Very faint ambient air current on the silk thread
            if context.species == .spider {
                swayVelocity += sin(CGFloat(animationTime) * 1.15) * 0.08 * CGFloat(dt)
            }

            if nextHold <= 0 {
                state = .retreating(startled: false)
            } else {
                state = .inspecting(holdRemaining: nextHold)
            }

        case .booped(let remaining):
            verticalVelocity = 0
            let nextRemaining = remaining - dt
            if nextRemaining <= 0 {
                state = .inspecting(holdRemaining: Double.random(in: 2.8...5.0))
            } else {
                state = .booped(remaining: nextRemaining)
            }

        case .retreating(let startled):
            let maxSpeed: CGFloat = startled ? 440 : 155
            let accel: CGFloat = startled ? 1800 : 480
            verticalVelocity = min(maxSpeed, verticalVelocity + accel * CGFloat(dt))

            let nextDepth = max(0, depth - verticalVelocity * CGFloat(dt))
            let deltaDepth = depth - nextDepth
            depth = nextDepth

            gaitPhase += deltaDepth * (startled ? 0.34 : 0.25)
            swayAngle *= CGFloat(max(0, 1 - dt * 7.5))
            geckoLateralOffset *= CGFloat(max(0, 1 - dt * 4.5))

            if depth <= 0.5 {
                depth = 0
                verticalVelocity = 0
                let range = context.frequency.hiddenDurationRange
                let wait = Double.random(in: range)
                state = .hidden(waitRemaining: wait)
            }
        }

        if abs(depth - previousDepth) < 0.01 {
            verticalVelocity = 0
        }
    }

    // MARK: - Private helpers

    private func pickNewAnchorOffset() {
        let halfSpan = max(16, anchor.notchWidth * 0.30)
        anchorXOffset = CGFloat.random(in: -halfSpan...halfSpan)
    }

    private func computeTargetDepth(cursorY: CGFloat?, activeWindowTopY: CGFloat?) -> CGFloat {
        let maxAllowed = max(80, anchor.notchBottomYInOverlay - 54)
        var candidates: [CGFloat] = [CGFloat.random(in: 85...min(195, maxAllowed))]

        if let cursorY {
            let cursorDepth = anchor.notchBottomYInOverlay - cursorY
            if cursorDepth >= 48 && cursorDepth <= maxAllowed {
                candidates.append(max(60, cursorDepth - 28))
            }
        }

        if let activeWindowTopY {
            let windowDepth = anchor.notchBottomYInOverlay - activeWindowTopY
            if windowDepth >= 42 && windowDepth <= maxAllowed {
                candidates.append(windowDepth + 16)
            }
        }

        let chosen = candidates.randomElement() ?? 115
        return min(max(60, chosen), maxAllowed)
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
            lookDirection = CGVector(dx: dx / len, dy: dy / len)
            // Compute subtle realistic head turn toward cursor (clamped to ±0.42 rad)
            // Downward (-Y) is angle 0 for a head-down critter.
            let rawAngle = atan2(dx, -dy)
            let targetYaw = min(max(rawAngle * 0.45, -0.42), 0.42)
            headYaw += (targetYaw - headYaw) * min(1, CGFloat(dt * 8.0))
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
        // Pendulum sway
        let effectiveLen = max(38, depth)
        let gravityFactor: CGFloat = 295 / effectiveLen
        let angularAccel = -gravityFactor * sin(swayAngle) - 2.4 * swayVelocity
        swayVelocity += angularAccel * CGFloat(dt)
        swayAngle += swayVelocity * CGFloat(dt)
        swayAngle = min(max(swayAngle, -0.52), 0.52)

        // Elastic silk spring bounce (stiff damped harmonic oscillator)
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
                blinkCooldown = Double.random(in: 2.8...6.5)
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

    private func easeOutCubic(_ t: CGFloat) -> CGFloat {
        let inv = 1 - t
        return 1 - inv * inv * inv
    }
}

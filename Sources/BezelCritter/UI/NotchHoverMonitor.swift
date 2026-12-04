import AppKit

/// Event-driven, zero-polling hover detector for the notch lip.
/// Uses `NSEvent.addGlobalMonitorForEvents(matching: .mouseMoved)` (zero macOS permissions required)
/// to gently lure a hidden critter into a peek when the cursor rests right beneath the notch.
@MainActor
public final class NotchHoverMonitor {
    private var globalMonitor: Any?
    private var dwellTimer: Timer?
    private var lastTriggerDate: Date = .distantPast
    private var lastMousePoint: CGPoint?
    private var lastMouseDate: Date?

    private let dwellDuration: TimeInterval
    private let cooldownDuration: TimeInterval
    private let maxDwellSpeed: CGFloat

    public var hoverZoneProvider: (() -> CGRect?)?
    public var canTriggerProvider: (() -> Bool)?
    public var onHoverPeek: (() -> Void)?

    public init(
        dwellDuration: TimeInterval = 0.48,
        cooldownDuration: TimeInterval = 6.0,
        maxDwellSpeed: CGFloat = 240
    ) {
        self.dwellDuration = dwellDuration
        self.cooldownDuration = cooldownDuration
        self.maxDwellSpeed = maxDwellSpeed
    }

    /// Computes the screen-coordinate hover zone directly beneath the hardware or virtual notch lip.
    public static func hoverZoneInScreen(for anchor: NotchAnchor) -> CGRect {
        let notch = anchor.notchRectInScreen
        let lipDrop: CGFloat = 18
        let horizontalPad: CGFloat = 8
        return CGRect(
            x: notch.minX - horizontalPad,
            y: notch.minY - lipDrop,
            width: notch.width + horizontalPad * 2,
            height: notch.height + lipDrop
        )
    }

    public var isMonitoring: Bool {
        globalMonitor != nil
    }

    public func start() {
        guard globalMonitor == nil else { return }
        globalMonitor = NSEvent.addGlobalMonitorForEvents(matching: .mouseMoved) { [weak self] _ in
            MainActor.assumeIsolated {
                self?.handleMouseMoved(at: NSEvent.mouseLocation)
            }
        }
    }

    public func stop() {
        cancelDwellTimer()
        if let monitor = globalMonitor {
            NSEvent.removeMonitor(monitor)
            globalMonitor = nil
        }
        lastMousePoint = nil
        lastMouseDate = nil
    }

    /// Exposed for unit tests and internal monitor dispatch.
    public func handleMouseMoved(at screenPoint: CGPoint, now: Date = Date()) {
        guard canTriggerProvider?() ?? true else {
            cancelDwellTimer()
            lastMousePoint = screenPoint
            lastMouseDate = now
            return
        }

        guard let zone = hoverZoneProvider?(), zone.contains(screenPoint) else {
            cancelDwellTimer()
            lastMousePoint = screenPoint
            lastMouseDate = now
            return
        }

        // Ignore fast mouse sweeps across the menu bar.
        if let prevPoint = lastMousePoint, let prevDate = lastMouseDate {
            let dt = now.timeIntervalSince(prevDate)
            if dt > 0.001 && dt < 0.25 {
                let speed = hypot(screenPoint.x - prevPoint.x, screenPoint.y - prevPoint.y) / CGFloat(dt)
                if speed > maxDwellSpeed {
                    cancelDwellTimer()
                    lastMousePoint = screenPoint
                    lastMouseDate = now
                    return
                }
            }
        }

        lastMousePoint = screenPoint
        lastMouseDate = now

        guard now.timeIntervalSince(lastTriggerDate) >= cooldownDuration else { return }
        guard dwellTimer == nil else { return }

        let timer = Timer(timeInterval: dwellDuration, repeats: false) { [weak self] _ in
            MainActor.assumeIsolated {
                self?.handleDwellFired()
            }
        }
        timer.tolerance = 0.05
        RunLoop.main.add(timer, forMode: .common)
        dwellTimer = timer
    }

    private func handleDwellFired() {
        dwellTimer = nil
        guard canTriggerProvider?() ?? true else { return }
        guard let zone = hoverZoneProvider?(), zone.contains(NSEvent.mouseLocation) else { return }
        lastTriggerDate = Date()
        onHoverPeek?()
    }

    private func cancelDwellTimer() {
        dwellTimer?.invalidate()
        dwellTimer = nil
    }
}

import AppKit

@MainActor
public final class AppDelegate: NSObject, NSApplicationDelegate {
    private let settings = CritterSettings.shared
    private var overlayWindow: CritterOverlayWindow?
    private var canvasView: CritterCanvasView?
    private var stateMachine: CritterStateMachine?
    private var statusBarController: StatusBarController?

    public func applicationDidFinishLaunching(_ notification: Notification) {
        terminateOtherInstances()

        guard let anchor = NotchGeometry.resolveCurrentAnchor(displayPreference: settings.displayPreference) else {
            return
        }

        // First peek happens quickly after launch so the user immediately meets their critter!
        let machine = CritterStateMachine(anchor: anchor, initialWait: 1.5)
        machine.onBoop = { [weak self] in
            self?.handleBoop()
        }
        machine.onVisitEnded = { [weak self] in
            self?.handleVisitEnded()
        }
        self.stateMachine = machine

        let window = CritterOverlayWindow(contentRect: anchor.overlayFrameInScreen)
        let canvas = CritterCanvasView(
            frame: CGRect(origin: .zero, size: anchor.overlayFrameInScreen.size),
            stateMachine: machine,
            settings: settings
        )
        canvas.autoresizingMask = [.width, .height]
        window.contentView = canvas
        window.orderFrontRegardless()

        self.overlayWindow = window
        self.canvasView = canvas

        self.statusBarController = StatusBarController(
            settings: settings,
            onSummon: { [weak self] in
                guard let self else { return }
                self.settings.clearSnooze()
                self.stateMachine?.summonNow(
                    species: self.settings.species,
                    dropReach: self.settings.dropReach
                )
            },
            onHide: { [weak self] in
                self?.stateMachine?.hideNow()
            }
        )

        settings.onChange = { [weak self] in
            self?.statusBarController?.refresh()
            self?.applyDisplayPreference()
            self?.canvasView?.needsDisplay = true
        }

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleScreenParametersChanged),
            name: NSApplication.didChangeScreenParametersNotification,
            object: nil
        )

        canvas.startAnimationLoop()
        LaunchAtLoginManager.shared.refreshStatusAsync { [weak self] in
            self?.statusBarController?.refresh()
        }
    }

    public func applicationWillTerminate(_ notification: Notification) {
        canvasView?.stopAnimationLoop()
    }

    private func handleBoop() {
        settings.boopCount += 1
        if settings.hapticsEnabled {
            NSHapticFeedbackManager.defaultPerformer.perform(.alignment, performanceTime: .now)
        }
        statusBarController?.refresh()
    }

    private func handleVisitEnded() {
        guard settings.randomizeSpecies else { return }
        let others = CritterSpecies.allCases.filter { $0 != settings.species }
        if let next = others.randomElement() {
            settings.species = next
        }
    }

    private func terminateOtherInstances() {
        let myPID = ProcessInfo.processInfo.processIdentifier
        for app in NSWorkspace.shared.runningApplications {
            guard app.processIdentifier != myPID else { continue }
            let isSameApp = app.bundleIdentifier == Bundle.main.bundleIdentifier
                || app.bundleIdentifier == "com.bezelcritter.app"
                || app.localizedName == "Bezel Critter"
                || app.executableURL?.lastPathComponent == "BezelCritter"
            if isSameApp {
                app.terminate()
            }
        }
    }

    @objc private func handleScreenParametersChanged() {
        applyDisplayPreference()
    }

    private func applyDisplayPreference() {
        guard let newAnchor = NotchGeometry.resolveCurrentAnchor(displayPreference: settings.displayPreference),
              let window = overlayWindow,
              let machine = stateMachine else { return }

        if machine.anchor != newAnchor {
            machine.updateAnchor(newAnchor)
            window.setFrame(newAnchor.overlayFrameInScreen, display: true)
        }
    }
}

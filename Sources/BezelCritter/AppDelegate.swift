import AppKit

@MainActor
public final class AppDelegate: NSObject, NSApplicationDelegate {
    private let isDemoMode = CommandLine.arguments.contains("--demo")
    private lazy var settings: CritterSettings = {
        if isDemoMode, let suite = UserDefaults(suiteName: "com.sarojshahi.bezelcritter.demo") {
            suite.removePersistentDomain(forName: "com.sarojshahi.bezelcritter.demo")
            return CritterSettings(defaults: suite)
        }
        return CritterSettings.shared
    }()
    private var overlayWindow: CritterOverlayWindow?
    private var canvasView: CritterCanvasView?
    private var stateMachine: CritterStateMachine?
    private var statusBarController: StatusBarController?
    private var hoverMonitor: NotchHoverMonitor?
    private var hotkeyManager: GlobalHotkeyManager?

    public func applicationDidFinishLaunching(_ notification: Notification) {
        terminateOtherInstances()

        guard let anchor = NotchGeometry.resolveCurrentAnchor(displayPreference: settings.displayPreference) else {
            return
        }

        // First peek happens quickly after launch so the user immediately meets their critter!
        let machine = CritterStateMachine(anchor: anchor, initialWait: 1.5)
        machine.onBoopEvent = { [weak self] isDoubleBoop in
            self?.handleBoop(isDoubleBoop: isDoubleBoop)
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
        canvas.onSnoozeExpired = { [weak self] in
            self?.statusBarController?.refresh()
        }
        machine.onWakeRequested = { [weak canvas] in
            canvas?.wakeForActivity()
        }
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
            self?.syncInteractiveMonitors()
            self?.canvasView?.handleEnvironmentOrSettingsChanged()
        }

        let hover = NotchHoverMonitor()
        hover.hoverZoneProvider = { [weak self] in
            guard let anchor = self?.stateMachine?.anchor else { return nil }
            return NotchHoverMonitor.hoverZoneInScreen(for: anchor)
        }
        hover.canTriggerProvider = { [weak self] in
            guard let self,
                  self.settings.hoverToPeekEnabled,
                  let machine = self.stateMachine,
                  let canvas = self.canvasView else { return false }
            return machine.isIdle && !canvas.isSuspended
        }
        hover.onHoverPeek = { [weak self] in
            guard let self else { return }
            if self.stateMachine?.peekFromHover(species: self.settings.species) == true,
               self.settings.hapticsEnabled {
                NSHapticFeedbackManager.defaultPerformer.perform(.generic, performanceTime: .now)
            }
        }
        self.hoverMonitor = hover

        let hotkey = GlobalHotkeyManager()
        hotkey.onToggleCritter = { [weak self] in
            guard let self, let machine = self.stateMachine else { return }
            if machine.isVisible {
                machine.hideNow()
            } else {
                self.settings.clearSnooze()
                self.settings.isPaused = false
                machine.summonNow(species: self.settings.species, dropReach: self.settings.dropReach)
            }
        }
        self.hotkeyManager = hotkey
        syncInteractiveMonitors()

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleScreenParametersChanged),
            name: NSApplication.didChangeScreenParametersNotification,
            object: nil
        )

        let workspaceCenter = NSWorkspace.shared.notificationCenter
        workspaceCenter.addObserver(
            self,
            selector: #selector(handleWorkspaceEnvironmentChanged),
            name: NSWorkspace.didActivateApplicationNotification,
            object: nil
        )
        workspaceCenter.addObserver(
            self,
            selector: #selector(handleWorkspaceEnvironmentChanged),
            name: NSWorkspace.activeSpaceDidChangeNotification,
            object: nil
        )
        workspaceCenter.addObserver(
            self,
            selector: #selector(handleWorkspaceEnvironmentChanged),
            name: NSWorkspace.didWakeNotification,
            object: nil
        )

        canvas.startAnimationLoop()
        LaunchAtLoginManager.shared.refreshStatusAsync { [weak self] in
            self?.statusBarController?.refresh()
        }

        if isDemoMode {
            runDemoChoreography()
        }
    }

    private func runDemoChoreography() {
        settings.autoHideInFullScreen = false
        settings.size = .normal
        settings.dropReach = .normal
        settings.frequency = .veryRare

        func at(_ delay: TimeInterval, _ action: @escaping @MainActor () -> Void) {
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                Task { @MainActor in action() }
            }
        }

        // Act 1: Golden Amber Spider -> rappel -> boop -> startled retreat
        at(0.35) { [weak self] in
            guard let self else { return }
            self.settings.species = .spider
            self.settings.style = .amber
            self.stateMachine?.summonNow(species: .spider, dropReach: .normal)
        }
        at(2.5) { [weak self] in self?.stateMachine?.boop() }
        at(3.5) { [weak self] in self?.stateMachine?.startle() }

        // Act 2: Emerald Gecko -> glass climb -> tongue blep boop -> retreat
        at(4.3) { [weak self] in
            guard let self else { return }
            self.settings.species = .gecko
            self.settings.style = .emerald
            self.stateMachine?.summonNow(species: .gecko, dropReach: .normal)
        }
        at(6.2) { [weak self] in self?.stateMachine?.boop() }
        at(7.1) { [weak self] in self?.stateMachine?.hideNow() }

        // Act 3: Bioluminescent Hovering Robot -> zero-G hover -> boop -> retreat
        at(7.9) { [weak self] in
            guard let self else { return }
            self.settings.species = .robot
            self.settings.style = .bioluminescent
            self.stateMachine?.summonNow(species: .robot, dropReach: .normal)
        }
        at(9.6) { [weak self] in self?.stateMachine?.boop() }
        at(10.5) { [weak self] in self?.stateMachine?.hideNow() }

        // Act 4: Ivory Pearl Luna Moth -> flutter -> retreat
        at(11.2) { [weak self] in
            guard let self else { return }
            self.settings.species = .moth
            self.settings.style = .ivory
            self.stateMachine?.summonNow(species: .moth, dropReach: .normal)
        }
        at(13.0) { [weak self] in self?.stateMachine?.hideNow() }
        at(14.0) { NSApp.terminate(nil) }
    }

    public func applicationWillTerminate(_ notification: Notification) {
        NotificationCenter.default.removeObserver(self)
        NSWorkspace.shared.notificationCenter.removeObserver(self)
        hoverMonitor?.stop()
        hotkeyManager?.unregister()
        canvasView?.stopAnimationLoop()
    }

    private func handleBoop(isDoubleBoop: Bool) {
        settings.boopCount += 1
        if settings.hapticsEnabled {
            if isDoubleBoop {
                NSHapticFeedbackManager.defaultPerformer.perform(.levelChange, performanceTime: .now)
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.065) {
                    NSHapticFeedbackManager.defaultPerformer.perform(.generic, performanceTime: .now)
                }
            } else {
                NSHapticFeedbackManager.defaultPerformer.perform(.alignment, performanceTime: .now)
            }
        }
        statusBarController?.refresh()
    }

    private func syncInteractiveMonitors() {
        if !isDemoMode && settings.hoverToPeekEnabled {
            hoverMonitor?.start()
        } else {
            hoverMonitor?.stop()
        }

        if !isDemoMode && settings.globalHotkeyEnabled {
            hotkeyManager?.register()
        } else {
            hotkeyManager?.unregister()
        }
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
        canvasView?.handleEnvironmentOrSettingsChanged()
    }

    @objc private func handleWorkspaceEnvironmentChanged() {
        applyDisplayPreference()
        canvasView?.handleEnvironmentOrSettingsChanged()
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

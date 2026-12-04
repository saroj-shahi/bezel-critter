import AppKit

@MainActor
public final class StatusBarController: NSObject, NSMenuDelegate {
    private let statusItem: NSStatusItem
    private let settings: CritterSettings
    private let aboutController = AboutAndUpdateController()
    private let onSummon: () -> Void
    private let onHide: () -> Void

    public init(
        settings: CritterSettings,
        onSummon: @escaping () -> Void,
        onHide: @escaping () -> Void
    ) {
        self.statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        self.settings = settings
        self.onSummon = onSummon
        self.onHide = onHide
        super.init()

        updateIcon()
        rebuildMenu()
    }

    public func refresh() {
        updateIcon()
        rebuildMenu()
    }

    public func menuNeedsUpdate(_ menu: NSMenu) {
        populate(menu)
    }

    private func updateIcon() {
        if let button = statusItem.button {
            button.image = PixelArt.makeMenuBarIcon(species: settings.species)
            button.toolTip = "Bezel Critter — \(settings.species.displayName)"
        }
    }

    private func rebuildMenu() {
        let menu = NSMenu()
        menu.delegate = self
        populate(menu)
        statusItem.menu = menu
    }

    private func populate(_ menu: NSMenu) {
        menu.removeAllItems()

        let headerTitle: String
        if let snoozeDate = settings.snoozeUntil {
            let mins = max(1, Int(ceil(snoozeDate.timeIntervalSinceNow / 60.0)))
            headerTitle = "Bezel Critter — Snoozed (\(mins)m left)"
        } else if settings.isPaused {
            headerTitle = "Bezel Critter — Paused"
        } else {
            headerTitle = "Bezel Critter (\(settings.species.displayName))"
        }

        let titleItem = NSMenuItem(title: headerTitle, action: nil, keyEquivalent: "")
        titleItem.isEnabled = false
        menu.addItem(titleItem)
        menu.addItem(.separator())

        let summonItem = NSMenuItem(
            title: "Summon Critter Now",
            action: #selector(handleSummon),
            keyEquivalent: ""
        )
        summonItem.target = self
        menu.addItem(summonItem)

        let hideItem = NSMenuItem(
            title: "Hide in Notch",
            action: #selector(handleHide),
            keyEquivalent: ""
        )
        hideItem.target = self
        menu.addItem(hideItem)

        // Snooze submenu
        let snoozeMenu = NSMenu()
        let snoozeDurations: [(String, TimeInterval)] = [
            ("For 15 Minutes", 15 * 60),
            ("For 1 Hour", 60 * 60),
            ("For 3 Hours", 3 * 60 * 60)
        ]
        for (label, seconds) in snoozeDurations {
            let item = NSMenuItem(title: label, action: #selector(handleSnooze(_:)), keyEquivalent: "")
            item.target = self
            item.representedObject = seconds
            snoozeMenu.addItem(item)
        }
        if settings.isSnoozed {
            snoozeMenu.addItem(.separator())
            let cancelItem = NSMenuItem(title: "Resume Now", action: #selector(handleCancelSnooze), keyEquivalent: "")
            cancelItem.target = self
            snoozeMenu.addItem(cancelItem)
        }
        let snoozeParent = NSMenuItem(
            title: settings.isSnoozed ? "Snooze (Active)" : "Snooze",
            action: nil,
            keyEquivalent: ""
        )
        snoozeParent.submenu = snoozeMenu
        menu.addItem(snoozeParent)

        let pauseItem = NSMenuItem(
            title: settings.isPaused ? "Resume Peeking" : "Pause in Notch",
            action: #selector(handleTogglePause),
            keyEquivalent: ""
        )
        pauseItem.target = self
        pauseItem.state = settings.isPaused ? .on : .off
        menu.addItem(pauseItem)

        menu.addItem(.separator())

        // Critter species submenu + Randomize toggle
        let speciesMenu = NSMenu()
        for species in CritterSpecies.allCases {
            let item = NSMenuItem(
                title: species.displayName,
                action: #selector(handleSelectSpecies(_:)),
                keyEquivalent: ""
            )
            item.target = self
            item.representedObject = species.rawValue
            item.state = (settings.species == species) ? .on : .off
            speciesMenu.addItem(item)
        }
        speciesMenu.addItem(.separator())
        let randomItem = NSMenuItem(
            title: "Randomize Each Visit",
            action: #selector(handleToggleRandomize),
            keyEquivalent: ""
        )
        randomItem.target = self
        randomItem.state = settings.randomizeSpecies ? .on : .off
        speciesMenu.addItem(randomItem)

        let speciesParent = NSMenuItem(title: "Critter", action: nil, keyEquivalent: "")
        speciesParent.submenu = speciesMenu
        menu.addItem(speciesParent)

        // Style / Coat submenu
        let styleMenu = NSMenu()
        for style in CritterStyle.allCases {
            let item = NSMenuItem(
                title: style.displayName,
                action: #selector(handleSelectStyle(_:)),
                keyEquivalent: ""
            )
            item.target = self
            item.representedObject = style.rawValue
            item.state = (settings.style == style) ? .on : .off
            styleMenu.addItem(item)
        }
        let styleParent = NSMenuItem(title: "Style", action: nil, keyEquivalent: "")
        styleParent.submenu = styleMenu
        menu.addItem(styleParent)

        // Size submenu
        let sizeMenu = NSMenu()
        for size in CritterSize.allCases {
            let item = NSMenuItem(
                title: size.displayName,
                action: #selector(handleSelectSize(_:)),
                keyEquivalent: ""
            )
            item.target = self
            item.representedObject = size.rawValue
            item.state = (settings.size == size) ? .on : .off
            sizeMenu.addItem(item)
        }
        let sizeParent = NSMenuItem(title: "Size", action: nil, keyEquivalent: "")
        sizeParent.submenu = sizeMenu
        menu.addItem(sizeParent)

        // Drop Reach submenu
        let reachMenu = NSMenu()
        for reach in DropReach.allCases {
            let item = NSMenuItem(
                title: reach.displayName,
                action: #selector(handleSelectDropReach(_:)),
                keyEquivalent: ""
            )
            item.target = self
            item.representedObject = reach.rawValue
            item.state = (settings.dropReach == reach) ? .on : .off
            reachMenu.addItem(item)
        }
        let reachParent = NSMenuItem(title: "Drop Reach", action: nil, keyEquivalent: "")
        reachParent.submenu = reachMenu
        menu.addItem(reachParent)

        menu.addItem(.separator())

        // Appearance Frequency submenu
        let freqMenu = NSMenu()
        for freq in ActivityFrequency.allCases {
            let item = NSMenuItem(
                title: freq.displayName,
                action: #selector(handleSelectFrequency(_:)),
                keyEquivalent: ""
            )
            item.target = self
            item.representedObject = freq.rawValue
            item.state = (settings.frequency == freq) ? .on : .off
            freqMenu.addItem(item)
        }
        let freqParent = NSMenuItem(title: "Frequency", action: nil, keyEquivalent: "")
        freqParent.submenu = freqMenu
        menu.addItem(freqParent)

        // Visit Duration submenu
        let durationMenu = NSMenu()
        for duration in VisitDuration.allCases {
            let item = NSMenuItem(
                title: duration.displayName,
                action: #selector(handleSelectDuration(_:)),
                keyEquivalent: ""
            )
            item.target = self
            item.representedObject = duration.rawValue
            item.state = (settings.visitDuration == duration) ? .on : .off
            durationMenu.addItem(item)
        }
        let durationParent = NSMenuItem(title: "Visit Duration", action: nil, keyEquivalent: "")
        durationParent.submenu = durationMenu
        menu.addItem(durationParent)

        // Shyness submenu
        let shyMenu = NSMenu()
        for shyness in ShynessLevel.allCases {
            let item = NSMenuItem(
                title: shyness.displayName,
                action: #selector(handleSelectShyness(_:)),
                keyEquivalent: ""
            )
            item.target = self
            item.representedObject = shyness.rawValue
            item.state = (settings.shyness == shyness) ? .on : .off
            shyMenu.addItem(item)
        }
        let shyParent = NSMenuItem(title: "Shyness", action: nil, keyEquivalent: "")
        shyParent.submenu = shyMenu
        menu.addItem(shyParent)

        // Multi-Monitor Display Picker submenu
        let displayMenu = NSMenu()
        let autoDisplay = NSMenuItem(title: "Notch Display (Auto)", action: #selector(handleSelectDisplay(_:)), keyEquivalent: "")
        autoDisplay.target = self
        autoDisplay.representedObject = "auto"
        autoDisplay.state = (settings.displayPreference == "auto") ? .on : .off
        displayMenu.addItem(autoDisplay)

        let activeDisplay = NSMenuItem(title: "Active Screen", action: #selector(handleSelectDisplay(_:)), keyEquivalent: "")
        activeDisplay.target = self
        activeDisplay.representedObject = "active"
        activeDisplay.state = (settings.displayPreference == "active") ? .on : .off
        displayMenu.addItem(activeDisplay)

        let screens = NSScreen.screens
        if !screens.isEmpty {
            displayMenu.addItem(.separator())
            for screen in screens {
                let name = screen.localizedName
                let notchTag = screen.safeAreaInsets.top > 0 ? " (Notch)" : ""
                let item = NSMenuItem(title: "\(name)\(notchTag)", action: #selector(handleSelectDisplay(_:)), keyEquivalent: "")
                item.target = self
                item.representedObject = name
                item.state = (settings.displayPreference == name) ? .on : .off
                displayMenu.addItem(item)
            }
        }
        let displayParent = NSMenuItem(title: "Display", action: nil, keyEquivalent: "")
        displayParent.submenu = displayMenu
        menu.addItem(displayParent)

        menu.addItem(.separator())

        let launchAtLoginItem = NSMenuItem(
            title: "Launch at Login",
            action: #selector(handleToggleLaunchAtLogin),
            keyEquivalent: ""
        )
        launchAtLoginItem.target = self
        launchAtLoginItem.state = LaunchAtLoginManager.shared.isEnabled ? .on : .off
        menu.addItem(launchAtLoginItem)

        let fullScreenItem = NSMenuItem(
            title: "Auto-Hide in Full Screen",
            action: #selector(handleToggleFullScreenHide),
            keyEquivalent: ""
        )
        fullScreenItem.target = self
        fullScreenItem.state = settings.autoHideInFullScreen ? .on : .off
        menu.addItem(fullScreenItem)

        let hapticItem = NSMenuItem(
            title: "Trackpad Haptic Boop",
            action: #selector(handleToggleHaptics),
            keyEquivalent: ""
        )
        hapticItem.target = self
        hapticItem.state = settings.hapticsEnabled ? .on : .off
        menu.addItem(hapticItem)

        let hoverPeekItem = NSMenuItem(
            title: "Peek on Notch Hover",
            action: #selector(handleToggleHoverPeek),
            keyEquivalent: ""
        )
        hoverPeekItem.target = self
        hoverPeekItem.state = settings.hoverToPeekEnabled ? .on : .off
        menu.addItem(hoverPeekItem)

        let hotkeyItem = NSMenuItem(
            title: "Global Shortcut (⌥⌘C)",
            action: #selector(handleToggleGlobalHotkey),
            keyEquivalent: ""
        )
        hotkeyItem.target = self
        hotkeyItem.state = settings.globalHotkeyEnabled ? .on : .off
        menu.addItem(hotkeyItem)

        menu.addItem(.separator())

        let boopsItem = NSMenuItem(
            title: "Boops: \(settings.boopCount)",
            action: nil,
            keyEquivalent: ""
        )
        boopsItem.isEnabled = false
        menu.addItem(boopsItem)

        menu.addItem(.separator())

        let aboutItem = NSMenuItem(
            title: "About Bezel Critter",
            action: #selector(handleAbout),
            keyEquivalent: ""
        )
        aboutItem.target = self
        menu.addItem(aboutItem)

        let updateItem = NSMenuItem(
            title: "Check for Updates…",
            action: #selector(handleCheckUpdates),
            keyEquivalent: ""
        )
        updateItem.target = self
        menu.addItem(updateItem)

        let coffeeItem = NSMenuItem(
            title: "Buy Me a Coffee",
            action: #selector(handleBuyMeACoffee),
            keyEquivalent: ""
        )
        coffeeItem.target = self
        menu.addItem(coffeeItem)

        menu.addItem(.separator())

        let quitItem = NSMenuItem(
            title: "Quit Bezel Critter",
            action: #selector(handleQuit),
            keyEquivalent: "q"
        )
        quitItem.target = self
        menu.addItem(quitItem)
    }

    @objc private func handleSummon() {
        if settings.isPaused {
            settings.isPaused = false
        }
        settings.clearSnooze()
        onSummon()
    }

    @objc private func handleHide() {
        onHide()
    }

    @objc private func handleSnooze(_ sender: NSMenuItem) {
        guard let seconds = sender.representedObject as? TimeInterval else { return }
        settings.snooze(for: seconds)
        onHide()
        refresh()
    }

    @objc private func handleCancelSnooze() {
        settings.clearSnooze()
        refresh()
    }

    @objc private func handleTogglePause() {
        settings.isPaused.toggle()
        refresh()
    }

    @objc private func handleSelectSpecies(_ sender: NSMenuItem) {
        guard let raw = sender.representedObject as? String,
              let species = CritterSpecies(rawValue: raw) else { return }
        settings.species = species
        refresh()
        if !settings.isPaused && !settings.isSnoozed {
            onSummon()
        }
    }

    @objc private func handleToggleRandomize() {
        settings.randomizeSpecies.toggle()
        refresh()
    }

    @objc private func handleSelectStyle(_ sender: NSMenuItem) {
        guard let raw = sender.representedObject as? String,
              let style = CritterStyle(rawValue: raw) else { return }
        settings.style = style
        refresh()
        if !settings.isPaused && !settings.isSnoozed {
            onSummon()
        }
    }

    @objc private func handleSelectSize(_ sender: NSMenuItem) {
        guard let raw = sender.representedObject as? String,
              let size = CritterSize(rawValue: raw) else { return }
        settings.size = size
        refresh()
        if !settings.isPaused && !settings.isSnoozed {
            onSummon()
        }
    }

    @objc private func handleSelectDropReach(_ sender: NSMenuItem) {
        guard let raw = sender.representedObject as? String,
              let reach = DropReach(rawValue: raw) else { return }
        settings.dropReach = reach
        refresh()
        if !settings.isPaused && !settings.isSnoozed {
            onSummon()
        }
    }

    @objc private func handleSelectFrequency(_ sender: NSMenuItem) {
        guard let raw = sender.representedObject as? String,
              let freq = ActivityFrequency(rawValue: raw) else { return }
        settings.frequency = freq
        refresh()
    }

    @objc private func handleSelectDuration(_ sender: NSMenuItem) {
        guard let raw = sender.representedObject as? String,
              let duration = VisitDuration(rawValue: raw) else { return }
        settings.visitDuration = duration
        refresh()
    }

    @objc private func handleSelectShyness(_ sender: NSMenuItem) {
        guard let raw = sender.representedObject as? String,
              let shyness = ShynessLevel(rawValue: raw) else { return }
        settings.shyness = shyness
        refresh()
    }

    @objc private func handleSelectDisplay(_ sender: NSMenuItem) {
        guard let pref = sender.representedObject as? String else { return }
        settings.displayPreference = pref
        refresh()
    }

    @objc private func handleToggleLaunchAtLogin() {
        let next = !LaunchAtLoginManager.shared.isEnabled
        LaunchAtLoginManager.shared.setEnabled(next) { [weak self] _ in
            self?.refresh()
        }
        refresh()
    }

    @objc private func handleToggleFullScreenHide() {
        settings.autoHideInFullScreen.toggle()
        refresh()
    }

    @objc private func handleToggleHaptics() {
        settings.hapticsEnabled.toggle()
        refresh()
    }

    @objc private func handleToggleHoverPeek() {
        settings.hoverToPeekEnabled.toggle()
        refresh()
    }

    @objc private func handleToggleGlobalHotkey() {
        settings.globalHotkeyEnabled.toggle()
        refresh()
    }

    @objc private func handleAbout() {
        aboutController.showAbout()
    }

    @objc private func handleCheckUpdates() {
        aboutController.checkForUpdates()
    }

    @objc private func handleBuyMeACoffee() {
        aboutController.openBuyMeACoffee()
    }

    @objc private func handleQuit() {
        NSApplication.shared.terminate(nil)
    }
}

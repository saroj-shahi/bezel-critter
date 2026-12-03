import AppKit

@MainActor
public final class StatusBarController: NSObject, NSMenuDelegate {
    private let statusItem: NSStatusItem
    private let settings: CritterSettings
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

    private func updateIcon() {
        if let button = statusItem.button {
            button.image = PixelArt.makeMenuBarIcon(species: settings.species)
            button.toolTip = "Bezel Critter — \(settings.species.displayName)"
        }
    }

    private func rebuildMenu() {
        let menu = NSMenu()
        menu.delegate = self

        let titleItem = NSMenuItem(
            title: "Bezel Critter (\(settings.species.displayName))",
            action: nil,
            keyEquivalent: ""
        )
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

        let pauseItem = NSMenuItem(
            title: settings.isPaused ? "Resume Peeking" : "Pause in Notch",
            action: #selector(handleTogglePause),
            keyEquivalent: ""
        )
        pauseItem.target = self
        pauseItem.state = settings.isPaused ? .on : .off
        menu.addItem(pauseItem)

        menu.addItem(.separator())

        // Species submenu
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
        let speciesParent = NSMenuItem(title: "Critter", action: nil, keyEquivalent: "")
        speciesParent.submenu = speciesMenu
        menu.addItem(speciesParent)

        // Style / Coat submenu (including high-contrast dark-background styles)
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

        // Curiosity / Frequency submenu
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
        let freqParent = NSMenuItem(title: "Curiosity", action: nil, keyEquivalent: "")
        freqParent.submenu = freqMenu
        menu.addItem(freqParent)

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

        let hapticItem = NSMenuItem(
            title: "Trackpad Haptic Boop",
            action: #selector(handleToggleHaptics),
            keyEquivalent: ""
        )
        hapticItem.target = self
        hapticItem.state = settings.hapticsEnabled ? .on : .off
        menu.addItem(hapticItem)

        menu.addItem(.separator())

        let boopsItem = NSMenuItem(
            title: "Boops: \(settings.boopCount)",
            action: nil,
            keyEquivalent: ""
        )
        boopsItem.isEnabled = false
        menu.addItem(boopsItem)

        let quitItem = NSMenuItem(
            title: "Quit Bezel Critter",
            action: #selector(handleQuit),
            keyEquivalent: "q"
        )
        quitItem.target = self
        menu.addItem(quitItem)

        statusItem.menu = menu
    }

    @objc private func handleSummon() {
        if settings.isPaused {
            settings.isPaused = false
        }
        onSummon()
    }

    @objc private func handleHide() {
        onHide()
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
    }

    @objc private func handleSelectStyle(_ sender: NSMenuItem) {
        guard let raw = sender.representedObject as? String,
              let style = CritterStyle(rawValue: raw) else { return }
        settings.style = style
        refresh()
    }

    @objc private func handleSelectFrequency(_ sender: NSMenuItem) {
        guard let raw = sender.representedObject as? String,
              let freq = ActivityFrequency(rawValue: raw) else { return }
        settings.frequency = freq
        refresh()
    }

    @objc private func handleSelectShyness(_ sender: NSMenuItem) {
        guard let raw = sender.representedObject as? String,
              let shyness = ShynessLevel(rawValue: raw) else { return }
        settings.shyness = shyness
        refresh()
    }

    @objc private func handleToggleHaptics() {
        settings.hapticsEnabled.toggle()
        refresh()
    }

    @objc private func handleQuit() {
        NSApplication.shared.terminate(nil)
    }
}

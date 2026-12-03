import Foundation

public enum CritterSpecies: String, CaseIterable, Sendable {
    case spider
    case gecko
    case bat
    case moth
    case frog
    case robot
    case deity

    public var displayName: String {
        switch self {
        case .spider: return "Notch Spider"
        case .gecko: return "Notch Gecko"
        case .bat: return "Notch Bat"
        case .moth: return "Notch Moth"
        case .frog: return "Notch Frog"
        case .robot: return "Hovering Robot"
        case .deity: return "Notch Deity"
        }
    }

    /// Whether the character hovers or flutters freely in mid-air below the notch.
    public var isHovering: Bool {
        self == .moth || self == .robot || self == .deity
    }

    /// Whether the character hangs directly from the notch lip rather than dropping far down.
    public var isNotchHanger: Bool {
        self == .bat
    }

    /// Whether the character clings/crawls along the glass surface.
    public var isGlassClimber: Bool {
        self == .gecko || self == .frog
    }
}

public enum CritterStyle: String, CaseIterable, Sendable {
    case natural
    case ivory
    case amber
    case emerald
    case bioluminescent

    public var displayName: String {
        switch self {
        case .natural: return "Natural"
        case .ivory: return "Ivory Pearl (Dark BG)"
        case .amber: return "Golden Amber"
        case .emerald: return "Emerald Jade"
        case .bioluminescent: return "Bioluminescent"
        }
    }
}

public enum ActivityFrequency: String, CaseIterable, Sendable {
    case veryRare
    case subtle
    case relaxed
    case occasional
    case playful

    public var displayName: String {
        switch self {
        case .veryRare: return "Very Rare (15–30 min)"
        case .subtle: return "Subtle (5–10 min)"
        case .relaxed: return "Relaxed (2–4 min)"
        case .occasional: return "Occasional (30–60 sec)"
        case .playful: return "Playful (10–25 sec)"
        }
    }

    /// Range of seconds the critter stays hidden before peeking out again.
    public var hiddenDurationRange: ClosedRange<TimeInterval> {
        switch self {
        case .veryRare: return 900.0...1800.0
        case .subtle: return 300.0...600.0
        case .relaxed: return 120.0...240.0
        case .occasional: return 30.0...60.0
        case .playful: return 10.0...25.0
        }
    }
}

public enum VisitDuration: String, CaseIterable, Sendable {
    case brief
    case normal
    case lingering

    public var displayName: String {
        switch self {
        case .brief: return "Brief Glance (2–4 sec)"
        case .normal: return "Normal (5–10 sec)"
        case .lingering: return "Lingering (12–20 sec)"
        }
    }

    /// Range of seconds the critter stays out inspecting before retreating.
    public var inspectingDurationRange: ClosedRange<TimeInterval> {
        switch self {
        case .brief: return 2.2...4.2
        case .normal: return 5.0...10.0
        case .lingering: return 12.0...20.0
        }
    }
}

public enum DropReach: String, CaseIterable, Sendable {
    case peekOnly
    case shallow
    case normal
    case deep

    public var displayName: String {
        switch self {
        case .peekOnly: return "Peek Only"
        case .shallow: return "Shallow (Upper Bar)"
        case .normal: return "Normal"
        case .deep: return "Deep"
        }
    }

    public var depthRange: ClosedRange<CGFloat> {
        switch self {
        case .peekOnly: return 24...38
        case .shallow: return 55...105
        case .normal: return 85...185
        case .deep: return 125...265
        }
    }
}

public enum CritterSize: String, CaseIterable, Sendable {
    case tiny
    case normal
    case large

    public var displayName: String {
        switch self {
        case .tiny: return "Tiny (0.75×)"
        case .normal: return "Normal (1.0×)"
        case .large: return "Large (1.3×)"
        }
    }

    public var scaleFactor: CGFloat {
        switch self {
        case .tiny: return 0.75
        case .normal: return 1.0
        case .large: return 1.3
        }
    }
}

public enum ShynessLevel: String, CaseIterable, Sendable {
    case chill
    case normal
    case jumpy

    public var displayName: String {
        switch self {
        case .chill: return "Chill"
        case .normal: return "Normal"
        case .jumpy: return "Jumpy"
        }
    }

    /// Cursor speed (points/sec) required to startle the critter when nearby.
    public var swipeSpeedThreshold: CGFloat {
        switch self {
        case .chill: return 1150
        case .normal: return 680
        case .jumpy: return 340
        }
    }

    /// Radius (points) around the critter where a fast mouse swipe startles it.
    public var startleRadius: CGFloat {
        switch self {
        case .chill: return 75
        case .normal: return 115
        case .jumpy: return 160
        }
    }
}

@MainActor
public final class CritterSettings {
    public static let shared = CritterSettings()

    private enum Keys {
        static let species = "bezelCritter.species"
        static let style = "bezelCritter.style"
        static let frequency = "bezelCritter.frequency"
        static let visitDuration = "bezelCritter.visitDuration"
        static let dropReach = "bezelCritter.dropReach"
        static let size = "bezelCritter.size"
        static let shyness = "bezelCritter.shyness"
        static let displayPreference = "bezelCritter.displayPreference"
        static let hapticsEnabled = "bezelCritter.hapticsEnabled"
        static let autoHideInFullScreen = "bezelCritter.autoHideInFullScreen"
        static let randomizeSpecies = "bezelCritter.randomizeSpecies"
        static let paused = "bezelCritter.paused"
        static let snoozeUntil = "bezelCritter.snoozeUntil"
        static let boopCount = "bezelCritter.boopCount"
    }

    private let defaults: UserDefaults

    public var onChange: (() -> Void)?

    public init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    public var species: CritterSpecies {
        get {
            defaults.string(forKey: Keys.species).flatMap(CritterSpecies.init(rawValue:)) ?? .spider
        }
        set {
            defaults.set(newValue.rawValue, forKey: Keys.species)
            onChange?()
        }
    }

    public var style: CritterStyle {
        get {
            defaults.string(forKey: Keys.style).flatMap(CritterStyle.init(rawValue:)) ?? .natural
        }
        set {
            defaults.set(newValue.rawValue, forKey: Keys.style)
            onChange?()
        }
    }

    public var frequency: ActivityFrequency {
        get {
            defaults.string(forKey: Keys.frequency).flatMap(ActivityFrequency.init(rawValue:)) ?? .relaxed
        }
        set {
            defaults.set(newValue.rawValue, forKey: Keys.frequency)
            onChange?()
        }
    }

    public var visitDuration: VisitDuration {
        get {
            defaults.string(forKey: Keys.visitDuration).flatMap(VisitDuration.init(rawValue:)) ?? .normal
        }
        set {
            defaults.set(newValue.rawValue, forKey: Keys.visitDuration)
            onChange?()
        }
    }

    public var dropReach: DropReach {
        get {
            defaults.string(forKey: Keys.dropReach).flatMap(DropReach.init(rawValue:)) ?? .normal
        }
        set {
            defaults.set(newValue.rawValue, forKey: Keys.dropReach)
            onChange?()
        }
    }

    public var size: CritterSize {
        get {
            defaults.string(forKey: Keys.size).flatMap(CritterSize.init(rawValue:)) ?? .normal
        }
        set {
            defaults.set(newValue.rawValue, forKey: Keys.size)
            onChange?()
        }
    }

    public var shyness: ShynessLevel {
        get {
            defaults.string(forKey: Keys.shyness).flatMap(ShynessLevel.init(rawValue:)) ?? .normal
        }
        set {
            defaults.set(newValue.rawValue, forKey: Keys.shyness)
            onChange?()
        }
    }

    /// `"auto"` (built-in notch display first), `"active"` (current main screen), or a display's `localizedName`.
    public var displayPreference: String {
        get {
            defaults.string(forKey: Keys.displayPreference) ?? "auto"
        }
        set {
            defaults.set(newValue, forKey: Keys.displayPreference)
            onChange?()
        }
    }

    public var hapticsEnabled: Bool {
        get {
            if defaults.object(forKey: Keys.hapticsEnabled) == nil { return true }
            return defaults.bool(forKey: Keys.hapticsEnabled)
        }
        set {
            defaults.set(newValue, forKey: Keys.hapticsEnabled)
            onChange?()
        }
    }

    public var autoHideInFullScreen: Bool {
        get {
            if defaults.object(forKey: Keys.autoHideInFullScreen) == nil { return true }
            return defaults.bool(forKey: Keys.autoHideInFullScreen)
        }
        set {
            defaults.set(newValue, forKey: Keys.autoHideInFullScreen)
            onChange?()
        }
    }

    public var randomizeSpecies: Bool {
        get { defaults.bool(forKey: Keys.randomizeSpecies) }
        set {
            defaults.set(newValue, forKey: Keys.randomizeSpecies)
            onChange?()
        }
    }

    public var isPaused: Bool {
        get { defaults.bool(forKey: Keys.paused) }
        set {
            defaults.set(newValue, forKey: Keys.paused)
            onChange?()
        }
    }

    public var snoozeUntil: Date? {
        get {
            let ts = defaults.double(forKey: Keys.snoozeUntil)
            guard ts > 0 else { return nil }
            let date = Date(timeIntervalSince1970: ts)
            return date > Date() ? date : nil
        }
        set {
            if let newValue {
                defaults.set(newValue.timeIntervalSince1970, forKey: Keys.snoozeUntil)
            } else {
                defaults.removeObject(forKey: Keys.snoozeUntil)
            }
            onChange?()
        }
    }

    public var isSnoozed: Bool {
        snoozeUntil != nil
    }

    public func snooze(for duration: TimeInterval) {
        snoozeUntil = Date().addingTimeInterval(duration)
    }

    public func clearSnooze() {
        snoozeUntil = nil
    }

    public var boopCount: Int {
        get { defaults.integer(forKey: Keys.boopCount) }
        set {
            defaults.set(newValue, forKey: Keys.boopCount)
            onChange?()
        }
    }
}

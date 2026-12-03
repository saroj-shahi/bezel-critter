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
    case rare
    case occasional
    case curious

    public var displayName: String {
        switch self {
        case .rare: return "Rare"
        case .occasional: return "Occasional"
        case .curious: return "Curious"
        }
    }

    /// Range of seconds the critter stays hidden before peeking out again.
    public var hiddenDurationRange: ClosedRange<TimeInterval> {
        switch self {
        case .rare: return 45.0...110.0
        case .occasional: return 14.0...38.0
        case .curious: return 4.0...12.0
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
        static let shyness = "bezelCritter.shyness"
        static let hapticsEnabled = "bezelCritter.hapticsEnabled"
        static let paused = "bezelCritter.paused"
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
            defaults.string(forKey: Keys.frequency).flatMap(ActivityFrequency.init(rawValue:)) ?? .occasional
        }
        set {
            defaults.set(newValue.rawValue, forKey: Keys.frequency)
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

    public var hapticsEnabled: Bool {
        get {
            if defaults.object(forKey: Keys.hapticsEnabled) == nil {
                return true
            }
            return defaults.bool(forKey: Keys.hapticsEnabled)
        }
        set {
            defaults.set(newValue, forKey: Keys.hapticsEnabled)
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

    public var boopCount: Int {
        get { defaults.integer(forKey: Keys.boopCount) }
        set {
            defaults.set(newValue, forKey: Keys.boopCount)
            onChange?()
        }
    }
}

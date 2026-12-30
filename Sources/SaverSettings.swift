import Foundation
import ScreenSaver

enum ArtDensity: String, CaseIterable {
    case minimal = "minimal"
    case balanced = "balanced"
    case lush = "lush"

    var displayName: String {
        switch self {
        case .minimal: return "Minimal"
        case .balanced: return "Balanced"
        case .lush: return "Lush"
        }
    }

    var multiplier: Double {
        switch self {
        case .minimal: return 0.7
        case .balanced: return 1.0
        case .lush: return 1.4
        }
    }
}

final class SaverSettings {
    static let moduleName = "com.pastelgarden.screensaver"

    private enum Keys {
        static let palette = "paletteID"
        static let enabledKinds = "enabledArtKinds"
        static let enabledNewYearKinds = "enabledNewYearArtKinds"
        static let density = "artDensity"
        static let growthSpeed = "growthSpeed"
        static let holdDuration = "holdDuration"
        static let fontSize = "fontSize"
        static let shimmerEnabled = "shimmerEnabled"
        static let newYearMode = "newYearMode"
        static let snowflakesEnabled = "snowflakesEnabled"
    }

    private let defaults: UserDefaults

    init() {
        if let ssDefaults = ScreenSaverDefaults(forModuleWithName: Self.moduleName) {
            self.defaults = ssDefaults
        } else {
            self.defaults = UserDefaults.standard
        }
        registerDefaults()
    }

    private func registerDefaults() {
        defaults.register(defaults: [
            Keys.palette: PastelPaletteID.cycleAll.rawValue,
            Keys.enabledKinds: ArtKind.classicCases.map { $0.rawValue },
            Keys.enabledNewYearKinds: ArtKind.newYearCases.map { $0.rawValue },
            Keys.density: ArtDensity.balanced.rawValue,
            Keys.growthSpeed: 1.0,
            Keys.holdDuration: 5.0,
            Keys.fontSize: 15.0,
            Keys.shimmerEnabled: true,
            Keys.newYearMode: true,
            Keys.snowflakesEnabled: true
        ])
    }

    func resetToDefaults() {
        paletteID = .cycleAll
        enabledKinds = Set(ArtKind.classicCases)
        enabledNewYearKinds = Set(ArtKind.newYearCases)
        density = .balanced
        growthSpeed = 1.0
        holdDuration = 5.0
        fontSize = 15.0
        shimmerEnabled = true
        newYearMode = true
        snowflakesEnabled = true
    }

    var paletteID: PastelPaletteID {
        get {
            let raw = defaults.string(forKey: Keys.palette) ?? PastelPaletteID.cycleAll.rawValue
            return PastelPaletteID(rawValue: raw) ?? .cycleAll
        }
        set {
            defaults.set(newValue.rawValue, forKey: Keys.palette)
            defaults.synchronize()
        }
    }

    var enabledKinds: Set<ArtKind> {
        get {
            guard let rawList = defaults.array(forKey: Keys.enabledKinds) as? [String] else {
                return Set(ArtKind.classicCases)
            }
            let parsed = Set(rawList.compactMap { ArtKind(rawValue: $0) }.filter { !$0.isNewYear })
            return parsed.isEmpty ? Set(ArtKind.classicCases) : parsed
        }
        set {
            let filtered = newValue.filter { !$0.isNewYear }
            let finalSet = filtered.isEmpty ? Set(ArtKind.classicCases) : filtered
            defaults.set(finalSet.map { $0.rawValue }, forKey: Keys.enabledKinds)
            defaults.synchronize()
        }
    }

    var enabledNewYearKinds: Set<ArtKind> {
        get {
            guard let rawList = defaults.array(forKey: Keys.enabledNewYearKinds) as? [String] else {
                return Set(ArtKind.newYearCases)
            }
            let parsed = Set(rawList.compactMap { ArtKind(rawValue: $0) }.filter { $0.isNewYear })
            return parsed.isEmpty ? Set(ArtKind.newYearCases) : parsed
        }
        set {
            let filtered = newValue.filter { $0.isNewYear }
            let finalSet = filtered.isEmpty ? Set(ArtKind.newYearCases) : filtered
            defaults.set(finalSet.map { $0.rawValue }, forKey: Keys.enabledNewYearKinds)
            defaults.synchronize()
        }
    }

    var activeEnabledKinds: Set<ArtKind> {
        newYearMode ? enabledNewYearKinds : enabledKinds
    }

    var density: ArtDensity {
        get {
            let raw = defaults.string(forKey: Keys.density) ?? ArtDensity.balanced.rawValue
            return ArtDensity(rawValue: raw) ?? .balanced
        }
        set {
            defaults.set(newValue.rawValue, forKey: Keys.density)
            defaults.synchronize()
        }
    }

    var growthSpeed: Double {
        get {
            let val = defaults.double(forKey: Keys.growthSpeed)
            return val > 0 ? max(0.3, min(3.0, val)) : 1.0
        }
        set {
            defaults.set(max(0.3, min(3.0, newValue)), forKey: Keys.growthSpeed)
            defaults.synchronize()
        }
    }

    var holdDuration: Double {
        get {
            let val = defaults.double(forKey: Keys.holdDuration)
            return val > 0 ? max(1.5, min(15.0, val)) : 5.0
        }
        set {
            defaults.set(max(1.5, min(15.0, newValue)), forKey: Keys.holdDuration)
            defaults.synchronize()
        }
    }

    var fontSize: Double {
        get {
            let val = defaults.double(forKey: Keys.fontSize)
            return val >= 10 ? max(10.0, min(26.0, val)) : 15.0
        }
        set {
            defaults.set(max(10.0, min(26.0, newValue)), forKey: Keys.fontSize)
            defaults.synchronize()
        }
    }

    var shimmerEnabled: Bool {
        get { defaults.bool(forKey: Keys.shimmerEnabled) }
        set {
            defaults.set(newValue, forKey: Keys.shimmerEnabled)
            defaults.synchronize()
        }
    }

    var newYearMode: Bool {
        get { defaults.bool(forKey: Keys.newYearMode) }
        set {
            defaults.set(newValue, forKey: Keys.newYearMode)
            defaults.synchronize()
        }
    }

    var snowflakesEnabled: Bool {
        get { defaults.bool(forKey: Keys.snowflakesEnabled) }
        set {
            defaults.set(newValue, forKey: Keys.snowflakesEnabled)
            defaults.synchronize()
        }
    }
}

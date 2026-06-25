import SwiftUI

enum AppThemeMode: String, CaseIterable, Identifiable {
    case system, light, dark
    var id: String { rawValue }
    var label: String {
        switch self {
        case .system: return "System"
        case .light:  return "Light"
        case .dark:   return "Dark"
        }
    }
    var scheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light:  return .light
        case .dark:   return .dark
        }
    }
}

enum UnitSystem: String, CaseIterable, Identifiable {
    case metric, imperial
    var id: String { rawValue }
    var label: String { self == .metric ? "Metric (m, mm)" : "Imperial (ft, in)" }
    // Linear: store everything internally in meters; these convert for display.
    var lengthSuffix: String { self == .metric ? "m" : "ft" }
    var smallSuffix: String { self == .metric ? "mm" : "in" }
    var areaSuffix: String { self == .metric ? "m²" : "ft²" }
}

/// App-wide preferences. ThemeManager is used as a View-level EnvironmentObject,
/// so @AppStorage publishes correctly here.
final class ThemeManager: ObservableObject {
    @AppStorage("cl.themeMode") var modeRaw: String = AppThemeMode.system.rawValue {
        willSet { objectWillChange.send() }
    }
    @AppStorage("cl.units") var unitsRaw: String = UnitSystem.metric.rawValue {
        willSet { objectWillChange.send() }
    }
    @AppStorage("cl.currency") var currency: String = "$" {
        willSet { objectWillChange.send() }
    }
    @AppStorage("cl.defaultCladding") var defaultCladdingRaw: String = CladdingType.timberPlanken.rawValue {
        willSet { objectWillChange.send() }
    }
    @AppStorage("cl.notificationsEnabled") var notificationsEnabled: Bool = true {
        willSet { objectWillChange.send() }
    }

    var mode: AppThemeMode {
        get { AppThemeMode(rawValue: modeRaw) ?? .system }
        set { modeRaw = newValue.rawValue }
    }
    var units: UnitSystem {
        get { UnitSystem(rawValue: unitsRaw) ?? .metric }
        set { unitsRaw = newValue.rawValue }
    }
    var defaultCladding: CladdingType {
        get { CladdingType(rawValue: defaultCladdingRaw) ?? .timberPlanken }
        set { defaultCladdingRaw = newValue.rawValue }
    }

    var colorScheme: ColorScheme? { mode.scheme }
}

import SwiftUI

enum CladdingType: String, Codable, CaseIterable, Identifiable {
    case timberPlanken, composite, metalSiding
    var id: String { rawValue }
    var label: String {
        switch self {
        case .timberPlanken: return "Timber Planken"
        case .composite:     return "Composite"
        case .metalSiding:   return "Metal Siding"
        }
    }
    var icon: String {
        switch self {
        case .timberPlanken: return "rectangle.split.3x1"
        case .composite:     return "square.stack.3d.up"
        case .metalSiding:   return "square.grid.3x1.below.line.grid.1x2"
        }
    }
    /// Default board geometry (mm) typical for the type.
    var defaultBoardWidth: Double {
        switch self {
        case .timberPlanken: return 140
        case .composite:     return 150
        case .metalSiding:   return 200
        }
    }
    var defaultOverlap: Double {
        switch self {
        case .timberPlanken: return 20
        case .composite:     return 15
        case .metalSiding:   return 25
        }
    }
}

enum Orientation: String, Codable, CaseIterable, Identifiable {
    case horizontal, vertical
    var id: String { rawValue }
    var label: String { self == .horizontal ? "Horizontal" : "Vertical" }
    var icon: String { self == .horizontal ? "line.3.horizontal" : "rectangle.split.3x1" }
}

enum BoardProfile: String, Codable, CaseIterable, Identifiable {
    case lap, tongueGroove, openGap
    var id: String { rawValue }
    var label: String {
        switch self {
        case .lap:          return "Lap / Overlap"
        case .tongueGroove: return "Tongue & Groove"
        case .openGap:      return "Open Gap"
        }
    }
    var shortLabel: String {
        switch self {
        case .lap:          return "Lap"
        case .tongueGroove: return "T&G"
        case .openGap:      return "Open"
        }
    }
    var icon: String {
        switch self {
        case .lap:          return "square.stack"
        case .tongueGroove: return "square.split.2x1"
        case .openGap:      return "square.dashed"
        }
    }
}

enum FixingType: String, Codable, CaseIterable, Identifiable {
    case hidden, face
    var id: String { rawValue }
    var label: String { self == .hidden ? "Hidden (Secret)" : "Face Fixed" }
    var icon: String { self == .hidden ? "eye.slash" : "circle.grid.cross" }
    /// Hidden clips usually need ~2× fasteners per intersection vs a face screw.
    var multiplier: Double { self == .hidden ? 2.0 : 1.0 }
}

enum MembraneType: String, Codable, CaseIterable, Identifiable {
    case breather, none, reflective
    var id: String { rawValue }
    var label: String {
        switch self {
        case .breather:   return "Breather Membrane"
        case .none:       return "None"
        case .reflective: return "Reflective Foil"
        }
    }
}

enum WallStatus: String, Codable, CaseIterable, Identifiable {
    case draft, inProgress, attention, approved
    var id: String { rawValue }
    var label: String {
        switch self {
        case .draft:      return "Draft"
        case .inProgress: return "In Progress"
        case .attention:  return "Attention"
        case .approved:   return "Approved"
        }
    }
    var color: Color {
        switch self {
        case .draft:      return CL.inactive
        case .inProgress: return CL.working
        case .attention:  return CL.warn
        case .approved:   return CL.ok
        }
    }
}

enum Priority: String, Codable, CaseIterable, Identifiable {
    case low, normal, high
    var id: String { rawValue }
    var label: String { rawValue.capitalized }
    var color: Color {
        switch self {
        case .low:    return CL.inactive
        case .normal: return CL.primary
        case .high:   return CL.action
        }
    }
}

enum IssueType: String, Codable, CaseIterable, Identifiable {
    case cupping, gaps, fixingPop, staining, rot, other
    var id: String { rawValue }
    var label: String {
        switch self {
        case .cupping:   return "Cupping / Warp"
        case .gaps:      return "Open Gaps"
        case .fixingPop: return "Fixing Pop-out"
        case .staining:  return "Staining / Run-off"
        case .rot:       return "Rot / Moisture"
        case .other:     return "Other"
        }
    }
    var icon: String {
        switch self {
        case .cupping:   return "wave.3.right"
        case .gaps:      return "rectangle.split.2x1"
        case .fixingPop: return "circle.dashed"
        case .staining:  return "drop"
        case .rot:       return "exclamationmark.triangle"
        case .other:     return "questionmark.circle"
        }
    }
}

enum ReminderType: String, Codable, CaseIterable, Identifiable {
    case acclimatize, ventCheck, endGrain, custom
    var id: String { rawValue }
    var label: String {
        switch self {
        case .acclimatize: return "Let Boards Acclimatize"
        case .ventCheck:   return "Check Vent Gaps (Top/Bottom)"
        case .endGrain:    return "Treat Board End-Grain"
        case .custom:      return "Custom Reminder"
        }
    }
    var icon: String {
        switch self {
        case .acclimatize: return "clock.arrow.circlepath"
        case .ventCheck:   return "wind"
        case .endGrain:    return "paintbrush"
        case .custom:      return "bell"
        }
    }
    var body: String {
        switch self {
        case .acclimatize: return "Boards should sit on site to acclimatize before fixing."
        case .ventCheck:   return "Confirm the cavity is open and ventilated top and bottom."
        case .endGrain:    return "Seal/treat cut board ends before fixing them."
        case .custom:      return "Cladding upkeep reminder."
        }
    }
}

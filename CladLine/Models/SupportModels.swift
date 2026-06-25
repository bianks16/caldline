import Foundation

// MARK: - Opening (window / door cut out of the clad area)

struct Opening: Identifiable, Codable, Hashable {
    var id = UUID()
    var name: String = "Window"
    var width: Double = 1.2      // meters
    var height: Double = 1.4     // meters
    var hasFlashing: Bool = false
    var hasDrip: Bool = false

    var area: Double { max(0, width * height) }
    var perimeter: Double { max(0, 2 * (width + height)) }
}

// MARK: - Photo attached to a wall

struct PhotoItem: Identifiable, Codable, Hashable {
    var id = UUID()
    var imageData: Data
    var caption: String = ""
    var date: Date = Date()
}

// MARK: - Markup pin (Wall Photo Markup screen)

struct MarkupPin: Identifiable, Codable, Hashable {
    var id = UUID()
    var x: Double      // normalized 0..1 over the photo/canvas
    var y: Double
    var label: String
    var severity: Int  // 1..5
}

// MARK: - Defect & movement note

struct DefectNote: Identifiable, Codable, Hashable {
    var id = UUID()
    var type: IssueType = .cupping
    var severity: Int = 2
    var fixAction: String = ""
    var note: String = ""
    var imageData: Data? = nil
    var date: Date = Date()
}

// MARK: - Approval / sign-off

struct Approval: Codable, Hashable {
    var reviewer: String = ""
    var decision: String = "Approved"   // Approved / Rework / Hold
    var signature: Data? = nil          // PNG of the signature pad
    var date: Date = Date()
}

// MARK: - Reminder

struct Reminder: Identifiable, Codable, Hashable {
    var id = UUID()
    var type: ReminderType = .acclimatize
    var message: String = ""
    var fireDate: Date = Date().addingTimeInterval(60 * 60 * 24)
    var notificationID: String = UUID().uuidString
}

// MARK: - Install sequence step

struct InstallStep: Identifiable, Codable, Hashable {
    var id = UUID()
    var title: String
    var detail: String
    var done: Bool = false
}

// MARK: - Layout board item (whole-facade plan)

enum LayoutItemKind: String, Codable, CaseIterable, Identifiable {
    case board, opening, corner, fixing, note
    var id: String { rawValue }
    var label: String {
        switch self {
        case .board:   return "Board Run"
        case .opening: return "Opening"
        case .corner:  return "Corner Trim"
        case .fixing:  return "Fixing Line"
        case .note:    return "Note"
        }
    }
    var icon: String {
        switch self {
        case .board:   return "rectangle"
        case .opening: return "rectangle.dashed"
        case .corner:  return "square.righthalf.filled"
        case .fixing:  return "circle.grid.cross"
        case .note:    return "note.text"
        }
    }
}

struct LayoutItem: Identifiable, Codable, Hashable {
    var id = UUID()
    var kind: LayoutItemKind
    var x: Double  // normalized 0..1
    var y: Double
    var label: String = ""
}

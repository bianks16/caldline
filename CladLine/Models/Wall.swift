import Foundation

// MARK: - Sub-systems of a wall

/// Board system & layout rules (screen 03 Cladding System).
struct WallSystem: Codable, Hashable {
    var orientation: Orientation = .horizontal
    var profile: BoardProfile = .lap
    var boardWidth: Double = 140      // mm — actual board width
    var overlap: Double = 20          // mm — lap profiles
    var gap: Double = 10              // mm — open-gap profiles
    var boardThickness: Double = 20   // mm
    var stockLength: Double = 4.0     // m — purchasable board length

    /// Usable cover width per board (mm), depending on profile.
    var coverWidth: Double {
        switch profile {
        case .lap:          return max(10, boardWidth - overlap)
        case .tongueGroove: return max(10, boardWidth - 8)   // ~8mm taken by the tongue
        case .openGap:      return max(10, boardWidth + gap) // board + open gap reveal
        }
    }
}

/// Membrane, battens & cavity (screen 04 Membrane & Battens).
struct BuildUp: Codable, Hashable {
    var membrane: MembraneType = .breather
    var battenSpacing: Double = 600   // mm centres
    var battenWidth: Double = 50      // mm
    var counterBatten: Bool = true
    var cavityDepth: Double = 25      // mm vent gap behind boards
}

/// Cavity ventilation (screen 07).
struct Ventilation: Codable, Hashable {
    var ventGap: Double = 25          // mm
    var topOpening: Bool = true
    var bottomOpening: Bool = true
    var insectMesh: Bool = true
    var drainage: Bool = true
}

/// Fixings (screen 06).
struct FixingSpec: Codable, Hashable {
    var type: FixingType = .face
    var perIntersection: Int = 2      // fasteners per board × batten crossing
    var spacing: Double = 400         // mm along the board
}

/// Corners, reveals & start/finish trims (screen 08).
struct TrimSpec: Codable, Hashable {
    var externalCorners: Int = 4
    var internalCorners: Int = 0
    var windowReveals: Int = 0
    var startFinish: Bool = true
}

/// Start & level course (screen 09).
struct StartCourse: Codable, Hashable {
    var datumHeight: Double = 150     // mm above ground
    var startTrim: Bool = true
    var packers: Bool = true
    var levelTolerance: Double = 3    // mm
}

/// Cost inputs (screen 12). Prices are per unit noted in the engine.
struct CostInputs: Codable, Hashable {
    var boardPricePerM: Double = 6.5      // per linear meter of board
    var battenMembranePerM2: Double = 8.0 // per m² of wall (battens + membrane)
    var fixingUnitPrice: Double = 0.18    // per fixing
    var trimPricePerM: Double = 9.0       // per linear meter of trim
    var labourPerM2: Double = 22.0        // per m² of wall
    var reservePercent: Double = 10       // contingency %
}

// MARK: - Wall (central entity)

struct Wall: Identifiable, Codable, Hashable {
    var id = UUID()
    var projectName: String = "My Facade"
    var title: String = "Wall"
    var dateCreated: Date = Date()
    var priority: Priority = .normal
    var status: WallStatus = .draft

    // Geometry (meters)
    var width: Double = 6.0
    var height: Double = 2.7
    var tolerance: Double = 5         // mm site tolerance
    var openings: [Opening] = []

    var claddingType: CladdingType = .timberPlanken
    var wastePercent: Double = 10

    // Sub-systems
    var system = WallSystem()
    var buildUp = BuildUp()
    var ventilation = Ventilation()
    var fixings = FixingSpec()
    var trims = TrimSpec()
    var startCourse = StartCourse()
    var cost = CostInputs()

    // Records
    var notes: String = ""
    var photos: [PhotoItem] = []
    var markups: [MarkupPin] = []
    var markupPhoto: Data? = nil
    var defects: [DefectNote] = []
    var approval: Approval? = nil
    var reminders: [Reminder] = []
    var installSteps: [InstallStep] = []
    var layoutItems: [LayoutItem] = []

    // MARK: Derived geometry

    var grossArea: Double { max(0, width * height) }
    var openingsArea: Double { openings.reduce(0) { $0 + $1.area } }
    var netArea: Double { max(0, grossArea - openingsArea) }

    static func defaultInstallSteps() -> [InstallStep] {
        [
            InstallStep(title: "Breather Membrane", detail: "Fix membrane, lap horizontal joints, tape penetrations."),
            InstallStep(title: "Battens", detail: "Vertical battens over studs at set centres."),
            InstallStep(title: "Counter-battens", detail: "Add counter-battens to form the vent cavity."),
            InstallStep(title: "Start / Level Course", detail: "Set datum, start trim and first course dead level."),
            InstallStep(title: "Boards", detail: "Work up the wall by cover width, keep overlap consistent."),
            InstallStep(title: "Corners & Trims", detail: "Corner profiles, reveals, start/finish trims, flashings.")
        ]
    }
}

extension Wall {
    /// A fresh empty wall using the user's default cladding type.
    static func new(defaultCladding: CladdingType) -> Wall {
        var w = Wall()
        w.claddingType = defaultCladding
        w.system.boardWidth = defaultCladding.defaultBoardWidth
        w.system.overlap = defaultCladding.defaultOverlap
        w.installSteps = Wall.defaultInstallSteps()
        return w
    }

    /// A richly populated sample facade for the "Use Sample" onboarding path.
    static func sample() -> Wall {
        var w = Wall()
        w.projectName = "Lakeside House"
        w.title = "South Gable"
        w.status = .inProgress
        w.priority = .high
        w.width = 7.4
        w.height = 5.2
        w.claddingType = .timberPlanken
        w.openings = [
            Opening(name: "Window L", width: 1.2, height: 1.4, hasFlashing: true, hasDrip: true),
            Opening(name: "Window R", width: 1.2, height: 1.4, hasFlashing: true, hasDrip: true),
            Opening(name: "Door", width: 0.9, height: 2.1, hasFlashing: true, hasDrip: false)
        ]
        w.system = WallSystem(orientation: .horizontal, profile: .lap,
                              boardWidth: 140, overlap: 20, gap: 10,
                              boardThickness: 20, stockLength: 4.0)
        w.buildUp = BuildUp(membrane: .breather, battenSpacing: 600, battenWidth: 50,
                            counterBatten: true, cavityDepth: 25)
        w.ventilation = Ventilation(ventGap: 25, topOpening: true, bottomOpening: true,
                                    insectMesh: true, drainage: true)
        w.fixings = FixingSpec(type: .hidden, perIntersection: 2, spacing: 400)
        w.trims = TrimSpec(externalCorners: 2, internalCorners: 1, windowReveals: 2, startFinish: true)
        w.startCourse = StartCourse(datumHeight: 150, startTrim: true, packers: true, levelTolerance: 3)
        w.notes = "North-facing gable. Cedar planken, secret-fix clips. Cavity vented top & bottom with insect mesh."
        w.installSteps = Wall.defaultInstallSteps()
        w.installSteps[0].done = true
        w.installSteps[1].done = true
        w.reminders = [
            Reminder(type: .acclimatize, message: ReminderType.acclimatize.body,
                     fireDate: Date().addingTimeInterval(60*60*24*3)),
            Reminder(type: .ventCheck, message: ReminderType.ventCheck.body,
                     fireDate: Date().addingTimeInterval(60*60*24*7))
        ]
        return w
    }
}

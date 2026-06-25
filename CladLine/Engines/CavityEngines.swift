import SwiftUI

// MARK: - Build-up (membrane, battens, counter-battens, cavity)

enum Verdict {
    case good, marginal, poor
    var label: String {
        switch self {
        case .good:     return "Good"
        case .marginal: return "Marginal"
        case .poor:     return "At Risk"
        }
    }
    var color: Color {
        switch self {
        case .good:     return CL.ok
        case .marginal: return CL.warn
        case .poor:     return CL.defect
        }
    }
    var icon: String {
        switch self {
        case .good:     return "checkmark.seal.fill"
        case .marginal: return "exclamationmark.triangle.fill"
        case .poor:     return "xmark.octagon.fill"
        }
    }
}

struct BuildUpResult {
    var membraneArea: Double
    var battenLines: Int
    var battenLinealM: Double
    var counterBattenLines: Int
    var counterBattenLinealM: Double
    var totalBattenLinealM: Double
    var cavityDepth: Double
    var verdict: Verdict
    var message: String
}

enum BuildUpEngine {
    static func compute(_ wall: Wall) -> BuildUpResult {
        let b = wall.buildUp
        // Membrane covers the net wall plus ~15% for laps/wrap.
        let membrane = wall.netArea * 1.15

        let spacing = max(0.05, b.battenSpacing / 1000)  // meters
        // Primary battens run perpendicular to the boards.
        let acrossDim = wall.system.orientation == .horizontal ? wall.width : wall.height
        let alongDim  = wall.system.orientation == .horizontal ? wall.height : wall.width
        let battenLines = acrossDim > 0 ? Int(ceil(acrossDim / spacing)) + 1 : 0
        let battenLineal = Double(battenLines) * alongDim

        var counterLines = 0
        var counterLineal = 0.0
        if b.counterBatten {
            counterLines = alongDim > 0 ? Int(ceil(alongDim / spacing)) + 1 : 0
            counterLineal = Double(counterLines) * acrossDim
        }

        // Cavity verdict — a vented cavity needs a counter-batten and adequate depth.
        let verdict: Verdict
        let msg: String
        if !b.counterBatten {
            verdict = .poor
            msg = "No counter-batten: boards sit tight on battens with no continuous vent cavity. Moisture can be trapped."
        } else if b.cavityDepth < 18 {
            verdict = .marginal
            msg = "Cavity \(Int(b.cavityDepth))mm is shallow. 25mm+ is recommended for free airflow."
        } else {
            verdict = .good
            msg = "Counter-batten cavity \(Int(b.cavityDepth))mm gives a ventilated gap behind the boards."
        }

        return BuildUpResult(
            membraneArea: membrane,
            battenLines: battenLines,
            battenLinealM: battenLineal,
            counterBattenLines: counterLines,
            counterBattenLinealM: counterLineal,
            totalBattenLinealM: battenLineal + counterLineal,
            cavityDepth: b.cavityDepth,
            verdict: verdict,
            message: msg
        )
    }
}

// MARK: - Ventilation

struct VentilationResult {
    var score: Int          // 0..100
    var verdict: Verdict
    var actions: [String]
}

enum VentilationEngine {
    static func compute(_ wall: Wall) -> VentilationResult {
        let v = wall.ventilation
        var score = 0
        var actions: [String] = []

        if v.bottomOpening { score += 30 } else { actions.append("Open a continuous air inlet at the bottom of the cavity.") }
        if v.topOpening { score += 30 } else { actions.append("Open an air outlet at the top of the cavity (under the eaves).") }
        if v.ventGap >= 25 { score += 20 }
        else if v.ventGap >= 10 { score += 10; actions.append("Increase the vent gap toward 25mm for a faster stack effect.") }
        else { actions.append("Vent gap is too small — open it to at least 10mm, ideally 25mm.") }
        if v.insectMesh { score += 10 } else { actions.append("Add insect mesh to inlet/outlet to stop nesting.") }
        if v.drainage { score += 10 } else { actions.append("Provide drainage so any water in the cavity escapes at the base.") }

        let verdict: Verdict = score >= 80 ? .good : (score >= 50 ? .marginal : .poor)
        if actions.isEmpty { actions.append("Cavity is vented top and bottom with mesh and drainage — good.") }
        return VentilationResult(score: min(100, score), verdict: verdict, actions: actions)
    }
}

// MARK: - Start & level course

struct StartCourseResult {
    var verdict: Verdict
    var message: String
    var packerNote: String
}

enum StartCourseEngine {
    static func compute(_ wall: Wall) -> StartCourseResult {
        let s = wall.startCourse
        let verdict: Verdict
        let message: String
        if s.levelTolerance <= wall.tolerance && s.startTrim {
            verdict = .good
            message = "Start course within \(Int(s.levelTolerance))mm of datum — cladding will run true."
        } else if s.startTrim {
            verdict = .marginal
            message = "Start tolerance \(Int(s.levelTolerance))mm exceeds the wall tolerance \(Int(wall.tolerance))mm — check the datum."
        } else {
            verdict = .poor
            message = "No start trim set — the first course can drift and the whole facade leans by the top."
        }
        let packerNote = s.packers
            ? "Use packers behind the start trim to take up substrate dips and keep the datum dead level."
            : "No packers planned — uneven substrate will tilt the first course."
        return StartCourseResult(verdict: verdict, message: message, packerNote: packerNote)
    }
}

// MARK: - Openings & reveals

struct OpeningResult {
    var netArea: Double
    var totalRevealM: Double      // linear meters of reveal trim around openings
    var flashingM: Double         // linear meters of head flashing
    var revealBoards: Int
}

enum OpeningEngine {
    static func compute(_ wall: Wall) -> OpeningResult {
        let reveal = wall.openings.reduce(0) { $0 + $1.perimeter }
        let flashing = wall.openings.filter { $0.hasFlashing }.reduce(0) { $0 + $1.width }
        // ~1 reveal board per side of each opening.
        let revealBoards = wall.openings.count * 4
        return OpeningResult(
            netArea: wall.netArea,
            totalRevealM: reveal,
            flashingM: flashing,
            revealBoards: revealBoards
        )
    }
}

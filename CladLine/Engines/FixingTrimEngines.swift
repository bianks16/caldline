import Foundation

// MARK: - Fixings (per board × batten line, hidden / face)

struct FixingResult {
    var boards: Int          // board pieces (courses/columns)
    var battenLines: Int
    var perBoard: Int        // fixings on a single board across all battens
    var totalFixings: Int
    var type: FixingType
    var spacingNote: String
}

enum FixingEngine {
    static func compute(_ wall: Wall) -> FixingResult {
        let coverage = BoardCoverageEngine.compute(wall)
        let buildUp = BuildUpEngine.compute(wall)
        let boards = coverage.courses
        let lines = max(1, buildUp.battenLines)
        let f = wall.fixings
        let perCrossing = Double(max(1, f.perIntersection)) * f.type.multiplier
        let perBoard = Int((Double(lines) * perCrossing).rounded())
        let total = boards * perBoard

        let note = f.type == .hidden
            ? "Hidden clips: ~\(Int(perCrossing)) fasteners at each board × batten crossing, faces stay clean."
            : "Face fixing: \(f.perIntersection) screw(s) per crossing at \(Int(f.spacing))mm centres along the board."

        return FixingResult(
            boards: boards,
            battenLines: lines,
            perBoard: perBoard,
            totalFixings: total,
            type: f.type,
            spacingNote: note
        )
    }
}

// MARK: - Corners, reveals, start/finish trims

struct TrimResult {
    var cornerCount: Int
    var cornerM: Double
    var revealM: Double
    var startFinishM: Double
    var totalTrimM: Double
}

enum TrimEngine {
    static func compute(_ wall: Wall) -> TrimResult {
        let t = wall.trims
        let cornerCount = t.externalCorners + t.internalCorners
        let cornerM = Double(cornerCount) * wall.height

        // Reveal trim runs around the openings (cap by the planned reveal count).
        let opening = OpeningEngine.compute(wall)
        let revealM = t.windowReveals > 0 ? opening.totalRevealM : 0

        // Start + finish trim run along the wall width, top and bottom.
        let startFinishM = t.startFinish ? wall.width * 2 : 0

        return TrimResult(
            cornerCount: cornerCount,
            cornerM: cornerM,
            revealM: revealM,
            startFinishM: startFinishM,
            totalTrimM: cornerM + revealM + startFinishM
        )
    }
}

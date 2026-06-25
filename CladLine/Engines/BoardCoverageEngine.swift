import Foundation

struct BoardCoverageResult {
    var coverWidthMM: Double
    var courses: Int             // rows (horizontal) or columns (vertical)
    var runLengthM: Double       // length of one course / board
    var linealMetersGross: Double
    var linealMetersNet: Double  // after deducting openings
    var linealMetersWithWaste: Double
    var boardsToBuy: Int         // number of stock-length pieces
    var stockLengthM: Double
    var wastePercent: Double
    var orientation: Orientation
    var profile: BoardProfile

    var courseLabel: String { orientation == .horizontal ? "Courses" : "Columns" }
    var coverWidthM: Double { coverWidthMM / 1000 }
}

/// Counts cladding boards by usable cover width and overlap — the heart of the app.
enum BoardCoverageEngine {
    static func compute(_ wall: Wall) -> BoardCoverageResult {
        let sys = wall.system
        let cover = max(0.01, sys.coverWidth / 1000)  // meters
        let stock = max(0.5, sys.stockLength)
        let waste = max(0, wall.wastePercent)

        let courses: Int
        let runLength: Double
        if sys.orientation == .horizontal {
            // Courses stack up the height; each spans the width.
            courses = wall.height > 0 ? Int(ceil(wall.height / cover)) : 0
            runLength = wall.width
        } else {
            // Boards stand full height; count across the width.
            courses = wall.width > 0 ? Int(ceil(wall.width / cover)) : 0
            runLength = wall.height
        }

        let linealGross = Double(courses) * runLength
        // Scale down by the proportion of net (clad) area to gross.
        let netFactor = wall.grossArea > 0 ? (wall.netArea / wall.grossArea) : 1
        let linealNet = linealGross * netFactor
        let linealWaste = linealNet * (1 + waste / 100)
        let boards = stock > 0 ? Int(ceil(linealWaste / stock)) : 0

        return BoardCoverageResult(
            coverWidthMM: sys.coverWidth,
            courses: courses,
            runLengthM: runLength,
            linealMetersGross: linealGross,
            linealMetersNet: linealNet,
            linealMetersWithWaste: linealWaste,
            boardsToBuy: boards,
            stockLengthM: stock,
            wastePercent: waste,
            orientation: sys.orientation,
            profile: sys.profile
        )
    }
}

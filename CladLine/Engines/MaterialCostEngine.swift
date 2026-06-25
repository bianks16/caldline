import Foundation

// MARK: - Material list

enum MaterialCategory: String, CaseIterable {
    case boards = "Boards"
    case buildUp = "Battens & Membrane"
    case fixings = "Fixings"
    case trims = "Trims & Accessories"
}

struct MaterialLine: Identifiable {
    let id = UUID()
    var name: String
    var qty: String
    var detail: String
    var category: MaterialCategory
}

enum MaterialEngine {
    static func compute(_ wall: Wall) -> [MaterialLine] {
        let cov = BoardCoverageEngine.compute(wall)
        let bu = BuildUpEngine.compute(wall)
        let trim = TrimEngine.compute(wall)
        let fix = FixingEngine.compute(wall)
        let vent = wall.ventilation
        let open = OpeningEngine.compute(wall)

        var lines: [MaterialLine] = []

        // Boards
        lines.append(MaterialLine(
            name: "\(wall.claddingType.label) boards",
            qty: "\(cov.boardsToBuy) × \(fmt(cov.stockLengthM))m",
            detail: "\(fmt(cov.linealMetersWithWaste))m total incl. \(Int(cov.wastePercent))% waste · cover \(Int(cov.coverWidthMM))mm",
            category: .boards))

        // Build-up
        if wall.buildUp.membrane != .none {
            lines.append(MaterialLine(
                name: wall.buildUp.membrane.label,
                qty: "\(fmt(bu.membraneArea)) m²",
                detail: "Net wall + 15% laps",
                category: .buildUp))
        }
        lines.append(MaterialLine(
            name: "Battens \(Int(wall.buildUp.battenWidth))mm",
            qty: "\(fmt(bu.battenLinealM)) m",
            detail: "\(bu.battenLines) lines @ \(Int(wall.buildUp.battenSpacing))mm centres",
            category: .buildUp))
        if wall.buildUp.counterBatten {
            lines.append(MaterialLine(
                name: "Counter-battens",
                qty: "\(fmt(bu.counterBattenLinealM)) m",
                detail: "\(bu.counterBattenLines) lines · \(Int(wall.buildUp.cavityDepth))mm cavity",
                category: .buildUp))
        }

        // Fixings
        lines.append(MaterialLine(
            name: fix.type.label + " fixings",
            qty: "\(fix.totalFixings) pcs",
            detail: "\(fix.perBoard) per board × \(fix.boards) boards",
            category: .fixings))

        // Trims
        if trim.cornerCount > 0 {
            lines.append(MaterialLine(
                name: "Corner trims",
                qty: "\(fmt(trim.cornerM)) m",
                detail: "\(trim.cornerCount) corners full height",
                category: .trims))
        }
        if trim.revealM > 0 {
            lines.append(MaterialLine(
                name: "Reveal trims",
                qty: "\(fmt(trim.revealM)) m",
                detail: "Around \(wall.openings.count) opening(s)",
                category: .trims))
        }
        if trim.startFinishM > 0 {
            lines.append(MaterialLine(
                name: "Start / finish profiles",
                qty: "\(fmt(trim.startFinishM)) m",
                detail: "Top & bottom of wall",
                category: .trims))
        }
        if vent.insectMesh {
            lines.append(MaterialLine(
                name: "Insect mesh",
                qty: "\(fmt(wall.width * 2)) m",
                detail: "Cavity inlet & outlet",
                category: .trims))
        }
        if open.flashingM > 0 {
            lines.append(MaterialLine(
                name: "Head flashing",
                qty: "\(fmt(open.flashingM)) m",
                detail: "Over flashed openings",
                category: .trims))
        }
        return lines
    }

    private static func fmt(_ v: Double) -> String {
        String(format: v < 10 ? "%.1f" : "%.0f", v)
    }
}

// MARK: - Cost estimate

struct CostLine: Identifiable {
    let id = UUID()
    var label: String
    var amount: Double
}

struct CostResult {
    var lines: [CostLine]
    var subtotal: Double
    var reserve: Double
    var total: Double
    var reservePercent: Double
}

enum CostEngine {
    static func compute(_ wall: Wall) -> CostResult {
        let cov = BoardCoverageEngine.compute(wall)
        let trim = TrimEngine.compute(wall)
        let fix = FixingEngine.compute(wall)
        let c = wall.cost

        let boards = cov.linealMetersWithWaste * c.boardPricePerM
        let buildUp = wall.netArea * c.battenMembranePerM2
        let fixings = Double(fix.totalFixings) * c.fixingUnitPrice
        let trims = trim.totalTrimM * c.trimPricePerM
        let labour = wall.netArea * c.labourPerM2

        let lines = [
            CostLine(label: "Boards", amount: boards),
            CostLine(label: "Battens & membrane", amount: buildUp),
            CostLine(label: "Fixings", amount: fixings),
            CostLine(label: "Trims", amount: trims),
            CostLine(label: "Labour", amount: labour)
        ]
        let subtotal = lines.reduce(0) { $0 + $1.amount }
        let reserve = subtotal * c.reservePercent / 100
        return CostResult(lines: lines, subtotal: subtotal,
                          reserve: reserve, total: subtotal + reserve,
                          reservePercent: c.reservePercent)
    }
}

// MARK: - Wall readiness (used on cards & reports)

enum ReadinessEngine {
    /// 0..1 completion of the facade plan + node health.
    static func readiness(_ wall: Wall) -> Double {
        var score = 0.0
        let weights = 6.0
        if wall.width > 0 && wall.height > 0 { score += 1 }
        if wall.buildUp.membrane != .none { score += 1 }
        if BuildUpEngine.compute(wall).verdict == .good { score += 1 }
        if VentilationEngine.compute(wall).verdict != .poor { score += 1 }
        if wall.trims.externalCorners + wall.trims.internalCorners > 0 { score += 1 }
        if wall.startCourse.startTrim { score += 1 }
        return score / weights
    }
}

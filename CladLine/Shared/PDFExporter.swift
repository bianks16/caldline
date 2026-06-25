import UIKit
import SwiftUI

struct ReportSections: OptionSet {
    let rawValue: Int
    static let buildUp   = ReportSections(rawValue: 1 << 0)
    static let boards    = ReportSections(rawValue: 1 << 1)
    static let fixings   = ReportSections(rawValue: 1 << 2)
    static let trims     = ReportSections(rawValue: 1 << 3)
    static let cost      = ReportSections(rawValue: 1 << 4)
    static let defects   = ReportSections(rawValue: 1 << 5)
    static let all: ReportSections = [.buildUp, .boards, .fixings, .trims, .cost, .defects]
}

enum PDFExporter {
    static func makeReport(walls: [Wall], project: String, sections: ReportSections,
                           notes: String, currency: String) -> URL? {
        let pageW: CGFloat = 612, pageH: CGFloat = 792, margin: CGFloat = 40
        let bounds = CGRect(x: 0, y: 0, width: pageW, height: pageH)
        let renderer = UIGraphicsPDFRenderer(bounds: bounds)
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("CladLine-\(project.replacingOccurrences(of: " ", with: "_")).pdf")

        let title = UIColor(Color(hex: "102A4A"))
        let body  = UIColor(Color(hex: "14315C"))
        let blue  = UIColor(Color(hex: "1F6FE0"))

        do {
            try renderer.writePDF(to: url) { ctx in
                ctx.beginPage()
                var y: CGFloat = margin

                func text(_ s: String, size: CGFloat, color: UIColor, bold: Bool = false, x: CGFloat = margin) {
                    let font = bold ? UIFont.boldSystemFont(ofSize: size) : UIFont.systemFont(ofSize: size)
                    let attrs: [NSAttributedString.Key: Any] = [.font: font, .foregroundColor: color]
                    (s as NSString).draw(at: CGPoint(x: x, y: y), withAttributes: attrs)
                    y += size + 7
                }
                func row(_ l: String, _ r: String) {
                    let f = UIFont.systemFont(ofSize: 11)
                    let fb = UIFont.boldSystemFont(ofSize: 11)
                    (l as NSString).draw(at: CGPoint(x: margin + 8, y: y),
                                         withAttributes: [.font: f, .foregroundColor: body])
                    (r as NSString).draw(at: CGPoint(x: pageW/2, y: y),
                                         withAttributes: [.font: fb, .foregroundColor: title])
                    y += 17
                }
                func rule() {
                    let p = UIBezierPath()
                    p.move(to: CGPoint(x: margin, y: y)); p.addLine(to: CGPoint(x: pageW - margin, y: y))
                    UIColor(Color(hex: "C9DCEF")).setStroke(); p.lineWidth = 0.7; p.stroke(); y += 12
                }
                func checkPage() {
                    if y > pageH - 90 { ctx.beginPage(); y = margin }
                }

                text("Clad Line — Cladding Report", size: 22, color: title, bold: true)
                text(project, size: 14, color: blue, bold: true)
                text("Generated \(Fmt.date(Date()))", size: 10, color: body)
                rule()

                for wall in walls {
                    checkPage()
                    text("\(wall.title) · \(wall.claddingType.label)", size: 15, color: title, bold: true)
                    row("Wall size", "\(Fmt.len1(wall.width)) × \(Fmt.len1(wall.height)) m")
                    row("Net clad area", "\(Fmt.area(wall.netArea)) m²")
                    row("Status", wall.status.label)

                    if sections.contains(.buildUp) {
                        let bu = BuildUpEngine.compute(wall)
                        let vent = VentilationEngine.compute(wall)
                        text("Build-up & cavity", size: 12, color: blue, bold: true)
                        row("Membrane", wall.buildUp.membrane.label)
                        row("Battens", "\(bu.battenLines) lines · \(Fmt.len1(bu.battenLinealM)) m")
                        row("Cavity", "\(Int(wall.buildUp.cavityDepth)) mm · \(bu.verdict.label)")
                        row("Ventilation", "\(vent.score)/100 · \(vent.verdict.label)")
                    }
                    if sections.contains(.boards) {
                        let cov = BoardCoverageEngine.compute(wall)
                        text("Boards", size: 12, color: blue, bold: true)
                        row("Orientation / profile", "\(cov.orientation.label) · \(cov.profile.shortLabel)")
                        row("Cover width", "\(Int(cov.coverWidthMM)) mm")
                        row("\(cov.courseLabel)", "\(cov.courses)")
                        row("Boards to buy", "\(cov.boardsToBuy) × \(Fmt.len1(cov.stockLengthM)) m")
                        row("Lineal (incl. waste)", "\(Fmt.len1(cov.linealMetersWithWaste)) m")
                    }
                    if sections.contains(.fixings) {
                        let fix = FixingEngine.compute(wall)
                        text("Fixings", size: 12, color: blue, bold: true)
                        row("Type", fix.type.label)
                        row("Per board", "\(fix.perBoard)")
                        row("Total fixings", "\(fix.totalFixings)")
                    }
                    if sections.contains(.trims) {
                        let trim = TrimEngine.compute(wall)
                        text("Trims", size: 12, color: blue, bold: true)
                        row("Corners", "\(trim.cornerCount) · \(Fmt.len1(trim.cornerM)) m")
                        row("Reveals", "\(Fmt.len1(trim.revealM)) m")
                        row("Start / finish", "\(Fmt.len1(trim.startFinishM)) m")
                    }
                    if sections.contains(.cost) {
                        let cost = CostEngine.compute(wall)
                        text("Cost estimate", size: 12, color: blue, bold: true)
                        for l in cost.lines { row(l.label, Fmt.money(l.amount, currency: currency)) }
                        row("Reserve (\(Int(cost.reservePercent))%)", Fmt.money(cost.reserve, currency: currency))
                        row("TOTAL", Fmt.money(cost.total, currency: currency))
                    }
                    if sections.contains(.defects) && !wall.defects.isEmpty {
                        text("Defects", size: 12, color: blue, bold: true)
                        for d in wall.defects { row(d.type.label, "Sev \(d.severity) · \(d.fixAction)") }
                    }
                    rule()
                    checkPage()
                }

                if !notes.isEmpty {
                    text("Notes", size: 13, color: title, bold: true)
                    text(notes, size: 11, color: body)
                }
            }
            return url
        } catch {
            return nil
        }
    }
}

/// UIActivityViewController bridge for sharing/exporting locally.
struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

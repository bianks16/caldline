import SwiftUI

struct BoardCoverageView: View {
    @Binding var wall: Wall
    @State private var showToast = false
    @State private var toastText = "Boards calculated"

    var body: some View {
        let r = BoardCoverageEngine.compute(wall)
        return ZStack {
            CL.bg.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 16) {
                    ScreenTitle(title: "Board Coverage & Count", subtitle: "Count boards by cover width and overlap.")

                    // headline result
                    CladCard {
                        VStack(spacing: 6) {
                            Text("\(r.boardsToBuy)")
                                .font(.system(size: 54, weight: .heavy)).foregroundColor(CL.wood)
                            Text("BOARDS @ \(Fmt.len1(r.stockLengthM))m TO BUY")
                                .font(.system(size: 12, weight: .bold)).foregroundColor(CL.muted)
                            Text("\(r.orientation.label) · \(r.profile.label)")
                                .font(.system(size: 13)).foregroundColor(CL.body)
                        }
                        .frame(maxWidth: .infinity)
                    }

                    CladCard {
                        VStack(alignment: .leading, spacing: 14) {
                            StepRow(label: "Board width", value: $wall.system.boardWidth, step: 5, range: 60...400, suffix: " mm")
                            if wall.system.profile == .lap {
                                StepRow(label: "Overlap", value: $wall.system.overlap, step: 1, range: 0...80, suffix: " mm")
                            } else if wall.system.profile == .openGap {
                                StepRow(label: "Open gap", value: $wall.system.gap, step: 1, range: 0...40, suffix: " mm")
                            }
                            StepRow(label: "Stock length", value: $wall.system.stockLength, step: 0.1, range: 1...6, suffix: " m")
                            StepRow(label: "Waste", value: $wall.wastePercent, step: 1, range: 0...30, suffix: " %")
                            HStack {
                                Text("Cover width").font(.system(size: 14, weight: .medium)).foregroundColor(CL.body)
                                Spacer()
                                Text("\(Int(r.coverWidthMM)) mm").font(.system(size: 15, weight: .bold)).foregroundColor(CL.primary)
                            }
                        }
                    }

                    CladCard {
                        VStack(spacing: 10) {
                            HStack(spacing: 10) {
                                ResultStat(value: "\(r.courses)", label: r.courseLabel, color: CL.primary)
                                ResultStat(value: "\(Fmt.len1(r.runLengthM))", label: "Run length m", color: CL.wood)
                                ResultStat(value: "\(Int(r.coverWidthMM))", label: "Cover mm", color: CL.action)
                            }
                            Divider().background(CL.divider)
                            InfoRow(label: "Lineal (gross)", value: "\(Fmt.len1(r.linealMetersGross)) m")
                            InfoRow(label: "Lineal (after openings)", value: "\(Fmt.len1(r.linealMetersNet)) m")
                            InfoRow(label: "Lineal (incl. \(Int(r.wastePercent))% waste)", value: "\(Fmt.len1(r.linealMetersWithWaste)) m", color: CL.ok)
                        }
                    }

                    ActionButton(title: "Calculate Boards", icon: "function") { flash("Boards calculated") }
                    ActionTriple(
                        keepTitle: "Keep Count", keep: { flash("Count kept") },
                        clearTitle: "Clear Fields", clear: { wall.wastePercent = 10; wall.system.overlap = wall.claddingType.defaultOverlap },
                        openTitle: "Open Fixings",
                        destination: { FixingsView(wall: $wall) })
                }
                .padding(.horizontal, 16).padding(.vertical, 12)
            }
        }
        .navigationBarTitle("Board Count", displayMode: .inline)
        .toast($showToast, text: toastText)
    }

    private func flash(_ t: String) { toastText = t; withAnimation { showToast = true } }
}

import SwiftUI

struct MembraneBattensView: View {
    @Binding var wall: Wall
    @State private var showToast = false
    @State private var toastText = "Build-up set"

    var body: some View {
        let bu = BuildUpEngine.compute(wall)
        return ZStack {
            CL.bg.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 16) {
                    ScreenTitle(title: "Membrane & Battens", subtitle: "Build the membrane, battens and cavity.")

                    CladCard {
                        VStack(alignment: .leading, spacing: 8) {
                            BuildUpDiagramView(hasMembrane: wall.buildUp.membrane != .none,
                                               hasCounterBatten: wall.buildUp.counterBatten,
                                               cavityDepth: wall.buildUp.cavityDepth)
                                .frame(height: 140)
                            HStack(spacing: 8) {
                                legend(CL.inactive.opacity(0.5), "Wall")
                                legend(CL.primaryHi, "Membrane")
                                legend(CL.batten, "Batten")
                                legend(CL.ventGap, "Cavity")
                                legend(CL.wood, "Board")
                            }
                        }
                    }

                    CladCard {
                        VStack(alignment: .leading, spacing: 14) {
                            Text("MEMBRANE").font(.system(size: 11, weight: .bold)).foregroundColor(CL.muted)
                            HStack(spacing: 8) {
                                ForEach(MembraneType.allCases) { m in
                                    CladChip(title: m.label, selected: wall.buildUp.membrane == m, tint: CL.primary) {
                                        wall.buildUp.membrane = m
                                    }
                                }
                            }
                            StepRow(label: "Batten spacing", value: $wall.buildUp.battenSpacing, step: 50, range: 200...900, suffix: " mm")
                            StepRow(label: "Batten width", value: $wall.buildUp.battenWidth, step: 5, range: 25...100, suffix: " mm")
                            Toggle("Counter-batten (forms vent cavity)", isOn: $wall.buildUp.counterBatten)
                                .toggleStyle(SwitchToggleStyle(tint: CL.primary))
                                .font(.system(size: 14, weight: .medium)).foregroundColor(CL.body)
                            StepRow(label: "Cavity depth", value: $wall.buildUp.cavityDepth, step: 1, range: 5...60, suffix: " mm")
                        }
                    }

                    // verdict
                    CladCard {
                        VStack(alignment: .leading, spacing: 10) {
                            HStack(spacing: 8) {
                                Image(systemName: bu.verdict.icon).foregroundColor(bu.verdict.color)
                                Text("Cavity: \(bu.verdict.label)").font(.system(size: 16, weight: .bold)).foregroundColor(CL.title)
                            }
                            Text(bu.message).font(.system(size: 13)).foregroundColor(CL.muted)
                            HStack(spacing: 10) {
                                ResultStat(value: "\(Fmt.area(bu.membraneArea))", label: "Membrane m²", color: CL.primary)
                                ResultStat(value: "\(bu.battenLines)", label: "Batten lines", color: CL.batten)
                                ResultStat(value: "\(Fmt.len1(bu.totalBattenLinealM))", label: "Batten m", color: CL.wood)
                            }
                        }
                    }

                    ActionButton(title: "Set Build-up", icon: "checkmark") {
                        if wall.status == .draft { wall.status = .inProgress }
                        flash("Build-up set")
                    }
                    ActionTriple(
                        keepTitle: "Keep Build-up", keep: { flash("Kept") },
                        clearTitle: "Clear Fields", clear: { wall.buildUp = BuildUp() },
                        openTitle: "Open Board Coverage",
                        destination: { BoardCoverageView(wall: $wall) })
                }
                .padding(.horizontal, 16).padding(.vertical, 12)
            }
        }
        .navigationBarTitle("Membrane & Battens", displayMode: .inline)
        .toast($showToast, text: toastText)
    }

    private func legend(_ c: Color, _ t: String) -> some View {
        HStack(spacing: 4) {
            RoundedRectangle(cornerRadius: 3).fill(c).frame(width: 12, height: 12)
            Text(t).font(.system(size: 10, weight: .medium)).foregroundColor(CL.muted)
        }
    }
    private func flash(_ t: String) { toastText = t; withAnimation { showToast = true } }
}

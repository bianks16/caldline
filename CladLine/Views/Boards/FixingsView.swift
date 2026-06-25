import SwiftUI

struct FixingsView: View {
    @Binding var wall: Wall
    @State private var showToast = false
    @State private var toastText = "Fixings calculated"

    var body: some View {
        let r = FixingEngine.compute(wall)
        return ZStack {
            CL.bg.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 16) {
                    ScreenTitle(title: "Fixings", subtitle: "Count fixings per board and batten.")

                    CladCard {
                        VStack(spacing: 6) {
                            Text("\(r.totalFixings)")
                                .font(.system(size: 54, weight: .heavy)).foregroundColor(CL.trim)
                            Text("TOTAL FIXINGS").font(.system(size: 12, weight: .bold)).foregroundColor(CL.muted)
                            Text(r.type.label).font(.system(size: 13)).foregroundColor(CL.body)
                        }
                        .frame(maxWidth: .infinity)
                    }

                    CladCard {
                        VStack(alignment: .leading, spacing: 14) {
                            Text("FIXING TYPE").font(.system(size: 11, weight: .bold)).foregroundColor(CL.muted)
                            HStack(spacing: 8) {
                                ForEach(FixingType.allCases) { t in
                                    CladChip(title: t.label, icon: t.icon, selected: wall.fixings.type == t, tint: CL.action) {
                                        wall.fixings.type = t
                                    }
                                }
                            }
                            StepRow(label: "Per board × batten", value: Binding(
                                get: { Double(wall.fixings.perIntersection) },
                                set: { wall.fixings.perIntersection = Int($0) }), step: 1, range: 1...4)
                            StepRow(label: "Fixing spacing", value: $wall.fixings.spacing, step: 25, range: 100...800, suffix: " mm")
                        }
                    }

                    CladCard {
                        VStack(spacing: 10) {
                            HStack(spacing: 10) {
                                ResultStat(value: "\(r.boards)", label: "Boards", color: CL.wood)
                                ResultStat(value: "\(r.battenLines)", label: "Batten lines", color: CL.batten)
                                ResultStat(value: "\(r.perBoard)", label: "Per board", color: CL.action)
                            }
                            Text(r.spacingNote).font(.system(size: 12)).foregroundColor(CL.muted)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }

                    ActionButton(title: "Calculate Fixings", icon: "function") { flash("Fixings calculated") }
                    ActionTriple(
                        keepTitle: "Keep Calc", keep: { flash("Saved") },
                        clearTitle: "Clear Fields", clear: { wall.fixings = FixingSpec() },
                        openTitle: "Open Cavity & Vent",
                        destination: { CavityVentilationView(wall: $wall) })
                }
                .padding(.horizontal, 16).padding(.vertical, 12)
            }
        }
        .navigationBarTitle("Fixings", displayMode: .inline)
        .toast($showToast, text: toastText)
    }

    private func flash(_ t: String) { toastText = t; withAnimation { showToast = true } }
}

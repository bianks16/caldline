import SwiftUI

struct CladdingSystemView: View {
    @Binding var wall: Wall
    @State private var showToast = false
    @State private var toastText = "System applied"

    var body: some View {
        ZStack {
            CL.bg.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 16) {
                    ScreenTitle(title: "Cladding System", subtitle: "Set board orientation and profile.")

                    CladCard { FacadeLayoutView(wall: wall).frame(height: 130) }

                    CladCard {
                        VStack(alignment: .leading, spacing: 14) {
                            Text("CLADDING TYPE").font(.system(size: 11, weight: .bold)).foregroundColor(CL.muted)
                            HStack(spacing: 8) {
                                ForEach(CladdingType.allCases) { t in
                                    CladChip(title: t.label, icon: t.icon, selected: wall.claddingType == t, tint: CL.wood) {
                                        wall.claddingType = t
                                    }
                                }
                            }
                            Text("ORIENTATION").font(.system(size: 11, weight: .bold)).foregroundColor(CL.muted)
                            HStack(spacing: 8) {
                                ForEach(Orientation.allCases) { o in
                                    CladChip(title: o.label, icon: o.icon, selected: wall.system.orientation == o) {
                                        wall.system.orientation = o
                                    }
                                }
                            }
                            Text("BOARD PROFILE").font(.system(size: 11, weight: .bold)).foregroundColor(CL.muted)
                            HStack(spacing: 8) {
                                ForEach(BoardProfile.allCases) { p in
                                    CladChip(title: p.shortLabel, icon: p.icon, selected: wall.system.profile == p, tint: CL.action) {
                                        wall.system.profile = p
                                    }
                                }
                            }
                        }
                    }

                    CladCard {
                        VStack(alignment: .leading, spacing: 14) {
                            StepRow(label: "Board width", value: $wall.system.boardWidth, step: 5, range: 60...400, suffix: " mm")
                            if wall.system.profile == .lap {
                                StepRow(label: "Overlap", value: $wall.system.overlap, step: 1, range: 0...80, suffix: " mm")
                            } else if wall.system.profile == .openGap {
                                StepRow(label: "Open gap", value: $wall.system.gap, step: 1, range: 0...40, suffix: " mm")
                            }
                            StepRow(label: "Board thickness", value: $wall.system.boardThickness, step: 1, range: 8...45, suffix: " mm")
                            StepRow(label: "Stock length", value: $wall.system.stockLength, step: 0.1, range: 1...6, suffix: " m")
                        }
                    }

                    CladCard {
                        HStack(spacing: 10) {
                            ResultStat(value: "\(Int(wall.system.coverWidth))", label: "Cover Width mm", color: CL.primary, icon: "arrow.left.and.right")
                            ResultStat(value: wall.system.profile.shortLabel, label: "Profile", color: CL.action, icon: "square.stack")
                            ResultStat(value: wall.system.orientation == .horizontal ? "Horiz" : "Vert", label: "Run", color: CL.wood, icon: "arrow.up.and.down")
                        }
                    }

                    ActionButton(title: "Apply System", icon: "checkmark") {
                        if wall.status == .draft { wall.status = .inProgress }
                        flash("System applied")
                    }
                    ActionTriple(
                        keepTitle: "Keep System", keep: { flash("Kept") },
                        clearTitle: "Clear Fields", clear: { wall.system = WallSystem() },
                        openTitle: "Open Membrane & Battens",
                        destination: { MembraneBattensView(wall: $wall) })
                }
                .padding(.horizontal, 16).padding(.vertical, 12)
            }
        }
        .navigationBarTitle("Cladding System", displayMode: .inline)
        .toast($showToast, text: toastText)
    }

    private func flash(_ t: String) { toastText = t; withAnimation { showToast = true } }
}

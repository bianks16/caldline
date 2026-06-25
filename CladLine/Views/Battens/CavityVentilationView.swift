import SwiftUI

struct CavityVentilationView: View {
    @Binding var wall: Wall
    @State private var showToast = false
    @State private var toastText = "Ventilation set"

    var body: some View {
        let v = VentilationEngine.compute(wall)
        return ZStack {
            CL.bg.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 16) {
                    ScreenTitle(title: "Cavity & Ventilation", subtitle: "Keep the cavity vented top and bottom.")

                    // score gauge
                    CladCard {
                        HStack(spacing: 16) {
                            ZStack {
                                Circle().stroke(CL.border, lineWidth: 9).frame(width: 84, height: 84)
                                Circle().trim(from: 0, to: CGFloat(v.score) / 100)
                                    .stroke(v.verdict.color, style: StrokeStyle(lineWidth: 9, lineCap: .round))
                                    .rotationEffect(.degrees(-90)).frame(width: 84, height: 84)
                                VStack(spacing: 0) {
                                    Text("\(v.score)").font(.system(size: 22, weight: .heavy)).foregroundColor(CL.title)
                                    Text("/100").font(.system(size: 10)).foregroundColor(CL.muted)
                                }
                            }
                            VStack(alignment: .leading, spacing: 5) {
                                HStack(spacing: 6) {
                                    Image(systemName: v.verdict.icon).foregroundColor(v.verdict.color)
                                    Text(v.verdict.label).font(.system(size: 18, weight: .bold)).foregroundColor(CL.title)
                                }
                                Text("Air enters low, rises through the cavity and exits at the top — drying the back of the boards.")
                                    .font(.system(size: 12)).foregroundColor(CL.muted)
                            }
                        }
                    }

                    CladCard {
                        VStack(alignment: .leading, spacing: 14) {
                            StepRow(label: "Vent gap", value: $wall.ventilation.ventGap, step: 1, range: 5...60, suffix: " mm")
                            Toggle("Bottom opening (air inlet)", isOn: $wall.ventilation.bottomOpening)
                                .toggleStyle(SwitchToggleStyle(tint: CL.primary))
                            Toggle("Top opening (air outlet)", isOn: $wall.ventilation.topOpening)
                                .toggleStyle(SwitchToggleStyle(tint: CL.primary))
                            Toggle("Insect mesh", isOn: $wall.ventilation.insectMesh)
                                .toggleStyle(SwitchToggleStyle(tint: CL.primary))
                            Toggle("Drainage at base", isOn: $wall.ventilation.drainage)
                                .toggleStyle(SwitchToggleStyle(tint: CL.primary))
                        }
                        .font(.system(size: 14, weight: .medium)).foregroundColor(CL.body)
                    }

                    CladCard {
                        VStack(alignment: .leading, spacing: 8) {
                            SectionHeader(title: "Actions", icon: "checklist")
                            ForEach(Array(v.actions.enumerated()), id: \.offset) { _, a in
                                HStack(alignment: .top, spacing: 8) {
                                    Image(systemName: "arrow.right.circle.fill").foregroundColor(CL.action).font(.system(size: 14))
                                    Text(a).font(.system(size: 13)).foregroundColor(CL.body)
                                }
                            }
                        }
                    }

                    ActionButton(title: "Set Ventilation", icon: "wind") { flash("Ventilation set") }
                    ActionTriple(
                        keepTitle: "Keep Ventilation", keep: { flash("Kept") },
                        clearTitle: "Clear Fields", clear: { wall.ventilation = Ventilation() },
                        openTitle: "Open Corners & Trims",
                        destination: { CornersTrimsView(wall: $wall) })
                }
                .padding(.horizontal, 16).padding(.vertical, 12)
            }
        }
        .navigationBarTitle("Cavity & Vent", displayMode: .inline)
        .toast($showToast, text: toastText)
    }

    private func flash(_ t: String) { toastText = t; withAnimation { showToast = true } }
}

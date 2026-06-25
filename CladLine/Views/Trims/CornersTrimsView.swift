import SwiftUI

struct CornersTrimsView: View {
    @Binding var wall: Wall
    @State private var showToast = false
    @State private var toastText = "Trims set"

    var body: some View {
        let r = TrimEngine.compute(wall)
        return ZStack {
            CL.bg.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 16) {
                    ScreenTitle(title: "Corners & Trims", subtitle: "Add corner and window trims.")

                    CladCard {
                        VStack(alignment: .leading, spacing: 14) {
                            StepRow(label: "External corners", value: Binding(
                                get: { Double(wall.trims.externalCorners) },
                                set: { wall.trims.externalCorners = Int($0) }), step: 1, range: 0...12)
                            StepRow(label: "Internal corners", value: Binding(
                                get: { Double(wall.trims.internalCorners) },
                                set: { wall.trims.internalCorners = Int($0) }), step: 1, range: 0...12)
                            StepRow(label: "Window reveals", value: Binding(
                                get: { Double(wall.trims.windowReveals) },
                                set: { wall.trims.windowReveals = Int($0) }), step: 1, range: 0...12)
                            Toggle("Start / finish profiles", isOn: $wall.trims.startFinish)
                                .toggleStyle(SwitchToggleStyle(tint: CL.primary))
                                .font(.system(size: 14, weight: .medium)).foregroundColor(CL.body)
                        }
                    }

                    CladCard {
                        VStack(spacing: 10) {
                            HStack(spacing: 10) {
                                ResultStat(value: "\(Fmt.len1(r.cornerM))", label: "Corner m", color: CL.trim)
                                ResultStat(value: "\(Fmt.len1(r.revealM))", label: "Reveal m", color: CL.primary)
                                ResultStat(value: "\(Fmt.len1(r.startFinishM))", label: "Start/Fin m", color: CL.secondary)
                            }
                            Divider().background(CL.divider)
                            InfoRow(label: "Total trim length", value: "\(Fmt.len1(r.totalTrimM)) m", color: CL.ok)
                            Text("Corners run full height; reveals wrap each opening; start/finish run the wall width top and bottom.")
                                .font(.system(size: 12)).foregroundColor(CL.muted)
                        }
                    }

                    ActionButton(title: "Set Trims", icon: "checkmark") { flash("Trims set") }
                    ActionTriple(
                        keepTitle: "Keep Trims", keep: { flash("Kept") },
                        clearTitle: "Clear Fields", clear: { wall.trims = TrimSpec() },
                        openTitle: "Open Start Course",
                        destination: { StartCourseView(wall: $wall) })
                }
                .padding(.horizontal, 16).padding(.vertical, 12)
            }
        }
        .navigationBarTitle("Corners & Trims", displayMode: .inline)
        .toast($showToast, text: toastText)
    }

    private func flash(_ t: String) { toastText = t; withAnimation { showToast = true } }
}

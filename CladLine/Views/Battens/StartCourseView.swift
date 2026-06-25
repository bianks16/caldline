import SwiftUI

struct StartCourseView: View {
    @Binding var wall: Wall
    @State private var showToast = false
    @State private var toastText = "Start set"

    var body: some View {
        let r = StartCourseEngine.compute(wall)
        return ZStack {
            CL.bg.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 16) {
                    ScreenTitle(title: "Start & Level Course", subtitle: "Set the first course dead level.")

                    // level illustration
                    CladCard {
                        ZStack {
                            RoundedRectangle(cornerRadius: 12).fill(CL.bgAlt).frame(height: 90)
                            // datum line
                            Rectangle().fill(CL.secondary).frame(height: 3)
                            // start board
                            RoundedRectangle(cornerRadius: 3).fill(CL.wood)
                                .frame(height: 22).offset(y: -14)
                                .padding(.horizontal, 20)
                            // bubble level
                            Capsule().fill(CL.primary.opacity(0.2)).frame(width: 70, height: 18).offset(y: 22)
                            Circle().fill(CL.ok).frame(width: 12, height: 12).offset(y: 22)
                        }
                    }

                    CladCard {
                        VStack(alignment: .leading, spacing: 14) {
                            StepRow(label: "Datum height", value: $wall.startCourse.datumHeight, step: 10, range: 0...600, suffix: " mm")
                            StepRow(label: "Level tolerance", value: $wall.startCourse.levelTolerance, step: 1, range: 0...20, suffix: " mm")
                            Toggle("Start trim", isOn: $wall.startCourse.startTrim)
                                .toggleStyle(SwitchToggleStyle(tint: CL.primary))
                            Toggle("Packers behind start", isOn: $wall.startCourse.packers)
                                .toggleStyle(SwitchToggleStyle(tint: CL.primary))
                        }
                        .font(.system(size: 14, weight: .medium)).foregroundColor(CL.body)
                    }

                    CladCard {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack(spacing: 8) {
                                Image(systemName: r.verdict.icon).foregroundColor(r.verdict.color)
                                Text(r.verdict.label).font(.system(size: 16, weight: .bold)).foregroundColor(CL.title)
                            }
                            Text(r.message).font(.system(size: 13)).foregroundColor(CL.body)
                            Text(r.packerNote).font(.system(size: 12)).foregroundColor(CL.muted)
                        }
                    }

                    ActionButton(title: "Set Start", icon: "level.fill") { flash("Start course set") }
                    ActionTriple(
                        keepTitle: "Keep Start", keep: { flash("Kept") },
                        clearTitle: "Clear Fields", clear: { wall.startCourse = StartCourse() },
                        openTitle: "Open Openings & Reveals",
                        destination: { OpeningsRevealsView(wall: $wall) })
                }
                .padding(.horizontal, 16).padding(.vertical, 12)
            }
        }
        .navigationBarTitle("Start Course", displayMode: .inline)
        .toast($showToast, text: toastText)
    }

    private func flash(_ t: String) { toastText = t; withAnimation { showToast = true } }
}

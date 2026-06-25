import SwiftUI

struct InstallSequenceView: View {
    @Binding var wall: Wall
    @State private var showToast = false
    @State private var toastText = "Sequence saved"

    var body: some View {
        ZStack {
            CL.bg.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 16) {
                    ScreenTitle(title: "Install Sequence", subtitle: "Install in order, membrane first.")

                    // progress ribbon
                    CladCard {
                        VStack(alignment: .leading, spacing: 10) {
                            let done = wall.installSteps.filter { $0.done }.count
                            let total = max(1, wall.installSteps.count)
                            HStack {
                                Text("Progress").font(.system(size: 14, weight: .semibold)).foregroundColor(CL.body)
                                Spacer()
                                Text("\(done)/\(wall.installSteps.count)").font(.system(size: 14, weight: .bold)).foregroundColor(CL.primary)
                            }
                            GeometryReader { geo in
                                ZStack(alignment: .leading) {
                                    Capsule().fill(CL.border).frame(height: 10)
                                    Capsule().fill(CL.ok)
                                        .frame(width: geo.size.width * CGFloat(done) / CGFloat(total), height: 10)
                                }
                            }.frame(height: 10)
                        }
                    }

                    if wall.installSteps.isEmpty {
                        PrimaryButton(title: "Load Standard Sequence", icon: "list.number") {
                            wall.installSteps = Wall.defaultInstallSteps()
                        }
                    }

                    ForEach($wall.installSteps) { $step in
                        Button(action: { step.done.toggle() }) {
                            HStack(spacing: 12) {
                                ZStack {
                                    Circle().fill(step.done ? CL.ok : CL.bgAlt).frame(width: 34, height: 34)
                                    Image(systemName: step.done ? "checkmark" : "circle")
                                        .font(.system(size: 15, weight: .bold))
                                        .foregroundColor(step.done ? .white : CL.inactive)
                                }
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(step.title).font(.system(size: 16, weight: .bold)).foregroundColor(CL.title)
                                    Text(step.detail).font(.system(size: 12)).foregroundColor(CL.muted)
                                }
                                Spacer()
                            }
                            .padding(13)
                            .background(RoundedRectangle(cornerRadius: 14).fill(CL.card))
                            .overlay(RoundedRectangle(cornerRadius: 14).stroke(step.done ? CL.ok.opacity(0.5) : CL.border, lineWidth: 1))
                        }
                        .buttonStyle(PressableStyle(scale: 0.98))
                    }

                    ActionButton(title: "Set Sequence", icon: "checkmark") {
                        let allDone = !wall.installSteps.isEmpty && wall.installSteps.allSatisfy { $0.done }
                        if allDone { wall.status = .approved }
                        flash("Sequence saved")
                    }
                    ActionTriple(
                        keepTitle: "Keep Sequence", keep: { flash("Kept") },
                        clearTitle: "Reset Steps", clear: { for i in wall.installSteps.indices { wall.installSteps[i].done = false } },
                        openTitle: "Open Defect Note",
                        destination: { DefectNoteView(wall: $wall) })
                }
                .padding(.horizontal, 16).padding(.vertical, 12)
            }
        }
        .navigationBarTitle("Install Sequence", displayMode: .inline)
        .toast($showToast, text: toastText)
        .onAppear { if wall.installSteps.isEmpty { wall.installSteps = Wall.defaultInstallSteps() } }
    }

    private func flash(_ t: String) { toastText = t; withAnimation { showToast = true } }
}

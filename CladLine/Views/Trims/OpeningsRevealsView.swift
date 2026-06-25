import SwiftUI

struct OpeningsRevealsView: View {
    @Binding var wall: Wall
    @State private var showToast = false
    @State private var toastText = "Openings set"

    var body: some View {
        let r = OpeningEngine.compute(wall)
        return ZStack {
            CL.bg.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 16) {
                    ScreenTitle(title: "Openings & Reveals", subtitle: "Clad around openings with flashings.")

                    CladCard {
                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                SectionHeader(title: "Openings", subtitle: "Flashings & drips", icon: "rectangle.dashed")
                                Spacer()
                                Button(action: { wall.openings.append(Opening()) }) {
                                    Image(systemName: "plus.circle.fill").font(.system(size: 26)).foregroundColor(CL.action)
                                }.buttonStyle(PressableStyle())
                            }
                            if wall.openings.isEmpty {
                                Text("No openings to clad around.").font(.system(size: 13)).foregroundColor(CL.muted)
                            } else {
                                ForEach($wall.openings) { $op in
                                    VStack(spacing: 8) {
                                        HStack {
                                            TextField("Name", text: $op.name)
                                                .font(.system(size: 14, weight: .semibold)).foregroundColor(CL.title)
                                            Spacer()
                                            Text("\(Fmt.len1(op.width))×\(Fmt.len1(op.height))m")
                                                .font(.system(size: 12)).foregroundColor(CL.muted)
                                            Button(action: { wall.openings.removeAll { $0.id == op.id } }) {
                                                Image(systemName: "trash").foregroundColor(CL.defect)
                                            }
                                        }
                                        HStack(spacing: 8) {
                                            miniToggle("Flashing", isOn: $op.hasFlashing)
                                            miniToggle("Drip", isOn: $op.hasDrip)
                                        }
                                    }
                                    .padding(10)
                                    .background(RoundedRectangle(cornerRadius: 10).fill(CL.bgAlt))
                                }
                            }
                        }
                    }

                    CladCard {
                        VStack(spacing: 10) {
                            HStack(spacing: 10) {
                                ResultStat(value: "\(r.revealBoards)", label: "Reveal boards", color: CL.wood)
                                ResultStat(value: "\(Fmt.len1(r.totalRevealM))", label: "Reveal m", color: CL.primary)
                                ResultStat(value: "\(Fmt.len1(r.flashingM))", label: "Flashing m", color: CL.action)
                            }
                            Text("Head flashings and drips throw water clear of the boards, so it can't track back behind the cladding.")
                                .font(.system(size: 12)).foregroundColor(CL.muted)
                        }
                    }

                    ActionButton(title: "Set Openings", icon: "checkmark") { flash("Openings set") }
                    ActionTriple(
                        keepTitle: "Keep Openings", keep: { flash("Kept") },
                        clearTitle: "Clear Flashings", clear: {
                            for i in wall.openings.indices { wall.openings[i].hasFlashing = false; wall.openings[i].hasDrip = false }
                        },
                        openTitle: "Open Material List",
                        destination: { MaterialListView(wall: $wall) })
                }
                .padding(.horizontal, 16).padding(.vertical, 12)
            }
        }
        .navigationBarTitle("Openings & Reveals", displayMode: .inline)
        .toast($showToast, text: toastText)
    }

    private func miniToggle(_ label: String, isOn: Binding<Bool>) -> some View {
        Button(action: { isOn.wrappedValue.toggle() }) {
            HStack(spacing: 6) {
                Image(systemName: isOn.wrappedValue ? "checkmark.square.fill" : "square")
                    .foregroundColor(isOn.wrappedValue ? CL.ok : CL.inactive)
                Text(label).font(.system(size: 13, weight: .medium)).foregroundColor(CL.body)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
            .background(RoundedRectangle(cornerRadius: 8).fill(CL.card))
        }
        .buttonStyle(PressableStyle(scale: 0.96))
    }
    private func flash(_ t: String) { toastText = t; withAnimation { showToast = true } }
}

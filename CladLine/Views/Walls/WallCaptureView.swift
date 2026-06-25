import SwiftUI

struct WallCaptureView: View {
    @EnvironmentObject var store: AppStore
    @Binding var wall: Wall
    @State private var showToast = false
    @State private var toastText = "Saved"

    var body: some View {
        ZStack {
            CL.bg.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 16) {
                    ScreenTitle(title: "Wall Capture", subtitle: "Enter the cladding area and openings.")

                    FacadeLayoutView(wall: wall).frame(height: 120)
                        .padding(.bottom, 2)

                    CladCard {
                        VStack(spacing: 12) {
                            CladField(label: "Project", placeholder: "My Facade", text: $wall.projectName)
                            CladField(label: "Wall / Title", placeholder: "South Wall", text: $wall.title)
                            HStack(spacing: 12) {
                                DecimalField(label: "Width", value: $wall.width, suffix: "m")
                                DecimalField(label: "Height", value: $wall.height, suffix: "m")
                            }
                            DecimalField(label: "Site Tolerance", value: $wall.tolerance, suffix: "mm")
                        }
                    }

                    openingsCard

                    resultCard

                    ActionButton(title: "Lock Wall", icon: "lock.fill") {
                        if wall.status == .draft { wall.status = .inProgress }
                        flash("Wall locked")
                    }

                    ActionTriple(
                        keepTitle: "Keep Measure", keep: { flash("Measure kept") },
                        clearTitle: "Clear Fields", clear: {
                            wall.width = 0; wall.height = 0; wall.openings = []; wall.tolerance = 5
                        },
                        openTitle: "Open Cladding System",
                        destination: { CladdingSystemView(wall: $wall) })
                }
                .padding(.horizontal, 16).padding(.vertical, 12)
            }
        }
        .navigationBarTitle("Wall Capture", displayMode: .inline)
        .toast($showToast, text: toastText)
    }

    private var openingsCard: some View {
        CladCard {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    SectionHeader(title: "Openings", subtitle: "Cut out of the clad area", icon: "rectangle.dashed")
                    Spacer()
                    Button(action: {
                        wall.openings.append(Opening())
                    }) {
                        Image(systemName: "plus.circle.fill").font(.system(size: 26)).foregroundColor(CL.action)
                    }.buttonStyle(PressableStyle())
                }
                if wall.openings.isEmpty {
                    Text("No openings — solid wall.").font(.system(size: 13)).foregroundColor(CL.muted)
                } else {
                    ForEach($wall.openings) { $op in
                        VStack(spacing: 8) {
                            HStack {
                                TextField("Name", text: $op.name)
                                    .font(.system(size: 14, weight: .semibold)).foregroundColor(CL.title)
                                Spacer()
                                Button(action: { wall.openings.removeAll { $0.id == op.id } }) {
                                    Image(systemName: "trash").foregroundColor(CL.defect)
                                }
                            }
                            HStack(spacing: 10) {
                                DecimalField(label: "W", value: $op.width, suffix: "m")
                                DecimalField(label: "H", value: $op.height, suffix: "m")
                            }
                        }
                        .padding(10)
                        .background(RoundedRectangle(cornerRadius: 10).fill(CL.bgAlt))
                    }
                }
            }
        }
    }

    private var resultCard: some View {
        CladCard {
            VStack(spacing: 10) {
                HStack(spacing: 10) {
                    ResultStat(value: "\(Fmt.area(wall.grossArea))", label: "Gross m²", color: CL.primary, icon: "square")
                    ResultStat(value: "\(Fmt.area(wall.openingsArea))", label: "Openings m²", color: CL.warn, icon: "rectangle.dashed")
                    ResultStat(value: "\(Fmt.area(wall.netArea))", label: "Net Clad m²", color: CL.ok, icon: "checkmark.square")
                }
                Text("Net area is the basis for boards, battens and fixings.")
                    .font(.system(size: 12)).foregroundColor(CL.muted)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }

    private func flash(_ t: String) { toastText = t; withAnimation { showToast = true } }
}

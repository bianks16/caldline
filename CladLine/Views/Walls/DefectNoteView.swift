import SwiftUI

struct DefectNoteView: View {
    @EnvironmentObject var store: AppStore
    @Binding var wall: Wall

    @State private var type: IssueType = .cupping
    @State private var severity = 2
    @State private var fixAction = ""
    @State private var note = ""
    @State private var photo: Data? = nil
    @State private var showPhoto = false
    @State private var showCamera = false
    @State private var showToast = false
    @State private var toastText = "Issue logged"

    var body: some View {
        ZStack {
            CL.bg.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 16) {
                    ScreenTitle(title: "Defect & Movement", subtitle: "Log cupping, gaps and fixing pops.")

                    CladCard {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("ISSUE TYPE").font(.system(size: 11, weight: .bold)).foregroundColor(CL.muted)
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 8) {
                                    ForEach(IssueType.allCases) { t in
                                        CladChip(title: t.label, icon: t.icon, selected: type == t, tint: CL.defect) { type = t }
                                    }
                                }
                            }
                            VStack(alignment: .leading, spacing: 6) {
                                HStack {
                                    Text("SEVERITY").font(.system(size: 11, weight: .bold)).foregroundColor(CL.muted)
                                    Spacer()
                                    Text("\(severity)/5").font(.system(size: 13, weight: .bold)).foregroundColor(sevColor)
                                }
                                Slider(value: Binding(get: { Double(severity) }, set: { severity = Int($0) }), in: 1...5, step: 1)
                                    .accentColor(sevColor)
                            }
                            CladField(label: "Fix Action", placeholder: "Re-fix board / seal end / monitor", text: $fixAction)
                            CladField(label: "Note", placeholder: "Details", text: $note)
                            HStack(spacing: 10) {
                                GhostButton(title: "Add Photo", icon: "photo") { showPhoto = true }
                                GhostButton(title: "Camera", icon: "camera") { showCamera = true }
                            }
                            if let data = photo, let ui = UIImage(data: data) {
                                Image(uiImage: ui).resizable().scaledToFill()
                                    .frame(height: 140).frame(maxWidth: .infinity).clipped()
                                    .clipShape(RoundedRectangle(cornerRadius: 10))
                            }
                        }
                    }

                    ActionButton(title: "Pin Issue", icon: "exclamationmark.triangle.fill") { pin() }

                    if !wall.defects.isEmpty {
                        CladCard {
                            VStack(alignment: .leading, spacing: 8) {
                                SectionHeader(title: "Logged Defects", subtitle: "\(wall.defects.count) item(s)", icon: "list.bullet.clipboard")
                                ForEach(wall.defects) { d in
                                    HStack(spacing: 10) {
                                        Image(systemName: d.type.icon).foregroundColor(sevC(d.severity))
                                        VStack(alignment: .leading, spacing: 1) {
                                            Text(d.type.label).font(.system(size: 14, weight: .semibold)).foregroundColor(CL.title)
                                            Text(d.fixAction.isEmpty ? Fmt.date(d.date) : d.fixAction)
                                                .font(.system(size: 12)).foregroundColor(CL.muted)
                                        }
                                        Spacer()
                                        StatusPill(text: "Sev \(d.severity)", color: sevC(d.severity))
                                        Button(action: { wall.defects.removeAll { $0.id == d.id } }) {
                                            Image(systemName: "trash").foregroundColor(CL.defect)
                                        }
                                    }
                                }
                            }
                        }
                    }

                    ActionTriple(
                        keepTitle: "Keep Note", keep: { flash("Saved") },
                        clearTitle: "Clear Fields", clear: { reset() },
                        openTitle: "Open Wall Detail",
                        destination: { WallDetailView(wall: $wall) })
                }
                .padding(.horizontal, 16).padding(.vertical, 12)
            }
        }
        .navigationBarTitle("Defect Note", displayMode: .inline)
        .sheet(isPresented: $showPhoto) { PhotoPicker { img in photo = img.compressed() } }
        .sheet(isPresented: $showCamera) { CameraPicker { img in photo = img.compressed() } }
        .toast($showToast, text: toastText)
    }

    private func pin() {
        let d = DefectNote(type: type, severity: severity, fixAction: fixAction, note: note, imageData: photo, date: Date())
        wall.defects.insert(d, at: 0)
        if severity >= 4 { wall.status = .attention }
        flash("Issue logged")
        reset()
    }
    private func reset() { type = .cupping; severity = 2; fixAction = ""; note = ""; photo = nil }

    private var sevColor: Color { sevC(severity) }
    private func sevC(_ s: Int) -> Color {
        switch s { case 1: return CL.ok; case 2,3: return CL.warn; default: return CL.defect }
    }
    private func flash(_ t: String) { toastText = t; withAnimation { showToast = true } }
}

import SwiftUI

struct WallPhotoMarkupView: View {
    @EnvironmentObject var store: AppStore
    @Binding var wall: Wall
    @State private var showPhoto = false
    @State private var showCamera = false
    @State private var caption = "Opening"
    @State private var severity = 2
    @State private var showToast = false
    @State private var toastText = "Pinned"

    var body: some View {
        ZStack {
            CL.bg.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 16) {
                    ScreenTitle(title: "Wall Photo Markup", subtitle: "Photo the substrate and mark openings.")

                    canvas

                    CladCard {
                        VStack(spacing: 12) {
                            HStack(spacing: 10) {
                                GhostButton(title: "Add Photo", icon: "photo") { showPhoto = true }
                                GhostButton(title: "Camera", icon: "camera") { showCamera = true }
                            }
                            CladField(label: "Caption", placeholder: "Opening / service / curvature", text: $caption)
                            VStack(alignment: .leading, spacing: 6) {
                                HStack {
                                    Text("SEVERITY").font(.system(size: 11, weight: .bold)).foregroundColor(CL.muted)
                                    Spacer()
                                    Text("\(severity)/5").font(.system(size: 13, weight: .bold)).foregroundColor(sevColor)
                                }
                                Slider(value: Binding(get: { Double(severity) }, set: { severity = Int($0) }), in: 1...5, step: 1)
                                    .accentColor(sevColor)
                            }
                            Text("Tap the image above to drop a markup pin.")
                                .font(.system(size: 12)).foregroundColor(CL.muted)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }

                    if !wall.markups.isEmpty {
                        CladCard {
                            VStack(alignment: .leading, spacing: 8) {
                                SectionHeader(title: "Pins", subtitle: "\(wall.markups.count) markup(s)", icon: "mappin")
                                ForEach(wall.markups) { m in
                                    HStack {
                                        Circle().fill(sevC(m.severity)).frame(width: 12, height: 12)
                                        Text(m.label).font(.system(size: 14, weight: .semibold)).foregroundColor(CL.title)
                                        Spacer()
                                        Text("Sev \(m.severity)").font(.system(size: 12)).foregroundColor(CL.muted)
                                        Button(action: { wall.markups.removeAll { $0.id == m.id } }) {
                                            Image(systemName: "trash").foregroundColor(CL.defect)
                                        }
                                    }
                                }
                            }
                        }
                    }

                    ActionButton(title: "Pin Markup", icon: "mappin.and.ellipse") {
                        flash("Markup saved (\(wall.markups.count) pins)")
                    }
                    ActionTriple(
                        keepTitle: "Keep Markup", keep: { flash("Markup kept") },
                        clearTitle: "Clear Fields", clear: { wall.markups = []; wall.markupPhoto = nil; caption = "Opening"; severity = 2 },
                        openTitle: "Open Cladding System",
                        destination: { CladdingSystemView(wall: $wall) })
                }
                .padding(.horizontal, 16).padding(.vertical, 12)
            }
        }
        .navigationBarTitle("Photo Markup", displayMode: .inline)
        .sheet(isPresented: $showPhoto) { PhotoPicker { img in wall.markupPhoto = img.compressed() } }
        .sheet(isPresented: $showCamera) { CameraPicker { img in wall.markupPhoto = img.compressed() } }
        .toast($showToast, text: toastText)
    }

    private var canvas: some View {
        GeometryReader { geo in
            ZStack {
                if let data = wall.markupPhoto, let ui = UIImage(data: data) {
                    Image(uiImage: ui).resizable().scaledToFill()
                        .frame(width: geo.size.width, height: geo.size.height)
                        .clipped()
                } else {
                    FacadeLayoutView(wall: wall)
                }
                // pins
                ForEach(wall.markups) { m in
                    Image(systemName: "mappin.circle.fill")
                        .font(.system(size: 26))
                        .foregroundColor(sevC(m.severity))
                        .background(Circle().fill(Color.white).frame(width: 18, height: 18))
                        .position(x: CGFloat(m.x) * geo.size.width, y: CGFloat(m.y) * geo.size.height)
                }
            }
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0).onEnded { v in
                    let nx = min(1, max(0, v.location.x / geo.size.width))
                    let ny = min(1, max(0, v.location.y / geo.size.height))
                    wall.markups.append(MarkupPin(x: Double(nx), y: Double(ny), label: caption, severity: severity))
                    flash("Pin added")
                }
            )
        }
        .frame(height: 230)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(CL.border, lineWidth: 1))
    }

    private var sevColor: Color { sevC(severity) }
    private func sevC(_ s: Int) -> Color {
        switch s { case 1: return CL.ok; case 2,3: return CL.warn; default: return CL.defect }
    }
    private func flash(_ t: String) { toastText = t; withAnimation { showToast = true } }
}

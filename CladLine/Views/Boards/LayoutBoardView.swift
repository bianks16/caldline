import SwiftUI

struct LayoutBoardView: View {
    @Binding var wall: Wall
    @State private var selectedKind: LayoutItemKind = .board
    @State private var snap = true
    @State private var showToast = false
    @State private var toastText = "Layout saved"

    var body: some View {
        ZStack {
            CL.bg.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 16) {
                    ScreenTitle(title: "Layout Board", subtitle: "See the whole cladding in one plan.")

                    canvas

                    CladCard {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("ITEM").font(.system(size: 11, weight: .bold)).foregroundColor(CL.muted)
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 8) {
                                    ForEach(LayoutItemKind.allCases) { k in
                                        CladChip(title: k.label, icon: k.icon, selected: selectedKind == k) { selectedKind = k }
                                    }
                                }
                            }
                            Toggle("Snap to grid", isOn: $snap)
                                .toggleStyle(SwitchToggleStyle(tint: CL.primary))
                                .font(.system(size: 14, weight: .medium)).foregroundColor(CL.body)
                            CladField(label: "Notes", placeholder: "Layout notes", text: $wall.notes)
                            Text("Tap the facade to place a \(selectedKind.label). Drag a pin to move it.")
                                .font(.system(size: 12)).foregroundColor(CL.muted)
                        }
                    }

                    ActionButton(title: "Place Items", icon: "hand.point.up.left") {
                        flash("\(wall.layoutItems.count) items placed")
                    }
                    ActionTriple(
                        keepTitle: "Keep Layout", keep: { flash("Layout kept") },
                        clearTitle: "Clear Fields", clear: { wall.layoutItems = [] },
                        openTitle: "Open Install Sequence",
                        destination: { InstallSequenceView(wall: $wall) })
                }
                .padding(.horizontal, 16).padding(.vertical, 12)
            }
        }
        .navigationBarTitle("Layout Board", displayMode: .inline)
        .toast($showToast, text: toastText)
    }

    private var canvas: some View {
        GeometryReader { geo in
            let w = geo.size.width, h = geo.size.height
            ZStack {
                FacadeLayoutView(wall: wall)
                ForEach($wall.layoutItems) { $item in
                    Image(systemName: item.kind.icon)
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.white)
                        .padding(8)
                        .background(Circle().fill(CL.primary).shadow(color: CL.shadow, radius: 3, y: 2))
                        .position(x: CGFloat(item.x) * w, y: CGFloat(item.y) * h)
                        .gesture(
                            DragGesture()
                                .onChanged { v in
                                    item.x = clampSnap(Double(v.location.x / w))
                                    item.y = clampSnap(Double(v.location.y / h))
                                }
                        )
                        .onLongPressGesture { wall.layoutItems.removeAll { $0.id == item.id } }
                }
            }
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0).onEnded { v in
                    let nx = clampSnap(Double(v.location.x / w))
                    let ny = clampSnap(Double(v.location.y / h))
                    wall.layoutItems.append(LayoutItem(kind: selectedKind, x: nx, y: ny, label: selectedKind.label))
                }
            )
        }
        .frame(height: 250)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(CL.border, lineWidth: 1))
    }

    private func clampSnap(_ v: Double) -> Double {
        let c = min(1, max(0, v))
        return snap ? (c * 10).rounded() / 10 : c
    }
    private func flash(_ t: String) { toastText = t; withAnimation { showToast = true } }
}

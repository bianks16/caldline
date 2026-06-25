import SwiftUI

struct MaterialListView: View {
    @Binding var wall: Wall
    @State private var showToast = false
    @State private var toastText = "List built"

    var body: some View {
        let lines = MaterialEngine.compute(wall)
        return ZStack {
            CL.bg.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 16) {
                    ScreenTitle(title: "Material List", subtitle: "Full cladding material list.")

                    ForEach(MaterialCategory.allCases, id: \.self) { cat in
                        let items = lines.filter { $0.category == cat }
                        if !items.isEmpty {
                            CladCard {
                                VStack(alignment: .leading, spacing: 10) {
                                    Text(cat.rawValue.uppercased())
                                        .font(.system(size: 12, weight: .bold)).foregroundColor(CL.primary)
                                    ForEach(items) { line in
                                        HStack(alignment: .top) {
                                            VStack(alignment: .leading, spacing: 2) {
                                                Text(line.name).font(.system(size: 15, weight: .semibold)).foregroundColor(CL.title)
                                                Text(line.detail).font(.system(size: 12)).foregroundColor(CL.muted)
                                            }
                                            Spacer()
                                            Text(line.qty).font(.system(size: 14, weight: .bold)).foregroundColor(CL.wood)
                                        }
                                        if line.id != items.last?.id { Divider().background(CL.divider) }
                                    }
                                }
                            }
                        }
                    }

                    ActionButton(title: "Build List", icon: "shippingbox.fill") { flash("List built") }
                    ActionTriple(
                        keepTitle: "Keep List", keep: { flash("Saved") },
                        clearTitle: "Recalculate", clear: { flash("Refreshed") },
                        openTitle: "Open Cost Estimate",
                        destination: { CostEstimateView(wall: $wall) })
                }
                .padding(.horizontal, 16).padding(.vertical, 12)
            }
        }
        .navigationBarTitle("Material List", displayMode: .inline)
        .toast($showToast, text: toastText)
    }

    private func flash(_ t: String) { toastText = t; withAnimation { showToast = true } }
}

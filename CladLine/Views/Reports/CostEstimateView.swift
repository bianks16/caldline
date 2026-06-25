import SwiftUI

struct CostEstimateView: View {
    @EnvironmentObject var theme: ThemeManager
    @Binding var wall: Wall
    @State private var showToast = false
    @State private var toastText = "Cost calculated"

    var body: some View {
        let r = CostEngine.compute(wall)
        return ZStack {
            CL.bg.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 16) {
                    ScreenTitle(title: "Cost Estimate", subtitle: "Add up boards, battens and trims.")

                    CladCard {
                        VStack(spacing: 4) {
                            Text(Fmt.money(r.total, currency: theme.currency))
                                .font(.system(size: 44, weight: .heavy)).foregroundColor(CL.ok)
                                .minimumScaleFactor(0.5).lineLimit(1)
                            Text("TOTAL INCL. \(Int(r.reservePercent))% RESERVE")
                                .font(.system(size: 12, weight: .bold)).foregroundColor(CL.muted)
                        }
                        .frame(maxWidth: .infinity)
                    }

                    CladCard {
                        VStack(spacing: 8) {
                            ForEach(r.lines) { line in
                                InfoRow(label: line.label, value: Fmt.money(line.amount, currency: theme.currency))
                            }
                            Divider().background(CL.divider)
                            InfoRow(label: "Subtotal", value: Fmt.money(r.subtotal, currency: theme.currency))
                            InfoRow(label: "Reserve (\(Int(r.reservePercent))%)", value: Fmt.money(r.reserve, currency: theme.currency), color: CL.warn)
                            Divider().background(CL.divider)
                            HStack {
                                Text("TOTAL").font(.system(size: 15, weight: .heavy)).foregroundColor(CL.title)
                                Spacer()
                                Text(Fmt.money(r.total, currency: theme.currency))
                                    .font(.system(size: 18, weight: .heavy)).foregroundColor(CL.ok)
                            }
                        }
                    }

                    CladCard {
                        VStack(alignment: .leading, spacing: 14) {
                            SectionHeader(title: "Rates", subtitle: "Currency: \(theme.currency)", icon: "slider.horizontal.3")
                            StepRow(label: "Board / m", value: $wall.cost.boardPricePerM, step: 0.5, range: 0...100, suffix: "")
                            StepRow(label: "Battens+membrane / m²", value: $wall.cost.battenMembranePerM2, step: 0.5, range: 0...100, suffix: "")
                            StepRow(label: "Fixing / unit", value: $wall.cost.fixingUnitPrice, step: 0.01, range: 0...5, suffix: "")
                            StepRow(label: "Trim / m", value: $wall.cost.trimPricePerM, step: 0.5, range: 0...100, suffix: "")
                            StepRow(label: "Labour / m²", value: $wall.cost.labourPerM2, step: 1, range: 0...200, suffix: "")
                            StepRow(label: "Reserve", value: $wall.cost.reservePercent, step: 1, range: 0...30, suffix: " %")
                        }
                    }

                    ActionButton(title: "Calculate Cost", icon: "function") { flash("Cost calculated") }
                    ActionTriple(
                        keepTitle: "Keep Estimate", keep: { flash("Estimate kept") },
                        clearTitle: "Reset Rates", clear: { wall.cost = CostInputs() },
                        openTitle: "Open Layout Board",
                        destination: { LayoutBoardView(wall: $wall) })
                }
                .padding(.horizontal, 16).padding(.vertical, 12)
            }
        }
        .navigationBarTitle("Cost Estimate", displayMode: .inline)
        .toast($showToast, text: toastText)
    }

    private func flash(_ t: String) { toastText = t; withAnimation { showToast = true } }
}

import SwiftUI

struct ReportsTabView: View {
    @EnvironmentObject var store: AppStore
    @EnvironmentObject var theme: ThemeManager

    var body: some View {
        NavigationView {
            ZStack {
                CL.bg.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 14) {
                        ScreenTitle(title: "Reports", subtitle: "Take-offs, cost and PDF export").padding(.top, 8)

                        analytics

                        if store.activeWall != nil { ActiveWallPicker() }

                        if let w = store.activeWall {
                            let wall = store.binding(for: w)
                            ToolCard(title: "Material List", subtitle: "Full cladding take-off", icon: "shippingbox", tint: CL.wood) { MaterialListView(wall: wall) }
                            ToolCard(title: "Cost Estimate", subtitle: "Boards, battens, trims, labour", icon: "dollarsign.circle", tint: CL.ok, badge: Fmt.money(CostEngine.compute(w).total, currency: theme.currency)) { CostEstimateView(wall: wall) }
                        }
                        ToolCard(title: "Reports & Export", subtitle: "Build a clean local report or PDF", icon: "doc.text", tint: CL.primary) { ReportsExportView() }
                        ToolCard(title: "Settings", subtitle: "Theme, units, currency, notifications", icon: "gearshape", tint: CL.muted) { SettingsView() }
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 30)
                }
                .navigationBarHidden(true)
            }
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }

    private var analytics: some View {
        let total = store.walls.count
        let approved = store.walls.filter { $0.status == .approved }.count
        let boards = store.walls.reduce(0) { $0 + BoardCoverageEngine.compute($1).boardsToBuy }
        return CladCard {
            VStack(alignment: .leading, spacing: 10) {
                SectionHeader(title: "Overview", subtitle: "Across all walls", icon: "chart.bar")
                HStack(spacing: 10) {
                    ResultStat(value: "\(total)", label: "Walls", color: CL.primary, icon: "square.split.2x2")
                    ResultStat(value: "\(approved)", label: "Approved", color: CL.ok, icon: "checkmark.seal")
                    ResultStat(value: "\(boards)", label: "Boards", color: CL.wood, icon: "rectangle.split.3x1")
                }
            }
        }
    }
}

import SwiftUI

struct WallDetailView: View {
    @EnvironmentObject var store: AppStore
    @EnvironmentObject var theme: ThemeManager
    @Binding var wall: Wall
    @State private var showToast = false
    @State private var toastText = ""

    var body: some View {
        ZStack {
            CL.bg.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 16) {
                    summaryCard
                    statsRow

                    section("Capture") {
                        ToolCard(title: "Wall Photo Markup", subtitle: "Mark openings, services, curvature", icon: "photo.on.rectangle.angled", tint: CL.primary) { WallPhotoMarkupView(wall: $wall) }
                        ToolCard(title: "Edit Wall Capture", subtitle: "Size, openings, tolerance", icon: "ruler", tint: CL.primary) { WallCaptureView(wall: $wall) }
                    }
                    section("Build-up & Cavity") {
                        ToolCard(title: "Membrane & Battens", subtitle: "Build the vented node", icon: "square.stack.3d.up", tint: CL.batten, badge: BuildUpEngine.compute(wall).verdict.label) { MembraneBattensView(wall: $wall) }
                        ToolCard(title: "Cavity & Ventilation", subtitle: "Air in at the bottom, out at top", icon: "wind", tint: CL.ventGap, badge: "\(VentilationEngine.compute(wall).score)") { CavityVentilationView(wall: $wall) }
                        ToolCard(title: "Start & Level Course", subtitle: "First course dead level", icon: "level", tint: CL.secondary) { StartCourseView(wall: $wall) }
                    }
                    section("Boards & Fixings") {
                        ToolCard(title: "Cladding System", subtitle: "Orientation & board profile", icon: "rectangle.split.3x1", tint: CL.wood) { CladdingSystemView(wall: $wall) }
                        ToolCard(title: "Board Coverage & Count", subtitle: "Boards by cover width & overlap", icon: "number", tint: CL.wood, badge: "\(BoardCoverageEngine.compute(wall).boardsToBuy)") { BoardCoverageView(wall: $wall) }
                        ToolCard(title: "Fixings", subtitle: "Per board × batten line", icon: "circle.grid.cross", tint: CL.trim, badge: "\(FixingEngine.compute(wall).totalFixings)") { FixingsView(wall: $wall) }
                    }
                    section("Trims & Openings") {
                        ToolCard(title: "Corners & Trims", subtitle: "Corner, reveal, start/finish", icon: "square.righthalf.filled", tint: CL.trim) { CornersTrimsView(wall: $wall) }
                        ToolCard(title: "Openings & Reveals", subtitle: "Clad around openings, flashings", icon: "rectangle.dashed", tint: CL.primary) { OpeningsRevealsView(wall: $wall) }
                    }
                    section("Plan & Output") {
                        ToolCard(title: "Layout Board", subtitle: "Whole facade in one plan", icon: "rectangle.3.group", tint: CL.primary) { LayoutBoardView(wall: $wall) }
                        ToolCard(title: "Install Sequence", subtitle: "Membrane first, boards last", icon: "list.number", tint: CL.secondary) { InstallSequenceView(wall: $wall) }
                        ToolCard(title: "Material List", subtitle: "Full cladding take-off", icon: "shippingbox", tint: CL.wood) { MaterialListView(wall: $wall) }
                        ToolCard(title: "Cost Estimate", subtitle: "Boards, battens, trims, labour", icon: "dollarsign.circle", tint: CL.ok, badge: Fmt.money(CostEngine.compute(wall).total, currency: theme.currency)) { CostEstimateView(wall: $wall) }
                    }
                    section("Records") {
                        ToolCard(title: "Defect & Movement", subtitle: "Cupping, gaps, fixing pops", icon: "exclamationmark.triangle", tint: CL.defect, badge: wall.defects.isEmpty ? nil : "\(wall.defects.count)") { DefectNoteView(wall: $wall) }
                        ToolCard(title: "Approval & Reminders", subtitle: "Sign off & upkeep nudges", icon: "signature", tint: CL.primary, badge: wall.approval == nil ? nil : "✓") { ApprovalView(wall: $wall) }
                    }

                    HStack(spacing: 10) {
                        GhostButton(title: "Duplicate", icon: "plus.square.on.square") {
                            store.duplicate(wall)
                            flash("Wall duplicated")
                        }
                        GhostButton(title: "Delete", icon: "trash", tint: CL.defect) {
                            store.delete(wall)
                        }
                    }
                    .padding(.top, 4)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }
        }
        .navigationBarTitle(wall.title, displayMode: .inline)
        .toast($showToast, text: toastText)
    }

    private var summaryCard: some View {
        CladCard {
            VStack(spacing: 12) {
                HStack {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(wall.title).font(.system(size: 20, weight: .heavy)).foregroundColor(CL.title)
                        Text(wall.projectName).font(.system(size: 13)).foregroundColor(CL.muted)
                        HStack(spacing: 6) {
                            StatusPill(text: wall.status.label, color: wall.status.color)
                            StatusPill(text: wall.priority.label, color: wall.priority.color)
                        }
                    }
                    Spacer()
                    ReadinessRing(progress: ReadinessEngine.readiness(wall), size: 58)
                }
                FacadeLayoutView(wall: wall, showItems: true).frame(height: 120)
                Menu {
                    ForEach(WallStatus.allCases) { s in
                        Button(s.label) { wall.status = s }
                    }
                } label: {
                    HStack {
                        Image(systemName: "arrow.triangle.2.circlepath")
                        Text("Set status: \(wall.status.label)")
                    }
                    .font(.system(size: 13, weight: .semibold)).foregroundColor(CL.primary)
                }
            }
        }
    }

    private var statsRow: some View {
        let cov = BoardCoverageEngine.compute(wall)
        let fix = FixingEngine.compute(wall)
        let bu = BuildUpEngine.compute(wall)
        return HStack(spacing: 10) {
            ResultStat(value: "\(cov.boardsToBuy)", label: "Boards", color: CL.wood, icon: "rectangle.split.3x1")
            ResultStat(value: "\(fix.totalFixings)", label: "Fixings", color: CL.trim, icon: "circle.grid.cross")
            ResultStat(value: bu.verdict.label, label: "Cavity", color: bu.verdict.color, icon: "wind")
        }
    }

    private func section<C: View>(_ title: String, @ViewBuilder content: () -> C) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title.uppercased()).font(.system(size: 12, weight: .bold)).foregroundColor(CL.muted)
                .padding(.leading, 4)
            content()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func flash(_ t: String) {
        toastText = t
        withAnimation { showToast = true }
    }
}

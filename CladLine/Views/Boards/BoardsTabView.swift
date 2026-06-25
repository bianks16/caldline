import SwiftUI

struct BoardsTabView: View {
    var body: some View {
        EngineTab(title: "Boards", subtitle: "Profile, coverage, count & fixings") { wall in
            VStack(spacing: 12) {
                CladCard {
                    VStack(alignment: .leading, spacing: 8) {
                        let cov = BoardCoverageEngine.compute(wall.wrappedValue)
                        HStack(spacing: 10) {
                            ResultStat(value: "\(cov.boardsToBuy)", label: "Boards", color: CL.wood, icon: "rectangle.split.3x1")
                            ResultStat(value: "\(Int(cov.coverWidthMM))", label: "Cover mm", color: CL.primary, icon: "arrow.left.and.right")
                            ResultStat(value: "\(cov.courses)", label: cov.courseLabel, color: CL.secondary, icon: "rectangle.grid.1x2")
                        }
                    }
                }
                ToolCard(title: "Cladding System", subtitle: "Set board orientation and profile", icon: "rectangle.split.3x1", tint: CL.wood) { CladdingSystemView(wall: wall) }
                ToolCard(title: "Board Coverage & Count", subtitle: "Count boards by cover width and overlap", icon: "number", tint: CL.wood, badge: "\(BoardCoverageEngine.compute(wall.wrappedValue).boardsToBuy)") { BoardCoverageView(wall: wall) }
                ToolCard(title: "Fixings", subtitle: "Count fixings per board and batten", icon: "circle.grid.cross", tint: CL.trim, badge: "\(FixingEngine.compute(wall.wrappedValue).totalFixings)") { FixingsView(wall: wall) }
                ToolCard(title: "Layout Board", subtitle: "See the whole cladding in one plan", icon: "rectangle.3.group", tint: CL.primary) { LayoutBoardView(wall: wall) }
            }
        }
    }
}

import SwiftUI

struct TrimsTabView: View {
    var body: some View {
        EngineTab(title: "Trims", subtitle: "Corners, reveals, start/finish & flashings") { wall in
            VStack(spacing: 12) {
                CladCard {
                    let t = TrimEngine.compute(wall.wrappedValue)
                    HStack(spacing: 10) {
                        ResultStat(value: "\(t.cornerCount)", label: "Corners", color: CL.trim, icon: "square.righthalf.filled")
                        ResultStat(value: "\(Fmt.len1(t.totalTrimM))", label: "Trim m", color: CL.action, icon: "ruler")
                        ResultStat(value: "\(wall.wrappedValue.openings.count)", label: "Openings", color: CL.primary, icon: "rectangle.dashed")
                    }
                }
                ToolCard(title: "Corners & Trims", subtitle: "Add corner and window trims", icon: "square.righthalf.filled", tint: CL.trim) { CornersTrimsView(wall: wall) }
                ToolCard(title: "Openings & Reveals", subtitle: "Clad around openings with flashings", icon: "rectangle.dashed", tint: CL.primary) { OpeningsRevealsView(wall: wall) }
                ToolCard(title: "Start & Level Course", subtitle: "Set the first course dead level", icon: "level", tint: CL.secondary) { StartCourseView(wall: wall) }
            }
        }
    }
}

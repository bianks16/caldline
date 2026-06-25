import SwiftUI

struct BattensTabView: View {
    var body: some View {
        EngineTab(title: "Battens", subtitle: "Membrane, battens & the vented cavity") { wall in
            VStack(spacing: 12) {
                // live cross-section preview
                CladCard {
                    VStack(alignment: .leading, spacing: 8) {
                        SectionHeader(title: "Build-up", subtitle: "Inside → out", icon: "square.stack.3d.up")
                        BuildUpDiagramView(hasMembrane: wall.wrappedValue.buildUp.membrane != .none,
                                           hasCounterBatten: wall.wrappedValue.buildUp.counterBatten,
                                           cavityDepth: wall.wrappedValue.buildUp.cavityDepth)
                            .frame(height: 130)
                    }
                }
                ToolCard(title: "Membrane & Battens", subtitle: "Build the membrane, battens and cavity", icon: "square.stack.3d.up", tint: CL.batten, badge: BuildUpEngine.compute(wall.wrappedValue).verdict.label) { MembraneBattensView(wall: wall) }
                ToolCard(title: "Cavity & Ventilation", subtitle: "Keep the cavity vented top and bottom", icon: "wind", tint: CL.ventGap, badge: "\(VentilationEngine.compute(wall.wrappedValue).score)") { CavityVentilationView(wall: wall) }
                ToolCard(title: "Start & Level Course", subtitle: "Set the first course dead level", icon: "level", tint: CL.secondary) { StartCourseView(wall: wall) }
                ToolCard(title: "Install Sequence", subtitle: "Install in order, membrane first", icon: "list.number", tint: CL.primary) { InstallSequenceView(wall: wall) }
            }
        }
    }
}

import SwiftUI

enum MainTab: Int, CaseIterable {
    case walls, battens, boards, trims, reports
    var label: String {
        switch self {
        case .walls:   return "Walls"
        case .battens: return "Battens"
        case .boards:  return "Boards"
        case .trims:   return "Trims"
        case .reports: return "Reports"
        }
    }
    var icon: String {
        switch self {
        case .walls:   return "square.split.2x2"
        case .battens: return "square.stack.3d.up"
        case .boards:  return "rectangle.split.3x1"
        case .trims:   return "square.righthalf.filled"
        case .reports: return "doc.text"
        }
    }
}

struct MainTabView: View {
    @EnvironmentObject var store: AppStore
    @State private var tab: MainTab = .walls

    var body: some View {
        ZStack(alignment: .bottom) {
            CL.bg.ignoresSafeArea()

            Group {
                switch tab {
                case .walls:   WallsListView()
                case .battens: BattensTabView()
                case .boards:  BoardsTabView()
                case .trims:   TrimsTabView()
                case .reports: ReportsTabView()
                }
            }
            .padding(.bottom, 64)

            CladTabBar(tab: $tab)
        }
    }
}

struct CladTabBar: View {
    @Binding var tab: MainTab
    var body: some View {
        HStack {
            ForEach(MainTab.allCases, id: \.self) { t in
                Button(action: {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) { tab = t }
                }) {
                    VStack(spacing: 4) {
                        Image(systemName: t.icon)
                            .font(.system(size: 18, weight: .semibold))
                        Text(t.label)
                            .font(.system(size: 10, weight: .semibold))
                    }
                    .foregroundColor(tab == t ? CL.primary : CL.inactive)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 9)
                    .background(
                        Group {
                            if tab == t {
                                RoundedRectangle(cornerRadius: 12).fill(CL.primary.opacity(0.12))
                            }
                        }
                    )
                }
                .buttonStyle(PressableStyle(scale: 0.9))
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 7)
        .background(
            RoundedRectangle(cornerRadius: 22)
                .fill(CL.card)
                .shadow(color: CL.shadow, radius: 16, x: 0, y: -2)
        )
        .overlay(RoundedRectangle(cornerRadius: 22).stroke(CL.border, lineWidth: 1))
        .padding(.horizontal, 12)
        .padding(.bottom, 6)
    }
}

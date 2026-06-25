import SwiftUI

/// Scaffold for Battens / Boards / Trims tabs: shows an active-wall picker and
/// passes a live binding into the tool cards, or an empty state if no wall exists.
struct EngineTab<Content: View>: View {
    @EnvironmentObject var store: AppStore
    let title: String
    let subtitle: String
    let content: (Binding<Wall>) -> Content

    init(title: String, subtitle: String, @ViewBuilder content: @escaping (Binding<Wall>) -> Content) {
        self.title = title; self.subtitle = subtitle; self.content = content
    }

    var body: some View {
        NavigationView {
            ZStack {
                CL.bg.ignoresSafeArea()
                if let w = store.activeWall {
                    ScrollView {
                        VStack(spacing: 14) {
                            ScreenTitle(title: title, subtitle: subtitle).padding(.top, 8)
                            ActiveWallPicker()
                            content(store.binding(for: w))
                        }
                        .padding(.horizontal, 16)
                        .padding(.bottom, 30)
                    }
                } else {
                    EmptyWallsState()
                }
            }
            .navigationBarTitle("", displayMode: .inline)
            .navigationBarHidden(true)
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
}

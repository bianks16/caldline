import SwiftUI

struct WallsListView: View {
    @EnvironmentObject var store: AppStore
    @EnvironmentObject var theme: ThemeManager
    @State private var goNew = false
    @State private var newWallID: UUID? = nil

    var body: some View {
        NavigationView {
            ZStack {
                CL.bg.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 16) {
                        HStack(alignment: .top) {
                            ScreenTitle(title: "Walls", subtitle: "\(store.walls.count) facade wall(s)")
                            Spacer()
                            Button(action: addWall) {
                                Image(systemName: "plus")
                                    .font(.system(size: 18, weight: .bold))
                                    .foregroundColor(.white)
                                    .frame(width: 44, height: 44)
                                    .background(Circle().fill(CL.action).shadow(color: CL.orangeGlow, radius: 8, y: 4))
                            }
                            .buttonStyle(PressableStyle())
                        }
                        .padding(.top, 8)

                        if store.walls.isEmpty {
                            emptyState
                        } else {
                            ForEach(store.walls) { w in
                                NavigationLink(destination: WallDetailView(wall: store.binding(for: w))) {
                                    WallCard(wall: w)
                                }
                                .buttonStyle(PressableStyle(scale: 0.98))
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 30)
                }

                // hidden link to drive navigation to a freshly-created wall
                NavigationLink(
                    destination: Group {
                        if let id = newWallID, let w = store.walls.first(where: { $0.id == id }) {
                            WallCaptureView(wall: store.binding(for: w))
                        }
                    },
                    isActive: $goNew
                ) { EmptyView() }.hidden()
            }
            .navigationBarTitle("", displayMode: .inline)
            .navigationBarHidden(true)
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            EmptyWallsState(message: "No walls yet",
                            hint: "Tap + to capture your first facade wall and start the cladding plan.")
                .frame(height: 320)
            PrimaryButton(title: "Create First Wall", icon: "plus") { addWall() }
            GhostButton(title: "Load Sample Facade", icon: "sparkles") {
                let w = Wall.sample(); store.add(w)
            }
        }
        .padding(.top, 30)
    }

    private func addWall() {
        let w = Wall.new(defaultCladding: theme.defaultCladding)
        store.add(w)
        newWallID = w.id
        goNew = true
    }
}

// MARK: - Wall card

struct WallCard: View {
    let wall: Wall
    var body: some View {
        let readiness = ReadinessEngine.readiness(wall)
        return CladCard {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(wall.title).font(.system(size: 18, weight: .bold)).foregroundColor(CL.title)
                        Text(wall.projectName).font(.system(size: 12)).foregroundColor(CL.muted)
                    }
                    Spacer()
                    ReadinessRing(progress: readiness)
                }
                // mini facade
                FacadeLayoutView(wall: wall)
                    .frame(height: 70)
                HStack(spacing: 8) {
                    StatusPill(text: wall.status.label, color: wall.status.color)
                    StatusPill(text: wall.claddingType.label, color: CL.wood)
                    Spacer()
                    Label("\(Fmt.area(wall.netArea)) m²", systemImage: "ruler")
                        .font(.system(size: 12, weight: .semibold)).foregroundColor(CL.muted)
                }
            }
        }
    }
}

struct ReadinessRing: View {
    let progress: Double
    var size: CGFloat = 44
    var body: some View {
        ZStack {
            Circle().stroke(CL.border, lineWidth: 5)
            Circle().trim(from: 0, to: CGFloat(progress))
                .stroke(progress > 0.66 ? CL.ok : (progress > 0.33 ? CL.warn : CL.action),
                        style: StrokeStyle(lineWidth: 5, lineCap: .round))
                .rotationEffect(.degrees(-90))
            Text("\(Int(progress * 100))")
                .font(.system(size: 13, weight: .heavy)).foregroundColor(CL.title)
        }
        .frame(width: size, height: size)
    }
}

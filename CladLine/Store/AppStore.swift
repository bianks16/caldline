import SwiftUI
import Combine

final class AppStore: ObservableObject {
    @Published var walls: [Wall] = []
    @Published var activeWallID: UUID? = nil

    private let key = "cladline.state.v1"
    private var bag = Set<AnyCancellable>()

    init() {
        load()
        // Debounced autosave whenever anything published changes.
        objectWillChange
            .debounce(for: .seconds(0.4), scheduler: RunLoop.main)
            .sink { [weak self] in self?.save() }
            .store(in: &bag)
    }

    // MARK: Persistence

    private struct State: Codable {
        var walls: [Wall]
        var activeWallID: UUID?
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: key) else { return }
        if let state = try? JSONDecoder().decode(State.self, from: data) {
            walls = state.walls
            activeWallID = state.activeWallID
        }
    }

    func save() {
        let state = State(walls: walls, activeWallID: activeWallID)
        if let data = try? JSONEncoder().encode(state) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    // MARK: CRUD

    func add(_ wall: Wall) {
        walls.insert(wall, at: 0)
        activeWallID = wall.id
    }

    @discardableResult
    func duplicate(_ wall: Wall) -> Wall {
        var copy = wall
        copy.id = UUID()
        copy.title = wall.title + " (copy)"
        copy.dateCreated = Date()
        copy.approval = nil
        walls.insert(copy, at: 0)
        activeWallID = copy.id
        return copy
    }

    func delete(_ wall: Wall) {
        // Cancel any scheduled reminders for this wall.
        for r in wall.reminders {
            NotificationManager.shared.cancel(id: r.notificationID)
        }
        walls.removeAll { $0.id == wall.id }
        if activeWallID == wall.id { activeWallID = walls.first?.id }
    }

    func update(_ wall: Wall) {
        guard let i = walls.firstIndex(where: { $0.id == wall.id }) else { return }
        walls[i] = wall
    }

    // MARK: Bindings

    /// A two-way binding into the stored wall, so editing screens write straight through.
    func binding(for wall: Wall) -> Binding<Wall> {
        Binding<Wall>(
            get: { self.walls.first(where: { $0.id == wall.id }) ?? wall },
            set: { newValue in
                if let i = self.walls.firstIndex(where: { $0.id == wall.id }) {
                    self.walls[i] = newValue
                }
            }
        )
    }

    var activeWall: Wall? {
        guard let id = activeWallID else { return walls.first }
        return walls.first(where: { $0.id == id }) ?? walls.first
    }

    func bindingForActive() -> Binding<Wall>? {
        guard let w = activeWall else { return nil }
        return binding(for: w)
    }

    func clearAll() {
        for w in walls { for r in w.reminders { NotificationManager.shared.cancel(id: r.notificationID) } }
        walls.removeAll()
        activeWallID = nil
    }
}

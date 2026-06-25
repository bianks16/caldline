import SwiftUI
import CoreMotion

/// Lightweight device-tilt source for parallax. Starts/stops on demand so it
/// never leaks updates into the main app.
final class MotionManager: ObservableObject {
    @Published var roll: Double = 0
    @Published var pitch: Double = 0
    private let manager = CMMotionManager()

    func start() {
        guard manager.isDeviceMotionAvailable, !manager.isDeviceMotionActive else { return }
        manager.deviceMotionUpdateInterval = 1 / 30
        manager.startDeviceMotionUpdates(to: .main) { [weak self] motion, _ in
            guard let self = self, let m = motion else { return }
            withAnimation(.easeOut(duration: 0.15)) {
                self.roll = m.attitude.roll
                self.pitch = m.attitude.pitch
            }
        }
    }

    func stop() {
        if manager.isDeviceMotionActive { manager.stopDeviceMotionUpdates() }
        roll = 0; pitch = 0
    }
}

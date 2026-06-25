import Foundation
import UserNotifications

final class NotificationManager {
    static let shared = NotificationManager()
    private init() {}

    func requestAuthorization(_ completion: ((Bool) -> Void)? = nil) {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
            DispatchQueue.main.async { completion?(granted) }
        }
    }

    func isAuthorized(_ completion: @escaping (Bool) -> Void) {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            DispatchQueue.main.async {
                completion(settings.authorizationStatus == .authorized ||
                           settings.authorizationStatus == .provisional)
            }
        }
    }

    /// Schedule a reminder. Returns immediately; requests auth if needed.
    func schedule(id: String, title: String, body: String, date: Date) {
        let center = UNUserNotificationCenter.current()
        center.getNotificationSettings { settings in
            let go = {
                let content = UNMutableNotificationContent()
                content.title = title
                content.body = body
                content.sound = .default

                let fire = max(date.timeIntervalSinceNow, 5)  // never schedule in the past
                let trigger = UNTimeIntervalNotificationTrigger(timeInterval: fire, repeats: false)
                let request = UNNotificationRequest(identifier: id, content: content, trigger: trigger)
                center.add(request, withCompletionHandler: nil)
            }
            if settings.authorizationStatus == .notDetermined {
                center.requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
                    if granted { go() }
                }
            } else if settings.authorizationStatus == .authorized || settings.authorizationStatus == .provisional {
                go()
            }
        }
    }

    func cancel(id: String) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [id])
    }

    func cancelAll() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }
}

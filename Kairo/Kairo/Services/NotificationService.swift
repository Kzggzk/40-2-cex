import Foundation
import UserNotifications

enum NotificationService {
    static func requestIfNeeded() async {
        let center = UNUserNotificationCenter.current()
        let settings = await center.notificationSettings()
        guard settings.authorizationStatus == .notDetermined else { return }
        _ = try? await center.requestAuthorization(options: [.alert, .sound, .badge])
    }

    static func scheduleBloom(for seed: Seed) async {
        let center = UNUserNotificationCenter.current()
        let settings = await center.notificationSettings()
        guard settings.authorizationStatus == .authorized || settings.authorizationStatus == .provisional else { return }

        let content = UNMutableNotificationContent()
        content.title = String(localized: "notify.bloom.title")
        content.body = seed.text
        content.sound = .default

        let day = Calendar.current.startOfDay(for: seed.bloomsOn)
        let fire = Calendar.current.date(bySettingHour: 8, minute: 30, second: 0, of: day) ?? seed.bloomsOn
        guard fire > Date.now else { return }

        let components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: fire)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        let request = UNNotificationRequest(identifier: "seed-\(seed.id.uuidString)", content: content, trigger: trigger)
        try? await center.add(request)
    }

    static func cancelBloom(id: UUID) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ["seed-\(id.uuidString)"])
    }
}

import Foundation
import UserNotifications

final class NudgeScheduler {
    static let shared = NudgeScheduler()

    private let center = UNUserNotificationCenter.current()
    private let calendar = Calendar(identifier: .gregorian)

    private init() {}

    func requestAuthorization() async -> Bool {
        await withCheckedContinuation { continuation in
            center.requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
                continuation.resume(returning: granted)
            }
        }
    }

    func clearScheduledNudges() {
        center.removeAllPendingNotificationRequests()
    }

    func scheduleNudge(
        type: NudgeType,
        fireDate: Date,
        tokens: Int = 0,
        streak: Int = 0
    ) {
        let content = UNMutableNotificationContent()
        content.sound = .default
        content.title = "BetterLoop"
        content.body = body(for: type, tokens: tokens, streak: streak)

        let triggerDate = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: fireDate)
        let trigger = UNCalendarNotificationTrigger(dateMatching: triggerDate, repeats: false)
        let request = UNNotificationRequest(identifier: identifier(for: type, at: fireDate), content: content, trigger: trigger)
        center.add(request)
    }

    private func body(for type: NudgeType, tokens: Int, streak: Int) -> String {
        switch type {
        case .conversion:
            return type.copy.replacingOccurrences(of: "{tokens}", with: tokens.description)
        case .streakRescue:
            return type.copy.replacingOccurrences(of: "{n}", with: streak.description)
        case .tokenPile:
            return type.copy.replacingOccurrences(of: "{tokens}", with: tokens.description)
        }
    }

    private func identifier(for type: NudgeType, at date: Date) -> String {
        let time = Int(date.timeIntervalSince1970)
        return "nudge-\(type.rawValue)-\(time)"
    }
}

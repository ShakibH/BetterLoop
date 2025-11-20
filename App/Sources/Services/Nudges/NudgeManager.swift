import Foundation
import UserNotifications

@MainActor
final class NudgeManager: ObservableObject {
    static let shared = NudgeManager()

    private let scheduler = NudgeScheduler.shared
    private let calendar = Calendar(identifier: .gregorian)

    private init() {}

    func refreshPermissions() async -> Bool {
        await scheduler.requestAuthorization()
    }

    func refreshScheduledNudges(appState: BetterLoopAppState) async {
        guard appState.featureFlags.nudgesV2 else {
            scheduler.clearScheduledNudges()
            return
        }
        scheduler.clearScheduledNudges()

        let now = Date()
        let prefs = appState.userPreferences
        let quietStart = prefs.quietHoursStart
        let quietEnd = prefs.quietHoursEnd

        if prefs.nudgesEnabled.tokenPile {
            scheduleTokenPileIfNeeded(appState: appState, now: now, quietStart: quietStart, quietEnd: quietEnd)
        }

        if prefs.nudgesEnabled.streakRescue {
            scheduleStreakRescueIfNeeded(appState: appState, now: now, quietStart: quietStart, quietEnd: quietEnd)
        }

        if prefs.nudgesEnabled.conversion {
            scheduleConversionIfNeeded(appState: appState, now: now, quietStart: quietStart, quietEnd: quietEnd)
        }
    }

    private func scheduleConversionIfNeeded(appState: BetterLoopAppState, now: Date, quietStart: DateComponents, quietEnd: DateComponents) {
        let threshold = appState.userPreferences.conversionThresholdMinutes
        guard appState.todaySummary.scrollMinutes >= threshold else { return }
        guard let fireDate = firstDateOutsideQuietHours(from: now, quietStart: quietStart, quietEnd: quietEnd) else { return }
        scheduler.scheduleNudge(type: .conversion, fireDate: fireDate, tokens: appState.availableTokens)
    }

    private func scheduleStreakRescueIfNeeded(appState: BetterLoopAppState, now: Date, quietStart: DateComponents, quietEnd: DateComponents) {
        guard appState.streakDays > 0, appState.todaySummary.questsCompleted == 0 else { return }
        var eveningComponents = calendar.dateComponents([.year, .month, .day], from: now)
        eveningComponents.hour = 19
        eveningComponents.minute = 0
        guard let evening = calendar.date(from: eveningComponents), evening > now else { return }
        guard let fireDate = firstDateOutsideQuietHours(from: evening, quietStart: quietStart, quietEnd: quietEnd) else { return }
        scheduler.scheduleNudge(type: .streakRescue, fireDate: fireDate, streak: appState.streakDays)
    }

    private func scheduleTokenPileIfNeeded(appState: BetterLoopAppState, now: Date, quietStart: DateComponents, quietEnd: DateComponents) {
        let tokens = appState.availableTokens
        guard tokens >= 30 else { return }
        let lastCompletionDate = appState.lastTenCompletions.first?.date
        if let lastCompletionDate,
           let hours = calendar.dateComponents([.hour], from: lastCompletionDate, to: now).hour,
           hours < 48 {
            return
        }
        guard let fireDate = firstDateOutsideQuietHours(from: now.addingTimeInterval(3600), quietStart: quietStart, quietEnd: quietEnd) else { return }
        scheduler.scheduleNudge(type: .tokenPile, fireDate: fireDate, tokens: tokens)
    }

    private func firstDateOutsideQuietHours(from date: Date, quietStart: DateComponents, quietEnd: DateComponents) -> Date? {
        guard let startHour = quietStart.hour, let endHour = quietEnd.hour else { return date }
        let hour = calendar.component(.hour, from: date)

        let nextQuietEnd: Date = {
            calendar.nextDate(after: date, matching: quietEnd, matchingPolicy: .nextTimePreservingSmallerComponents)
                ?? calendar.date(byAdding: .day, value: 1, to: date)
                ?? date
        }()

        if startHour == endHour {
            return date
        }

        if startHour < endHour {
            if hour >= startHour && hour < endHour {
                return nextQuietEnd
            }
            return date
        } else {
            if hour >= startHour || hour < endHour {
                return nextQuietEnd
            }
            return date
        }
    }
}

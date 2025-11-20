import Foundation
import Combine
import SwiftUI

struct WeeklySummary: Equatable {
    let startDate: Date
    let endDate: Date
    let totalScrollMinutes: Int
    let totalQuests: Int
    let mostCommonCategory: QuestCategory?
    let bestDay: (summary: DaySummary, date: Date)?

    static func == (lhs: WeeklySummary, rhs: WeeklySummary) -> Bool {
        lhs.startDate == rhs.startDate &&
        lhs.endDate == rhs.endDate &&
        lhs.totalScrollMinutes == rhs.totalScrollMinutes &&
        lhs.totalQuests == rhs.totalQuests &&
        lhs.mostCommonCategory == rhs.mostCommonCategory &&
        lhs.bestDay?.summary == rhs.bestDay?.summary &&
        lhs.bestDay?.date == rhs.bestDay?.date
    }
}

@MainActor
final class BetterLoopAppState: ObservableObject {
    @Published var focus: BetterLoopFocus
    @Published var todaySummary: DaySummary
    @Published var daySummaries: [DaySummary]
    @Published var streakDays: Int
    @Published var lastQuestDate: String?
    @Published var allQuests: [Quest]
    @Published var completions: [QuestCompletion]
    @Published var trackedApps: [String]
    @Published var notificationsEnabled: Bool
    @Published var featureFlags: FeatureFlags
    @Published var userPreferences: UserPreferences
    @Published private(set) var ledger: [LoopLedgerEntry]

    private let store: AppStateStore
    private let usageTrackingService: UsageTrackingService
    private let calendar = Calendar(identifier: .gregorian)

    init(
        store: AppStateStore = .shared,
        usageTrackingService: UsageTrackingService = ScreenTimeUsageTrackingService()
    ) {
        self.store = store
        self.usageTrackingService = usageTrackingService

        if let persisted = store.load() {
            self.focus = persisted.focus
            self.todaySummary = persisted.todaySummary
            self.daySummaries = persisted.daySummaries
            self.streakDays = persisted.streakDays
            self.lastQuestDate = persisted.lastQuestDate
            self.allQuests = persisted.allQuests
            self.completions = persisted.completions
            self.trackedApps = persisted.trackedApps
            self.notificationsEnabled = false
            self.featureFlags = persisted.featureFlags
            self.userPreferences = persisted.userPreferences
            self.ledger = persisted.ledger
        } else {
            let today = DaySummary.empty(for: .now)
            self.focus = .mix
            self.todaySummary = today
            self.daySummaries = [today]
            self.streakDays = 0
            self.lastQuestDate = nil
            self.allQuests = Quest.defaults
            self.completions = []
            self.trackedApps = [
                "com.zhiliaoapp.musically",
                "com.burbn.instagram",
                "com.google.ios.youtube"
            ]
            self.notificationsEnabled = false
            self.featureFlags = .defaults
            self.userPreferences = .defaults
            self.ledger = []
        }

        ensureDefaultQuests()
        hydrateLedgerIfNeeded()

        refreshForNewDayIfNeeded()
        applyExpiryPolicy()
        persistState()
    }

    var availableTokens: Int {
        let total = ledger.reduce(0) { partial, entry in
            switch entry.type {
            case .earn:
                return partial + entry.amount
            case .spend, .expire:
                return partial - entry.amount
            }
        }
        return max(0, total)
    }

    var tokensExpiringSoon: (amount: Int, daysRemaining: Int)? {
        guard featureFlags.tokenExpiry else { return nil }
        let expirationDays = userPreferences.expiryDays
        guard expirationDays > 0 else { return nil }
        let sortedSummaries = daySummaries.sorted { $0.dateString < $1.dateString }
        let today = Date()
        var result: (amount: Int, daysRemaining: Int)?
        for summary in sortedSummaries {
            guard summary.tokensEarned > summary.tokensSpent,
                  let date = DateFormatter.yyyyMMdd.date(from: summary.dateString) else { continue }
            let elapsed = calendar.dateComponents([.day], from: date, to: today).day ?? 0
            let remaining = expirationDays - elapsed
            guard remaining <= 3 && remaining >= 0 else { continue }
            let available = max(0, summary.tokensEarned - summary.tokensSpent)
            guard available > 0 else { continue }

            if let existing = result {
                if remaining < existing.daysRemaining {
                    result = (available, remaining)
                } else if remaining == existing.daysRemaining {
                    result = (existing.amount + available, existing.daysRemaining)
                }
            } else {
                result = (available, remaining)
            }
        }
        return result
    }

    var weeklySummary: WeeklySummary? {
        guard let interval = calendar.dateInterval(of: .weekOfYear, for: Date()) else { return nil }
        let summariesWithDate: [(DaySummary, Date)] = daySummaries.compactMap { summary in
            guard let date = DateFormatter.yyyyMMdd.date(from: summary.dateString) else { return nil }
            return (summary, date)
        }
        let weekSummaries = summariesWithDate.filter { interval.contains($0.1) }
        guard !weekSummaries.isEmpty else {
            return WeeklySummary(
                startDate: interval.start,
                endDate: interval.end,
                totalScrollMinutes: 0,
                totalQuests: 0,
                mostCommonCategory: nil,
                bestDay: nil
            )
        }

        let totalScroll = weekSummaries.reduce(0) { $0 + $1.0.scrollMinutes }
        let totalQuests = weekSummaries.reduce(0) { $0 + $1.0.questsCompleted }

        let weekCompletions = completions.filter { interval.contains($0.date) }
        let categoryCounts = Dictionary(grouping: weekCompletions, by: { $0.category })
            .mapValues { $0.count }
        let mostCommonCategory = categoryCounts.max { lhs, rhs in lhs.value < rhs.value }?.key

        let bestDayEntry = weekSummaries.max { lhs, rhs in
            if lhs.0.questsCompleted == rhs.0.questsCompleted {
                return lhs.1 < rhs.1
            }
            return lhs.0.questsCompleted < rhs.0.questsCompleted
        }

        return WeeklySummary(
            startDate: interval.start,
            endDate: interval.end,
            totalScrollMinutes: totalScroll,
            totalQuests: totalQuests,
            mostCommonCategory: mostCommonCategory,
            bestDay: bestDayEntry
        )
    }

    var lastTenCompletions: [QuestCompletion] {
        completions.sorted(by: { $0.date > $1.date }).prefix(10).map { $0 }
    }

    func refreshUsage() async {
        await refreshUsageAndApplyCap()
    }

    func setTestScrollTime(_ minutes: Int) {
        #if DEBUG
        todaySummary.scrollMinutes = minutes
        let cap = userPreferences.dailyLoopCap
        let previousEarned = todaySummary.tokensEarned
        let newEarned = cap > 0 ? min(minutes, cap) : minutes
        todaySummary.tokensEarned = max(previousEarned, newEarned)
        
        if todaySummary.tokensEarned > cap, cap > 0 {
            todaySummary.tokensEarned = cap
        }

        let delta = todaySummary.tokensEarned - previousEarned
        if delta > 0 {
            appendLedgerEntry(type: .earn, amount: delta, reason: "Test scroll time", date: .now)
        }

        enforceDailyCap()
        ensureDaySummaryStored(for: todaySummary)
        persistState()
        #endif
    }

    func requestUsagePermission() async -> Bool {
        await withCheckedContinuation { continuation in
            usageTrackingService.requestPermissionIfNeeded { granted in
                continuation.resume(returning: granted)
            }
        }
    }

    func complete(_ quest: Quest, on date: Date = .now) {
        guard availableTokens >= quest.tokenCost else { return }

        applySpend(amount: quest.tokenCost)
        todaySummary.questsCompleted += 1

        let completion = QuestCompletion(
            id: UUID(),
            questId: quest.id,
            date: date,
            category: quest.category
        )
        completions.append(completion)

        appendLedgerEntry(type: .spend, amount: quest.tokenCost, reason: quest.title, date: date)
        updateStreak(on: date)
        ensureDaySummaryStored(for: todaySummary)
        persistState()
    }

    func addSpecialQuest(_ quest: Quest) {
        guard !allQuests.contains(where: { $0.id == quest.id }) else { return }
        allQuests.append(quest)
        persistState()
    }

    func updateFocus(_ focus: BetterLoopFocus) {
        self.focus = focus
        persistState()
    }

    func updateTrackedApp(_ bundleId: String, isEnabled: Bool) {
        if isEnabled {
            if !trackedApps.contains(bundleId) {
                trackedApps.append(bundleId)
            }
        } else {
            trackedApps.removeAll { $0 == bundleId }
        }

        Task {
            await refreshUsage()
        }
        persistState()
    }

    func updateNotificationsEnabled(_ value: Bool) {
        notificationsEnabled = value
        persistState()
    }

    func updateFeatureFlag(_ keyPath: WritableKeyPath<FeatureFlags, Bool>, value: Bool) {
        featureFlags[keyPath: keyPath] = value
        persistState()
        if keyPath == \FeatureFlags.nudgesV2 {
            Task {
                if value {
                    await NudgeManager.shared.refreshScheduledNudges(appState: self)
                } else {
                    NudgeScheduler.shared.clearScheduledNudges()
                }
            }
        }
    }

    func updateUserPreferences(_ update: (inout UserPreferences) -> Void) {
        update(&userPreferences)
        applyExpiryPolicy()
        persistState()
        enforceDailyCap()
    }

    func summary(for dateString: String) -> DaySummary? {
        daySummaries.first { $0.dateString == dateString }
    }

    func refreshForNewDayIfNeeded(reference date: Date = .now) {
        let todayId = DateFormatter.yyyyMMdd.string(from: date)
        if todaySummary.dateString != todayId {
            let newSummary = DaySummary.empty(for: date)
            todaySummary = newSummary
            ensureDaySummaryStored(for: newSummary)
            applyExpiryPolicy()
            persistState()
        } else {
            applyExpiryPolicy()
        }
    }

    private func updateStreak(on date: Date) {
        let todayString = DateFormatter.yyyyMMdd.string(from: date)
        guard let lastDateString = lastQuestDate else {
            lastQuestDate = todayString
            streakDays = 1
            return
        }

        if lastDateString == todayString {
            streakDays = max(streakDays, 1)
            return
        }

        if let lastDate = DateFormatter.yyyyMMdd.date(from: lastDateString),
           let expectedPreviousDay = calendar.date(byAdding: .day, value: -1, to: date) {
            let expectedString = DateFormatter.yyyyMMdd.string(from: expectedPreviousDay)
            if lastDateString == expectedString {
                streakDays += 1
            } else {
                streakDays = 1
            }
            if calendar.isDate(lastDate, inSameDayAs: date) {
                streakDays = max(streakDays, 1)
            }
        } else {
            streakDays = 1
        }

        lastQuestDate = todayString
    }

    private func applySpend(amount: Int) {
        var remaining = amount
        let sortedIndices = daySummaries.indices.sorted { lhs, rhs in
            (DateFormatter.yyyyMMdd.date(from: daySummaries[lhs].dateString) ?? .distantPast) <
            (DateFormatter.yyyyMMdd.date(from: daySummaries[rhs].dateString) ?? .distantPast)
        }

        for index in sortedIndices where remaining > 0 {
            var summary = daySummaries[index]
            let available = max(0, summary.tokensEarned - summary.tokensSpent)
            guard available > 0 else { continue }
            let consume = min(available, remaining)
            summary.tokensSpent += consume
            daySummaries[index] = summary
            if summary.id == todaySummary.id {
                todaySummary.tokensSpent = summary.tokensSpent
            }
            remaining -= consume
        }

        if remaining > 0 {
            todaySummary.tokensSpent += remaining
            ensureDaySummaryStored(for: todaySummary)
        }
    }

    private func updateTokens(scrollMinutes: Int) async {
        let previousEarned = todaySummary.tokensEarned
        todaySummary.scrollMinutes = scrollMinutes

        let cap = userPreferences.dailyLoopCap
        let newEarned = cap > 0 ? min(cap, scrollMinutes) : scrollMinutes
        todaySummary.tokensEarned = max(previousEarned, newEarned)

        if cap > 0 && todaySummary.tokensEarned > cap {
            todaySummary.tokensEarned = cap
        }

        if todaySummary.tokensSpent > todaySummary.tokensEarned {
            todaySummary.tokensSpent = todaySummary.tokensEarned
        }

        let delta = todaySummary.tokensEarned - previousEarned
        if delta > 0 {
            appendLedgerEntry(type: .earn, amount: delta, reason: "Scroll time", date: .now)
        }

        ensureDaySummaryStored(for: todaySummary)
        persistState()
    }

    private func enforceDailyCap() {
        let cap = userPreferences.dailyLoopCap
        guard cap > 0 else { return }
        if todaySummary.tokensEarned > cap {
            todaySummary.tokensEarned = cap
            ensureDaySummaryStored(for: todaySummary)
            persistState()
        }
    }

    private func applyExpiryPolicy() {
        guard featureFlags.tokenExpiry else { return }
        let expiryDays = userPreferences.expiryDays
        guard expiryDays > 0 else { return }
        let today = Date()
        var updatedSummaries: [DaySummary] = []
        for var summary in daySummaries {
            guard summary.tokensEarned > summary.tokensSpent,
                  let date = DateFormatter.yyyyMMdd.date(from: summary.dateString) else {
                updatedSummaries.append(summary)
                continue
            }
            let elapsed = calendar.dateComponents([.day], from: date, to: today).day ?? 0
            if elapsed >= expiryDays {
                let remaining = max(0, summary.tokensEarned - summary.tokensSpent)
                if remaining > 0 {
                    summary.tokensEarned -= remaining
                    summary.tokensEarned = max(summary.tokensEarned, summary.tokensSpent)
                    appendLedgerEntry(type: .expire, amount: remaining, reason: "Expiry", date: today)
                }
            }
            updatedSummaries.append(summary)
            if summary.id == todaySummary.id {
                todaySummary.tokensEarned = summary.tokensEarned
                if todaySummary.tokensSpent > todaySummary.tokensEarned {
                    todaySummary.tokensSpent = todaySummary.tokensEarned
                }
            }
        }
        daySummaries = updatedSummaries
        if todaySummary.tokensEarned < todaySummary.tokensSpent {
            todaySummary.tokensSpent = todaySummary.tokensEarned
        }
    }

    private func refreshUsageAndApplyCap() async {
        let ids = trackedApps
        let minutes: Int
        if ids.isEmpty {
            minutes = 0
        } else {
            minutes = await withCheckedContinuation { continuation in
                usageTrackingService.fetchTodayUsage(for: ids) { totalMinutes in
                    continuation.resume(returning: totalMinutes)
                }
            }
        }

        await updateTokens(scrollMinutes: minutes)
        enforceDailyCap()
        applyExpiryPolicy()
        persistState()
    }

    private func appendLedgerEntry(type: LoopLedgerEntry.EntryType, amount: Int, reason: String?, date: Date) {
        guard amount > 0 else { return }
        ledger.append(LoopLedgerEntry(id: UUID(), type: type, amount: amount, date: date, reason: reason))
        ledger.sort { $0.date < $1.date }
        if ledger.count > 200 {
            ledger.removeFirst(ledger.count - 200)
        }
    }

    private func ensureDaySummaryStored(for summary: DaySummary) {
        if let index = daySummaries.firstIndex(where: { $0.dateString == summary.dateString }) {
            daySummaries[index] = summary
        } else {
            daySummaries.append(summary)
        }
        daySummaries.sort { $0.dateString > $1.dateString }
        if daySummaries.count > 30 {
            daySummaries = Array(daySummaries.prefix(30))
        }
    }

    private func persistState() {
        let persistent = PersistentAppState(
            focus: focus,
            todaySummary: todaySummary,
            streakDays: streakDays,
            lastQuestDate: lastQuestDate,
            allQuests: allQuests,
            completions: completions,
            trackedApps: trackedApps,
            daySummaries: daySummaries,
            featureFlags: featureFlags,
            userPreferences: userPreferences,
            ledger: ledger
        )
        store.save(persistent)
        refreshNudgesIfNeeded()
    }

    private func ensureDefaultQuests() {
        let defaults = Set(Quest.defaults.map { $0.id })
        let existing = Set(allQuests.map { $0.id })
        let missingIds = defaults.subtracting(existing)
        guard !missingIds.isEmpty else { return }
        let missing = Quest.defaults.filter { missingIds.contains($0.id) }
        allQuests.append(contentsOf: missing)
    }

    private func hydrateLedgerIfNeeded() {
        guard ledger.isEmpty else { return }
        var entries: [LoopLedgerEntry] = []
        for summary in daySummaries {
            guard let date = DateFormatter.yyyyMMdd.date(from: summary.dateString) else { continue }
            if summary.tokensEarned > 0 {
                entries.append(
                    LoopLedgerEntry(
                        id: UUID(),
                        type: .earn,
                        amount: summary.tokensEarned,
                        date: date,
                        reason: "Scroll time"
                    )
                )
            }
            if summary.tokensSpent > 0 {
                entries.append(
                    LoopLedgerEntry(
                        id: UUID(),
                        type: .spend,
                        amount: summary.tokensSpent,
                        date: date,
                        reason: "Quest spend"
                    )
                )
            }
        }
        ledger = entries.sorted(by: { $0.date < $1.date })
    }

    private func refreshNudgesIfNeeded() {
        guard featureFlags.nudgesV2 else { return }
        Task { await NudgeManager.shared.refreshScheduledNudges(appState: self) }
    }
}

import Foundation

struct PersistentAppState: Codable {
    var focus: BetterLoopFocus
    var todaySummary: DaySummary
    var streakDays: Int
    var lastQuestDate: String?
    var allQuests: [Quest]
    var completions: [QuestCompletion]
    var trackedApps: [String]
    var daySummaries: [DaySummary]
    var featureFlags: FeatureFlags
    var userPreferences: UserPreferences
    var ledger: [LoopLedgerEntry]

    init(
        focus: BetterLoopFocus,
        todaySummary: DaySummary,
        streakDays: Int,
        lastQuestDate: String?,
        allQuests: [Quest],
        completions: [QuestCompletion],
        trackedApps: [String],
        daySummaries: [DaySummary],
        featureFlags: FeatureFlags = .defaults,
        userPreferences: UserPreferences = .defaults,
        ledger: [LoopLedgerEntry] = []
    ) {
        self.focus = focus
        self.todaySummary = todaySummary
        self.streakDays = streakDays
        self.lastQuestDate = lastQuestDate
        self.allQuests = allQuests
        self.completions = completions
        self.trackedApps = trackedApps
        self.daySummaries = daySummaries
        self.featureFlags = featureFlags
        self.userPreferences = userPreferences
        self.ledger = ledger
    }

    private enum CodingKeys: String, CodingKey {
        case focus
        case todaySummary
        case streakDays
        case lastQuestDate
        case allQuests
        case completions
        case trackedApps
        case daySummaries
        case featureFlags
        case userPreferences
        case ledger
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.focus = try container.decode(BetterLoopFocus.self, forKey: .focus)
        self.todaySummary = try container.decode(DaySummary.self, forKey: .todaySummary)
        self.streakDays = try container.decode(Int.self, forKey: .streakDays)
        self.lastQuestDate = try container.decodeIfPresent(String.self, forKey: .lastQuestDate)
        self.allQuests = try container.decode([Quest].self, forKey: .allQuests)
        self.completions = try container.decode([QuestCompletion].self, forKey: .completions)
        self.trackedApps = try container.decode([String].self, forKey: .trackedApps)
        self.daySummaries = try container.decode([DaySummary].self, forKey: .daySummaries)
        self.featureFlags = try container.decodeIfPresent(FeatureFlags.self, forKey: .featureFlags) ?? .defaults
        self.userPreferences = try container.decodeIfPresent(UserPreferences.self, forKey: .userPreferences) ?? .defaults
        self.ledger = try container.decodeIfPresent([LoopLedgerEntry].self, forKey: .ledger) ?? []
    }
}

final class AppStateStore {
    static let shared = AppStateStore()

    private let storageKey = "com.betterloop.appState"
    private let defaults: UserDefaults
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func load() -> PersistentAppState? {
        guard let data = defaults.data(forKey: storageKey) else { return nil }
        do {
            return try decoder.decode(PersistentAppState.self, from: data)
        } catch {
            #if DEBUG
            print("Failed to decode app state:", error)
            #endif
            return nil
        }
    }

    func save(_ state: PersistentAppState) {
        do {
            let data = try encoder.encode(state)
            defaults.set(data, forKey: storageKey)
        } catch {
            #if DEBUG
            print("Failed to encode app state:", error)
            #endif
        }
    }

    func clear() {
        defaults.removeObject(forKey: storageKey)
    }
}

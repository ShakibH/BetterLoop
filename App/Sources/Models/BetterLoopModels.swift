import Foundation

// MARK: - Focus & Categories

enum BetterLoopFocus: String, CaseIterable, Codable, Identifiable {
    case social
    case move
    case calm
    case mix

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .social: return "Social"
        case .move: return "Move"
        case .calm: return "Calm"
        case .mix: return "Mix"
        }
    }

    var description: String {
        switch self {
        case .social: return "Connect with friends and family"
        case .move: return "Get your body moving"
        case .calm: return "Find peace and mindfulness"
        case .mix: return "A bit of everything"
        }
    }
}

enum QuestCategory: String, CaseIterable, Codable, Identifiable {
    case social
    case move
    case calm

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .social: return "Social"
        case .move: return "Move"
        case .calm: return "Calm"
        }
    }
}

struct Quest: Identifiable, Codable, Equatable {
    let id: String
    let title: String
    let description: String
    let category: QuestCategory
    let tokenCost: Int
    let timeEstimateMinutes: Int
    let isSpecial: Bool

    private enum CodingKeys: String, CodingKey {
        case id
        case title
        case description
        case category
        case tokenCost
        case timeEstimateMinutes
        case isSpecial
    }

    init(
        id: String,
        title: String,
        description: String,
        category: QuestCategory,
        tokenCost: Int,
        timeEstimateMinutes: Int,
        isSpecial: Bool = false
    ) {
        self.id = id
        self.title = title
        self.description = description
        self.category = category
        self.tokenCost = tokenCost
        self.timeEstimateMinutes = timeEstimateMinutes
        self.isSpecial = isSpecial
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decode(String.self, forKey: .id)
        self.title = try container.decode(String.self, forKey: .title)
        self.description = try container.decode(String.self, forKey: .description)
        self.category = try container.decode(QuestCategory.self, forKey: .category)
        self.tokenCost = try container.decode(Int.self, forKey: .tokenCost)
        self.timeEstimateMinutes = try container.decode(Int.self, forKey: .timeEstimateMinutes)
        self.isSpecial = try container.decodeIfPresent(Bool.self, forKey: .isSpecial) ?? false
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(title, forKey: .title)
        try container.encode(description, forKey: .description)
        try container.encode(category, forKey: .category)
        try container.encode(tokenCost, forKey: .tokenCost)
        try container.encode(timeEstimateMinutes, forKey: .timeEstimateMinutes)
        if isSpecial {
            try container.encode(isSpecial, forKey: .isSpecial)
        }
    }
}

struct DaySummary: Identifiable, Codable, Equatable {
    var id: String { dateString }
    let dateString: String
    var scrollMinutes: Int
    var tokensEarned: Int
    var tokensSpent: Int
    var questsCompleted: Int
    var appBreakdown: [String: Int]

    init(
        dateString: String,
        scrollMinutes: Int,
        tokensEarned: Int,
        tokensSpent: Int,
        questsCompleted: Int,
        appBreakdown: [String: Int] = [:]
    ) {
        self.dateString = dateString
        self.scrollMinutes = scrollMinutes
        self.tokensEarned = tokensEarned
        self.tokensSpent = tokensSpent
        self.questsCompleted = questsCompleted
        self.appBreakdown = appBreakdown
    }

    private enum CodingKeys: String, CodingKey {
        case dateString
        case scrollMinutes
        case tokensEarned
        case tokensSpent
        case questsCompleted
        case appBreakdown
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.dateString = try container.decode(String.self, forKey: .dateString)
        self.scrollMinutes = try container.decode(Int.self, forKey: .scrollMinutes)
        self.tokensEarned = try container.decode(Int.self, forKey: .tokensEarned)
        self.tokensSpent = try container.decode(Int.self, forKey: .tokensSpent)
        self.questsCompleted = try container.decode(Int.self, forKey: .questsCompleted)
        self.appBreakdown = try container.decodeIfPresent([String: Int].self, forKey: .appBreakdown) ?? [:]
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(dateString, forKey: .dateString)
        try container.encode(scrollMinutes, forKey: .scrollMinutes)
        try container.encode(tokensEarned, forKey: .tokensEarned)
        try container.encode(tokensSpent, forKey: .tokensSpent)
        try container.encode(questsCompleted, forKey: .questsCompleted)
        if !appBreakdown.isEmpty {
            try container.encode(appBreakdown, forKey: .appBreakdown)
        }
    }
}

struct QuestCompletion: Identifiable, Codable, Equatable {
    let id: UUID
    let questId: String
    let date: Date
    let category: QuestCategory
}

struct LoopLedgerEntry: Identifiable, Codable, Equatable {
    enum EntryType: String, Codable {
        case earn
        case spend
        case expire
    }

    let id: UUID
    let type: EntryType
    let amount: Int
    let date: Date
    let reason: String?
}

// MARK: - Helpers

extension Quest {
    static let defaults: [Quest] = [
        Quest(
            id: "social-voice-note",
            title: "Send a voice note to someone you like",
            description: "Pick anyone you like or miss. Send a short voice note. Hello is enough.",
            category: .social,
            tokenCost: 10,
            timeEstimateMinutes: 3
        ),
        Quest(
            id: "move-walk",
            title: "Walk around for 3 minutes",
            description: "Stand up and walk around your home or outside for a few minutes.",
            category: .move,
            tokenCost: 10,
            timeEstimateMinutes: 3
        ),
        Quest(
            id: "calm-breath",
            title: "Ten deep breaths away from your phone",
            description: "Put your phone down, sit or stand, and take ten slow breaths.",
            category: .calm,
            tokenCost: 5,
            timeEstimateMinutes: 2
        ),
        Quest(
            id: "move-stretch",
            title: "Stretch for five minutes",
            description: "Do a gentle stretch focusing on your neck, shoulders, and back.",
            category: .move,
            tokenCost: 12,
            timeEstimateMinutes: 5
        ),
        Quest(
            id: "social-text",
            title: "Send a quick check-in text",
            description: "Send a short message to someone you have not talked to in a while.",
            category: .social,
            tokenCost: 8,
            timeEstimateMinutes: 2
        ),
        Quest(
            id: "special-mini-adventure",
            title: "Plan a mini adventure",
            description: "Use 10 minutes to plan a small outing or treat for yourself or someone you care about.",
            category: .social,
            tokenCost: 20,
            timeEstimateMinutes: 10,
            isSpecial: true
        ),
        Quest(
            id: "special-focus-reset",
            title: "Focus reset ritual",
            description: "Put your phone away, brew tea or coffee, and journal three intentions for tomorrow.",
            category: .calm,
            tokenCost: 30,
            timeEstimateMinutes: 12,
            isSpecial: true
        )
    ]
}

extension DaySummary {
    static func empty(for date: Date) -> DaySummary {
        DaySummary(
            dateString: DateFormatter.yyyyMMdd.string(from: date),
            scrollMinutes: 0,
            tokensEarned: 0,
            tokensSpent: 0,
            questsCompleted: 0,
            appBreakdown: [:]
        )
    }
}

extension DateFormatter {
    static let yyyyMMdd: DateFormatter = {
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()
}

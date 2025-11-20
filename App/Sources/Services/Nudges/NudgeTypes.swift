import Foundation

enum NudgeType: String, Codable, CaseIterable, Identifiable {
    case conversion
    case streakRescue
    case tokenPile

    var id: String { rawValue }

    var copy: String {
        switch self {
        case .conversion:
            return "You have {tokens} Loops ready. Want a quick win?"
        case .streakRescue:
            return "Your streak is at {n}. One tiny quest keeps it alive."
        case .tokenPile:
            return "{tokens} Loops want to become wins this week."
        }
    }
}

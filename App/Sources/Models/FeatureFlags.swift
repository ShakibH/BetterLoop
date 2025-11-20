import Foundation

struct FeatureFlags: Codable, Equatable {
    var nudgesV2: Bool
    var tokenExpiry: Bool
    var buddyBeta: Bool
    var weeklyCard: Bool

    init(
        nudgesV2: Bool = false,
        tokenExpiry: Bool = true,
        buddyBeta: Bool = false,
        weeklyCard: Bool = true
    ) {
        self.nudgesV2 = nudgesV2
        self.tokenExpiry = tokenExpiry
        self.buddyBeta = buddyBeta
        self.weeklyCard = weeklyCard
    }
}

extension FeatureFlags {
    static let defaults = FeatureFlags()
}

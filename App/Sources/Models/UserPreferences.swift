import Foundation

struct UserPreferences: Codable, Equatable {
    var dailyLoopCap: Int
    var expiryDays: Int
    var conversionThresholdMinutes: Int
    var quietHoursStart: DateComponents
    var quietHoursEnd: DateComponents
    var nudgesEnabled: Nudges

    struct Nudges: Codable, Equatable {
        var conversion: Bool
        var streakRescue: Bool
        var tokenPile: Bool
    }

    init(
        dailyLoopCap: Int = 90,
        expiryDays: Int = 7,
        conversionThresholdMinutes: Int = 30,
        quietHoursStart: DateComponents = DateComponents(hour: 22),
        quietHoursEnd: DateComponents = DateComponents(hour: 7),
        nudgesEnabled: Nudges = Nudges(conversion: true, streakRescue: true, tokenPile: true)
    ) {
        self.dailyLoopCap = dailyLoopCap
        self.expiryDays = expiryDays
        self.conversionThresholdMinutes = conversionThresholdMinutes
        self.quietHoursStart = quietHoursStart
        self.quietHoursEnd = quietHoursEnd
        self.nudgesEnabled = nudgesEnabled
    }
}

extension UserPreferences {
    static let defaults = UserPreferences()
}

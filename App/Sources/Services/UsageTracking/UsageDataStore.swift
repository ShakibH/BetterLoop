import Foundation

/// Shared storage for usage data between the extension and main app
final class UsageDataStore {
    static let shared = UsageDataStore()
    
    private let appGroupIdentifier = "group.com.betterloop"
    private var userDefaults: UserDefaults? {
        UserDefaults(suiteName: appGroupIdentifier)
    }
    
    private let usageDataKey = "com.betterloop.usageData"
    private let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()
    
    struct UsageData: Codable {
        var dailyUsage: [String: Int] // [dateString: minutes]
        
        init(dailyUsage: [String: Int] = [:]) {
            self.dailyUsage = dailyUsage
        }
    }
    
    private init() {}
    
    func saveUsage(minutes: Int, for date: Date) {
        guard let defaults = userDefaults else { return }
        let dateString = dateFormatter.string(from: date)
        
        var data = loadUsageData()
        data.dailyUsage[dateString] = minutes
        
        if let encoded = try? JSONEncoder().encode(data) {
            defaults.set(encoded, forKey: usageDataKey)
            defaults.synchronize()
        }
    }
    
    func getUsage(for date: Date) -> Int {
        guard let defaults = userDefaults else { return 0 }
        let dateString = dateFormatter.string(from: date)
        let data = loadUsageData()
        return data.dailyUsage[dateString] ?? 0
    }
    
    private func loadUsageData() -> UsageData {
        guard let defaults = userDefaults,
              let data = defaults.data(forKey: usageDataKey),
              let usageData = try? JSONDecoder().decode(UsageData.self, from: data) else {
            return UsageData()
        }
        return usageData
    }
    
    func clearOldData(olderThan days: Int = 7) {
        guard let defaults = userDefaults else { return }
        let cutoffDate = Calendar.current.date(byAdding: .day, value: -days, to: Date()) ?? Date()
        var data = loadUsageData()
        
        data.dailyUsage = data.dailyUsage.filter { dateString, _ in
            guard let date = dateFormatter.date(from: dateString) else { return false }
            return date >= cutoffDate
        }
        
        if let encoded = try? JSONEncoder().encode(data) {
            defaults.set(encoded, forKey: usageDataKey)
            defaults.synchronize()
        }
    }
}


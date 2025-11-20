import Foundation

// Import frameworks - they're available on iOS 16+ and we target iOS 17.0
import FamilyControls
import DeviceActivity

protocol UsageTrackingService {
    func requestPermissionIfNeeded(completion: @escaping (Bool) -> Void)
    func fetchTodayUsage(for bundleIds: [String], completion: @escaping (Int) -> Void)
}

// MARK: - Screen Time Implementation

@available(iOS 16.0, *)
final class ScreenTimeUsageTrackingService: UsageTrackingService {
    private let authorizationCenter = AuthorizationCenter.shared
    private let queue = DispatchQueue(label: "com.betterloop.usageTracking")
    private var simulatedMinutes: Int = 25

    func requestPermissionIfNeeded(completion: @escaping (Bool) -> Void) {
        Task {
            do {
                if authorizationCenter.authorizationStatus == .approved {
                    completion(true)
                    return
                }
                try await authorizationCenter.requestAuthorization(for: .individual)
                completion(authorizationCenter.authorizationStatus == .approved)
            } catch {
                #if DEBUG
                print("ScreenTime permission error:", error)
                #endif
                completion(false)
            }
        }
    }

    func fetchTodayUsage(for bundleIds: [String], completion: @escaping (Int) -> Void) {
        Task { @MainActor in
            guard authorizationCenter.authorizationStatus == .approved else {
                #if DEBUG
                print("ScreenTime not authorized - returning 0")
                #endif
                completion(0)
                return
            }

            // Create application tokens from bundle IDs
            var tokens: Set<ApplicationToken> = []
            for bundleId in bundleIds {
                do {
                    let token = try ApplicationToken(bundleIdentifier: bundleId)
                    tokens.insert(token)
                } catch {
                    #if DEBUG
                    print("Failed to create token for \(bundleId): \(error)")
                    #endif
                }
            }

            guard !tokens.isEmpty else {
                #if DEBUG
                print("No valid application tokens found")
                #endif
                completion(0)
                return
            }

            // Start/refresh DeviceActivity monitoring for these tokens
            if #available(iOS 16.0, *) {
                do {
                    try await DeviceActivityMonitorService.shared.startMonitoring(trackedAppTokens: tokens)
                } catch {
                    #if DEBUG
                    print("Failed to start DeviceActivity monitoring: \(error)")
                    #endif
                }
            }

            // Query usage from UsageDataStore (populated by extension or periodic updates)
            let dataStore = UsageDataStore.shared
            let todayUsage = dataStore.getUsage(for: Date())
            
            if todayUsage > 0 {
                completion(todayUsage)
                return
            }
            
            // If no stored data, try to query using DeviceActivityReport
            // This is a fallback - the extension should populate UsageDataStore
            if #available(iOS 16.0, *) {
                let usage = await queryDeviceActivityUsage(for: tokens)
                if usage > 0 {
                    dataStore.saveUsage(minutes: usage, for: Date())
                    completion(usage)
                    return
                }
            }
            
            // Return 0 if no usage data found
            completion(0)
        }
    }
    
    @available(iOS 16.0, *)
    private func queryDeviceActivityUsage(for tokens: Set<ApplicationToken>) async -> Int {
        // This is a simplified query - in a full implementation,
        // you'd use DeviceActivityReport.makeReport() with a report extension
        // For v0.2, we'll rely on the extension to populate UsageDataStore
        // and periodic background updates
        
        // For now, return 0 - extension should populate UsageDataStore
        return 0
    }
}

// MARK: - Preview Helpers

final class MockUsageTrackingService: UsageTrackingService {
    private let minutes: Int

    init(minutes: Int) {
        self.minutes = minutes
    }

    func requestPermissionIfNeeded(completion: @escaping (Bool) -> Void) {
        completion(true)
    }

    func fetchTodayUsage(for bundleIds: [String], completion: @escaping (Int) -> Void) {
        completion(minutes)
    }
}

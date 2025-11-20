import Foundation

// Import frameworks - they're available on iOS 16+ and we target iOS 17.0
import FamilyControls
import DeviceActivity

/// Service for managing DeviceActivity monitoring
@available(iOS 16.0, *)
final class DeviceActivityMonitorService {
    static let shared = DeviceActivityMonitorService()
    
    private let activityCenter = DeviceActivityCenter()
    private let calendar = Calendar(identifier: .gregorian)
    private let activityName = DeviceActivityName("usageMonitoring")
    private let dataStore = UsageDataStore.shared
    
    private init() {}
    
    /// Start monitoring for tracked apps
    func startMonitoring(trackedAppTokens: Set<ApplicationToken>) async throws {
        // Stop existing monitoring if any
        await stopMonitoring()
        
        // Create a schedule that runs every day from midnight to midnight
        // This ensures continuous monitoring
        let schedule = DeviceActivitySchedule(
            intervalStart: DateComponents(hour: 0, minute: 0),
            intervalEnd: DateComponents(hour: 23, minute: 59),
            repeats: true
        )
        
        // Start monitoring
        // Note: DeviceActivityCenter doesn't take a filter parameter
        // App filtering is handled via FamilyActivityPicker and stored in ManagedSettings
        try await activityCenter.startMonitoring(
            activityName,
            during: schedule,
            events: []
        )
        
        #if DEBUG
        print("DeviceActivity monitoring started")
        #endif
    }
    
    /// Stop monitoring
    func stopMonitoring() async {
        await activityCenter.stopMonitoring([activityName])
        #if DEBUG
        print("DeviceActivity monitoring stopped")
        #endif
    }
    
    /// Refresh monitoring for new app selection
    func refreshMonitoring(trackedAppTokens: Set<ApplicationToken>) async {
        do {
            try await startMonitoring(trackedAppTokens: trackedAppTokens)
        } catch {
            #if DEBUG
            print("Failed to refresh monitoring: \(error)")
            #endif
        }
    }
}

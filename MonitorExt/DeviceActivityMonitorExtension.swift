//
//  DeviceActivityMonitorExtension.swift
//  MonitorExt
//
//  Created by Shak Hamden on 2025-11-12.
//

import DeviceActivity
import Foundation

// DeviceActivityName for BetterLoop usage monitoring
extension DeviceActivityName {
    static let usageMonitoring = Self("usageMonitoring")
}

// DeviceActivityEvent for usage tracking
extension DeviceActivityEvent.Name {
    static let usageThreshold = Self("usageThreshold")
}

// Make sure that your class name matches the NSExtensionPrincipalClass in your Info.plist.
class DeviceActivityMonitorExtension: DeviceActivityMonitor {
    private let dataStore = UsageDataStore.shared
    private let calendar = Calendar(identifier: .gregorian)
    
    override func intervalDidStart(for activity: DeviceActivityName) {
        super.intervalDidStart(for: activity)
        
        // When monitoring interval starts, we can initialize tracking
        if activity == .usageMonitoring {
            // Interval started - usage monitoring is active
            #if DEBUG
            print("DeviceActivityMonitor: Usage monitoring interval started")
            #endif
        }
    }
    
    override func intervalDidEnd(for activity: DeviceActivityName) {
        super.intervalDidEnd(for: activity)
        
        // When monitoring interval ends, collect and store usage data
        if activity == .usageMonitoring {
            Task {
                await collectAndStoreUsage()
            }
        }
    }
    
    /// Collect usage data and store it in UsageDataStore
    private func collectAndStoreUsage() async {
        let now = Date()
        let startOfDay = calendar.startOfDay(for: now)
        
        // Query usage for today using DeviceActivityReport
        // Note: To actually query usage, we need a DeviceActivityReportExtension
        // For v0.2, the extension will be called during intervals,
        // and the main app will query usage using DeviceActivityReport
        
        // Store placeholder - actual implementation would query DeviceActivityReport here
        // For now, the main app's periodic queries will populate UsageDataStore
        #if DEBUG
        print("DeviceActivityMonitor: Collecting usage data")
        #endif
    }
    
    override func eventDidReachThreshold(_ event: DeviceActivityEvent.Name, activity: DeviceActivityName) {
        super.eventDidReachThreshold(event, activity: activity)
        
        // Handle threshold reached events if needed
        if activity == .usageMonitoring {
            #if DEBUG
            print("DeviceActivityMonitor: Usage threshold reached")
            #endif
        }
    }
    
    override func intervalWillStartWarning(for activity: DeviceActivityName) {
        super.intervalWillStartWarning(for: activity)
        
        // Optional: Show warning before interval starts
    }
    
    override func intervalWillEndWarning(for activity: DeviceActivityName) {
        super.intervalWillEndWarning(for: activity)
        
        // Optional: Show warning before interval ends
    }
    
    override func eventWillReachThresholdWarning(_ event: DeviceActivityEvent.Name, activity: DeviceActivityName) {
        super.eventWillReachThresholdWarning(event, activity: activity)
        
        // Optional: Show warning before threshold is reached
    }
}

import SwiftUI

struct SettingsScreen: View {
    @EnvironmentObject private var appState: BetterLoopAppState
    @State private var showFocusPicker = false
    @State private var isRequestingNudgePermission = false
    @State private var permissionStatusMessage: String?

    private struct AppOption: Identifiable {
        let id = UUID()
        let name: String
        let bundleId: String
    }

    private let appOptions: [AppOption] = [
        AppOption(name: "TikTok", bundleId: "com.zhiliaoapp.musically"),
        AppOption(name: "Instagram", bundleId: "com.burbn.instagram"),
        AppOption(name: "YouTube", bundleId: "com.google.ios.youtube")
    ]

    private let calendar = Calendar(identifier: .gregorian)

    var body: some View {
        NavigationStack {
            Form {
                focusSection
                loopSettingsSection
                nudgesSection
                trackedAppsSection
                testModeSection
                notificationsSection
                aboutSection
            }
            .scrollContentBackground(.hidden)
            .background(BetterLoopTheme.Colors.background)
            .navigationTitle("Settings")
        }
    }

    private var focusSection: some View {
        Section("Focus") {
            Button {
                showFocusPicker = true
            } label: {
                HStack {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Current Focus")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundStyle(BetterLoopTheme.Colors.primaryText)
                        Text(appState.focus.displayName)
                            .font(.system(size: 15))
                            .foregroundStyle(BetterLoopTheme.Colors.secondaryText)
                    }
                    Spacer()
                    Text("Change")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(BetterLoopTheme.Colors.accent)
                }
            }
        }
        .sheet(isPresented: $showFocusPicker) {
            FocusPicker(selected: appState.focus) { newFocus in
                appState.updateFocus(newFocus)
                showFocusPicker = false
            }
            .presentationDetents([.fraction(0.45)])
        }
    }

    private var loopSettingsSection: some View {
        Section("Loops") {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("Daily cap")
                        .foregroundStyle(BetterLoopTheme.Colors.primaryText)
                    Spacer()
                    Text("\(appState.userPreferences.dailyLoopCap)" )
                        .foregroundStyle(BetterLoopTheme.Colors.secondaryText)
                }
                Slider(
                    value: Binding(
                        get: { Double(appState.userPreferences.dailyLoopCap) },
                        set: { newValue in
                            let intValue = Int(newValue.rounded())
                            appState.updateUserPreferences { prefs in
                                prefs.dailyLoopCap = intValue
                            }
                        }
                    ),
                    in: 30...180,
                    step: 10
                )
                .tint(BetterLoopTheme.Colors.accent)
            }

            Picker("Loop expiry", selection: Binding(
                get: { appState.userPreferences.expiryDays },
                set: { newValue in
                    appState.updateUserPreferences { prefs in
                        prefs.expiryDays = newValue
                    }
                }
            )) {
                Text("Never").tag(0)
                Text("7 days").tag(7)
                Text("14 days").tag(14)
            }
            .pickerStyle(.segmented)

            Text("Loops beyond the window quietly expire so your stash stays fresh.")
                .font(.system(size: 13))
                .foregroundStyle(BetterLoopTheme.Colors.secondaryText)
        }
    }

    private var nudgesSection: some View {
        Section("Nudges") {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("Conversion threshold")
                        .foregroundStyle(BetterLoopTheme.Colors.primaryText)
                    Spacer()
                    Text("\(appState.userPreferences.conversionThresholdMinutes) min")
                        .foregroundStyle(BetterLoopTheme.Colors.secondaryText)
                }
                Slider(
                    value: Binding(
                        get: { Double(appState.userPreferences.conversionThresholdMinutes) },
                        set: { newValue in
                            appState.updateUserPreferences { prefs in
                                prefs.conversionThresholdMinutes = Int(newValue.rounded())
                            }
                        }
                    ),
                    in: 10...120,
                    step: 5
                )
                .tint(BetterLoopTheme.Colors.accent)
                Text("We nudge once you’ve scrolled past this many minutes in a day.")
                    .font(.system(size: 13))
                    .foregroundStyle(BetterLoopTheme.Colors.secondaryText)
            }

            Toggle(isOn: Binding(
                get: { appState.userPreferences.nudgesEnabled.conversion },
                set: { newValue in
                    appState.updateUserPreferences { prefs in
                        prefs.nudgesEnabled.conversion = newValue
                    }
                }
            )) {
                Text("Conversion nudge")
                    .foregroundStyle(BetterLoopTheme.Colors.primaryText)
            }
            .tint(BetterLoopTheme.Colors.accent)

            Toggle(isOn: Binding(
                get: { appState.userPreferences.nudgesEnabled.streakRescue },
                set: { newValue in
                    appState.updateUserPreferences { prefs in
                        prefs.nudgesEnabled.streakRescue = newValue
                    }
                }
            )) {
                Text("Streak rescue")
                    .foregroundStyle(BetterLoopTheme.Colors.primaryText)
            }
            .tint(BetterLoopTheme.Colors.accent)

            Toggle(isOn: Binding(
                get: { appState.userPreferences.nudgesEnabled.tokenPile },
                set: { newValue in
                    appState.updateUserPreferences { prefs in
                        prefs.nudgesEnabled.tokenPile = newValue
                    }
                }
            )) {
                Text("Token pile reminder")
                    .foregroundStyle(BetterLoopTheme.Colors.primaryText)
            }
            .tint(BetterLoopTheme.Colors.accent)

            VStack(alignment: .leading, spacing: 8) {
                Text("Quiet hours")
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(BetterLoopTheme.Colors.primaryText)
                HStack(spacing: 12) {
                    DatePicker(
                        "Start",
                        selection: Binding(
                            get: { date(from: appState.userPreferences.quietHoursStart) },
                            set: { newValue in
                                appState.updateUserPreferences { prefs in
                                    prefs.quietHoursStart = components(from: newValue)
                                }
                            }
                        ),
                        displayedComponents: [.hourAndMinute]
                    )
                    .labelsHidden()
                    DatePicker(
                        "End",
                        selection: Binding(
                            get: { date(from: appState.userPreferences.quietHoursEnd) },
                            set: { newValue in
                                appState.updateUserPreferences { prefs in
                                    prefs.quietHoursEnd = components(from: newValue)
                                }
                            }
                        ),
                        displayedComponents: [.hourAndMinute]
                    )
                    .labelsHidden()
                }
                Text("We avoid nudges between these times.")
                    .font(.system(size: 13))
                    .foregroundStyle(BetterLoopTheme.Colors.secondaryText)
            }

            Button(action: requestNudgePermission) {
                if isRequestingNudgePermission {
                    ProgressView()
                        .progressViewStyle(.circular)
                } else {
                    Text("Refresh notification permission")
                        .font(.system(size: 15, weight: .semibold))
                        .frame(maxWidth: .infinity)
                }
            }
            .padding(.vertical, 6)

            if let message = permissionStatusMessage {
                Text(message)
                    .font(.system(size: 13))
                    .foregroundStyle(BetterLoopTheme.Colors.secondaryText)
            }
        }
    }

    private var testModeSection: some View {
        #if DEBUG
        return Section("Test Mode") {
            VStack(alignment: .leading, spacing: 8) {
                Text("Manual scroll time entry")
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(BetterLoopTheme.Colors.primaryText)
                HStack {
                    Stepper(
                        "Minutes",
                        value: Binding(
                            get: { appState.todaySummary.scrollMinutes },
                            set: { newValue in
                                appState.setTestScrollTime(newValue)
                            }
                        ),
                        in: 0...180
                    )
                    .labelsHidden()
                    Text("\(appState.todaySummary.scrollMinutes) min")
                        .foregroundStyle(BetterLoopTheme.Colors.secondaryText)
                        .frame(width: 60, alignment: .trailing)
                }
                Text("For v0.2, real Screen Time usage requires a DeviceActivity extension. Use this to test the app.")
                    .font(.system(size: 13))
                    .foregroundStyle(BetterLoopTheme.Colors.secondaryText)
            }
        }
        #else
        return Section("Test Mode") {
            EmptyView()
        }
        #endif
    }

    private var trackedAppsSection: some View {
        Section("Tracked Apps") {
            ForEach(appOptions) { option in
                Toggle(isOn: Binding(
                    get: { appState.trackedApps.contains(option.bundleId) },
                    set: { appState.updateTrackedApp(option.bundleId, isEnabled: $0) }
                )) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(option.name)
                            .foregroundStyle(BetterLoopTheme.Colors.primaryText)
                        Text(option.bundleId)
                            .font(.system(size: 13))
                            .foregroundStyle(BetterLoopTheme.Colors.secondaryText)
                    }
                }
                .tint(BetterLoopTheme.Colors.accent)
            }
        }
    }

    private var notificationsSection: some View {
        Section("Notifications") {
            Toggle(isOn: Binding(
                get: { appState.notificationsEnabled },
                set: { appState.updateNotificationsEnabled($0) }
            )) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Daily Reminders")
                        .foregroundStyle(BetterLoopTheme.Colors.primaryText)
                    Text("Get reminded to complete quests")
                        .font(.system(size: 13))
                        .foregroundStyle(BetterLoopTheme.Colors.secondaryText)
                }
            }
            .tint(BetterLoopTheme.Colors.accent)
            Text("Reminders configuration is coming soon in v0.2")
                .font(.system(size: 13))
                .foregroundStyle(BetterLoopTheme.Colors.secondaryText)
        }
    }

    private var aboutSection: some View {
        Section("About") {
            VStack(alignment: .leading, spacing: 6) {
                Text("BetterLoop v0.1")
                    .foregroundStyle(BetterLoopTheme.Colors.primaryText)
                Text("Built to turn doom-scroll time into small, good actions.")
                    .font(.system(size: 13))
                    .foregroundStyle(BetterLoopTheme.Colors.secondaryText)
            }
        }
    }

    private func date(from components: DateComponents) -> Date {
        var base = calendar.dateComponents([.year, .month, .day], from: Date())
        base.hour = components.hour ?? 0
        base.minute = components.minute ?? 0
        return calendar.date(from: base) ?? Date()
    }

    private func components(from date: Date) -> DateComponents {
        calendar.dateComponents([.hour, .minute], from: date)
    }

    private func requestNudgePermission() {
        isRequestingNudgePermission = true
        Task {
            let granted = await NudgeManager.shared.refreshPermissions()
            await MainActor.run {
                permissionStatusMessage = granted ? "Notifications are on." : "Notifications are disabled. Enable them in Settings."
                isRequestingNudgePermission = false
            }
        }
    }
}

private struct FocusPicker: View {
    @State private var selected: BetterLoopFocus
    var onSelect: (BetterLoopFocus) -> Void

    init(selected: BetterLoopFocus, onSelect: @escaping (BetterLoopFocus) -> Void) {
        _selected = State(initialValue: selected)
        self.onSelect = onSelect
    }

    var body: some View {
        NavigationStack {
            List {
                ForEach(BetterLoopFocus.allCases) { focus in
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(focus.displayName)
                                .foregroundStyle(BetterLoopTheme.Colors.primaryText)
                            Text(focus.description)
                                .font(.system(size: 14))
                                .foregroundStyle(BetterLoopTheme.Colors.secondaryText)
                        }
                        Spacer()
                        if selected == focus {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundStyle(BetterLoopTheme.Colors.accent)
                        }
                    }
                    .contentShape(Rectangle())
                    .onTapGesture {
                        selected = focus
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(BetterLoopTheme.Colors.background)
            .navigationTitle("Focus")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        onSelect(selected)
                    }
                }
            }
        }
    }
}

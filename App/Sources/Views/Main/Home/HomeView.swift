import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var appState: BetterLoopAppState
    @State private var isRefreshingUsage = false
    @State private var showPermissionHint = false

    private let timeFormatter: DateComponentsFormatter = {
        let formatter = DateComponentsFormatter()
        formatter.allowedUnits = [.hour, .minute]
        formatter.unitsStyle = .short
        formatter.zeroFormattingBehavior = [.pad]
        return formatter
    }()

    private let weekdayFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale.current
        formatter.dateFormat = "EEE"
        return formatter
    }()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    tokenCard
                    if let expiring = appState.tokensExpiringSoon {
                        ExpiringLoopsPill(expiring: expiring)
                    }
                    if appState.featureFlags.weeklyCard, let summary = appState.weeklySummary {
                        WeeklySummaryCard(summary: summary, timeFormatter: timeFormatter)
                        HighlightsRow(summary: summary, weekdayFormatter: weekdayFormatter)
                    }
                    statsGrid
                    permissionNotice
                    NavigationLink {
                        QuestListView()
                            .environmentObject(appState)
                    } label: {
                        Text("Use tokens on a quest")
                            .font(.system(size: 20, weight: .semibold))
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(BetterLoopTheme.Colors.accent)
                            .foregroundStyle(Color.white)
                            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                    }
                }
                .padding(.horizontal, 24)
                .padding(.top, 32)
                .padding(.bottom, 48)
            }
            .background(BetterLoopTheme.Colors.background)
            .scrollIndicators(.hidden)
            .navigationTitle("")
            .toolbar { ToolbarItem(placement: .principal) { homeTitle } }
            .task { await refreshUsage() }
            .refreshable { await refreshUsage() }
        }
    }

    private var homeTitle: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Today")
                .font(.system(size: 34, weight: .bold))
                .foregroundStyle(BetterLoopTheme.Colors.primaryText)
            Text(Date.now.formatted(date: .long, time: .omitted))
                .font(.system(size: 16, weight: .medium))
                .foregroundStyle(BetterLoopTheme.Colors.secondaryText)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var tokenCard: some View {
        HStack {
            VStack(alignment: .leading, spacing: 8) {
                Text("Loops available")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundStyle(BetterLoopTheme.Colors.secondaryText)
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text("\(appState.availableTokens)")
                        .font(.system(size: 44, weight: .bold))
                        .foregroundStyle(BetterLoopTheme.Colors.accent)
                    if isRefreshingUsage {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: BetterLoopTheme.Colors.accent))
                    }
                }
                Text("From \(appState.todaySummary.scrollMinutes) minutes in your scroll apps")
                    .font(.system(size: 16))
                    .foregroundStyle(BetterLoopTheme.Colors.secondaryText)
            }
            Spacer()
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(BetterLoopTheme.Colors.card.opacity(0.75))
        )
    }

    private var statsGrid: some View {
        HStack(spacing: 16) {
            statCard(title: "Quests today", value: appState.todaySummary.questsCompleted.description, icon: "target")
            statCard(title: "Day streak", value: appState.streakDays.description, icon: "flame.fill")
        }
    }

    private func statCard(title: String, value: String, icon: String) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Image(systemName: icon)
                .foregroundStyle(BetterLoopTheme.Colors.calmAccent)
                .font(.system(size: 22, weight: .semibold))
            Text(title)
                .font(.system(size: 16, weight: .medium))
                .foregroundStyle(BetterLoopTheme.Colors.secondaryText)
            Text(value)
                .font(.system(size: 28, weight: .bold))
                .foregroundStyle(BetterLoopTheme.Colors.primaryText)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(BetterLoopTheme.Colors.card.opacity(0.6))
        )
    }

    private var permissionNotice: some View {
        Group {
            if showPermissionHint {
                VStack(alignment: .leading, spacing: 12) {
                    HStack(alignment: .top, spacing: 12) {
                        Image(systemName: "info.circle")
                            .foregroundStyle(BetterLoopTheme.Colors.warning)
                            .font(.system(size: 20, weight: .medium))
                        Text("BetterLoop cannot read your usage yet. For v0.2, Screen Time usage requires a DeviceActivity extension which is currently disabled. To test the app, scroll time is simulated.")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundStyle(BetterLoopTheme.Colors.secondaryText)
                            .multilineTextAlignment(.leading)
                        Spacer()
                    }
                    #if DEBUG
                    Button(action: {
                        appState.setTestScrollTime(45)
                        showPermissionHint = false
                    }) {
                        Text("Add 45 min test scroll time (debug)")
                            .font(.system(size: 14, weight: .semibold))
                            .padding(.vertical, 8)
                            .padding(.horizontal, 12)
                            .background(BetterLoopTheme.Colors.accent.opacity(0.2))
                            .foregroundStyle(BetterLoopTheme.Colors.accent)
                            .clipShape(Capsule())
                    }
                    #endif
                }
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .fill(BetterLoopTheme.Colors.card.opacity(0.5))
                        .overlay(
                            RoundedRectangle(cornerRadius: 20, style: .continuous)
                                .stroke(BetterLoopTheme.Colors.warning.opacity(0.4), lineWidth: 1)
                        )
                )
            }
        }
    }

    private func refreshUsage() async {
        guard !isRefreshingUsage else { return }
        isRefreshingUsage = true
        await appState.refreshUsage()
        await MainActor.run {
            showPermissionHint = appState.todaySummary.scrollMinutes == 0 && !appState.trackedApps.isEmpty
            isRefreshingUsage = false
        }
    }
}

private struct WeeklySummaryCard: View {
    let summary: WeeklySummary
    let timeFormatter: DateComponentsFormatter

    private func formattedDuration(minutes: Int) -> String {
        let seconds = Double(minutes * 60)
        return timeFormatter.string(from: seconds) ?? "0m"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Weekly wins")
                .font(.system(size: 18, weight: .medium))
                .foregroundStyle(BetterLoopTheme.Colors.secondaryText)
            Text("This week you turned \(formattedDuration(minutes: summary.totalScrollMinutes)) of scroll into \(summary.totalQuests) wins.")
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(BetterLoopTheme.Colors.primaryText)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(BetterLoopTheme.Colors.card.opacity(0.75))
        )
    }
}

private struct HighlightsRow: View {
    let summary: WeeklySummary
    let weekdayFormatter: DateFormatter

    var body: some View {
        HStack(spacing: 12) {
            if let category = summary.mostCommonCategory {
                HighlightChip(icon: "sparkles", title: "Most common", value: category.displayName)
            }
            if let bestDay = summary.bestDay {
                let dayLabel = weekdayFormatter.string(from: bestDay.date)
                HighlightChip(icon: "calendar", title: "Best day", value: dayLabel)
            }
            Spacer(minLength: 0)
        }
    }
}

private struct HighlightChip: View {
    let icon: String
    let title: String
    let value: String

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .semibold))
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 12, weight: .medium))
                Text(value)
                    .font(.system(size: 14, weight: .semibold))
            }
        }
        .foregroundStyle(BetterLoopTheme.Colors.primaryText)
        .padding(.vertical, 8)
        .padding(.horizontal, 12)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(BetterLoopTheme.Colors.card.opacity(0.6))
        )
    }
}

private struct ExpiringLoopsPill: View {
    let expiring: (amount: Int, daysRemaining: Int)

    private var message: String {
        if expiring.daysRemaining == 0 {
            return "\(expiring.amount) Loops expire today. Turn a few into a win."
        } else if expiring.daysRemaining == 1 {
            return "\(expiring.amount) Loops expire in 1 day. Turn a few into a win."
        } else {
            return "\(expiring.amount) Loops expire in \(expiring.daysRemaining) days. Turn a few into a win."
        }
    }

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "hourglass")
                .font(.system(size: 16, weight: .semibold))
            Text(message)
                .font(.system(size: 15, weight: .semibold))
                .multilineTextAlignment(.leading)
        }
        .foregroundStyle(BetterLoopTheme.Colors.accent)
        .padding(.vertical, 12)
        .padding(.horizontal, 16)
        .background(
            Capsule(style: .continuous)
                .fill(BetterLoopTheme.Colors.card.opacity(0.6))
        )
    }
}

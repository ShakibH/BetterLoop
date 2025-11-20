import SwiftUI

struct ProgressScreen: View {
    @EnvironmentObject private var appState: BetterLoopAppState
    @State private var selectedQuest: Quest?

    private var recentSummaries: [DaySummary] {
        let last7 = appState.daySummaries.prefix(7)
        return Array(last7)
    }

    private var historyCompletions: [QuestCompletion] {
        appState.lastTenCompletions
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    streakCard
                    weeklySummary
                    historyList
                }
                .padding(.horizontal, 24)
                .padding(.top, 32)
                .padding(.bottom, 48)
            }
            .background(BetterLoopTheme.Colors.background)
            .navigationTitle("Progress")
            .sheet(item: $selectedQuest) { quest in
                QuestDetailView(quest: quest)
                    .environmentObject(appState)
            }
        }
    }

    private var streakCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Current streak")
                .font(.system(size: 18, weight: .medium))
                .foregroundStyle(BetterLoopTheme.Colors.secondaryText)
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text("\(appState.streakDays)")
                    .font(.system(size: 42, weight: .bold))
                    .foregroundStyle(BetterLoopTheme.Colors.accent)
                Text("days")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(BetterLoopTheme.Colors.secondaryText)
            }
            Text(appState.streakDays > 0 ? "Keep it going!" : "Start your streak by completing a quest.")
                .font(.system(size: 16))
                .foregroundStyle(BetterLoopTheme.Colors.secondaryText)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(BetterLoopTheme.Colors.card.opacity(0.75))
        )
    }

    private var weeklySummary: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("This week")
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(BetterLoopTheme.Colors.primaryText)
            if recentSummaries.isEmpty {
                Text("No quests yet. Complete one to see your progress here.")
                    .font(.system(size: 16))
                    .foregroundStyle(BetterLoopTheme.Colors.secondaryText)
            } else {
                ForEach(recentSummaries) { summary in
                    HStack {
                        Text(formattedWeekday(from: summary.dateString))
                            .font(.system(size: 16, weight: .medium))
                            .foregroundStyle(BetterLoopTheme.Colors.secondaryText)
                        Spacer()
                        Text("\(summary.questsCompleted) quest\(summary.questsCompleted == 1 ? "" : "s")")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(BetterLoopTheme.Colors.primaryText)
                    }
                    .padding(.vertical, 6)
                    Divider()
                        .overlay(BetterLoopTheme.Colors.divider)
                }
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(BetterLoopTheme.Colors.card.opacity(0.65))
        )
    }

    private var historyList: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("History")
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(BetterLoopTheme.Colors.primaryText)

            if historyCompletions.isEmpty {
                Text("No completions yet. Start your first quest!")
                    .font(.system(size: 16))
                    .foregroundStyle(BetterLoopTheme.Colors.secondaryText)
            } else {
                ForEach(historyCompletions) { completion in
                    if let quest = appState.allQuests.first(where: { $0.id == completion.questId }) {
                        Button {
                            selectedQuest = quest
                        } label: {
                            VStack(alignment: .leading, spacing: 6) {
                                HStack {
                                    Text(quest.title)
                                        .font(.system(size: 17, weight: .semibold))
                                        .foregroundStyle(BetterLoopTheme.Colors.primaryText)
                                    Spacer()
                                    Image(systemName: "arrow.turn.down.right")
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundStyle(BetterLoopTheme.Colors.secondaryText)
                                }
                                HStack(spacing: 12) {
                                    Text(completion.date, style: .date)
                                        .font(.system(size: 15))
                                        .foregroundStyle(BetterLoopTheme.Colors.secondaryText)
                                    Text(completion.date, style: .time)
                                        .font(.system(size: 15))
                                        .foregroundStyle(BetterLoopTheme.Colors.secondaryText.opacity(0.85))
                                    Text(quest.category.displayName)
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundStyle(color(for: quest.category))
                                        .padding(.vertical, 4)
                                        .padding(.horizontal, 8)
                                        .background(
                                            Capsule(style: .continuous)
                                                .fill(color(for: quest.category).opacity(0.15))
                                        )
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.vertical, 4)
                        }
                        .buttonStyle(.plain)

                        if completion.id != historyCompletions.last?.id {
                            Divider()
                                .overlay(BetterLoopTheme.Colors.divider)
                        }
                    }
                }
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(BetterLoopTheme.Colors.card.opacity(0.65))
        )
    }

    private func formattedWeekday(from dateString: String) -> String {
        guard let date = DateFormatter.yyyyMMdd.date(from: dateString) else { return dateString }
        return date.formatted(.dateTime.weekday(.abbreviated))
    }

    private func color(for category: QuestCategory) -> Color {
        switch category {
        case .social: return BetterLoopTheme.Colors.accent
        case .move: return Color(hex: "1CDBA3")
        case .calm: return BetterLoopTheme.Colors.calmAccent
        }
    }
}

import SwiftUI

struct QuestListView: View {
    @EnvironmentObject private var appState: BetterLoopAppState
    @State private var filter: QuestFilter = .all
    @State private var selectedQuest: Quest?

    enum QuestFilter: String, CaseIterable, Identifiable {
        case all
        case special
        case social
        case move
        case calm

        var id: String { rawValue }

        var title: String {
            switch self {
            case .all: return "All"
            case .special: return "Special"
            case .social: return "Social"
            case .move: return "Move"
            case .calm: return "Calm"
            }
        }

        func matches(_ quest: Quest) -> Bool {
            switch self {
            case .all: return true
            case .special: return quest.isSpecial
            case .social: return quest.category == .social && !quest.isSpecial
            case .move: return quest.category == .move && !quest.isSpecial
            case .calm: return quest.category == .calm && !quest.isSpecial
            }
        }
    }

    private var filteredQuests: [Quest] {
        appState.allQuests.filter { filter.matches($0) }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    tokenBanner
                    filterPicker
                    LazyVStack(spacing: 16) {
                        ForEach(filteredQuests) { quest in
                            Button {
                                selectedQuest = quest
                            } label: {
                                QuestCardView(quest: quest)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(.horizontal, 24)
                .padding(.top, 24)
                .padding(.bottom, 48)
            }
            .background(BetterLoopTheme.Colors.background)
            .navigationTitle("Quests")
            .sheet(item: $selectedQuest) { quest in
                QuestDetailView(quest: quest)
                    .environmentObject(appState)
            }
        }
    }

    private var tokenBanner: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("You have \(appState.availableTokens) tokens")
                .font(.system(size: 24, weight: .bold))
                .foregroundStyle(BetterLoopTheme.Colors.accent)
            Text("Pick a quest and turn those minutes into something good.")
                .font(.system(size: 16))
                .foregroundStyle(BetterLoopTheme.Colors.secondaryText)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(BetterLoopTheme.Colors.card.opacity(0.75))
        )
    }

    private var filterPicker: some View {
        HStack(spacing: 8) {
            ForEach(QuestFilter.allCases) { item in
                Button {
                    withAnimation(.spring(response: 0.25, dampingFraction: 0.8)) {
                        filter = item
                    }
                } label: {
                    Text(item.title)
                        .font(.system(size: 15, weight: .semibold))
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                        .padding(.vertical, 8)
                        .padding(.horizontal, 14)
                        .background(
                            Capsule(style: .continuous)
                                .fill(filter == item ? BetterLoopTheme.Colors.accent.opacity(0.2) : Color.clear)
                        )
                        .overlay(
                            Capsule(style: .continuous)
                                .stroke(filter == item ? BetterLoopTheme.Colors.accent : BetterLoopTheme.Colors.divider, lineWidth: 1)
                        )
                        .foregroundStyle(filter == item ? BetterLoopTheme.Colors.accent : BetterLoopTheme.Colors.secondaryText)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct QuestCardView: View {
    let quest: Quest

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(quest.title)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(BetterLoopTheme.Colors.primaryText)
                Spacer()
                if quest.isSpecial {
                    Text("SPECIAL")
                        .font(.system(size: 12, weight: .heavy))
                        .padding(.vertical, 4)
                        .padding(.horizontal, 8)
                        .background(
                            Capsule(style: .continuous)
                                .fill(BetterLoopTheme.Colors.accent.opacity(0.2))
                        )
                        .foregroundStyle(BetterLoopTheme.Colors.accent)
                } else {
                    categoryChip
                }
            }
            Text(quest.description)
                .font(.system(size: 16))
                .foregroundStyle(BetterLoopTheme.Colors.secondaryText)
            HStack(spacing: 16) {
                Label("\(quest.tokenCost) tokens", systemImage: "circle.hexagonpath")
                    .font(.system(size: 15, weight: .medium))
                Label("\(quest.timeEstimateMinutes) min", systemImage: "clock")
                    .font(.system(size: 15, weight: .medium))
            }
            .foregroundStyle(BetterLoopTheme.Colors.secondaryText)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: quest.isSpecial ? 28 : 24, style: .continuous)
                .fill(BetterLoopTheme.Colors.card.opacity(quest.isSpecial ? 0.85 : 0.7))
        )
    }

    private var categoryChip: some View {
        Text(quest.category.displayName.uppercased())
            .font(.system(size: 13, weight: .bold))
            .padding(.vertical, 6)
            .padding(.horizontal, 10)
            .background(
                Capsule(style: .continuous)
                    .fill(colorForCategory.opacity(0.2))
            )
            .foregroundStyle(colorForCategory)
    }

    private var colorForCategory: Color {
        switch quest.category {
        case .social:
            return BetterLoopTheme.Colors.accent
        case .move:
            return Color(hex: "1CDBA3")
        case .calm:
            return BetterLoopTheme.Colors.calmAccent
        }
    }
}

import SwiftUI

struct QuestDetailView: View {
    @EnvironmentObject private var appState: BetterLoopAppState
    let quest: Quest
    @Environment(\.dismiss) private var dismiss
    @State private var showingStartSheet = false
    @State private var showingCongrats = false

    private var hasEnoughTokens: Bool {
        appState.availableTokens >= quest.tokenCost
    }

    var body: some View {
        VStack(spacing: 24) {
            header
            infoCard
            Spacer()
            buttons
        }
        .padding(.horizontal, 24)
        .padding(.top, 32)
        .padding(.bottom, 40)
        .background(BetterLoopTheme.Colors.background)
        .sheet(isPresented: $showingStartSheet) {
            QuestStartSheet(quest: quest, onComplete: {
                appState.complete(quest)
                showingStartSheet = false
                showingCongrats = true
            }, onCancel: {
                showingStartSheet = false
            })
            .presentationDetents([.fraction(0.4)])
            .presentationDragIndicator(.visible)
            .presentationBackground(BetterLoopTheme.Colors.card.opacity(0.95))
        }
        .alert("Nice job", isPresented: $showingCongrats) {
            Button("Back to Home") {
                dismiss()
            }
        } message: {
            Text("You used \(quest.tokenCost) tokens and completed 1 quest today. Streak: \(appState.streakDays) days.")
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(quest.title)
                .font(.system(size: 28, weight: .bold))
                .foregroundStyle(BetterLoopTheme.Colors.primaryText)
            if quest.isSpecial {
                Text("SPECIAL QUEST")
                    .font(.system(size: 14, weight: .heavy))
                    .foregroundStyle(BetterLoopTheme.Colors.accent)
                    .padding(.vertical, 4)
                    .padding(.horizontal, 10)
                    .background(
                        Capsule(style: .continuous)
                            .fill(BetterLoopTheme.Colors.accent.opacity(0.18))
                    )
            } else {
                Text(quest.category.displayName)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(chipColor)
                    .padding(.vertical, 6)
                    .padding(.horizontal, 12)
                    .background(
                        Capsule(style: .continuous)
                            .fill(chipColor.opacity(0.2))
                    )
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var infoCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Label("Cost: \(quest.tokenCost) tokens", systemImage: "circle.hexagonpath")
            Label("About \(quest.timeEstimateMinutes) minutes", systemImage: "clock")
            Divider()
                .background(BetterLoopTheme.Colors.divider)
            Text(quest.description)
                .font(.system(size: 17))
                .foregroundStyle(BetterLoopTheme.Colors.secondaryText)
            if quest.isSpecial {
                Text("Special quests are bigger wins. Treat yourself to the full moment.")
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(BetterLoopTheme.Colors.secondaryText.opacity(0.9))
            }
        }
        .foregroundStyle(BetterLoopTheme.Colors.primaryText)
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(BetterLoopTheme.Colors.card.opacity(0.75))
        )
    }

    private var buttons: some View {
        VStack(spacing: 16) {
            Button {
                showingStartSheet = true
            } label: {
                Text(hasEnoughTokens ? (quest.isSpecial ? "Start special quest" : "Start quest") : "Need more tokens")
                    .font(.system(size: 20, weight: .semibold))
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(hasEnoughTokens ? BetterLoopTheme.Colors.accent : BetterLoopTheme.Colors.card.opacity(0.5))
                    .foregroundStyle(Color.white.opacity(hasEnoughTokens ? 1 : 0.7))
                    .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            }
            .disabled(!hasEnoughTokens)

            Button("Close") {
                dismiss()
            }
            .font(.system(size: 18, weight: .medium))
            .foregroundStyle(BetterLoopTheme.Colors.secondaryText)
        }
    }

    private var chipColor: Color {
        switch quest.category {
        case .social: return BetterLoopTheme.Colors.accent
        case .move: return Color(hex: "1CDBA3")
        case .calm: return BetterLoopTheme.Colors.calmAccent
        }
    }
}

private struct QuestStartSheet: View {
    let quest: Quest
    var onComplete: () -> Void
    var onCancel: () -> Void

    var body: some View {
        VStack(spacing: 20) {
            Capsule()
                .fill(BetterLoopTheme.Colors.divider.opacity(0.6))
                .frame(width: 60, height: 4)
                .padding(.top, 8)

            Text("Do the quest")
                .font(.system(size: 22, weight: .semibold))
                .foregroundStyle(BetterLoopTheme.Colors.primaryText)

            Text("Go do the thing. Come back when you are done.")
                .font(.system(size: 16))
                .foregroundStyle(BetterLoopTheme.Colors.secondaryText)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 16)

            Spacer()

            VStack(spacing: 12) {
                Button(action: onComplete) {
                    Text("I did it")
                        .font(.system(size: 20, weight: .semibold))
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(BetterLoopTheme.Colors.accent)
                        .foregroundStyle(Color.white)
                        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                }

                Button(action: onCancel) {
                    Text("Cancel")
                        .font(.system(size: 18, weight: .medium))
                        .frame(maxWidth: .infinity)
                        .padding()
                        .foregroundStyle(BetterLoopTheme.Colors.secondaryText)
                        .background(
                            RoundedRectangle(cornerRadius: 20, style: .continuous)
                                .fill(BetterLoopTheme.Colors.card.opacity(0.5))
                        )
                }
            }
            .padding(.bottom, 24)
        }
        .padding(.horizontal, 24)
        .background(BetterLoopTheme.Colors.background)
    }
}

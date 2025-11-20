import SwiftUI

struct OnboardingHowItWorksView: View {
    var onNext: () -> Void
    var onBack: () -> Void

    private struct Step: Identifiable {
        let id = UUID()
        let icon: String
        let title: String
        let description: String
    }

    private let steps = [
        Step(icon: "iphone.gen3", title: "We track your scroll time", description: "BetterLoop reads how long you use selected apps like TikTok, Instagram, and YouTube."),
        Step(icon: "clock.badge.checkmark", title: "Time becomes tokens", description: "Every minute you scroll earns you 1 token. These are yours to spend."),
        Step(icon: "target", title: "Spend tokens on quests", description: "Use your tokens on small real-life actions. Build a daily streak.")
    ]

    var body: some View {
        VStack(spacing: 24) {
            header
            VStack(spacing: 18) {
                ForEach(steps) { step in
                    HStack(alignment: .top, spacing: 16) {
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(BetterLoopTheme.Colors.card.opacity(0.8))
                            .frame(width: 54, height: 54)
                            .overlay(
                                Image(systemName: step.icon)
                                    .font(.system(size: 24, weight: .medium))
                                    .foregroundStyle(BetterLoopTheme.Colors.accent)
                            )
                        VStack(alignment: .leading, spacing: 6) {
                            Text(step.title)
                                .font(.system(size: 20, weight: .semibold))
                                .foregroundStyle(BetterLoopTheme.Colors.primaryText)
                            Text(step.description)
                                .font(.system(size: 16))
                                .foregroundStyle(BetterLoopTheme.Colors.secondaryText)
                        }
                        Spacer()
                    }
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .fill(BetterLoopTheme.Colors.card.opacity(0.65))
                    )
                }
            }
            Spacer()
            controls
        }
        .padding(.horizontal, 24)
        .padding(.top, 32)
        .background(BetterLoopTheme.Colors.background)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("How it works")
                .font(.system(size: 32, weight: .bold))
                .foregroundStyle(BetterLoopTheme.Colors.primaryText)
            Text("Three simple steps to turn scrolling into action")
                .font(.system(size: 18))
                .foregroundStyle(BetterLoopTheme.Colors.secondaryText)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var controls: some View {
        VStack(spacing: 16) {
            Button(action: onNext) {
                Text("Continue")
                    .font(.system(size: 20, weight: .semibold))
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(BetterLoopTheme.Colors.accent)
                    .foregroundStyle(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            }
            Button(action: onBack) {
                Text("Back")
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
        .padding(.bottom, 32)
    }
}

import SwiftUI

struct OnboardingWelcomeView: View {
    var onContinue: () -> Void

    var body: some View {
        VStack(spacing: 32) {
            Spacer()
            VStack(spacing: 16) {
                Image(systemName: "sparkles")
                    .font(.system(size: 56))
                    .foregroundStyle(BetterLoopTheme.Colors.accent)
                Text("Welcome to BetterLoop")
                    .font(.system(size: 36, weight: .bold))
                    .foregroundStyle(BetterLoopTheme.Colors.primaryText)
                Text("Turn your scroll time into something better. Complete small real-life quests and build a streak.")
                    .font(.system(size: 18, weight: .medium))
                    .multilineTextAlignment(.center)
                    .foregroundStyle(BetterLoopTheme.Colors.secondaryText)
                    .padding(.horizontal, 32)
            }
            Spacer()
            Button(action: onContinue) {
                Text("Get Started")
                    .font(.system(size: 20, weight: .semibold))
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(BetterLoopTheme.Colors.accent)
                    .foregroundStyle(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 32)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(BetterLoopTheme.Colors.background)
    }
}

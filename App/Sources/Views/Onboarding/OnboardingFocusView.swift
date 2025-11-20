import SwiftUI

struct OnboardingFocusView: View {
    @EnvironmentObject private var appState: BetterLoopAppState
    @State private var selectedFocus: BetterLoopFocus
    var onNext: () -> Void
    var onBack: () -> Void

    init(onNext: @escaping () -> Void, onBack: @escaping () -> Void) {
        self.onNext = onNext
        self.onBack = onBack
        _selectedFocus = State(initialValue: .mix)
    }

    var body: some View {
        VStack(spacing: 24) {
            header
            focusOptions
            Spacer()
            buttons
        }
        .padding(.horizontal, 24)
        .padding(.top, 32)
        .background(BetterLoopTheme.Colors.background)
        .onAppear {
            selectedFocus = appState.focus
        }
    }

    private var header: some View {
        VStack(spacing: 12) {
            Text("What's your focus?")
                .font(.system(size: 32, weight: .bold))
                .foregroundStyle(BetterLoopTheme.Colors.primaryText)
            Text("Choose what kind of quests you want to see more of.")
                .font(.system(size: 18))
                .foregroundStyle(BetterLoopTheme.Colors.secondaryText)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var focusOptions: some View {
        VStack(spacing: 16) {
            ForEach(BetterLoopFocus.allCases) { focus in
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        selectedFocus = focus
                    }
                } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(focus.displayName)
                                .font(.system(size: 20, weight: .semibold))
                                .foregroundStyle(BetterLoopTheme.Colors.primaryText)
                            Text(focus.description)
                                .font(.system(size: 16))
                                .foregroundStyle(BetterLoopTheme.Colors.secondaryText)
                        }
                        Spacer()
                        if selectedFocus == focus {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundStyle(BetterLoopTheme.Colors.accent)
                        }
                    }
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .fill(BetterLoopTheme.Colors.card.opacity(selectedFocus == focus ? 1.0 : 0.6))
                            .overlay(
                                RoundedRectangle(cornerRadius: 20, style: .continuous)
                                    .stroke(selectedFocus == focus ? BetterLoopTheme.Colors.accent.opacity(0.6) : Color.clear, lineWidth: 2)
                            )
                    )
                }
            }
        }
    }

    private var buttons: some View {
        VStack(spacing: 16) {
            Button {
                appState.updateFocus(selectedFocus)
                onNext()
            } label: {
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

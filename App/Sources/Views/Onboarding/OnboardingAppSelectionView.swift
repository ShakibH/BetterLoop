import SwiftUI

struct OnboardingAppSelectionView: View {
    @EnvironmentObject private var appState: BetterLoopAppState
    var onContinue: () -> Void
    var onBack: () -> Void

    private struct AppOption: Identifiable {
        let id = UUID()
        let name: String
        let bundleId: String
    }

    private let options: [AppOption] = [
        AppOption(name: "TikTok", bundleId: "com.zhiliaoapp.musically"),
        AppOption(name: "Instagram", bundleId: "com.burbn.instagram"),
        AppOption(name: "YouTube", bundleId: "com.google.ios.youtube")
    ]

    var body: some View {
        VStack(spacing: 24) {
            header
            VStack(spacing: 16) {
                ForEach(options) { option in
                    Toggle(isOn: Binding(
                        get: { appState.trackedApps.contains(option.bundleId) },
                        set: { newValue in
                            appState.updateTrackedApp(option.bundleId, isEnabled: newValue)
                        }
                    )) {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(option.name)
                                .font(.system(size: 20, weight: .semibold))
                                .foregroundStyle(BetterLoopTheme.Colors.primaryText)
                            Text(option.bundleId)
                                .font(.system(size: 15))
                                .foregroundStyle(BetterLoopTheme.Colors.secondaryText)
                        }
                    }
                    .toggleStyle(SwitchToggleStyle(tint: BetterLoopTheme.Colors.accent))
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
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
            Text("Select apps to track")
                .font(.system(size: 32, weight: .bold))
                .foregroundStyle(BetterLoopTheme.Colors.primaryText)
            Text("Choose which apps you want to convert into tokens")
                .font(.system(size: 18))
                .foregroundStyle(BetterLoopTheme.Colors.secondaryText)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var controls: some View {
        VStack(spacing: 16) {
            Button(action: onContinue) {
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

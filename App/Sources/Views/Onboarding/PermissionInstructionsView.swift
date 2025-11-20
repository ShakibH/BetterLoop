import SwiftUI

struct PermissionInstructionsView: View {
    @EnvironmentObject private var appState: BetterLoopAppState
    @State private var isRequesting = false
    @State private var permissionGranted = false
    var onFinish: () -> Void
    var onBack: () -> Void

    var body: some View {
        VStack(spacing: 24) {
            header
            infoCard
            Spacer()
            controls
        }
        .padding(.horizontal, 24)
        .padding(.top, 32)
        .background(BetterLoopTheme.Colors.background)
        .task {
            appState.refreshForNewDayIfNeeded()
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("One last thing")
                .font(.system(size: 32, weight: .bold))
                .foregroundStyle(BetterLoopTheme.Colors.primaryText)
            Text("We need permission to read your app usage")
                .font(.system(size: 18))
                .foregroundStyle(BetterLoopTheme.Colors.secondaryText)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var infoCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Label {
                Text("Your privacy matters")
                    .font(.system(size: 18, weight: .semibold))
            } icon: {
                Image(systemName: "shield.fill")
                    .foregroundStyle(BetterLoopTheme.Colors.calmAccent)
            }
            .foregroundStyle(BetterLoopTheme.Colors.primaryText)

            Text("BetterLoop only reads the total time spent in your selected apps. No other data is collected. Everything stays on your device.")
                .font(.system(size: 16))
                .foregroundStyle(BetterLoopTheme.Colors.secondaryText)
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(BetterLoopTheme.Colors.card.opacity(0.75))
        )
    }

    private var controls: some View {
        VStack(spacing: 16) {
            Button(action: requestPermission) {
                HStack {
                    if isRequesting {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: Color.white))
                    }
                    Text(permissionGranted ? "Permission Granted" : "Grant Permission")
                        .font(.system(size: 20, weight: .semibold))
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(permissionGranted ? BetterLoopTheme.Colors.card.opacity(0.6) : BetterLoopTheme.Colors.accent)
                .foregroundStyle(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            }
            .disabled(isRequesting)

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

    private func requestPermission() {
        guard !permissionGranted else {
            onFinish()
            return
        }
        isRequesting = true
        Task {
            let granted = await appState.requestUsagePermission()
            await MainActor.run {
                permissionGranted = granted
                isRequesting = false
                if granted {
                    onFinish()
                }
            }
        }
    }
}

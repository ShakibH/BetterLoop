import SwiftUI
import BackgroundTasks
import UserNotifications

@main
struct BetterLoopApp: App {
    @AppStorage("com.betterloop.hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @StateObject private var appState = BetterLoopAppState()

    init() {
        NudgeBackgroundScheduler.shared.register()
    }

    var body: some Scene {
        WindowGroup {
            AppRootView(hasCompletedOnboarding: $hasCompletedOnboarding)
                .environmentObject(appState)
        }
    }
}

private struct AppRootView: View {
    @Binding var hasCompletedOnboarding: Bool
    @EnvironmentObject private var appState: BetterLoopAppState
    @Environment(\.scenePhase) private var scenePhase
    @State private var hasRequestedPermissions = false

    var body: some View {
        ZStack {
            BetterLoopTheme.Colors.background.ignoresSafeArea()
            if hasCompletedOnboarding {
                MainTabView()
            } else {
                OnboardingFlow(hasCompletedOnboarding: $hasCompletedOnboarding)
            }
        }
        .environmentObject(appState)
        .onAppear(perform: handleAppear)
        .onChange(of: scenePhase, perform: handleScenePhaseChange)
    }

    private func handleAppear() {
        BetterLoopAppHolder.shared.appState = appState
        Task {
            if !hasRequestedPermissions {
                _ = await NudgeManager.shared.refreshPermissions()
                hasRequestedPermissions = true
            }
            await NudgeManager.shared.refreshScheduledNudges(appState: appState)
        }
        NudgeBackgroundScheduler.shared.scheduleRefresh()
    }

    private func handleScenePhaseChange(_ phase: ScenePhase) {
        switch phase {
        case .active:
            Task { await NudgeManager.shared.refreshScheduledNudges(appState: appState) }
        case .background:
            NudgeBackgroundScheduler.shared.scheduleRefresh()
        default:
            break
        }
    }
}

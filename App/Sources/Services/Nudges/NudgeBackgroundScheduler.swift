import Foundation
import BackgroundTasks

final class NudgeBackgroundScheduler {
    static let shared = NudgeBackgroundScheduler()

    private let refreshIdentifier = "com.betterloop.nudges.refresh"

    private init() {}

    func register() {
        BGTaskScheduler.shared.register(forTaskWithIdentifier: refreshIdentifier, using: nil) { task in
            self.handleRefresh(task: task as? BGAppRefreshTask)
        }
    }

    func scheduleRefresh() {
        let request = BGAppRefreshTaskRequest(identifier: refreshIdentifier)
        request.earliestBeginDate = Date(timeIntervalSinceNow: 60 * 60)
        do {
            try BGTaskScheduler.shared.submit(request)
        } catch {
            #if DEBUG
            print("Failed to schedule nudge refresh:", error)
            #endif
        }
    }

    private func handleRefresh(task: BGAppRefreshTask?) {
        guard let task else { return }
        scheduleRefresh()

        Task {
            if let appState = await BetterLoopAppHolder.shared.appState {
                await NudgeManager.shared.refreshScheduledNudges(appState: appState)
            }
            task.setTaskCompleted(success: true)
        }
    }
}

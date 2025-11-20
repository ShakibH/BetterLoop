import Foundation

@MainActor
final class BetterLoopAppHolder {
    static let shared = BetterLoopAppHolder()

    private init() {}

    weak var appState: BetterLoopAppState?
}

import SwiftUI

struct MainTabView: View {
    enum Tab: Hashable {
        case home
        case quests
        case progress
        case settings

        var label: String {
            switch self {
            case .home: return "Home"
            case .quests: return "Quests"
            case .progress: return "Progress"
            case .settings: return "Settings"
            }
        }

        var systemImage: String {
            switch self {
            case .home: return "house.fill"
            case .quests: return "target"
            case .progress: return "chart.line.uptrend.xyaxis"
            case .settings: return "gearshape.fill"
            }
        }
    }

    @State private var selected: Tab = .home

    var body: some View {
        TabView(selection: $selected) {
            HomeView()
                .tabItem { Label(Tab.home.label, systemImage: Tab.home.systemImage) }
                .tag(Tab.home)

            QuestListView()
                .tabItem { Label(Tab.quests.label, systemImage: Tab.quests.systemImage) }
                .tag(Tab.quests)

            ProgressScreen()
                .tabItem { Label(Tab.progress.label, systemImage: Tab.progress.systemImage) }
                .tag(Tab.progress)

            SettingsScreen()
                .tabItem { Label(Tab.settings.label, systemImage: Tab.settings.systemImage) }
                .tag(Tab.settings)
        }
        .tint(BetterLoopTheme.Colors.accent)
    }
}

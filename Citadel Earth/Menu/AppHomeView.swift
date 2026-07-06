import SwiftUI

enum Route: Hashable {
    case levelSelect
    case statistics
    case statisticsDetail(Int)
    case howToPlay
    case achievements
    case settings
    case shop
    case game(Int)
}

struct AppHomeView: View {

    @StateObject private var statistics = StatisticsStore.shared
    @StateObject private var economy = EconomyStore.shared
    @State private var path: [Route] = []

    var body: some View {
        NavigationStack(path: $path) {
            MainMenuView(onSelect: { path.append($0) })
                .navigationDestination(for: Route.self) { route in
                    destination(for: route)
                }
        }
        .environmentObject(statistics)
        .environmentObject(economy)
        .tint(.white)
        .onAppear { OrientationGate.shared.lockPortrait() }
    }

    @ViewBuilder
    private func destination(for route: Route) -> some View {
        switch route {
        case .levelSelect:
            LevelSelectView(onSelect: { level in path.append(.game(level.id)) })
        case .statistics:
            StatisticsView(onSelect: { levelID in path.append(.statisticsDetail(levelID)) })
        case let .statisticsDetail(levelID):
            StatisticsDetailView(level: LevelLibrary.level(with: levelID))
        case .howToPlay:
            HowToPlayView()
        case .achievements:
            AchievementsView()
        case .settings:
            SettingsView()
        case .shop:
            ShopView()
        case let .game(levelID):
            GameContainerView(
                level: LevelLibrary.level(with: levelID),
                onExit: { path.removeAll { isGameRoute($0) } },
                onPlayAgain: { level in restart(with: level) },
                onAdvance: { level in restart(with: level) }
            )
        }
    }

    private func isGameRoute(_ route: Route) -> Bool {
        if case .game = route { return true }
        return false
    }

    private func restart(with level: LevelConfig) {
        path.removeAll { isGameRoute($0) }
        DispatchQueue.main.async {
            path.append(.game(level.id))
        }
    }
}

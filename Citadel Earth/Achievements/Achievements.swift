import SwiftUI

struct Achievement: Identifiable {
    let id: String
    let title: String
    let detail: String
    let icon: String
    let goal: Int
    let progress: Int

    var isUnlocked: Bool { progress >= goal }
    var fraction: Double {
        guard goal > 0 else { return 0 }
        return min(1, Double(progress) / Double(goal))
    }
}

enum AchievementsBuilder {

    static func build(from stats: StatisticsStore) -> [Achievement] {
        [
            Achievement(
                id: "first_block",
                title: "First Contact",
                detail: "Shield your very first asteroid.",
                icon: "shield.lefthalf.filled",
                goal: 1,
                progress: stats.totalBlocksAll
            ),
            Achievement(
                id: "century",
                title: "Centurion",
                detail: "Shield 100 asteroids in total.",
                icon: "shield.fill",
                goal: 100,
                progress: stats.totalBlocksAll
            ),
            Achievement(
                id: "perfectionist",
                title: "Perfectionist",
                detail: "Land 50 perfect blocks.",
                icon: "target",
                goal: 50,
                progress: stats.totalPerfectAll
            ),
            Achievement(
                id: "aurora_hunter",
                title: "Aurora Hunter",
                detail: "Catch 15 Aurora asteroids.",
                icon: "sparkles",
                goal: 15,
                progress: stats.totalWildAll
            ),
            Achievement(
                id: "combo_master",
                title: "Combo Master",
                detail: "Reach a combo streak of 25.",
                icon: "flame.fill",
                goal: 25,
                progress: stats.bestComboAll
            ),
            Achievement(
                id: "survivor",
                title: "Long Watch",
                detail: "Survive 90 seconds in a single round.",
                icon: "clock.fill",
                goal: 90,
                progress: Int(stats.longestSurvivalAll)
            ),
            Achievement(
                id: "world_saver",
                title: "Guardian of Worlds",
                detail: "Win every level at least once.",
                icon: "globe.americas.fill",
                goal: LevelLibrary.all.count,
                progress: stats.levelsWonCount
            ),
            Achievement(
                id: "three_star",
                title: "Stellar Defense",
                detail: "Earn three stars on 3 levels.",
                icon: "star.fill",
                goal: 3,
                progress: stats.perfectGamesCount
            )
        ]
    }
}

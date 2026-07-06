import SwiftUI
import Combine

struct LevelStats: Codable, Identifiable {
    var levelID: Int
    var gamesPlayed: Int = 0
    var wins: Int = 0
    var losses: Int = 0
    var bestScore: Int = 0
    var bestPoints: Int = 0
    var bestStars: Int = 0
    var totalBlocks: Int = 0
    var fireBlocked: Int = 0
    var iceBlocked: Int = 0
    var perfectBlocks: Int = 0
    var wildBlocked: Int = 0
    var bestCombo: Int = 0
    var longestSurvival: Double = 0
    var totalPlayTime: Double = 0
    var lastPlayed: Date?

    var id: Int { levelID }

    var winRate: Double {
        guard gamesPlayed > 0 else { return 0 }
        return Double(wins) / Double(gamesPlayed)
    }

    var averageScore: Double {
        guard gamesPlayed > 0 else { return 0 }
        return Double(totalBlocks) / Double(gamesPlayed)
    }

    var averageSurvival: Double {
        guard gamesPlayed > 0 else { return 0 }
        return totalPlayTime / Double(gamesPlayed)
    }
}

@MainActor
final class StatisticsStore: ObservableObject {

    static let shared = StatisticsStore()

    @Published private(set) var stats: [Int: LevelStats] = [:]
    @Published private(set) var unlocked: Set<Int> = [0]

    private let store = UserDefaults.standard
    private let statsKey = "ce.stats.v2"
    private let unlockedKey = "ce.unlocked.v1"

    private init() {
        load()
    }

    func stats(for levelID: Int) -> LevelStats {
        stats[levelID] ?? LevelStats(levelID: levelID)
    }

    var totalBlocksAll: Int { stats.values.reduce(0) { $0 + $1.totalBlocks } }
    var totalPerfectAll: Int { stats.values.reduce(0) { $0 + $1.perfectBlocks } }
    var totalWildAll: Int { stats.values.reduce(0) { $0 + $1.wildBlocked } }
    var totalWinsAll: Int { stats.values.reduce(0) { $0 + $1.wins } }
    var totalStarsAll: Int { stats.values.reduce(0) { $0 + $1.bestStars } }
    var bestComboAll: Int { stats.values.map { $0.bestCombo }.max() ?? 0 }
    var longestSurvivalAll: Double { stats.values.map { $0.longestSurvival }.max() ?? 0 }
    var levelsWonCount: Int { stats.values.filter { $0.wins > 0 }.count }
    var perfectGamesCount: Int { stats.values.filter { $0.bestStars >= 3 }.count }

    func isUnlocked(_ levelID: Int) -> Bool {
        unlocked.contains(levelID)
    }

    func record(_ result: RoundResult) {
        var entry = stats(for: result.levelID)
        entry.gamesPlayed += 1
        entry.totalBlocks += result.blocks
        entry.fireBlocked += result.fireBlocked
        entry.iceBlocked += result.iceBlocked
        entry.totalPlayTime += result.survival
        entry.perfectBlocks += result.perfectBlocks
        entry.wildBlocked += result.wildBlocked
        entry.bestScore = max(entry.bestScore, result.blocks)
        entry.bestPoints = max(entry.bestPoints, result.score)
        entry.bestStars = max(entry.bestStars, result.stars)
        entry.bestCombo = max(entry.bestCombo, result.bestCombo)
        entry.longestSurvival = max(entry.longestSurvival, result.survival)
        entry.lastPlayed = Date()
        if result.didWin {
            entry.wins += 1
            unlocked.insert(result.levelID + 1)
        } else {
            entry.losses += 1
        }
        stats[result.levelID] = entry
        persist()
    }

    func resetAll() {
        stats = [:]
        unlocked = [0]
        persist()
    }

    private func persist() {
        let encoder = JSONEncoder()
        if let data = try? encoder.encode(Array(stats.values)) {
            store.set(data, forKey: statsKey)
        }
        store.set(Array(unlocked), forKey: unlockedKey)
    }

    private func load() {
        if let data = store.data(forKey: statsKey),
           let decoded = try? JSONDecoder().decode([LevelStats].self, from: data) {
            stats = Dictionary(uniqueKeysWithValues: decoded.map { ($0.levelID, $0) })
        }
        if let saved = store.array(forKey: unlockedKey) as? [Int] {
            unlocked = Set(saved)
        }
        unlocked.insert(0)
    }
}

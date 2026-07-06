import SwiftUI

enum Element: String, Codable {
    case fire
    case ice

    var opposite: Element {
        self == .fire ? .ice : .fire
    }
}

enum AsteroidKind {
    case normal
    case wild
}

struct Asteroid: Identifiable {
    let id = UUID()
    var element: Element
    var angle: Double
    var distance: Double
    var speed: Double
    var radius: Double
    var spin: Double
    var kind: AsteroidKind = .normal
}

struct Burst: Identifiable {
    let id = UUID()
    var position: CGPoint
    var element: Element
    var age: Double = 0
    var lifetime: Double
    var success: Bool
    var perfect: Bool = false
}

struct FloatingText: Identifiable {
    let id = UUID()
    var position: CGPoint
    var text: String
    var color: Color
    var age: Double = 0
    var lifetime: Double = 0.9
}

struct LevelConfig: Identifiable, Equatable {
    let id: Int
    let name: String
    let tagline: String
    let palette: Palette
    let goalBlocks: Int
    let initialSpawnInterval: Double
    let minSpawnInterval: Double
    let spawnTightening: Double
    let baseSpin: Double
    let spinGrowth: Double
    let asteroidSpeed: Double
    let speedGrowth: Double
    let maxConcurrent: Int
    let wildChance: Double
    let parScore: Int

    static func == (lhs: LevelConfig, rhs: LevelConfig) -> Bool {
        lhs.id == rhs.id
    }

    func stars(for score: Int, didWin: Bool) -> Int {
        guard didWin else { return 0 }
        if score >= parScore { return 3 }
        if score >= Int(Double(parScore) * 0.6) { return 2 }
        return 1
    }
}

struct RoundResult {
    let levelID: Int
    let didWin: Bool
    let blocks: Int
    let fireBlocked: Int
    let iceBlocked: Int
    let bestCombo: Int
    let survival: Double
    let score: Int
    let perfectBlocks: Int
    let wildBlocked: Int
    let stars: Int
}

import SwiftUI

enum LevelLibrary {

    static let all: [LevelConfig] = [
        LevelConfig(
            id: 0,
            name: "Aurora Dawn",
            tagline: "Calm orbit, gentle strikes",
            palette: Palette(
                backgroundTop: Color(hex: 0x0B1E3F),
                backgroundBottom: Color(hex: 0x041024),
                planetCore: Color(hex: 0x2E6FB0),
                planetGlow: Color(hex: 0x5FC9F8),
                fire: Color(hex: 0xFF8A3D),
                fireGlow: Color(hex: 0xFFD08A),
                ice: Color(hex: 0x6FE3FF),
                iceGlow: Color(hex: 0xBFF4FF),
                accent: Color(hex: 0x7FD4FF)
            ),
            goalBlocks: 15,
            initialSpawnInterval: 2.2,
            minSpawnInterval: 0.9,
            spawnTightening: 0.03,
            baseSpin: 0.9,
            spinGrowth: 0.05,
            asteroidSpeed: 120,
            speedGrowth: 3.0,
            maxConcurrent: 2,
            wildChance: 0.10,
            parScore: 6000
        ),
        LevelConfig(
            id: 1,
            name: "Crimson Drift",
            tagline: "Heat rises across the field",
            palette: Palette(
                backgroundTop: Color(hex: 0x3A0A12),
                backgroundBottom: Color(hex: 0x140206),
                planetCore: Color(hex: 0xB5402F),
                planetGlow: Color(hex: 0xFF7A59),
                fire: Color(hex: 0xFF5630),
                fireGlow: Color(hex: 0xFFB089),
                ice: Color(hex: 0x53D1E8),
                iceGlow: Color(hex: 0xB3F2FB),
                accent: Color(hex: 0xFF8566)
            ),
            goalBlocks: 20,
            initialSpawnInterval: 1.9,
            minSpawnInterval: 0.75,
            spawnTightening: 0.04,
            baseSpin: 1.1,
            spinGrowth: 0.07,
            asteroidSpeed: 140,
            speedGrowth: 4.0,
            maxConcurrent: 3,
            wildChance: 0.09,
            parScore: 9000
        ),
        LevelConfig(
            id: 2,
            name: "Violet Nebula",
            tagline: "Twisting storms of dust",
            palette: Palette(
                backgroundTop: Color(hex: 0x2A0E45),
                backgroundBottom: Color(hex: 0x0E0320),
                planetCore: Color(hex: 0x7B3FB0),
                planetGlow: Color(hex: 0xC88BFF),
                fire: Color(hex: 0xFF6FB5),
                fireGlow: Color(hex: 0xFFB7DC),
                ice: Color(hex: 0x8AD7FF),
                iceGlow: Color(hex: 0xCFF0FF),
                accent: Color(hex: 0xC79BFF)
            ),
            goalBlocks: 25,
            initialSpawnInterval: 1.7,
            minSpawnInterval: 0.65,
            spawnTightening: 0.05,
            baseSpin: 1.25,
            spinGrowth: 0.09,
            asteroidSpeed: 155,
            speedGrowth: 4.5,
            maxConcurrent: 3,
            wildChance: 0.08,
            parScore: 12000
        ),
        LevelConfig(
            id: 3,
            name: "Emerald Expanse",
            tagline: "Relentless waves incoming",
            palette: Palette(
                backgroundTop: Color(hex: 0x05331F),
                backgroundBottom: Color(hex: 0x021109),
                planetCore: Color(hex: 0x2C9D6B),
                planetGlow: Color(hex: 0x73F0B5),
                fire: Color(hex: 0xFFB13D),
                fireGlow: Color(hex: 0xFFE0A1),
                ice: Color(hex: 0x57E6C8),
                iceGlow: Color(hex: 0xBFFBEC),
                accent: Color(hex: 0x6FF0B5)
            ),
            goalBlocks: 30,
            initialSpawnInterval: 1.5,
            minSpawnInterval: 0.55,
            spawnTightening: 0.06,
            baseSpin: 1.45,
            spinGrowth: 0.11,
            asteroidSpeed: 170,
            speedGrowth: 5.0,
            maxConcurrent: 4,
            wildChance: 0.07,
            parScore: 16000
        ),
        LevelConfig(
            id: 4,
            name: "Midnight Frost",
            tagline: "Only the steadiest survive",
            palette: Palette(
                backgroundTop: Color(hex: 0x07131F),
                backgroundBottom: Color(hex: 0x01060C),
                planetCore: Color(hex: 0x1F5A8A),
                planetGlow: Color(hex: 0x49B7FF),
                fire: Color(hex: 0xFF7044),
                fireGlow: Color(hex: 0xFFB594),
                ice: Color(hex: 0x9BEAFF),
                iceGlow: Color(hex: 0xE0FAFF),
                accent: Color(hex: 0x9BE3FF)
            ),
            goalBlocks: 38,
            initialSpawnInterval: 1.3,
            minSpawnInterval: 0.45,
            spawnTightening: 0.07,
            baseSpin: 1.6,
            spinGrowth: 0.14,
            asteroidSpeed: 185,
            speedGrowth: 6.0,
            maxConcurrent: 4,
            wildChance: 0.06,
            parScore: 22000
        )
    ]

    static func level(with id: Int) -> LevelConfig {
        all.first(where: { $0.id == id }) ?? all[0]
    }
}

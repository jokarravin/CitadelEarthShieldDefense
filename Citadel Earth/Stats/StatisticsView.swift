import SwiftUI

struct StatisticsView: View {

    let onSelect: (Int) -> Void

    @EnvironmentObject private var statistics: StatisticsStore

    var body: some View {
        ZStack {
            SpaceBackdrop(
                top: Color(hex: 0x0A1430),
                bottom: Color(hex: 0x02060F),
                glowA: Color(hex: 0x7B3FB0),
                glowB: Color(hex: 0x2E6FB0)
            )

            ScrollView {
                VStack(spacing: 18) {
                    OverallSummaryView(stats: statistics.stats)

                    ForEach(LevelLibrary.all) { level in
                        StatisticsRow(level: level, stats: statistics.stats(for: level.id))
                            .onTapGesture { onSelect(level.id) }
                    }

                    Button(role: .destructive, action: { statistics.resetAll() }) {
                        Text("Reset all statistics")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(Color(hex: 0xFF5630))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(
                                Capsule().strokeBorder(Color(hex: 0xFF5630).opacity(0.5), lineWidth: 1.5)
                            )
                    }
                    .padding(.top, 6)
                }
                .padding(20)
            }
        }
        .navigationTitle("Statistics")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct OverallSummaryView: View {
    let stats: [Int: LevelStats]

    private var totalGames: Int { stats.values.reduce(0) { $0 + $1.gamesPlayed } }
    private var totalWins: Int { stats.values.reduce(0) { $0 + $1.wins } }
    private var totalBlocks: Int { stats.values.reduce(0) { $0 + $1.totalBlocks } }

    var body: some View {
        HStack(spacing: 12) {
            SummaryTile(title: "Games", value: "\(totalGames)")
            SummaryTile(title: "Wins", value: "\(totalWins)")
            SummaryTile(title: "Shielded", value: "\(totalBlocks)")
        }
    }
}

struct SummaryTile: View {
    let title: String
    let value: String

    var body: some View {
        VStack(spacing: 6) {
            Text(value)
                .font(.system(size: 24, weight: .heavy, design: .rounded))
                .foregroundStyle(.white)
            Text(title)
                .font(.caption2.weight(.semibold))
                .foregroundStyle(.white.opacity(0.6))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [.white.opacity(0.13), .white.opacity(0.03)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .strokeBorder(.white.opacity(0.12), lineWidth: 1)
                )
        )
        .shadow(color: .black.opacity(0.3), radius: 8, y: 4)
    }
}

struct StatisticsRow: View {
    let level: LevelConfig
    let stats: LevelStats

    var body: some View {
        HStack(spacing: 16) {
            Circle()
                .fill(
                    RadialGradient(
                        colors: [level.palette.planetGlow, level.palette.planetCore, level.palette.backgroundBottom],
                        center: UnitPoint(x: 0.32, y: 0.3),
                        startRadius: 1,
                        endRadius: 40
                    )
                )
                .frame(width: 44, height: 44)
                .shadow(color: level.palette.planetGlow.opacity(0.6), radius: 8)

            VStack(alignment: .leading, spacing: 4) {
                Text(level.name)
                    .font(.headline.bold())
                    .foregroundStyle(.white)
                Text("Played \(stats.gamesPlayed)  •  Wins \(stats.wins)")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.6))
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 4) {
                Text("Best \(stats.bestScore)")
                    .font(.subheadline.bold())
                    .foregroundStyle(level.palette.accent)
                Text(percentText(stats.winRate))
                    .font(.caption2)
                    .foregroundStyle(.white.opacity(0.6))
            }
            Image(systemName: "chevron.right")
                .foregroundStyle(.white.opacity(0.5))
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [.white.opacity(0.11), .white.opacity(0.03)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .strokeBorder(level.palette.accent.opacity(0.3), lineWidth: 1)
                )
        )
        .shadow(color: .black.opacity(0.3), radius: 10, y: 5)
    }

    private func percentText(_ value: Double) -> String {
        "\(Int((value * 100).rounded()))% win"
    }
}

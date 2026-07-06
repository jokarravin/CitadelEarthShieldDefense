import SwiftUI

struct StatisticsDetailView: View {

    let level: LevelConfig

    @EnvironmentObject private var statistics: StatisticsStore

    private var stats: LevelStats {
        statistics.stats(for: level.id)
    }

    var body: some View {
        ZStack {
            SpaceBackdrop(
                top: level.palette.backgroundTop,
                bottom: level.palette.backgroundBottom,
                glowA: level.palette.fire,
                glowB: level.palette.ice
            )

            ScrollView {
                VStack(spacing: 20) {
                    header

                    metricGrid

                    elementBreakdown
                }
                .padding(20)
            }
        }
        .navigationTitle(level.name)
        .navigationBarTitleDisplayMode(.inline)
    }

    private var header: some View {
        VStack(spacing: 12) {
            Text(level.tagline)
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.7))
            StarRatingView(earned: stats.bestStars, size: 26)
            Text(lastPlayedText)
                .font(.caption)
                .foregroundStyle(.white.opacity(0.5))
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 8)
    }

    private var metricGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 14) {
            MetricTile(title: "Games played", value: "\(stats.gamesPlayed)", tint: level.palette.accent)
            MetricTile(title: "Win rate", value: "\(Int((stats.winRate * 100).rounded()))%", tint: level.palette.accent)
            MetricTile(title: "Wins", value: "\(stats.wins)", tint: level.palette.ice)
            MetricTile(title: "Losses", value: "\(stats.losses)", tint: level.palette.fire)
            MetricTile(title: "Best points", value: "\(stats.bestPoints)", tint: level.palette.accent)
            MetricTile(title: "Best shielded", value: "\(stats.bestScore)", tint: level.palette.accent)
            MetricTile(title: "Perfect blocks", value: "\(stats.perfectBlocks)", tint: level.palette.iceGlow)
            MetricTile(title: "Aurora caught", value: "\(stats.wildBlocked)", tint: Color(hex: 0xC8A2FF))
            MetricTile(title: "Best combo", value: "\(stats.bestCombo)", tint: level.palette.accent)
            MetricTile(title: "Longest run", value: durationText(stats.longestSurvival), tint: level.palette.accent)
            MetricTile(title: "Avg run", value: durationText(stats.averageSurvival), tint: level.palette.accent)
            MetricTile(title: "Total play time", value: durationText(stats.totalPlayTime), tint: level.palette.accent)
        }
    }

    private var elementBreakdown: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Asteroids neutralized")
                .font(.headline.bold())
                .foregroundStyle(.white)

            ElementBar(
                title: "Fire",
                value: stats.fireBlocked,
                total: max(1, stats.totalBlocks),
                color: level.palette.fire
            )
            ElementBar(
                title: "Ice",
                value: stats.iceBlocked,
                total: max(1, stats.totalBlocks),
                color: level.palette.ice
            )
            HStack {
                Text("Total shielded")
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.7))
                Spacer()
                Text("\(stats.totalBlocks)")
                    .font(.headline.bold())
                    .foregroundStyle(.white)
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [.white.opacity(0.1), .white.opacity(0.03)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .strokeBorder(.white.opacity(0.1), lineWidth: 1)
                )
        )
        .shadow(color: .black.opacity(0.3), radius: 10, y: 5)
    }

    private var lastPlayedText: String {
        guard let date = stats.lastPlayed else { return "Not played yet" }
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return "Last played \(formatter.string(from: date))"
    }

    private func durationText(_ seconds: Double) -> String {
        let total = Int(seconds)
        return String(format: "%02d:%02d", total / 60, total % 60)
    }
}

struct MetricTile: View {
    let title: String
    let value: String
    let tint: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(value)
                .font(.system(size: 24, weight: .heavy, design: .rounded))
                .foregroundStyle(.white)
            Text(title)
                .font(.caption2.weight(.semibold))
                .foregroundStyle(.white.opacity(0.65))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [.white.opacity(0.12), .white.opacity(0.03)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .strokeBorder(tint.opacity(0.3), lineWidth: 1)
                )
        )
        .shadow(color: .black.opacity(0.3), radius: 8, y: 4)
    }
}

struct ElementBar: View {
    let title: String
    let value: Int
    let total: Int
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white)
                Spacer()
                Text("\(value)")
                    .font(.subheadline.bold())
                    .foregroundStyle(.white)
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(.white.opacity(0.12))
                    Capsule()
                        .fill(color)
                        .frame(width: geo.size.width * fraction)
                }
            }
            .frame(height: 10)
        }
    }

    private var fraction: Double {
        guard total > 0 else { return 0 }
        return min(1, Double(value) / Double(total))
    }
}

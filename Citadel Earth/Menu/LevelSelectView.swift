import SwiftUI

struct LevelSelectView: View {

    let onSelect: (LevelConfig) -> Void

    @EnvironmentObject private var statistics: StatisticsStore

    var body: some View {
        ZStack {
            SpaceBackdrop(
                top: Color(hex: 0x0A1430),
                bottom: Color(hex: 0x02060F),
                glowA: Color(hex: 0x2E6FB0),
                glowB: Color(hex: 0x3FA0B0)
            )

            ScrollView {
                VStack(spacing: 16) {
                    ForEach(LevelLibrary.all) { level in
                        let unlocked = statistics.isUnlocked(level.id)
                        LevelCard(
                            level: level,
                            stats: statistics.stats(for: level.id),
                            unlocked: unlocked
                        )
                        .onTapGesture {
                            if unlocked { onSelect(level) }
                        }
                        .opacity(unlocked ? 1 : 0.5)
                    }
                }
                .padding(20)
            }
        }
        .navigationTitle("Select Level")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct LevelCard: View {
    let level: LevelConfig
    let stats: LevelStats
    let unlocked: Bool

    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(level.palette.planetGlow.opacity(0.3))
                    .frame(width: 70, height: 70)
                    .blur(radius: 8)
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [level.palette.planetGlow, level.palette.planetCore, level.palette.backgroundBottom],
                            center: UnitPoint(x: 0.32, y: 0.3),
                            startRadius: 1,
                            endRadius: 50
                        )
                    )
                    .frame(width: 58, height: 58)
                    .overlay(
                        Circle()
                            .fill(.white.opacity(0.3))
                            .frame(width: 14, height: 14)
                            .offset(x: -12, y: -12)
                            .blur(radius: 3)
                    )
                    .shadow(color: level.palette.planetGlow.opacity(0.6), radius: 10)
                HStack(spacing: 5) {
                    Circle().fill(level.palette.fire).frame(width: 12, height: 12)
                        .shadow(color: level.palette.fireGlow, radius: 4)
                    Circle().fill(level.palette.ice).frame(width: 12, height: 12)
                        .shadow(color: level.palette.iceGlow, radius: 4)
                }
                .offset(y: 38)
            }
            .frame(width: 60, height: 74)

            VStack(alignment: .leading, spacing: 4) {
                Text(level.name)
                    .font(.headline.bold())
                    .foregroundStyle(.white)
                Text(level.tagline)
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.6))
                HStack(spacing: 8) {
                    if unlocked {
                        StarRatingView(earned: stats.bestStars, size: 11)
                    }
                    Text("Best \(stats.bestPoints)")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(level.palette.accent)
                }
                .padding(.top, 3)
            }

            Spacer()

            Image(systemName: unlocked ? "chevron.right" : "lock.fill")
                .foregroundStyle(.white.opacity(0.7))
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [.white.opacity(0.12), .white.opacity(0.03)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .strokeBorder(
                            LinearGradient(
                                colors: [level.palette.accent.opacity(0.55), level.palette.accent.opacity(0.1)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1
                        )
                )
        )
        .shadow(color: .black.opacity(0.35), radius: 12, y: 6)
    }
}

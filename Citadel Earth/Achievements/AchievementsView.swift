import SwiftUI

struct AchievementsView: View {

    @EnvironmentObject private var statistics: StatisticsStore

    private var achievements: [Achievement] {
        AchievementsBuilder.build(from: statistics)
    }

    private var unlockedCount: Int {
        achievements.filter { $0.isUnlocked }.count
    }

    var body: some View {
        ZStack {
            SpaceBackdrop(
                top: Color(hex: 0x1A1230),
                bottom: Color(hex: 0x05030F),
                glowA: Color(hex: 0xFFB13D),
                glowB: Color(hex: 0x7B3FB0)
            )

            ScrollView {
                VStack(spacing: 16) {
                    HStack {
                        Text("\(unlockedCount) / \(achievements.count) unlocked")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.white.opacity(0.7))
                        Spacer()
                    }
                    .padding(.horizontal, 4)

                    ForEach(achievements) { achievement in
                        AchievementRow(achievement: achievement)
                    }
                }
                .padding(20)
            }
        }
        .navigationTitle("Achievements")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct AchievementRow: View {
    let achievement: Achievement

    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(
                        achievement.isUnlocked
                            ? AnyShapeStyle(LinearGradient(colors: [Color(hex: 0xFFD15A), Color(hex: 0xFF9D3D)], startPoint: .top, endPoint: .bottom))
                            : AnyShapeStyle(Color.white.opacity(0.08))
                    )
                    .frame(width: 52, height: 52)
                Image(systemName: achievement.isUnlocked ? achievement.icon : "lock.fill")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(achievement.isUnlocked ? Color(hex: 0x2A1500) : .white.opacity(0.5))
            }
            .shadow(color: achievement.isUnlocked ? Color(hex: 0xFFB13D).opacity(0.6) : .clear, radius: 10)

            VStack(alignment: .leading, spacing: 5) {
                Text(achievement.title)
                    .font(.headline.bold())
                    .foregroundStyle(.white)
                Text(achievement.detail)
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.65))

                if !achievement.isUnlocked {
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule().fill(.white.opacity(0.12))
                            Capsule()
                                .fill(Color(hex: 0xFFB13D))
                                .frame(width: geo.size.width * achievement.fraction)
                        }
                    }
                    .frame(height: 6)
                    Text("\(min(achievement.progress, achievement.goal)) / \(achievement.goal)")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(.white.opacity(0.5))
                }
            }

            Spacer(minLength: 0)

            if achievement.isUnlocked {
                Image(systemName: "checkmark.seal.fill")
                    .foregroundStyle(Color(hex: 0xFFD15A))
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [.white.opacity(achievement.isUnlocked ? 0.14 : 0.06), .white.opacity(0.03)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .strokeBorder(
                            achievement.isUnlocked ? Color(hex: 0xFFD15A).opacity(0.4) : .white.opacity(0.1),
                            lineWidth: 1
                        )
                )
        )
        .shadow(color: .black.opacity(0.3), radius: 10, y: 5)
    }
}

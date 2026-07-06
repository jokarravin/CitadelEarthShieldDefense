import SwiftUI

struct ResultView: View {

    let level: LevelConfig
    let didWin: Bool
    let blocks: Int
    let score: Int
    let stars: Int
    let perfectBlocks: Int
    let bestCombo: Int
    let survival: Double
    let hasNext: Bool
    let onRetry: () -> Void
    let onNext: () -> Void
    let onMenu: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.72).ignoresSafeArea()

            VStack(spacing: 22) {
                Image(systemName: didWin ? "checkmark.seal.fill" : "burst.fill")
                    .font(.system(size: 66))
                    .foregroundStyle(didWin ? level.palette.accent : Color(hex: 0xFF5630))
                    .shadow(color: (didWin ? level.palette.accent : Color(hex: 0xFF5630)).opacity(0.8), radius: 22)

                Text(didWin ? "Planet Defended" : "Shield Breached")
                    .font(.system(size: 26, weight: .heavy, design: .rounded))
                    .foregroundStyle(.white)
                    .shadow(color: .black.opacity(0.4), radius: 6)

                if didWin {
                    StarRatingView(earned: stars)
                }

                VStack(spacing: 12) {
                    ResultRow(title: "Score", value: "\(score)")
                    ResultRow(title: "Asteroids shielded", value: "\(blocks) / \(level.goalBlocks)")
                    ResultRow(title: "Perfect blocks", value: "\(perfectBlocks)")
                    ResultRow(title: "Best combo", value: "\(bestCombo)")
                    ResultRow(title: "Survived", value: timeText)
                }
                .padding(.horizontal, 28)

                VStack(spacing: 12) {
                    if didWin && hasNext {
                        ResultButton(title: "Next Level", filled: true, tint: level.palette.accent, action: onNext)
                    }
                    ResultButton(title: "Play Again", filled: !(didWin && hasNext), tint: level.palette.accent, action: onRetry)
                    ResultButton(title: "Menu", filled: false, tint: level.palette.accent, action: onMenu)
                }
                .padding(.horizontal, 36)
            }
            .padding(.vertical, 36)
            .frame(maxWidth: 360)
            .background(
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [Color(hex: 0x142036), Color(hex: 0x080E1C)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 28, style: .continuous)
                            .strokeBorder(level.palette.accent.opacity(0.45), lineWidth: 1)
                    )
            )
            .shadow(color: .black.opacity(0.55), radius: 28, y: 14)
            .padding(28)
        }
    }

    private var timeText: String {
        let total = Int(survival)
        return String(format: "%02d:%02d", total / 60, total % 60)
    }
}

struct ResultRow: View {
    let title: String
    let value: String

    var body: some View {
        HStack {
            Text(title)
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.7))
            Spacer()
            Text(value)
                .font(.headline.bold())
                .foregroundStyle(.white)
        }
    }
}

struct ResultButton: View {
    let title: String
    let filled: Bool
    let tint: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.headline.bold())
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .foregroundStyle(filled ? Color(hex: 0x041024) : .white)
                .background(
                    Group {
                        if filled {
                            Capsule().fill(
                                LinearGradient(
                                    colors: [tint, tint.opacity(0.75)],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                        } else {
                            Capsule()
                                .fill(.white.opacity(0.06))
                                .overlay(Capsule().strokeBorder(.white.opacity(0.4), lineWidth: 1.5))
                        }
                    }
                )
                .shadow(color: filled ? tint.opacity(0.5) : .clear, radius: 14, y: 6)
        }
    }
}

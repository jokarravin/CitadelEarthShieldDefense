import SwiftUI

struct HowToPlayView: View {

    private struct Rule: Identifiable {
        let id = UUID()
        let icon: String
        let tint: Color
        let title: String
        let body: String
    }

    private let rules: [Rule] = [
        Rule(icon: "globe.americas.fill", tint: Color(hex: 0x5FC9F8),
             title: "Defend the planet",
             body: "Asteroids fly in from the edges toward the planet at the center. Two shields orbit it: the fiery Sun and the icy Moon, locked on opposite ends like a seesaw."),
        Rule(icon: "hand.draw.fill", tint: Color(hex: 0x7FD4FF),
             title: "Rotate the shields",
             body: "Swipe your finger up or down anywhere on the screen to swing the orbit. The longer the round lasts, the faster it drifts on its own — so keep adjusting."),
        Rule(icon: "flame.fill", tint: Color(hex: 0xFF8A3D),
             title: "Match the opposite",
             body: "Block each asteroid with the OPPOSITE element: the fire shield stops ice asteroids, the ice shield stops fire ones. Matching the same element causes an explosion and ends the run."),
        Rule(icon: "target", tint: .white,
             title: "Aim for perfect",
             body: "Catch an asteroid near the center of a shield for a PERFECT hit: extra points, a bigger multiplier and faster Pulse charge."),
        Rule(icon: "sparkles", tint: Color(hex: 0xC8A2FF),
             title: "Catch the Aurora",
             body: "Glowing Aurora asteroids are safe with any shield. Grab them for big points and a surge of Pulse energy."),
        Rule(icon: "bolt.fill", tint: Color(hex: 0x9BE3FF),
             title: "Unleash the Pulse",
             body: "Blocking fills the Pulse meter. When it is full, tap PULSE to clear every asteroid on screen — your escape from impossible waves."),
        Rule(icon: "star.fill", tint: Color(hex: 0xFFD15A),
             title: "Earn stars",
             body: "Reach the level goal to win. The higher your score, the more of the three stars you earn — and the more Stardust you collect for the shop.")
    ]

    var body: some View {
        ZStack {
            SpaceBackdrop(
                top: Color(hex: 0x0A1430),
                bottom: Color(hex: 0x02060F),
                glowA: Color(hex: 0x2E6FB0),
                glowB: Color(hex: 0xFF8A3D)
            )

            ScrollView {
                VStack(spacing: 14) {
                    ForEach(rules) { rule in
                        HStack(alignment: .top, spacing: 16) {
                            ZStack {
                                Circle()
                                    .fill(rule.tint.opacity(0.18))
                                    .frame(width: 50, height: 50)
                                Image(systemName: rule.icon)
                                    .font(.system(size: 22, weight: .bold))
                                    .foregroundStyle(rule.tint)
                            }
                            .shadow(color: rule.tint.opacity(0.5), radius: 8)

                            VStack(alignment: .leading, spacing: 5) {
                                Text(rule.title)
                                    .font(.headline.bold())
                                    .foregroundStyle(.white)
                                Text(rule.body)
                                    .font(.subheadline)
                                    .foregroundStyle(.white.opacity(0.7))
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            Spacer(minLength: 0)
                        }
                        .padding(16)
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
                                        .strokeBorder(rule.tint.opacity(0.3), lineWidth: 1)
                                )
                        )
                        .shadow(color: .black.opacity(0.3), radius: 10, y: 5)
                    }
                }
                .padding(20)
            }
        }
        .navigationTitle("How to Play")
        .navigationBarTitleDisplayMode(.inline)
    }
}

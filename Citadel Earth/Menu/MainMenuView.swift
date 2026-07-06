import SwiftUI

struct MainMenuView: View {

    let onSelect: (Route) -> Void

    @EnvironmentObject private var economy: EconomyStore

    private let tiles: [(Route, String, String, Color)] = [
        (.statistics, "Statistics", "chart.bar.fill", Color(hex: 0x7FD4FF)),
        (.howToPlay, "How to Play", "questionmark.circle.fill", Color(hex: 0x6FF0B5)),
        (.achievements, "Achievements", "trophy.fill", Color(hex: 0xFFD15A)),
        (.settings, "Settings", "gearshape.fill", Color(hex: 0xC8A2FF)),
        (.shop, "Shop", "bag.fill", Color(hex: 0xFF9D7A))
    ]

    private let columns = [GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14)]

    var body: some View {
        ZStack {
            SpaceBackdrop(
                top: Color(hex: 0x0C1A3A),
                bottom: Color(hex: 0x01040C),
                glowA: Color(hex: 0x2E6FB0),
                glowB: Color(hex: 0x7B3FB0)
            )

            ScrollView {
                VStack(spacing: 0) {
                    HStack {
                        Spacer()
                        StardustPill(amount: economy.stardust)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 8)

                    EmblemView()
                        .frame(width: 200, height: 200)
                        .padding(.top, 4)

                    Text("CITADEL EARTH")
                        .font(.system(size: 32, weight: .heavy, design: .rounded))
                        .foregroundStyle(
                            LinearGradient(colors: [.white, Color(hex: 0x8FD8FF)], startPoint: .top, endPoint: .bottom)
                        )
                        .tracking(3)
                        .shadow(color: Color(hex: 0x5FC9F8).opacity(0.6), radius: 16)
                        .padding(.top, 8)

                    Text("Shield the planet. Match every element.")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.65))
                        .padding(.top, 6)

                    MenuButton(title: "Play", icon: "play.fill", filled: true, action: { onSelect(.levelSelect) })
                        .padding(.horizontal, 40)
                        .padding(.top, 26)

                    LazyVGrid(columns: columns, spacing: 14) {
                        ForEach(tiles, id: \.1) { tile in
                            MenuTile(title: tile.1, icon: tile.2, tint: tile.3) {
                                onSelect(tile.0)
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 16)
                    .padding(.bottom, 24)
                }
            }
        }
        .navigationBarHidden(true)
    }
}

struct StardustPill: View {
    let amount: Int

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: "sparkles")
                .font(.system(size: 13, weight: .bold))
                .foregroundStyle(Color(hex: 0xFFD15A))
            Text("\(amount)")
                .font(.subheadline.weight(.heavy))
                .foregroundStyle(.white)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .background(
            Capsule()
                .fill(.white.opacity(0.08))
                .overlay(Capsule().strokeBorder(Color(hex: 0xFFD15A).opacity(0.35), lineWidth: 1))
        )
    }
}

struct MenuButton: View {
    let title: String
    let icon: String
    let filled: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Image(systemName: icon)
                Text(title)
                    .font(.title3.bold())
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 18)
            .foregroundStyle(filled ? Color(hex: 0x041024) : .white)
            .background(background)
            .shadow(color: filled ? Color(hex: 0x5FC9F8).opacity(0.55) : .black.opacity(0.4),
                    radius: filled ? 18 : 10, y: 8)
        }
    }

    @ViewBuilder
    private var background: some View {
        if filled {
            Capsule()
                .fill(
                    LinearGradient(colors: [Color(hex: 0xA9E6FF), Color(hex: 0x4FB8F5)], startPoint: .top, endPoint: .bottom)
                )
                .overlay(Capsule().stroke(.white.opacity(0.5), lineWidth: 1).blendMode(.overlay))
        } else {
            Capsule()
                .fill(.white.opacity(0.06))
                .overlay(Capsule().strokeBorder(.white.opacity(0.35), lineWidth: 1.5))
        }
    }
}

struct MenuTile: View {
    let title: String
    let icon: String
    let tint: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 10) {
                ZStack {
                    Circle().fill(tint.opacity(0.18)).frame(width: 52, height: 52)
                    Image(systemName: icon)
                        .font(.system(size: 23, weight: .bold))
                        .foregroundStyle(tint)
                }
                .shadow(color: tint.opacity(0.5), radius: 8)
                Text(title)
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(.white)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 22)
            .background(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(
                        LinearGradient(colors: [.white.opacity(0.1), .white.opacity(0.03)], startPoint: .top, endPoint: .bottom)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .strokeBorder(tint.opacity(0.3), lineWidth: 1)
                    )
            )
            .shadow(color: .black.opacity(0.3), radius: 10, y: 5)
        }
    }
}

struct EmblemView: View {
    var body: some View {
        TimelineView(.animation) { timeline in
            let angle = timeline.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 12) / 12 * 360

            ZStack {
                Circle()
                    .fill(
                        RadialGradient(colors: [Color(hex: 0x6BD0FF).opacity(0.35), .clear], center: .center, startRadius: 10, endRadius: 130)
                    )
                    .frame(width: 240, height: 240)
                    .blur(radius: 8)

                Circle()
                    .strokeBorder(.white.opacity(0.12), lineWidth: 1.5)
                    .frame(width: 190, height: 190)
                Circle()
                    .strokeBorder(.white.opacity(0.07), lineWidth: 1)
                    .frame(width: 150, height: 150)

                Circle()
                    .fill(
                        RadialGradient(
                            colors: [Color(hex: 0x7FD9FF), Color(hex: 0x2E6FB0), Color(hex: 0x123A66)],
                            center: UnitPoint(x: 0.35, y: 0.3),
                            startRadius: 2,
                            endRadius: 70
                        )
                    )
                    .frame(width: 100, height: 100)
                    .overlay(
                        Circle()
                            .fill(
                                LinearGradient(colors: [.white.opacity(0.45), .clear], startPoint: .topLeading, endPoint: .center)
                            )
                            .padding(10)
                            .blendMode(.screen)
                    )
                    .shadow(color: Color(hex: 0x5FC9F8).opacity(0.7), radius: 26)

                orb(symbol: "sun.max.fill", tint: Color(hex: 0xFF8A3D))
                    .offset(x: 95)
                    .rotationEffect(.degrees(angle))
                orb(symbol: "moon.fill", tint: Color(hex: 0xCFF4FF))
                    .offset(x: 95)
                    .rotationEffect(.degrees(angle + 180))
            }
        }
    }

    private func orb(symbol: String, tint: Color) -> some View {
        Image(systemName: symbol)
            .font(.system(size: 24, weight: .bold))
            .foregroundStyle(tint)
            .padding(9)
            .background(Circle().fill(tint.opacity(0.22)))
            .overlay(Circle().strokeBorder(tint.opacity(0.7), lineWidth: 1))
            .shadow(color: tint.opacity(0.7), radius: 12)
    }
}

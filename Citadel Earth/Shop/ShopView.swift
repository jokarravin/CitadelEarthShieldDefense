import SwiftUI

struct ShopView: View {

    @EnvironmentObject private var economy: EconomyStore

    var body: some View {
        ZStack {
            SpaceBackdrop(
                top: Color(hex: 0x10122E),
                bottom: Color(hex: 0x03040E),
                glowA: Color(hex: 0xC8A2FF),
                glowB: Color(hex: 0x3FA0B0)
            )

            ScrollView {
                VStack(spacing: 16) {
                    StardustBanner(amount: economy.stardust)

                    Text("Permanent upgrades that carry into every run.")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.6))
                        .frame(maxWidth: .infinity, alignment: .leading)

                    ForEach(ShopCatalog.items) { item in
                        ShopItemRow(
                            item: item,
                            owned: economy.owns(item.id),
                            canAfford: economy.canAfford(item),
                            onBuy: { _ = economy.purchase(item) }
                        )
                    }
                }
                .padding(20)
            }
        }
        .navigationTitle("Shop")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct StardustBanner: View {
    let amount: Int

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: "sparkles")
                .font(.system(size: 28, weight: .bold))
                .foregroundStyle(Color(hex: 0xFFD15A))
                .shadow(color: Color(hex: 0xFFD15A).opacity(0.6), radius: 10)
            VStack(alignment: .leading, spacing: 2) {
                Text("\(amount)")
                    .font(.system(size: 30, weight: .heavy, design: .rounded))
                    .foregroundStyle(.white)
                Text("STARDUST")
                    .font(.caption2.weight(.heavy))
                    .tracking(2)
                    .foregroundStyle(.white.opacity(0.6))
            }
            Spacer()
        }
        .padding(18)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color(hex: 0x2A2350), Color(hex: 0x120E2A)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .strokeBorder(Color(hex: 0xFFD15A).opacity(0.35), lineWidth: 1)
                )
        )
        .shadow(color: .black.opacity(0.35), radius: 12, y: 6)
    }
}

struct ShopItemRow: View {
    let item: ShopItem
    let owned: Bool
    let canAfford: Bool
    let onBuy: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 16) {
                ZStack {
                    Circle().fill(Color(hex: 0x7FD4FF).opacity(0.18)).frame(width: 52, height: 52)
                    Image(systemName: item.icon)
                        .font(.system(size: 24, weight: .bold))
                        .foregroundStyle(Color(hex: 0x9BE3FF))
                }
                .shadow(color: Color(hex: 0x5FC9F8).opacity(0.5), radius: 8)

                VStack(alignment: .leading, spacing: 4) {
                    Text(item.title)
                        .font(.headline.bold())
                        .foregroundStyle(.white)
                    Text(item.detail)
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.65))
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
            }

            Button(action: onBuy) {
                HStack(spacing: 6) {
                    if owned {
                        Image(systemName: "checkmark.circle.fill")
                        Text("Owned")
                    } else {
                        Image(systemName: "sparkles")
                        Text("\(item.price)")
                    }
                }
                .font(.subheadline.bold())
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .foregroundStyle(buttonForeground)
                .background(buttonBackground)
            }
            .disabled(owned || !canAfford)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [.white.opacity(owned ? 0.13 : 0.07), .white.opacity(0.03)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .strokeBorder(owned ? Color(hex: 0x6FF0B5).opacity(0.4) : .white.opacity(0.1), lineWidth: 1)
                )
        )
        .shadow(color: .black.opacity(0.3), radius: 10, y: 5)
    }

    private var buttonForeground: Color {
        if owned { return Color(hex: 0x6FF0B5) }
        return canAfford ? Color(hex: 0x041024) : .white.opacity(0.4)
    }

    @ViewBuilder
    private var buttonBackground: some View {
        if owned {
            Capsule().fill(.clear).overlay(Capsule().strokeBorder(Color(hex: 0x6FF0B5).opacity(0.5), lineWidth: 1.5))
        } else if canAfford {
            Capsule().fill(
                LinearGradient(colors: [Color(hex: 0xA9E6FF), Color(hex: 0x4FB8F5)], startPoint: .top, endPoint: .bottom)
            )
        } else {
            Capsule().fill(.white.opacity(0.08))
        }
    }
}

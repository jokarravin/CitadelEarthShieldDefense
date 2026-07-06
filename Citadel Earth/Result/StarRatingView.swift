import SwiftUI

struct StarRatingView: View {

    let earned: Int
    var size: CGFloat = 34
    var tint: Color = Color(hex: 0xFFD15A)

    var body: some View {
        HStack(spacing: 10) {
            ForEach(0..<3, id: \.self) { index in
                Image(systemName: index < earned ? "star.fill" : "star")
                    .font(.system(size: size, weight: .bold))
                    .foregroundStyle(index < earned ? tint : .white.opacity(0.25))
                    .shadow(color: index < earned ? tint.opacity(0.7) : .clear, radius: 10)
                    .scaleEffect(index < earned ? 1 : 0.85)
            }
        }
    }
}

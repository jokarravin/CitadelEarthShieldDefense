import SwiftUI

struct SwipeHint: View {

    let palette: Palette

    @State private var animate = false

    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: "chevron.up")
                .offset(y: animate ? -3 : 1)
            Image(systemName: "hand.draw.fill")
                .font(.system(size: 22, weight: .bold))
            Image(systemName: "chevron.down")
                .offset(y: animate ? 3 : -1)
            Text("SWIPE")
                .font(.system(size: 9, weight: .heavy))
                .tracking(2)
        }
        .font(.system(size: 14, weight: .bold))
        .foregroundStyle(.white.opacity(0.85))
        .padding(.vertical, 14)
        .padding(.horizontal, 16)
        .background(
            Capsule()
                .fill(.ultraThinMaterial)
                .overlay(Capsule().strokeBorder(palette.accent.opacity(0.35), lineWidth: 1))
        )
        .shadow(color: palette.accent.opacity(0.3), radius: 10)
        .onAppear {
            withAnimation(.easeInOut(duration: 0.7).repeatForever(autoreverses: true)) {
                animate = true
            }
        }
    }
}

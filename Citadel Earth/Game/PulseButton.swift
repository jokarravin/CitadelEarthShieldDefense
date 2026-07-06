import SwiftUI

struct PulseButton: View {

    let palette: Palette
    let energy: Double
    let ready: Bool
    let action: () -> Void

    @State private var pulsate = false

    var body: some View {
        Button(action: action) {
            ZStack {
                Circle()
                    .fill(palette.accent.opacity(ready ? 0.3 : 0.12))
                    .blur(radius: 8)

                Circle()
                    .fill(.white.opacity(0.05))
                    .overlay(Circle().strokeBorder(.white.opacity(0.18), lineWidth: 1))

                Circle()
                    .trim(from: 0, to: max(0.001, energy))
                    .stroke(
                        LinearGradient(
                            colors: [palette.iceGlow, palette.accent],
                            startPoint: .top,
                            endPoint: .bottom
                        ),
                        style: StrokeStyle(lineWidth: 5, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))
                    .padding(5)

                VStack(spacing: 2) {
                    Image(systemName: "bolt.fill")
                        .font(.system(size: 22, weight: .bold))
                    Text("PULSE")
                        .font(.system(size: 9, weight: .heavy))
                        .tracking(1)
                }
                .foregroundStyle(ready ? .white : .white.opacity(0.45))
            }
            .frame(width: 78, height: 78)
            .scaleEffect(ready && pulsate ? 1.06 : 1)
            .shadow(color: palette.accent.opacity(ready ? 0.6 : 0.2), radius: ready ? 16 : 6)
        }
        .disabled(!ready)
        .onAppear {
            withAnimation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true)) {
                pulsate = true
            }
        }
    }
}

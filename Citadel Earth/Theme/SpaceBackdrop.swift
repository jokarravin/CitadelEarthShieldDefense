import SwiftUI

struct SpaceBackdrop: View {

    var top: Color
    var bottom: Color
    var glowA: Color
    var glowB: Color

    @AppStorage(SettingsKey.reduceMotion) private var reduceMotion = false
    private let stars = StarField.generate(count: 110)

    var body: some View {
        ZStack {
            LinearGradient(colors: [top, bottom], startPoint: .top, endPoint: .bottom)

            GeometryReader { geo in
                ZStack {
                    nebula(color: glowA, size: geo.size.width * 1.3)
                        .position(x: geo.size.width * 0.18, y: geo.size.height * 0.16)
                    nebula(color: glowB, size: geo.size.width * 1.5)
                        .position(x: geo.size.width * 0.85, y: geo.size.height * 0.78)
                    nebula(color: glowA, size: geo.size.width * 0.9)
                        .position(x: geo.size.width * 0.95, y: geo.size.height * 0.1)
                }
            }

            if reduceMotion {
                Canvas { context, size in
                    drawStatic(context: context, size: size)
                }
            } else {
                TimelineView(.animation) { timeline in
                    Canvas { context, size in
                        let time = timeline.date.timeIntervalSinceReferenceDate
                        for star in stars {
                            let phase = star.x * 6.28 + star.y * 9.42
                            let twinkle = 0.45 + 0.55 * (0.5 + 0.5 * sin(time * 1.6 + phase))
                            drawStar(context: context, size: size, star: star, alpha: star.opacity * twinkle)
                        }
                    }
                }
            }

            RadialGradient(
                colors: [.clear, .black.opacity(0.55)],
                center: .center,
                startRadius: 120,
                endRadius: 560
            )
        }
        .ignoresSafeArea()
    }

    private func drawStatic(context: GraphicsContext, size: CGSize) {
        for star in stars {
            drawStar(context: context, size: size, star: star, alpha: star.opacity)
        }
    }

    private func drawStar(context: GraphicsContext, size: CGSize, star: StarSpec, alpha: Double) {
        let point = CGPoint(x: star.x * size.width, y: star.y * size.height)
        let r = star.radius
        if r > 2 {
            context.fill(
                Path(ellipseIn: CGRect(x: point.x - r * 2, y: point.y - r * 2, width: r * 4, height: r * 4)),
                with: .radialGradient(
                    Gradient(colors: [.white.opacity(alpha * 0.5), .clear]),
                    center: point, startRadius: 0, endRadius: r * 2
                )
            )
        }
        context.fill(
            Path(ellipseIn: CGRect(x: point.x - r / 2, y: point.y - r / 2, width: r, height: r)),
            with: .color(.white.opacity(alpha))
        )
    }

    private func nebula(color: Color, size: CGFloat) -> some View {
        Circle()
            .fill(
                RadialGradient(
                    colors: [color.opacity(0.5), color.opacity(0.12), .clear],
                    center: .center,
                    startRadius: 0,
                    endRadius: size / 2
                )
            )
            .frame(width: size, height: size)
            .blur(radius: 50)
    }
}

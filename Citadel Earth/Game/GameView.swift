import SwiftUI

struct GameContainerView: View {

    let level: LevelConfig
    let onExit: () -> Void
    let onPlayAgain: (LevelConfig) -> Void
    let onAdvance: (LevelConfig) -> Void

    @StateObject private var viewModel: GameViewModel
    @EnvironmentObject private var statistics: StatisticsStore

    init(level: LevelConfig,
         onExit: @escaping () -> Void,
         onPlayAgain: @escaping (LevelConfig) -> Void,
         onAdvance: @escaping (LevelConfig) -> Void) {
        self.level = level
        self.onExit = onExit
        self.onPlayAgain = onPlayAgain
        self.onAdvance = onAdvance
        _viewModel = StateObject(wrappedValue: GameViewModel(level: level, onFinish: { result in
            StatisticsStore.shared.record(result)
            EconomyStore.shared.reward(for: result)
        }))
    }

    var body: some View {
        ZStack {
            GameView(viewModel: viewModel, onQuit: { viewModel.stop(); onExit() })

            if viewModel.status == .won || viewModel.status == .lost {
                ResultView(
                    level: level,
                    didWin: viewModel.status == .won,
                    blocks: viewModel.blocks,
                    score: viewModel.score,
                    stars: viewModel.earnedStars,
                    perfectBlocks: viewModel.perfectBlocksCount,
                    bestCombo: viewModel.bestCombo,
                    survival: viewModel.elapsed,
                    hasNext: statistics.isUnlocked(level.id + 1) && LevelLibrary.all.contains(where: { $0.id == level.id + 1 }),
                    onRetry: { onPlayAgain(level) },
                    onNext: {
                        if let next = LevelLibrary.all.first(where: { $0.id == level.id + 1 }) {
                            onAdvance(next)
                        }
                    },
                    onMenu: onExit
                )
                .transition(.opacity)
            }
        }
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)
        .onDisappear { viewModel.stop() }
    }
}

struct GameView: View {

    @ObservedObject var viewModel: GameViewModel
    let onQuit: () -> Void

    @State private var lastDragHeight: CGFloat = 0
    private let rotationSensitivity: Double = 0.011

    private let stars: [StarSpec] = StarField.generate(count: 70)

    var body: some View {
        GeometryReader { geo in
            let palette = viewModel.level.palette
            ZStack {
                LinearGradient(
                    colors: [palette.backgroundTop, palette.backgroundBottom],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                Circle()
                    .fill(
                        RadialGradient(
                            colors: [palette.accent.opacity(0.28), .clear],
                            center: .center, startRadius: 0, endRadius: geo.size.width * 0.7
                        )
                    )
                    .frame(width: geo.size.width * 1.4)
                    .blur(radius: 40)
                    .position(x: geo.size.width * 0.5, y: geo.size.height * 0.42)

                Canvas { context, size in
                    drawStars(context: context, size: size)
                    drawOrbitGuide(context: context, size: size, palette: palette)
                    drawPlanet(context: context, size: size, palette: palette)
                    drawShields(context: context, size: size, palette: palette)
                    drawAsteroids(context: context, palette: palette)
                    drawBursts(context: context, palette: palette)
                    drawFloatingTexts(context: context)
                }
                .ignoresSafeArea()

                RadialGradient(
                    colors: [.clear, .black.opacity(0.5)],
                    center: .center,
                    startRadius: geo.size.height * 0.22,
                    endRadius: geo.size.height * 0.62
                )
                .ignoresSafeArea()
                .allowsHitTesting(false)

                Color.clear
                    .contentShape(Rectangle())
                    .gesture(rotationGesture)

                hud(palette: palette)

                if viewModel.status == .ready {
                    startOverlay(palette: palette)
                }
            }
            .onAppear {
                viewModel.configure(size: geo.size)
            }
            .onChange(of: geo.size) { newValue in
                viewModel.configure(size: newValue)
            }
        }
    }

    private func hud(palette: Palette) -> some View {
        VStack {
            HStack(alignment: .top) {
                Button(action: onQuit) {
                    Image(systemName: "xmark")
                        .font(.headline.bold())
                        .foregroundStyle(.white)
                        .padding(12)
                        .background(.white.opacity(0.12), in: Circle())
                }

                Spacer()

                VStack(spacing: 2) {
                    Text("\(viewModel.blocks) / \(viewModel.goal)")
                        .font(.system(size: 28, weight: .heavy, design: .rounded))
                        .foregroundStyle(.white)
                        .shadow(color: palette.accent.opacity(0.7), radius: 10)
                    Text("\(viewModel.score) PTS")
                        .font(.caption2.weight(.bold))
                        .tracking(1)
                        .foregroundStyle(palette.accent)
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 8)
                .background(
                    Capsule().fill(.ultraThinMaterial)
                        .overlay(Capsule().strokeBorder(.white.opacity(0.12), lineWidth: 1))
                )

                Spacer()

                VStack(alignment: .trailing, spacing: 4) {
                    Text(timeText)
                        .font(.system(size: 18, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                    Text("×\(viewModel.multiplier)  •  \(viewModel.combo)")
                        .font(.caption2.weight(.heavy))
                        .foregroundStyle(palette.accent)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(
                    Capsule().fill(.ultraThinMaterial)
                        .overlay(Capsule().strokeBorder(.white.opacity(0.1), lineWidth: 1))
                )
            }
            .padding(.horizontal, 22)
            .padding(.top, 14)

            Spacer()

            HStack(alignment: .bottom) {
                SwipeHint(palette: palette)
                Spacer()
                PulseButton(
                    palette: palette,
                    energy: viewModel.energy,
                    ready: viewModel.pulseReady,
                    action: { viewModel.firePulse() }
                )
            }
            .padding(.horizontal, 28)
            .padding(.bottom, 40)
        }
    }

    private var rotationGesture: some Gesture {
        DragGesture(minimumDistance: 0)
            .onChanged { value in
                let delta = value.translation.height - lastDragHeight
                lastDragHeight = value.translation.height
                viewModel.rotate(by: Double(-delta) * rotationSensitivity)
            }
            .onEnded { _ in
                lastDragHeight = 0
            }
    }

    private func startOverlay(palette: Palette) -> some View {
        ZStack {
            Color.black.opacity(0.5).ignoresSafeArea()
            VStack(spacing: 18) {
                Text(viewModel.level.name)
                    .font(.system(size: 30, weight: .heavy, design: .rounded))
                    .foregroundStyle(.white)
                    .shadow(color: palette.accent.opacity(0.6), radius: 12)
                VStack(spacing: 10) {
                    Text("Swipe up or down anywhere to swing the Sun and Moon shields. Block each asteroid with the opposite element.")
                    Text("Center hits score PERFECT. Catch glowing Aurora rocks for bonus charge, then unleash PULSE to clear the field.")
                }
                .font(.subheadline)
                .multilineTextAlignment(.center)
                .foregroundStyle(.white.opacity(0.85))
                .padding(.horizontal, 8)
                Button(action: { viewModel.begin() }) {
                    Text("Start")
                        .font(.headline.bold())
                        .foregroundStyle(Color(hex: 0x041024))
                        .padding(.horizontal, 56)
                        .padding(.vertical, 15)
                        .background(
                            Capsule().fill(
                                LinearGradient(
                                    colors: [palette.iceGlow, palette.accent],
                                    startPoint: .top, endPoint: .bottom
                                )
                            )
                        )
                        .shadow(color: palette.accent.opacity(0.6), radius: 16, y: 6)
                }
                .padding(.top, 4)
            }
            .padding(28)
            .frame(maxWidth: 340)
            .background(
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 28, style: .continuous)
                            .strokeBorder(palette.accent.opacity(0.4), lineWidth: 1)
                    )
            )
            .shadow(color: .black.opacity(0.5), radius: 24, y: 10)
            .padding(28)
        }
    }

    private var timeText: String {
        let total = Int(viewModel.elapsed)
        return String(format: "%02d:%02d", total / 60, total % 60)
    }

    private func drawStars(context: GraphicsContext, size: CGSize) {
        let time = viewModel.elapsed
        for star in stars {
            let phase = star.x * 6.28 + star.y * 9.42
            let twinkle = 0.45 + 0.55 * (0.5 + 0.5 * sin(time * 2 + phase))
            let alpha = star.opacity * twinkle
            let point = CGPoint(x: star.x * size.width, y: star.y * size.height)
            let r = star.radius
            context.fill(
                Path(ellipseIn: CGRect(x: point.x - r / 2, y: point.y - r / 2, width: r, height: r)),
                with: .color(.white.opacity(alpha))
            )
        }
    }

    private func drawOrbitGuide(context: GraphicsContext, size: CGSize, palette: Palette) {
        let center = CGPoint(x: size.width / 2, y: size.height / 2)
        let radius = viewModel.orbitRadius
        let rect = CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2)
        context.stroke(
            Path(ellipseIn: rect),
            with: .color(.white.opacity(0.08)),
            style: StrokeStyle(lineWidth: 1, dash: [4, 8])
        )
    }

    private func drawPlanet(context: GraphicsContext, size: CGSize, palette: Palette) {
        let center = CGPoint(x: size.width / 2, y: size.height / 2)
        let radius = viewModel.planetRadius
        let lightCenter = CGPoint(x: center.x - radius * 0.35, y: center.y - radius * 0.35)

        let glowRect = CGRect(
            x: center.x - radius * 1.9,
            y: center.y - radius * 1.9,
            width: radius * 3.8,
            height: radius * 3.8
        )
        context.fill(
            Path(ellipseIn: glowRect),
            with: .radialGradient(
                Gradient(colors: [palette.planetGlow.opacity(0.55), palette.planetGlow.opacity(0.12), .clear]),
                center: center,
                startRadius: radius * 0.7,
                endRadius: radius * 1.9
            )
        )

        let planetRect = CGRect(
            x: center.x - radius,
            y: center.y - radius,
            width: radius * 2,
            height: radius * 2
        )
        let planetPath = Path(ellipseIn: planetRect)

        context.fill(
            planetPath,
            with: .radialGradient(
                Gradient(colors: [palette.planetGlow, palette.planetCore, palette.backgroundBottom]),
                center: lightCenter,
                startRadius: 0,
                endRadius: radius * 1.7
            )
        )

        var surface = context
        surface.clip(to: planetPath)

        for index in 0..<3 {
            let offset = radius * (0.2 + Double(index) * 0.32)
            let bandRect = CGRect(
                x: center.x - radius * 1.2,
                y: center.y - radius + offset,
                width: radius * 2.4,
                height: radius * 0.22
            )
            surface.fill(
                Path(ellipseIn: bandRect),
                with: .color(palette.planetCore.opacity(0.35))
            )
        }

        surface.fill(
            planetPath,
            with: .radialGradient(
                Gradient(colors: [.clear, .black.opacity(0.55)]),
                center: CGPoint(x: center.x + radius * 0.5, y: center.y + radius * 0.5),
                startRadius: radius * 0.4,
                endRadius: radius * 1.5
            )
        )

        surface.fill(
            Path(ellipseIn: CGRect(x: lightCenter.x - radius * 0.5, y: lightCenter.y - radius * 0.5, width: radius * 0.9, height: radius * 0.9)),
            with: .radialGradient(
                Gradient(colors: [.white.opacity(0.4), .clear]),
                center: lightCenter,
                startRadius: 0,
                endRadius: radius * 0.7
            )
        )

        context.stroke(
            planetPath,
            with: .color(palette.planetGlow.opacity(0.7)),
            style: StrokeStyle(lineWidth: 1.5)
        )
    }

    private func drawShields(context: GraphicsContext, size: CGSize, palette: Palette) {
        let center = CGPoint(x: size.width / 2, y: size.height / 2)
        let radius = viewModel.orbitRadius
        let width = max(14, viewModel.orbitRadius * 0.2)
        let fireAngle = viewModel.fireShieldAngle

        var firePath = Path()
        firePath.addArc(
            center: center,
            radius: radius,
            startAngle: .radians(fireAngle - .pi / 2),
            endAngle: .radians(fireAngle + .pi / 2),
            clockwise: false
        )

        var icePath = Path()
        icePath.addArc(
            center: center,
            radius: radius,
            startAngle: .radians(fireAngle + .pi / 2),
            endAngle: .radians(fireAngle + 3 * .pi / 2),
            clockwise: false
        )

        let fireStart = viewModel.point(angle: fireAngle - .pi / 2, distance: radius)
        let fireEnd = viewModel.point(angle: fireAngle + .pi / 2, distance: radius)
        let iceStart = viewModel.point(angle: fireAngle + .pi / 2, distance: radius)
        let iceEnd = viewModel.point(angle: fireAngle + 3 * .pi / 2, distance: radius)

        context.stroke(firePath, with: .color(palette.fireGlow.opacity(0.3)), style: StrokeStyle(lineWidth: width * 2, lineCap: .round))
        context.stroke(icePath, with: .color(palette.iceGlow.opacity(0.3)), style: StrokeStyle(lineWidth: width * 2, lineCap: .round))

        context.stroke(
            firePath,
            with: .linearGradient(
                Gradient(colors: [palette.fire, palette.fireGlow, palette.fire]),
                startPoint: fireStart, endPoint: fireEnd
            ),
            style: StrokeStyle(lineWidth: width, lineCap: .round)
        )
        context.stroke(
            icePath,
            with: .linearGradient(
                Gradient(colors: [palette.ice, palette.iceGlow, palette.ice]),
                startPoint: iceStart, endPoint: iceEnd
            ),
            style: StrokeStyle(lineWidth: width, lineCap: .round)
        )

        context.stroke(firePath, with: .color(.white.opacity(0.5)), style: StrokeStyle(lineWidth: width * 0.22, lineCap: .round))
        context.stroke(icePath, with: .color(.white.opacity(0.5)), style: StrokeStyle(lineWidth: width * 0.22, lineCap: .round))

        drawSun(context: context, center: viewModel.point(angle: fireAngle, distance: radius), palette: palette, width: width)
        drawMoon(context: context, center: viewModel.point(angle: fireAngle + .pi, distance: radius), palette: palette, width: width)
    }

    private func drawSun(context: GraphicsContext, center: CGPoint, palette: Palette, width: Double) {
        let size = width * 1.7
        let rect = CGRect(x: center.x - size / 2, y: center.y - size / 2, width: size, height: size)
        context.fill(Path(ellipseIn: rect), with: .color(palette.fireGlow))
        context.fill(
            Path(ellipseIn: rect.insetBy(dx: size * 0.22, dy: size * 0.22)),
            with: .color(palette.fire)
        )
        let rayCount = 8
        for index in 0..<rayCount {
            let angle = Double(index) / Double(rayCount) * 2 * .pi
            let inner = CGPoint(x: center.x + cos(angle) * size * 0.55, y: center.y + sin(angle) * size * 0.55)
            let outer = CGPoint(x: center.x + cos(angle) * size * 0.78, y: center.y + sin(angle) * size * 0.78)
            var ray = Path()
            ray.move(to: inner)
            ray.addLine(to: outer)
            context.stroke(ray, with: .color(palette.fireGlow), style: StrokeStyle(lineWidth: 3, lineCap: .round))
        }
    }

    private func drawMoon(context: GraphicsContext, center: CGPoint, palette: Palette, width: Double) {
        let size = width * 1.7
        let rect = CGRect(x: center.x - size / 2, y: center.y - size / 2, width: size, height: size)
        context.fill(Path(ellipseIn: rect), with: .color(palette.iceGlow))
        let cutout = rect.offsetBy(dx: size * 0.32, dy: -size * 0.12)
        context.fill(Path(ellipseIn: cutout), with: .color(palette.ice.opacity(0.95)))
    }

    private func drawAsteroids(context: GraphicsContext, palette: Palette) {
        for asteroid in viewModel.asteroids {
            let position = viewModel.point(angle: asteroid.angle, distance: asteroid.distance)
            let isWild = asteroid.kind == .wild
            let color = isWild ? Color(hex: 0xC8A2FF) : (asteroid.element == .fire ? palette.fire : palette.ice)
            let glow = isWild ? Color(hex: 0xFFE9A8) : (asteroid.element == .fire ? palette.fireGlow : palette.iceGlow)
            let r = asteroid.radius

            let tailStart = viewModel.point(angle: asteroid.angle, distance: asteroid.distance + r * 1.2)
            let tailEnd = viewModel.point(angle: asteroid.angle, distance: asteroid.distance + r * 6)
            var tail = Path()
            tail.move(to: tailStart)
            tail.addLine(to: tailEnd)
            context.stroke(
                tail,
                with: .linearGradient(
                    Gradient(colors: [glow.opacity(0.6), .clear]),
                    startPoint: tailStart, endPoint: tailEnd
                ),
                style: StrokeStyle(lineWidth: r * 1.1, lineCap: .round)
            )

            let glowRect = CGRect(x: position.x - r * 2, y: position.y - r * 2, width: r * 4, height: r * 4)
            context.fill(
                Path(ellipseIn: glowRect),
                with: .radialGradient(
                    Gradient(colors: [glow.opacity(0.55), .clear]),
                    center: position,
                    startRadius: 0,
                    endRadius: r * 2
                )
            )

            let rect = CGRect(x: position.x - r, y: position.y - r, width: r * 2, height: r * 2)
            context.fill(
                Path(ellipseIn: rect),
                with: .radialGradient(
                    Gradient(colors: [glow, color, color.opacity(0.85)]),
                    center: CGPoint(x: position.x - r * 0.35, y: position.y - r * 0.35),
                    startRadius: 0,
                    endRadius: r * 1.5
                )
            )

            context.fill(
                Path(ellipseIn: CGRect(x: position.x - r * 0.55, y: position.y - r * 0.55, width: r * 0.5, height: r * 0.5)),
                with: .color(.white.opacity(0.55))
            )

            context.stroke(
                Path(ellipseIn: rect),
                with: .color(glow.opacity(0.8)),
                style: StrokeStyle(lineWidth: isWild ? 2 : 1)
            )

            if isWild {
                let spikeCount = 4
                for index in 0..<spikeCount {
                    let angle = viewModel.elapsed * 1.5 + Double(index) / Double(spikeCount) * 2 * .pi
                    let tip = CGPoint(x: position.x + cos(angle) * r * 1.7, y: position.y + sin(angle) * r * 1.7)
                    let base1 = CGPoint(x: position.x + cos(angle + 0.25) * r * 0.6, y: position.y + sin(angle + 0.25) * r * 0.6)
                    let base2 = CGPoint(x: position.x + cos(angle - 0.25) * r * 0.6, y: position.y + sin(angle - 0.25) * r * 0.6)
                    var spike = Path()
                    spike.move(to: base1)
                    spike.addLine(to: tip)
                    spike.addLine(to: base2)
                    spike.closeSubpath()
                    context.fill(spike, with: .color(glow.opacity(0.85)))
                }
            }
        }
    }

    private func drawFloatingTexts(context: GraphicsContext) {
        for item in viewModel.floatingTexts {
            let progress = item.age / item.lifetime
            let point = CGPoint(x: item.position.x, y: item.position.y - progress * 38)
            let resolved = Text(item.text)
                .font(.system(size: 15, weight: .heavy, design: .rounded))
                .foregroundColor(item.color)
            var layer = context
            layer.opacity = 1 - progress
            layer.draw(resolved, at: point, anchor: .center)
        }
    }

    private func drawBursts(context: GraphicsContext, palette: Palette) {
        for burst in viewModel.bursts {
            let progress = burst.age / burst.lifetime
            let opacity = 1 - progress

            if burst.success {
                let color = burst.element == .fire ? palette.fire : palette.ice
                let glow = burst.element == .fire ? palette.fireGlow : palette.iceGlow
                let radius = viewModel.orbitRadius * 0.4 * progress
                let rect = CGRect(x: burst.position.x - radius, y: burst.position.y - radius, width: radius * 2, height: radius * 2)
                context.stroke(
                    Path(ellipseIn: rect),
                    with: .color(glow.opacity(opacity)),
                    style: StrokeStyle(lineWidth: 4)
                )
                let sparkRadius = viewModel.orbitRadius * 0.2 * (1 - progress)
                context.fill(
                    Path(ellipseIn: CGRect(x: burst.position.x - sparkRadius, y: burst.position.y - sparkRadius, width: sparkRadius * 2, height: sparkRadius * 2)),
                    with: .radialGradient(
                        Gradient(colors: [.white.opacity(opacity), color.opacity(opacity * 0.5), .clear]),
                        center: burst.position, startRadius: 0, endRadius: sparkRadius
                    )
                )
            } else {
                let core = Color(hex: 0xFFE08A)
                let flame = Color(hex: 0xFF5630)
                let radius = viewModel.orbitRadius * 1.0 * progress
                let rect = CGRect(x: burst.position.x - radius, y: burst.position.y - radius, width: radius * 2, height: radius * 2)
                context.stroke(
                    Path(ellipseIn: rect),
                    with: .color(flame.opacity(opacity)),
                    style: StrokeStyle(lineWidth: 8 * opacity + 2)
                )
                let fireRadius = radius * 0.7
                context.fill(
                    Path(ellipseIn: CGRect(x: burst.position.x - fireRadius, y: burst.position.y - fireRadius, width: fireRadius * 2, height: fireRadius * 2)),
                    with: .radialGradient(
                        Gradient(colors: [core.opacity(opacity), flame.opacity(opacity * 0.7), .clear]),
                        center: burst.position, startRadius: 0, endRadius: fireRadius
                    )
                )
                let shardCount = 10
                let baseAngle = Double(burst.position.x + burst.position.y)
                for index in 0..<shardCount {
                    let angle = baseAngle + Double(index) / Double(shardCount) * 2 * .pi
                    let inner = radius * 0.6
                    let outer = radius * (1.1 + 0.4 * Double((index % 3)) / 2)
                    let start = CGPoint(x: burst.position.x + cos(angle) * inner, y: burst.position.y + sin(angle) * inner)
                    let end = CGPoint(x: burst.position.x + cos(angle) * outer, y: burst.position.y + sin(angle) * outer)
                    var shard = Path()
                    shard.move(to: start)
                    shard.addLine(to: end)
                    context.stroke(shard, with: .color(core.opacity(opacity)), style: StrokeStyle(lineWidth: 3, lineCap: .round))
                }
            }
        }
    }
}

struct StarSpec {
    let x: Double
    let y: Double
    let radius: Double
    let opacity: Double
}

enum StarField {
    static func generate(count: Int) -> [StarSpec] {
        var generator = SystemRandomNumberGenerator()
        return (0..<count).map { _ in
            StarSpec(
                x: Double.random(in: 0...1, using: &generator),
                y: Double.random(in: 0...1, using: &generator),
                radius: Double.random(in: 1...2.6, using: &generator),
                opacity: Double.random(in: 0.2...0.9, using: &generator)
            )
        }
    }
}

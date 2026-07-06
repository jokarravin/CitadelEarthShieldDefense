import SwiftUI
import Combine
import QuartzCore

@MainActor
final class GameViewModel: ObservableObject {

    enum Status {
        case ready
        case running
        case won
        case lost
    }

    let level: LevelConfig

    @Published private(set) var asteroids: [Asteroid] = []
    @Published private(set) var bursts: [Burst] = []
    @Published private(set) var floatingTexts: [FloatingText] = []
    @Published private(set) var orbitAngle: Double = -.pi / 2
    @Published private(set) var blocks: Int = 0
    @Published private(set) var combo: Int = 0
    @Published private(set) var bestCombo: Int = 0
    @Published private(set) var multiplier: Int = 1
    @Published private(set) var score: Int = 0
    @Published private(set) var energy: Double = 0
    @Published private(set) var elapsed: Double = 0
    @Published private(set) var status: Status = .ready
    @Published private(set) var spinIntensity: Double = 0

    private var fireBlocked = 0
    private var iceBlocked = 0
    private var perfectBlocks = 0
    private var wildBlocked = 0
    private var spawnAccumulator: Double = 0

    private let perfectWindow: Double = 0.32
    private let multiplierCap: Int = 9

    var pulseReady: Bool { energy >= 1 }

    private var fieldSize: CGSize = .zero
    private(set) var planetRadius: Double = 40
    private(set) var orbitRadius: Double = 120

    private var displayLink: CADisplayLink?
    private var lastTimestamp: CFTimeInterval = 0

    private let onFinish: (RoundResult) -> Void

    init(level: LevelConfig, onFinish: @escaping (RoundResult) -> Void) {
        self.level = level
        self.onFinish = onFinish
    }

    var goal: Int { level.goalBlocks }

    func configure(size: CGSize) {
        guard size.width > 0, size.height > 0 else { return }
        fieldSize = size
        let minSide = min(size.width, size.height)
        planetRadius = minSide * 0.075
        orbitRadius = minSide * 0.23
    }

    func begin() {
        guard status == .ready else { return }
        status = .running
        if EconomyStore.shared.owns("kickstart") {
            energy = 0.25
        }
        lastTimestamp = 0
        let link = CADisplayLink(target: self, selector: #selector(step(_:)))
        link.add(to: .main, forMode: .common)
        displayLink = link
    }

    func stop() {
        displayLink?.invalidate()
        displayLink = nil
    }

    func rotate(by delta: Double) {
        guard status == .running else { return }
        orbitAngle += delta
    }

    var fireShieldAngle: Double { orbitAngle }
    var iceShieldAngle: Double { orbitAngle + .pi }

    @objc private func step(_ link: CADisplayLink) {
        guard status == .running else { return }
        if lastTimestamp == 0 {
            lastTimestamp = link.timestamp
            return
        }
        let dt = min(link.timestamp - lastTimestamp, 1.0 / 20.0)
        lastTimestamp = link.timestamp
        advance(by: dt)
    }

    private func advance(by dt: Double) {
        elapsed += dt

        let spinSpeed = level.baseSpin + level.spinGrowth * elapsed
        spinIntensity = spinSpeed
        orbitAngle += spinSpeed * dt

        spawnAsteroids(dt: dt)
        moveAsteroids(dt: dt)
        ageEffects(dt: dt)
    }

    private func spawnAsteroids(dt: Double) {
        spawnAccumulator += dt
        let interval = max(level.minSpawnInterval, level.initialSpawnInterval - level.spawnTightening * elapsed)
        guard spawnAccumulator >= interval, asteroids.count < level.maxConcurrent else { return }
        spawnAccumulator = 0

        let angle = Double.random(in: 0..<(2 * .pi))
        let spawnDistance = hypot(fieldSize.width, fieldSize.height) / 2 + 80
        let element: Element = Bool.random() ? .fire : .ice
        let speed = level.asteroidSpeed + level.speedGrowth * elapsed
        let wildChance = EconomyStore.shared.owns("aurora_magnet") ? level.wildChance * 1.6 : level.wildChance
        let isWild = elapsed > 6 && Double.random(in: 0...1) < wildChance
        let asteroid = Asteroid(
            element: element,
            angle: angle,
            distance: spawnDistance,
            speed: speed,
            radius: Double.random(in: 16...24),
            spin: Double.random(in: -2...2),
            kind: isWild ? .wild : .normal
        )
        asteroids.append(asteroid)
    }

    private func moveAsteroids(dt: Double) {
        var survivors: [Asteroid] = []
        for var asteroid in asteroids {
            asteroid.distance -= asteroid.speed * dt
            if asteroid.distance <= orbitRadius {
                evaluateImpact(asteroid)
                if status != .running { return }
            } else {
                survivors.append(asteroid)
            }
        }
        asteroids = survivors
    }

    private func evaluateImpact(_ asteroid: Asteroid) {
        let shieldHalf = shieldElement(at: asteroid.angle)
        let position = point(angle: asteroid.angle, distance: orbitRadius)

        if asteroid.kind == .wild {
            registerBlock(asteroid: asteroid, shieldHalf: shieldHalf, position: position, wild: true)
            return
        }

        if shieldHalf != asteroid.element {
            registerBlock(asteroid: asteroid, shieldHalf: shieldHalf, position: position, wild: false)
        } else {
            bursts.append(Burst(position: point(angle: asteroid.angle, distance: planetRadius), element: asteroid.element, lifetime: 0.8, success: false))
            combo = 0
            Haptics.notify(.error)
            finish(won: false)
        }
    }

    private func registerBlock(asteroid: Asteroid, shieldHalf: Element, position: CGPoint, wild: Bool) {
        let center = shieldHalf == .fire ? fireShieldAngle : iceShieldAngle
        let isPerfect = abs(shortestDelta(asteroid.angle, center)) < perfectWindow

        blocks += 1
        combo += 1
        bestCombo = max(bestCombo, combo)
        let divisor = EconomyStore.shared.owns("momentum") ? 2 : 3
        multiplier = min(multiplierCap, 1 + combo / divisor)

        if asteroid.element == .fire { fireBlocked += 1 } else { iceBlocked += 1 }

        var gained = 100 * multiplier
        var popup = "+\(gained)"
        var popupColor = shieldHalf == .fire ? level.palette.fireGlow : level.palette.iceGlow

        if wild {
            wildBlocked += 1
            gained += 250
            energy = min(1, energy + 0.4)
            popup = "AURORA +\(gained)"
            popupColor = level.palette.accent
            Haptics.tap(.medium)
        } else if isPerfect {
            perfectBlocks += 1
            let bonus = 120 * multiplier
            gained += bonus
            energy = min(1, energy + 0.18)
            popup = "PERFECT +\(gained)"
            popupColor = .white
            Haptics.notify(.success)
        } else {
            energy = min(1, energy + 0.1)
            Haptics.tap(.light)
        }

        score += gained
        floatingTexts.append(FloatingText(position: position, text: popup, color: popupColor))
        bursts.append(Burst(position: position, element: shieldHalf, lifetime: isPerfect || wild ? 0.6 : 0.45, success: true, perfect: isPerfect || wild))

        if blocks >= level.goalBlocks {
            Haptics.notify(.success)
            finish(won: true)
        }
    }

    func firePulse() {
        guard status == .running, pulseReady else { return }
        energy = 0
        Haptics.tap(.heavy)
        let center = CGPoint(x: fieldSize.width / 2, y: fieldSize.height / 2)
        bursts.append(Burst(position: center, element: .ice, lifetime: 0.7, success: true, perfect: true))
        for asteroid in asteroids {
            let position = point(angle: asteroid.angle, distance: asteroid.distance)
            score += 60
            bursts.append(Burst(position: position, element: asteroid.element, lifetime: 0.4, success: true))
        }
        if !asteroids.isEmpty {
            floatingTexts.append(FloatingText(position: CGPoint(x: center.x, y: center.y - orbitRadius), text: "PULSE +\(asteroids.count * 60)", color: level.palette.accent))
        }
        asteroids.removeAll()
    }

    private func shieldElement(at angle: Double) -> Element {
        let difference = shortestDelta(angle, fireShieldAngle)
        return abs(difference) <= .pi / 2 ? .fire : .ice
    }

    private func ageEffects(dt: Double) {
        for index in bursts.indices {
            bursts[index].age += dt
        }
        bursts.removeAll { $0.age >= $0.lifetime }

        for index in floatingTexts.indices {
            floatingTexts[index].age += dt
        }
        floatingTexts.removeAll { $0.age >= $0.lifetime }
    }

    private func finish(won: Bool) {
        status = won ? .won : .lost
        stop()
        let result = RoundResult(
            levelID: level.id,
            didWin: won,
            blocks: blocks,
            fireBlocked: fireBlocked,
            iceBlocked: iceBlocked,
            bestCombo: bestCombo,
            survival: elapsed,
            score: score,
            perfectBlocks: perfectBlocks,
            wildBlocked: wildBlocked,
            stars: level.stars(for: score, didWin: won)
        )
        onFinish(result)
    }

    var earnedStars: Int {
        level.stars(for: score, didWin: status == .won)
    }

    var perfectBlocksCount: Int { perfectBlocks }

    func point(angle: Double, distance: Double) -> CGPoint {
        let centerX = fieldSize.width / 2
        let centerY = fieldSize.height / 2
        return CGPoint(x: centerX + cos(angle) * distance, y: centerY + sin(angle) * distance)
    }

    private func shortestDelta(_ lhs: Double, _ rhs: Double) -> Double {
        var delta = (lhs - rhs).truncatingRemainder(dividingBy: 2 * .pi)
        if delta > .pi { delta -= 2 * .pi }
        if delta < -.pi { delta += 2 * .pi }
        return delta
    }
}

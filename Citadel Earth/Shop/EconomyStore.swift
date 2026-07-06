import SwiftUI
import Combine

struct ShopItem: Identifiable {
    let id: String
    let title: String
    let detail: String
    let icon: String
    let price: Int
}

enum ShopCatalog {
    static let items: [ShopItem] = [
        ShopItem(
            id: "kickstart",
            title: "Charged Core",
            detail: "Start every round with a quarter of the Pulse meter already charged.",
            icon: "bolt.circle.fill",
            price: 400
        ),
        ShopItem(
            id: "momentum",
            title: "Momentum Drive",
            detail: "Your score multiplier climbs faster with each shielded asteroid.",
            icon: "gauge.with.dots.needle.67percent",
            price: 700
        ),
        ShopItem(
            id: "aurora_magnet",
            title: "Aurora Magnet",
            detail: "Glowing Aurora asteroids appear far more often for bonus charge.",
            icon: "sparkles",
            price: 600
        )
    ]
}

@MainActor
final class EconomyStore: ObservableObject {

    static let shared = EconomyStore()

    @Published private(set) var stardust: Int = 0
    @Published private(set) var owned: Set<String> = []

    private let store = UserDefaults.standard
    private let stardustKey = "ce.economy.stardust"
    private let ownedKey = "ce.economy.owned"

    private init() {
        stardust = store.integer(forKey: stardustKey)
        if let saved = store.array(forKey: ownedKey) as? [String] {
            owned = Set(saved)
        }
    }

    func owns(_ id: String) -> Bool {
        owned.contains(id)
    }

    func canAfford(_ item: ShopItem) -> Bool {
        stardust >= item.price
    }

    func reward(for result: RoundResult) {
        let gained = result.score / 20 + result.stars * 40 + (result.didWin ? 60 : 0)
        guard gained > 0 else { return }
        stardust += gained
        persist()
    }

    @discardableResult
    func purchase(_ item: ShopItem) -> Bool {
        guard !owns(item.id), canAfford(item) else { return false }
        stardust -= item.price
        owned.insert(item.id)
        persist()
        return true
    }

    private func persist() {
        store.set(stardust, forKey: stardustKey)
        store.set(Array(owned), forKey: ownedKey)
    }
}

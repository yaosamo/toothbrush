import Foundation

struct Reward: Identifiable, Equatable {
    var id: String { item.id }
    let item: Item
    let quantity: Int
    /// First time the player gets this item.
    let isNew: Bool
}

/// Decides what's in a gift. Pure: it reads the state and returns rewards, `GameStore` applies them.
enum RewardEngine {
    static func roll<R: RandomNumberGenerator>(catalog: Catalog, state: GameState, rules: Rules, rng: inout R) -> [Reward] {
        var foodPicks: [String: Int] = [:]
        var gear: [Item] = []

        // Gear the player doesn't own yet. If they own everything, they get extra food instead.
        var locked = ItemCategory.unlockables.flatMap(catalog.items(in:)).filter { !state.unlocked.contains($0.id) }
        var extraFood = 0
        for _ in 0..<rules.giftGearCount {
            guard let pick = weightedPick(locked, rng: &rng) else { extraFood += 1; continue }
            gear.append(pick)
            locked.removeAll { $0.id == pick.id }
        }

        var foods = catalog.items(in: .food)
        let kinds = Int.random(in: rules.giftFoodKinds, using: &rng) + extraFood
        for _ in 0..<kinds {
            guard let pick = weightedPick(foods, rng: &rng) else { break }
            foodPicks[pick.id] = Int.random(in: rules.giftFoodQuantity, using: &rng)
            foods.removeAll { $0.id == pick.id }
        }

        let foodRewards = foodPicks.compactMap { id, qty in
            catalog[id].map { Reward(item: $0, quantity: qty, isNew: (state.food[id] ?? 0) == 0) }
        }
        .sorted { ($0.item.rarity, $0.item.name) > ($1.item.rarity, $1.item.name) }

        return gear.map { Reward(item: $0, quantity: 1, isNew: true) } + foodRewards
    }

    /// A Rainbow Box: a normal gift plus a new place and a new trick (when there are any left).
    static func rollRainbow<R: RandomNumberGenerator>(catalog: Catalog, state: GameState, rules: Rules, rng: inout R) -> [Reward] {
        var normal = roll(catalog: catalog, state: state, rules: rules, rng: &rng)
        var extras: [Reward] = []
        let taken = Set(normal.map(\.item.id))
        for category in [ItemCategory.location, .action] {
            let locked = catalog.items(in: category).filter { !state.unlocked.contains($0.id) && !taken.contains($0.id) }
            if let pick = weightedPick(locked, rng: &rng) { extras.append(Reward(item: pick, quantity: 1, isNew: true)) }
        }
        // If the normal part already rolled a place or trick, keep it; the extras come first.
        normal.removeAll { r in extras.contains { $0.item.id == r.item.id } }
        return extras + normal
    }

    static func weightedPick<R: RandomNumberGenerator>(_ items: [Item], rng: inout R) -> Item? {
        let total = items.reduce(0) { $0 + $1.rarity.weight }
        guard total > 0 else { return nil }
        var roll = Double.random(in: 0..<total, using: &rng)
        for item in items {
            roll -= item.rarity.weight
            if roll < 0 { return item }
        }
        return items.last
    }
}

/// Small seedable generator so tests get the same gift every time.
struct SplitMix64: RandomNumberGenerator {
    private var state: UInt64
    init(seed: UInt64 = UInt64.random(in: .min ... .max)) { state = seed }
    mutating func next() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        return z ^ (z >> 31)
    }
}

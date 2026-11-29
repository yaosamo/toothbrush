import Foundation
import Observation

enum PetMood: String {
    case happy, okay, uneasy, angry

    var line: String {
        switch self {
        case .happy: "Yum, thank you!"
        case .okay: "Let's brush our teeth!"
        case .uneasy: "Ew… can you clean that?"
        case .angry: "Hmph! Clean up my mess!"
        }
    }
}

enum FeedResult: Equatable {
    case ate
    /// Doesn't own that food.
    case none
    /// Too many meals digesting.
    case full
    /// Refuses food until the mess is cleaned.
    case angry
}

/// The game: holds the state, enforces the rules, saves after every change.
@MainActor
@Observable
final class GameStore {
    private(set) var state: GameState
    let catalog: Catalog
    let rules: Rules

    @ObservationIgnored private let persistence: Persistence?
    @ObservationIgnored private let now: () -> Date
    @ObservationIgnored private var rng: SplitMix64

    init(catalog: Catalog = .bundled,
         rules: Rules = .current,
         persistence: Persistence? = .standard,
         seed: UInt64? = nil,
         now: @escaping () -> Date = Date.init) {
        self.catalog = catalog
        self.rules = rules
        self.persistence = persistence
        self.now = now
        rng = seed.map(SplitMix64.init(seed:)) ?? SplitMix64()
        state = persistence?.load() ?? GameStore.newGame(rules)
        tick()
    }

    static func newGame(_ rules: Rules) -> GameState {
        var s = GameState()
        s.food = rules.starterFood
        s.unlocked = Set(rules.starterUnlocked)
        s.equipped = Dictionary(uniqueKeysWithValues: rules.starterEquipped.map { ($0.key.rawValue, $0.value) })
        return s
    }

    private func mutate(_ change: (inout GameState) -> Void) {
        var s = state
        change(&s)
        guard s != state else { return }
        state = s
        persistence?.save(s)
    }

    // MARK: Time

    /// Moves finished meals into poops. Call regularly (the home screen does it every second) and on launch.
    func tick() {
        let t = now()
        guard state.digesting.contains(where: { $0 <= t }) else { return }
        mutate { s in
            let due = s.digesting.filter { $0 <= t }
            s.digesting.removeAll { $0 <= t }
            for date in due {
                s.poops.append(Poop(droppedAt: date, x: .random(in: 0.12...0.88, using: &rng), y: .random(in: 0.8...0.94, using: &rng)))
            }
        }
    }

    var mood: PetMood { mood(at: now()) }

    func mood(at t: Date) -> PetMood {
        if state.poops.contains(where: { t.timeIntervalSince($0.droppedAt) >= rules.angerDelay }) { return .angry }
        if !state.poops.isEmpty { return .uneasy }
        if let fed = state.lastFedAt, t.timeIntervalSince(fed) < rules.happyWindow { return .happy }
        return .okay
    }

    // MARK: Brushing

    /// Counts a finished brushing session and earns a gift.
    func completeBrushing() {
        mutate { s in
            s.brushCount += 1
            s.brushLog.append(now())
            s.pendingGifts += 1
        }
    }

    // MARK: Gifts

    /// Opens one pending gift and adds its contents to the inventory. Nil when there's no gift.
    func openGift() -> [Reward]? {
        guard state.pendingGifts > 0 else { return nil }
        let rewards = RewardEngine.roll(catalog: catalog, state: state, rules: rules, rng: &rng)
        mutate { s in
            s.pendingGifts -= 1
            for r in rewards {
                if r.item.category == .food { s.food[r.item.id, default: 0] += r.quantity }
                else { s.unlocked.insert(r.item.id) }
            }
        }
        return rewards
    }

    // MARK: Feeding

    /// Owned foods, rarest first.
    var pantry: [(item: Item, count: Int)] {
        state.food.compactMap { id, n in n > 0 ? catalog[id].map { ($0, n) } : nil }
            .sorted { ($0.item.rarity, $1.item.name) > ($1.item.rarity, $0.item.name) }
    }

    func canFeed() -> FeedResult {
        if mood == .angry { return .angry }
        if state.digesting.count >= rules.maxDigesting { return .full }
        return .ate
    }

    @discardableResult
    func feed(_ foodID: String) -> FeedResult {
        guard (state.food[foodID] ?? 0) > 0 else { return .none }
        let check = canFeed()
        guard check == .ate else { return check }
        let t = now()
        mutate { s in
            s.food[foodID]! -= 1
            if s.food[foodID] == 0 { s.food[foodID] = nil }
            s.digesting.append(t.addingTimeInterval(rules.digestDelay))
            s.lastFedAt = t
            s.mealsEaten += 1
        }
        return .ate
    }

    // MARK: Cleaning

    func clean(_ poopID: UUID) {
        mutate { s in
            let before = s.poops.count
            s.poops.removeAll { $0.id == poopID }
            s.poopsCleaned += before - s.poops.count
        }
    }

    // MARK: Wardrobe

    func equipped(_ slot: ItemCategory) -> Item? {
        state.equipped[slot.rawValue].flatMap { catalog[$0] }
    }

    func isUnlocked(_ item: Item) -> Bool { state.unlocked.contains(item.id) }

    /// Wears an unlocked item (replacing whatever was in that slot).
    func equip(_ item: Item) {
        guard item.category != .food, isUnlocked(item) else { return }
        mutate { $0.equipped[item.category.rawValue] = item.id }
    }

    /// Wears an unlocked item, or takes it off if it's already on. The location slot can't be emptied.
    func toggle(_ item: Item) {
        guard item.category != .food, isUnlocked(item) else { return }
        let slot = item.category.rawValue
        mutate { s in
            if s.equipped[slot] == item.id {
                if item.category != .location { s.equipped[slot] = nil }
            } else {
                s.equipped[slot] = item.id
            }
        }
    }

    // MARK: Debug

    func debugGiveGift() { mutate { $0.pendingGifts += 1 } }
    func debugDropPoop() { mutate { $0.digesting.append(now()) }; tick() }
    func debugAgePoops() { mutate { s in for i in s.poops.indices { s.poops[i].droppedAt -= rules.angerDelay } } }
    func reset() { mutate { $0 = GameStore.newGame(rules) } }
}

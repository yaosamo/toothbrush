import Foundation
import Observation

enum PetMood: String, CaseIterable {
    case happy, okay, uneasy, angry
}

enum TrickResult: Equatable {
    case performed
    case locked
    /// Laser Eyes is used up until the next evening brushing.
    case recharging
    /// Sulks instead of performing until the mess is cleaned.
    case angry
}

enum PoopOffer: Equatable {
    /// Gobbled it up (it doesn't come out again).
    case ate
    case refused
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
        var loaded = persistence?.load() ?? GameStore.newGame(rules)
        let upgraded = GameStore.migrate(&loaded, rules, catalog: catalog)
        state = loaded
        if upgraded { persistence?.save(loaded) }
        tick()
    }

    static func newGame(_ rules: Rules) -> GameState {
        var s = GameState()
        s.food = rules.starterFood
        s.unlocked = Set(rules.starterUnlocked)
        s.equipped = Dictionary(uniqueKeysWithValues: rules.starterEquipped.map { ($0.key.rawValue, $0.value) })
        s.discovered = s.unlocked.union(s.food.keys)
        return s
    }

    /// Brings an older save up to date. Returns true if anything changed.
    static func migrate(_ s: inout GameState, _ rules: Rules, catalog: Catalog = .bundled) -> Bool {
        let before = s
        // Drop things that were removed from the game (e.g. places without art, retired tricks).
        s.unlocked = s.unlocked.filter { catalog[$0] != nil }
        s.food = s.food.filter { catalog[$0.key] != nil }
        for (slot, id) in s.equipped where catalog[id] == nil {
            s.equipped[slot] = slot == ItemCategory.location.rawValue ? rules.starterEquipped[.location] : nil
        }
        // Starter items added in later versions reach existing players too.
        s.unlocked.formUnion(rules.starterUnlocked)
        if s.version < 2 {
            // v2: the bathroom became the default place.
            if let start = rules.starterEquipped[.location] { s.equipped[ItemCategory.location.rawValue] = start }
        }
        s.version = GameState.currentVersion
        return s != before
    }

    private func mutate(_ change: (inout GameState) -> Void) {
        var s = state
        change(&s)
        // Anything the player gets is remembered as discovered, even after it's gone.
        if !s.food.keys.allSatisfy(s.discovered.contains) || !s.unlocked.isSubset(of: s.discovered) {
            s.discovered.formUnion(s.food.keys)
            s.discovered.formUnion(s.unlocked)
        }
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
            for date in due { s.poops += makePiles(at: date) }
            // Pooped: the tummy is empty again.
            s.fullness = 0
            s.fullnessAt = t
        }
    }

    /// 1–3 piles scattered on the ground around the pet: beside it, in front of its feet (lower on screen)
    /// or a little behind. Never on the pet's body, and not on top of another pile.
    private func makePiles(at date: Date) -> [Poop] {
        let roll = Double.random(in: 0..<rules.pileWeights.reduce(0, +), using: &rng)
        var acc = 0.0
        let count = (rules.pileWeights.firstIndex { acc += $0; return roll < acc } ?? 0) + 1
        var placed = state.poops.map { ($0.dx, $0.dy) }
        var piles: [Poop] = []
        for _ in 0..<count {
            var spot = Poop.randomSpot(using: &rng)
            for _ in 0..<12 where placed.contains(where: { hypot($0.0 - spot.dx, ($0.1 - spot.dy) * 1.5) < 0.3 }) {
                spot = Poop.randomSpot(using: &rng)
            }
            placed.append((spot.dx, spot.dy))
            piles.append(Poop(droppedAt: date, dx: spot.dx, dy: spot.dy))
        }
        return piles
    }

    var mood: PetMood { mood(at: now()) }

    func mood(at t: Date) -> PetMood {
        if state.poops.contains(where: { t.timeIntervalSince($0.droppedAt) >= rules.angerDelay }) { return .angry }
        if !state.poops.isEmpty { return .uneasy }
        if isSatisfied(at: t) || fullness(at: t) >= rules.happyFrom { return .happy }
        return .okay
    }

    // MARK: Tummy

    /// The start of the mealtime `t` falls in (today's morning or evening).
    func mealtime(of t: Date) -> Date {
        let cal = Calendar.current
        let day = cal.startOfDay(for: t)
        let hour = cal.component(.hour, from: t)
        let start = rules.mealtimeHours.filter { $0 <= hour }.max() ?? 0
        return cal.date(byAdding: .hour, value: start, to: day) ?? day
    }

    /// How much is in the belly (0 empty ... 1 full): what the panda's size shows. Meals add to it; a full
    /// belly stays full until it poops, then it's empty. Each new mealtime starts empty.
    func fullness(at t: Date) -> Double {
        if state.rainbowTummy { return min(1, Double(state.rainbowBites) * rules.fullnessPerMeal) }
        if !state.digesting.isEmpty { return 1 }
        guard let at = state.fullnessAt, mealtime(of: at) == mealtime(of: t) else { return 0 }
        return state.fullness
    }

    /// Ate its fill this mealtime: won't eat again until the next one.
    func isSatisfied(at t: Date) -> Bool {
        guard rules.fullUntilNextMealtime, let at = state.satisfiedAt else { return false }
        return mealtime(of: at) == mealtime(of: t)
    }

    /// The tummy meter: full while satisfied (even after it pooped), otherwise the belly.
    func tummy(at t: Date) -> Double { isSatisfied(at: t) ? 1 : fullness(at: t) }

    var fullness: Double { fullness(at: now()) }
    var isSatisfied: Bool { isSatisfied(at: now()) }
    var isHungry: Bool { !isSatisfied && fullness < rules.hungryBelow }

    // MARK: Rainbow tummy

    /// Decides, once each mealtime while the pet is hungry, whether this is a rainbow one. True when it starts.
    func maybeStartRainbowTummy() -> Bool {
        let meal = mealtime(of: now())
        guard !state.rainbowTummy, state.rainbowRolledFor != meal, canFeed() == .ate else { return false }
        let yes = Double.random(in: 0..<1, using: &rng) < rules.rainbowTummyChance
        mutate { s in
            s.rainbowRolledFor = meal
            if yes { Self.startRainbow(&s, bites: Int((fullness / rules.fullnessPerMeal).rounded())) }
        }
        return yes
    }

    private static func startRainbow(_ s: inout GameState, bites: Int) {
        s.rainbowTummy = true
        s.rainbowBites = bites
    }

    /// Had the last bite: time to burst out of the room and stand on the Earth.
    var giantReady: Bool { state.rainbowTummy && state.rainbowBites >= rules.rainbowTummyMeals }

    /// How many times its size the pet is. It gets fat first, then all of it grows.
    var petScale: Double {
        guard state.rainbowTummy else { return 1 }
        let full = (1 / rules.fullnessPerMeal).rounded(), bites = Double(state.rainbowBites)
        guard bites > full else { return 1 }
        if giantReady { return 5 }
        return pow(2.6, (bites - full) / max(1, Double(rules.rainbowTummyMeals) - full - 1))
    }

    /// Small again after being a giant: just a very full pet, which poops in a moment like after any big meal.
    func finishGiant() {
        guard state.rainbowTummy else { return }
        let t = now()
        mutate { s in
            s.rainbowTummy = false
            s.rainbowBites = 0
            s.fullness = 1
            s.fullnessAt = t
            s.satisfiedAt = t
            s.digesting.append(t.addingTimeInterval(rules.digestDelay))
        }
    }

    // MARK: Art

    func saveArtwork(_ art: Artwork, for lesson: String) { mutate { $0.artworks[lesson] = art } }

    // MARK: Brushing

    /// It's morning or evening and that brushing hasn't been done yet.
    var mustBrushFirst: Bool {
        guard rules.brushFirst else { return false }
        let t = now(), hour = Calendar.current.component(.hour, from: t)
        let today = BrushHistory(log: state.brushLog).day(t)
        return rules.morningBrushHours.contains(hour) && !today.morning || rules.eveningBrushHours.contains(hour) && !today.night
    }

    /// Counts a finished brushing session and earns a gift.
    func completeBrushing() {
        mutate { s in
            s.brushCount += 1
            s.brushLog.append(now())
            // An evening brushing charges Laser Eyes.
            if Calendar.current.component(.hour, from: now()) >= BrushHistory.morningEndsAtHour { s.laserUsed = 0 }
            if s.brushCount % rules.rainbowEvery == 0 { s.pendingRainbowGifts += 1 } else { s.pendingGifts += 1 }
            if s.treasures.count < MoonRock.diggable.count { s.treasureBuried = true }
            if s.moonRocks.count < min(rules.moonRockCount, MoonRock.all.count) { s.moonGiftReady = true }
        }
    }

    // MARK: Gifts

    /// Opens one pending gift and adds its contents to the inventory. Nil when there's no gift.
    /// Brushings left until the next Rainbow Box (1...rainbowEvery).
    var brushesUntilRainbow: Int { rules.rainbowEvery - state.brushCount % rules.rainbowEvery }

    /// Gifts waiting, of both kinds.
    var giftsWaiting: Int { state.pendingGifts + state.pendingRainbowGifts }

    /// The next gift to open is a Rainbow Box.
    var nextGiftIsRainbow: Bool { state.pendingRainbowGifts > 0 }

    func openGift() -> [Reward]? {
        guard giftsWaiting > 0 else { return nil }
        let rainbow = nextGiftIsRainbow
        let rewards = rainbow
            ? RewardEngine.rollRainbow(catalog: catalog, state: state, rules: rules, rng: &rng)
            : RewardEngine.roll(catalog: catalog, state: state, rules: rules, rng: &rng)
        mutate { s in
            if rainbow { s.pendingRainbowGifts -= 1 } else { s.pendingGifts -= 1 }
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
        if state.rainbowTummy { return giantReady ? .full : .ate }
        if fullness >= 1 || isSatisfied { return .full }
        return .ate
    }

    @discardableResult
    func feed(_ foodID: String) -> FeedResult {
        guard (state.food[foodID] ?? 0) > 0 else { return .none }
        let check = canFeed()
        guard check == .ate else { return check }
        let t = now()
        if state.rainbowTummy {
            // Rainbow bites don't use up the food, so the pantry can't run out halfway.
            mutate { s in
                s.rainbowBites += 1
                s.lastFedAt = t
                s.mealsEaten += 1
            }
            return .ate
        }
        mutate { s in
            s.food[foodID]! -= 1
            if s.food[foodID] == 0 { s.food[foodID] = nil }
            // Fills the tummy; when it's completely full, the pet poops a moment later.
            // (Within 1% counts as full: the tummy empties a tiny bit between meals.)
            let f = fullness(at: t) + rules.fullnessPerMeal
            s.fullness = f >= 0.99 ? 1 : f
            s.fullnessAt = t
            if s.fullness >= 1 {
                s.digesting.append(t.addingTimeInterval(rules.digestDelay))
                s.satisfiedAt = t
            }
            s.lastFedAt = t
            s.mealsEaten += 1
        }
        return .ate
    }

    /// Offer a poop pile as food. Sometimes the pet eats it (and it's simply gone), sometimes it won't;
    /// never when angry. Eating poop doesn't make more poop: only real food does.
    @discardableResult
    func offerPoop(_ poopID: UUID) -> PoopOffer {
        guard state.poops.contains(where: { $0.id == poopID }), mood != .angry,
              Double.random(in: 0..<1, using: &rng) < rules.poopEatChance else { return .refused }
        mutate { s in
            s.poops.removeAll { $0.id == poopID }
            s.poopsEaten += 1
        }
        return .ate
    }

    // MARK: Tricks

    var tricks: [Item] { catalog.items(in: .action).filter(isUnlocked) }

    @discardableResult
    func perform(_ trickID: String) -> TrickResult {
        guard let item = catalog[trickID], item.category == .action, isUnlocked(item) else { return .locked }
        if mood == .angry { return .angry }
        if item.motion == "laser", laserLeft <= 0 { return .recharging }
        mutate { $0.tricksPerformed += 1 }
        return .performed
    }

    /// Seconds of Laser Eyes left until the next evening brushing.
    var laserLeft: TimeInterval { max(0, rules.laserSeconds - state.laserUsed) }

    func useLaser(_ seconds: TimeInterval) {
        guard seconds > 0 else { return }
        mutate { $0.laserUsed = min(rules.laserSeconds, $0.laserUsed + seconds) }
    }

    /// The Rocket trick takes the pet to space; it stays there (even after the app closes) until sent back.
    func setInSpace(_ on: Bool) { mutate { $0.inSpace = on; if !on { $0.onMoon = false } } }

    // MARK: Moon

    /// Lands on the Moon (from space).
    func landOnMoon() {
        mutate { s in
            guard s.inSpace else { return }
            s.onMoon = true
        }
    }

    /// Back up into space from the Moon.
    func leaveMoon() { mutate { $0.onMoon = false } }

    /// Whether a moon gift is waiting on the Moon right now.
    var moonGiftReady: Bool { state.moonGiftReady && state.moonRocks.count < min(rules.moonRockCount, MoonRock.all.count) }

    /// Opens the moon gift: a rock design not found yet (rarer ones less often). It goes to the museum,
    /// and the next one appears after the next brushing.
    func openMoonGift() -> MoonRock? {
        guard moonGiftReady else { return nil }
        let pool = MoonRock.all.prefix(rules.moonRockCount)
        let left = pool.filter { !state.moonRocks.contains($0.id) }
        var roll = Double.random(in: 0..<max(left.reduce(0) { $0 + $1.rarity.weight }, 0.001), using: &rng)
        let rock = left.first { roll -= $0.rarity.weight; return roll < 0 } ?? left.last
        mutate { s in
            s.moonGiftReady = false
            if let rock { s.moonRocks.append(rock.id) }
        }
        return rock
    }

    var moonRocks: [MoonRock] { state.moonRocks.compactMap(MoonRock.find) }

    // MARK: Treasure

    /// Whether the detector has something to find right now.
    var treasureBuried: Bool { state.treasureBuried && state.treasures.count < MoonRock.diggable.count }

    /// Digs up what's buried: a piece not found yet (rarer ones less often), of the kind that belongs to the place
    /// the pet is in, or of any kind once that place has nothing new left. It goes to the museum, and the
    /// next one is buried at the next brushing.
    func digUpTreasure() -> MoonRock? {
        guard treasureBuried else { return nil }
        func missing(_ pieces: [MoonRock]) -> [MoonRock] { pieces.filter { !state.treasures.contains($0.id) } }
        let here = missing(MoonRock.buried(in: equipped(.location)?.id))
        let left = here.isEmpty ? missing(MoonRock.diggable) : here
        var roll = Double.random(in: 0..<max(left.reduce(0) { $0 + $1.rarity.weight }, 0.001), using: &rng)
        let found = left.first { roll -= $0.rarity.weight; return roll < 0 } ?? left.last
        mutate { s in
            s.treasureBuried = false
            if let found { s.treasures.append(found.id) }
        }
        return found
    }

    // MARK: Museum

    /// Everything in the museum: moon rocks, whatever was dug up, then gemstones.
    var collection: [MoonRock] {
        moonRocks + state.treasures.compactMap(MoonRock.find) + state.gems.compactMap(MoonRock.find)
    }

    /// The museum's slots, found or not: every piece has its own slot.
    var exhibits: [Exhibit] {
        func wing(_ wing: Exhibit.Wing, _ pieces: [MoonRock], found: [String]) -> [Exhibit] {
            let found = Set(found)
            return pieces.map { Exhibit(id: $0.id, wing: wing, rock: found.contains($0.id) ? $0 : nil) }
        }
        return wing(.moon, Array(MoonRock.all.prefix(rules.moonRockCount)), found: state.moonRocks)
            + wing(.treasure, MoonRock.treasures, found: state.treasures)
            + wing(.gems, MoonRock.gems, found: state.gems)
            + wing(.fossils, MoonRock.fossils, found: state.treasures)
            + wing(.shells, MoonRock.shells, found: state.treasures)
    }

    /// Pieces that arrived since their room was last visited.
    var newPieces: Set<String> { Set(collection.map(\.id)).subtracting(state.museumSeenPieces) }
    var museumHasNews: Bool { !newPieces.isEmpty }
    /// The rooms with something new in them.
    var roomsWithNews: Set<Exhibit.Wing> {
        let new = newPieces
        return Set(exhibits.filter { $0.rock.map { new.contains($0.id) } ?? false }.map(\.wing))
    }
    /// The pet went into a room: everything in it has been seen.
    func visitRoom(_ wing: Exhibit.Wing) {
        let there = exhibits.filter { $0.wing == wing }.compactMap { $0.rock?.id }
        guard !state.museumSeenPieces.isSuperset(of: there) else { return }
        mutate { $0.museumSeenPieces.formUnion(there) }
    }

    // MARK: Hidden gems

    /// Whether `spot` has a gem to give right now: one a day per spot, while there are gems left to find.
    func gemWaiting(at spot: GemSpot) -> Bool {
        guard state.gems.count < MoonRock.gems.count else { return false }
        guard let last = state.gemSpotsUsed[spot.rawValue] else { return true }
        return !Calendar.current.isDate(last, inSameDayAs: now())
    }

    /// A gem not found yet (rarer ones less often), not one of `skipping` (already lying around).
    func pickGem(skipping: Set<String> = []) -> MoonRock? {
        let left = MoonRock.gems.filter { !state.gems.contains($0.id) && !skipping.contains($0.id) }
        var roll = Double.random(in: 0..<max(left.reduce(0) { $0 + $1.rarity.weight }, 0.001), using: &rng)
        return left.first { roll -= $0.rarity.weight; return roll < 0 } ?? left.last
    }

    /// Picked up: off to the museum, and that spot is done for today.
    func collectGem(_ id: String, from spot: GemSpot) {
        mutate { s in
            if !s.gems.contains(id) { s.gems.append(id) }
            s.gemSpotsUsed[spot.rawValue] = now()
        }
    }

    /// An alien beamed down a candy: one more of it in the pantry.
    func receiveAlienCandy(_ id: String) {
        guard catalog[id]?.category == .food else { return }
        mutate { $0.food[id, default: 0] += 1 }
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

    /// Had it at some point (even if it's used up now).
    func isDiscovered(_ item: Item) -> Bool { state.discovered.contains(item.id) || isUnlocked(item) }

    /// Wears an unlocked item (replacing whatever was in that slot).
    func equip(_ item: Item) {
        guard ItemCategory.slots.contains(item.category), isUnlocked(item) else { return }
        mutate { $0.equipped[item.category.rawValue] = item.id }
    }

    /// Takes off whatever is in a slot. The location can't be emptied.
    func unequip(_ slot: ItemCategory) {
        guard slot != .location, ItemCategory.slots.contains(slot) else { return }
        mutate { $0.equipped[slot.rawValue] = nil }
    }

    /// Wears an unlocked item, or takes it off if it's already on. The location slot can't be emptied.
    func toggle(_ item: Item) {
        guard ItemCategory.slots.contains(item.category), isUnlocked(item) else { return }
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
    func debugGiveRainbow() { mutate { $0.pendingRainbowGifts += 1 } }
    /// Next mealtime now: empty tummy, hungry again.
    func debugMakeHungry() { mutate { $0.satisfiedAt = nil; $0.fullness = 0 } }
    func debugDropPoop() { mutate { $0.digesting.append(now()) }; tick() }
    func debugAgePoops() { mutate { s in for i in s.poops.indices { s.poops[i].droppedAt -= rules.angerDelay } } }
    func debugUnlockAll(_ category: ItemCategory) {
        mutate { s in for i in catalog.items(in: category) { s.unlocked.insert(i.id) } }
    }
    /// Undoes "Unlock all tricks": back to just the starter trick(s).
    func debugLockTricks() {
        let starter = Set(rules.starterUnlocked)
        mutate { s in for i in catalog.items(in: .action) where !starter.contains(i.id) { s.unlocked.remove(i.id) } }
    }
    /// In-memory game with plenty of everything, for UI tests (`-uiTesting`). Nothing is saved.
    static func forUITests() -> GameStore {
        let store = GameStore(rules: .current, persistence: nil, seed: 1)
        // -freshGame: a brand-new game (only the starter kit), nothing saved.
        if ProcessInfo.processInfo.arguments.contains("-freshGame") { return store }
        store.mutate { s in
            for c in ItemCategory.unlockables { for i in store.catalog.items(in: c) { s.unlocked.insert(i.id) } }
            // -fewItems: just two foods; -allItems: every food; default: 40.
            let args = ProcessInfo.processInfo.arguments
            let count = args.contains("-fewItems") ? 2 : args.contains("-allItems") ? Int.max : 40
            for i in store.catalog.items(in: .food).prefix(count) { s.food[i.id] = 3 }
        }
        // -museum: part of the collection already found.
        if ProcessInfo.processInfo.arguments.contains("-museum") {
            store.mutate { s in
                s.moonRocks = MoonRock.all.enumerated().filter { $0.offset % 4 != 3 }.map(\.element.id)
                s.treasures = MoonRock.diggable.enumerated().filter { $0.offset % 4 != 3 }.map(\.element.id)
                s.gems = MoonRock.gems.enumerated().filter { $0.offset % 3 != 2 }.map(\.element.id)
            }
        }
        return store
    }

    func debugRainbowTummy() { mutate { $0.satisfiedAt = nil; $0.digesting = []; Self.startRainbow(&$0, bites: 0) } }
    func debugChargeLaser() { mutate { $0.laserUsed = 0 } }
    func reset() { mutate { $0 = GameStore.newGame(rules) } }
}

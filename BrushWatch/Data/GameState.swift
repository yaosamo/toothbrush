import Foundation

/// Everything that is saved. Plain data, no logic: `GameStore` owns the rules.
/// New fields need a default value so older save files still decode.
struct GameState: Codable, Equatable {
    /// Bumped when a save needs a one-time upgrade (see `GameStore.migrate`). Missing in old files = 1.
    static let currentVersion = 2
    var version = GameState.currentVersion

    var brushCount = 0
    /// When each completed brushing session ended.
    var brushLog: [Date] = []
    /// Gifts earned by brushing but not opened yet.
    var pendingGifts = 0
    /// Rainbow Boxes earned but not opened (opened before normal gifts).
    var pendingRainbowGifts = 0

    /// Food inventory: item ID → how many.
    var food: [String: Int] = [:]
    /// Unlocked wearables and locations.
    var unlocked: Set<String> = []
    /// What the pet wears: slot (`ItemCategory.rawValue`) → item ID.
    var equipped: [String: String] = [:]

    /// Meals being digested: the time each one comes out as poop.
    var digesting: [Date] = []
    var poops: [Poop] = []
    var lastFedAt: Date?
    var mealsEaten = 0
    var poopsCleaned = 0
    var tricksPerformed = 0
    /// Tummy 0...1 as of `fullnessAt`; it empties slowly over time (see `GameStore.fullness(at:)`).
    var fullness = 0.0
    var fullnessAt: Date?
    /// When the pet last ate its fill: it's satisfied until the next mealtime.
    var satisfiedAt: Date?
    /// The tummy meter is rainbow: how many bites the pet has had, growing with each (see `Rules.rainbowTummyMeals`).
    var rainbowTummy = false
    var rainbowBites = 0
    /// The mealtime it was last decided for, so it's decided once each.
    var rainbowRolledFor: Date?
    /// Finished drawings from the Art trick, by lesson (the latest of each).
    var artworks: [String: Artwork] = [:]
    var poopsEaten = 0
    /// Blasted off with the Rocket trick: the pet floats in space until it's sent back to Earth.
    var inSpace = false
    /// Every item the player has ever had (food stays here after it's eaten up), so the drawers can show it
    /// faded instead of as an unknown silhouette.
    var discovered: Set<String> = []
    /// Tapped the moon while in space: standing on the Moon (only while `inSpace`).
    var onMoon = false
    /// Moon rocks found, in the order found (shown in the museum).
    var moonRocks: [String] = []
    /// A moon gift is sitting on the Moon waiting to be opened (a new one after every brushing).
    var moonGiftReady = true
    /// Treasures, fossils and seashells dug up with the Treasure Detector, in the order found (shown in the museum).
    var treasures: [String] = []
    /// A treasure is buried, waiting for the detector (a new one after every brushing).
    var treasureBuried = true
    /// Hidden gemstones found, in the order found (shown in the museum).
    var gems: [String] = []
    /// When each `GemSpot` last gave a gem (one a day each).
    var gemSpotsUsed: [String: Date] = [:]
    /// Seconds of Laser Eyes used since it was last charged (an evening brushing charges it).
    var laserUsed = 0.0
    /// The museum pieces whose room has been visited since they arrived. The rest are marked NEW!.
    var museumSeenPieces: Set<String> = []

    init() {}

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        let d = GameState()
        version = try c.decodeIfPresent(Int.self, forKey: .version) ?? 1
        brushCount = try c.decodeIfPresent(Int.self, forKey: .brushCount) ?? d.brushCount
        brushLog = try c.decodeIfPresent([Date].self, forKey: .brushLog) ?? d.brushLog
        pendingGifts = try c.decodeIfPresent(Int.self, forKey: .pendingGifts) ?? d.pendingGifts
        pendingRainbowGifts = try c.decodeIfPresent(Int.self, forKey: .pendingRainbowGifts) ?? d.pendingRainbowGifts
        food = try c.decodeIfPresent([String: Int].self, forKey: .food) ?? d.food
        unlocked = try c.decodeIfPresent(Set<String>.self, forKey: .unlocked) ?? d.unlocked
        equipped = try c.decodeIfPresent([String: String].self, forKey: .equipped) ?? d.equipped
        digesting = try c.decodeIfPresent([Date].self, forKey: .digesting) ?? d.digesting
        poops = try c.decodeIfPresent([Poop].self, forKey: .poops) ?? d.poops
        lastFedAt = try c.decodeIfPresent(Date.self, forKey: .lastFedAt)
        mealsEaten = try c.decodeIfPresent(Int.self, forKey: .mealsEaten) ?? d.mealsEaten
        poopsCleaned = try c.decodeIfPresent(Int.self, forKey: .poopsCleaned) ?? d.poopsCleaned
        tricksPerformed = try c.decodeIfPresent(Int.self, forKey: .tricksPerformed) ?? d.tricksPerformed
        fullness = try c.decodeIfPresent(Double.self, forKey: .fullness) ?? d.fullness
        fullnessAt = try c.decodeIfPresent(Date.self, forKey: .fullnessAt)
        satisfiedAt = try c.decodeIfPresent(Date.self, forKey: .satisfiedAt)
        rainbowTummy = try c.decodeIfPresent(Bool.self, forKey: .rainbowTummy) ?? d.rainbowTummy
        rainbowBites = try c.decodeIfPresent(Int.self, forKey: .rainbowBites) ?? d.rainbowBites
        rainbowRolledFor = try c.decodeIfPresent(Date.self, forKey: .rainbowRolledFor)
        artworks = try c.decodeIfPresent([String: Artwork].self, forKey: .artworks) ?? d.artworks
        poopsEaten = try c.decodeIfPresent(Int.self, forKey: .poopsEaten) ?? d.poopsEaten
        inSpace = try c.decodeIfPresent(Bool.self, forKey: .inSpace) ?? d.inSpace
        onMoon = try c.decodeIfPresent(Bool.self, forKey: .onMoon) ?? d.onMoon
        moonRocks = try c.decodeIfPresent([String].self, forKey: .moonRocks) ?? d.moonRocks
        moonGiftReady = try c.decodeIfPresent(Bool.self, forKey: .moonGiftReady) ?? d.moonGiftReady
        treasures = try c.decodeIfPresent([String].self, forKey: .treasures) ?? d.treasures
        treasureBuried = try c.decodeIfPresent(Bool.self, forKey: .treasureBuried) ?? d.treasureBuried
        gems = try c.decodeIfPresent([String].self, forKey: .gems) ?? d.gems
        gemSpotsUsed = try c.decodeIfPresent([String: Date].self, forKey: .gemSpotsUsed) ?? d.gemSpotsUsed
        laserUsed = try c.decodeIfPresent(Double.self, forKey: .laserUsed) ?? d.laserUsed
        if let seen = try c.decodeIfPresent(Set<String>.self, forKey: .museumSeenPieces) {
            museumSeenPieces = seen
        } else {
            // Before pieces were tracked one by one: what's already in the museum isn't news.
            museumSeenPieces = Set(moonRocks + treasures + gems)
        }
        // Older saves didn't track this: start from what they have now.
        discovered = try c.decodeIfPresent(Set<String>.self, forKey: .discovered)
            ?? unlocked.union(food.keys)
    }
}

/// One pile, placed next to the pet.
struct Poop: Codable, Equatable, Identifiable {
    var id = UUID()
    var droppedAt: Date
    /// Horizontal offset from the pet's center, in pet widths. Negative = left side.
    var dx: Double
    /// Height above the pet's feet, in pet heights. Negative = in front of the pet (lower on screen).
    var dy: Double

    /// Where a pile may land, in the same units as `dx`/`dy`:
    /// anywhere from 1 pet width left to 1 right, from 0.35 heights in front of the feet to 0.2 behind.
    /// Spots that would sit on the pet's body (|dx| < 0.45 and not in front) are pushed out to the side.
    static let maxDx = 1.0, frontDy = -0.35, backDy = 0.2, bodyHalfWidth = 0.45

    static func randomSpot<R: RandomNumberGenerator>(using rng: inout R) -> (dx: Double, dy: Double) {
        var dx = Double.random(in: -maxDx...maxDx, using: &rng)
        let dy = Double.random(in: frontDy...backDy, using: &rng)
        if abs(dx) < bodyHalfWidth, dy > -0.15 {
            dx = (dx < 0 ? -1 : 1) * Double.random(in: bodyHalfWidth...maxDx, using: &rng)
        }
        return (dx, dy)
    }

    init(id: UUID = UUID(), droppedAt: Date, dx: Double, dy: Double) {
        self.id = id; self.droppedAt = droppedAt; self.dx = dx; self.dy = dy
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decodeIfPresent(UUID.self, forKey: .id) ?? UUID()
        droppedAt = try c.decode(Date.self, forKey: .droppedAt)
        dx = try c.decodeIfPresent(Double.self, forKey: .dx) ?? 0.7
        dy = try c.decodeIfPresent(Double.self, forKey: .dy) ?? 0.05
    }
}

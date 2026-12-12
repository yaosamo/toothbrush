import Foundation

/// Every tunable number in the game in one place.
struct Rules {
    /// One full brushing session.
    var brushDuration: TimeInterval = 120

    /// How much one meal fills the tummy (0...1). Full tummy = huge panda that poops, then it's empty again.
    var fullnessPerMeal = 0.25
    /// Two meals a day, like brushing: morning (until 2 pm) and evening. The tummy starts empty at each
    /// mealtime; once the pet has eaten its fill it won't eat again until the next one.
    var mealtimeHours = [0, BrushHistory.morningEndsAtHour]
    var fullUntilNextMealtime = true
    /// Below this the pet is hungry.
    var hungryBelow = 0.15
    /// At or above this (and no mess) the pet is happy.
    var happyFrom = 0.3

    /// When it's time to brush (hours of the day). Until that brushing is done the pet wants clean teeth first:
    /// the drawers and the museum wait. Outside these hours, or with `brushFirst` off, nothing waits.
    var brushFirst = true
    var morningBrushHours = 5..<14
    var eveningBrushHours = 18..<24

    /// Once in a while (this often, rolled once a mealtime) the tummy meter goes rainbow: then the pet can eat past
    /// full, growing with every bite, and after this many it's so big it stands on the Earth, seen from space.
    var rainbowTummyChance = 0.2
    var rainbowTummyMeals = 10

    /// How long after the tummy gets full the pet poops (a beat so you see it get huge first).
    var digestDelay: TimeInterval = 2
    /// Chance the pet eats a poop you offer it (it refuses otherwise, and always when angry).
    var poopEatChance = 0.4
    /// Chance of a meal making 1, 2 or 3 piles.
    var pileWeights: [Double] = [0.6, 0.3, 0.1]
    /// A poop left this long makes the pet angry.
    var angerDelay: TimeInterval = 30 * 60

    /// While the home screen is open, a blue tractor drives across the back of the room every so often (seconds).
    var tractorFirst: ClosedRange<TimeInterval> = 20...60
    var tractorEvery: ClosedRange<TimeInterval> = 60...180
    /// How often a tractor breaks down on the way and blows up (a new one comes next time).
    var tractorBoomChance = 0.35

    /// While the pet is in space, an alien flies by in a saucer every so often and beams down a candy (seconds).
    var alienFirst: ClosedRange<TimeInterval> = 15...40
    var alienEvery: ClosedRange<TimeInterval> = 45...120
    var alienCandies = ["food_candy", "food_lollipop", "food_gummy_bears", "food_chocolate_bar", "food_cotton_candy", "food_star_candy"]

    /// Laser Eyes runs this long in all (only while it can fire), then it's locked until the next evening
    /// brushing (after 2 pm) charges it up again.
    var laserSeconds: TimeInterval = 15

    /// With Laser Eyes on, waves of alien ships keep swooping in to be blasted: a new one this long after the last.
    var shipsGap: TimeInterval = 2

    /// How many moon rocks there are to find. The first landing finds a gift with one (a random design);
    /// once they're all found, the Moon has no more gifts. The museum keeps this many slots for them.
    var moonRockCount = 1

    /// Hidden gemstones: a laser gem shows up in a hole after this many zaps, the tractor drops one this often
    /// when tapped, the dummy after this many strikes.
    var gemLaserZaps: ClosedRange<Int> = 4...9
    var gemTractorChance = 0.5
    var gemDummyStrikes = 5

    /// Every Nth brushing earns a Rainbow Box (a new place and a new trick) instead of a normal gift.
    var rainbowEvery = 5

    /// Different foods per gift, and how many of each.
    var giftFoodKinds = 2...3
    var giftFoodQuantity = 1...3
    /// Wearables per normal gift (only ones the player doesn't have yet; places and tricks come only in Rainbow Boxes).
    var giftGearCount = 1

    /// What a brand new player starts with.
    var starterFood: [String: Int] = ["food_apple": 2, "food_carrot": 1]
    var starterUnlocked: [String] = ["loc_bathroom", "act_jump", "act_art"]
    var starterEquipped: [ItemCategory: String] = [.location: "loc_bathroom"]

    static let standard = Rules()

    /// Short timers for testing on a device. Launch with `-fast`.
    static let fast: Rules = {
        var r = Rules()
        r.brushDuration = 12
        r.digestDelay = 1
        r.angerDelay = 20
        r.tractorFirst = 3...5
        r.tractorEvery = 12...20
        r.alienFirst = 4...6
        r.alienEvery = 15...20
        r.gemLaserZaps = 3...3
        r.gemTractorChance = 1
        r.gemDummyStrikes = 2
        return r
    }()

    static var current: Rules {
        let args = ProcessInfo.processInfo.arguments
        var r: Rules = args.contains("-fast") ? .fast : .standard
        // `-laserSeconds N`: a shorter or longer laser, for UI tests.
        if let i = args.firstIndex(of: "-laserSeconds"), i + 1 < args.count, let s = Double(args[i + 1]) { r.laserSeconds = s }
        // `-tractorBooms`: every tractor blows up.
        if args.contains("-tractorBooms") { r.tractorBoomChance = 1 }
        // UI tests play at any hour; `-brushFirst` makes it always time to brush (until it's done).
        if args.contains("-uiTesting") { r.brushFirst = false }
        if args.contains("-brushFirst") { r.brushFirst = true; r.morningBrushHours = 0..<14; r.eveningBrushHours = 14..<24 }
        // Not at random in UI tests; `-rainbowTummy` makes it happen.
        if args.contains("-uiTesting") { r.rainbowTummyChance = 0 }
        if args.contains("-rainbowTummy") { r.rainbowTummyChance = 1 }
        return r
    }
}

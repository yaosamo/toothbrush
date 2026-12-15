import AVFoundation
import Foundation
import Testing
import SwiftUI
import UIKit
@testable import BrushWatch

/// A controllable clock.
final class Clock {
    var now = Date(timeIntervalSince1970: 1_000_000)
    func advance(_ s: TimeInterval) { now += s }
}

@MainActor
struct GameStoreTests {
    let clock = Clock()

    func makeStore(rules: Rules = .oneMealFills, persistence: Persistence? = nil, catalog: Catalog = .bundled) -> GameStore {
        GameStore(catalog: catalog, rules: rules, persistence: persistence, seed: 42, now: { [clock] in clock.now })
    }

    // MARK: Catalog

    @Test func bundledCatalogIsValid() {
        let c = Catalog.bundled
        #expect(c.items(in: .food).count >= 200)
        let tricks = c.items(in: .action)
        #expect(tricks.map(\.id) == ["act_jump", "act_rocket", "act_palm_strike", "act_high_kick", "act_flying_kick", "act_laser", "act_piano", "act_art", "act_detector", "act_dance"])
        // Only places with real art.
        for p in c.items(in: .location) { #expect(p.sprite != nil, "\(p.id) has no art") }
        for t in tricks { #expect(PetMotion(rawValue: t.motion ?? "") != nil, "\(t.id) has unknown motion") }
        for slot in ItemCategory.slots { #expect(!c.items(in: slot).isEmpty, "no \(slot)") }
        #expect(Set(c.items.map(\.id)).count == c.items.count, "duplicate IDs")
        let r = Rules.standard
        for id in Array(r.starterFood.keys) + r.starterUnlocked { #expect(c[id] != nil, "starter \(id) missing") }
    }

    // MARK: New game

    @Test func newGameHasStarterKit() {
        let s = makeStore()
        #expect(s.state.brushCount == 0)
        #expect(s.state.food["food_apple"] == 2)
        #expect(s.equipped(.location)?.id == "loc_bathroom")
        #expect(s.mood == .okay)
    }

    // MARK: Brushing & gifts

    @Test func brushingCountsAndEarnsGift() {
        let s = makeStore()
        s.completeBrushing()
        s.completeBrushing()
        #expect(s.state.brushCount == 2)
        #expect(s.state.brushLog.count == 2)
        #expect(s.state.pendingGifts == 2)
    }

    @Test func openingGiftAddsFoodAndOneNewGear() throws {
        let s = makeStore()
        #expect(s.openGift() == nil)
        s.completeBrushing()
        let foodBefore = s.state.food.values.reduce(0, +)
        let rewards = try #require(s.openGift())
        #expect(s.state.pendingGifts == 0)

        let gear = rewards.filter { $0.item.category != .food }
        let food = rewards.filter { $0.item.category == .food }
        #expect(gear.count == 1)
        #expect((2...3).contains(food.count))
        #expect(s.isUnlocked(gear[0].item))
        #expect(s.state.food.values.reduce(0, +) == foodBefore + food.map(\.quantity).reduce(0, +))
    }

    @Test func giftsNeverRepeatOwnedGearAndFallBackToFood() {
        let s = makeStore()
        // Normal gifts give only wearables (places and tricks come in Rainbow Boxes).
        let wearables = ItemCategory.unlockables.filter { $0 != .location && $0 != .action }
            .flatMap(s.catalog.items(in:)).map(\.id)
        let gearCount = wearables.count
        var seen = Set(s.state.unlocked).intersection(wearables)
        for _ in 0..<(gearCount + 5) {
            s.debugGiveGift()
            for r in s.openGift()! where r.item.category != .food {
                #expect(!seen.contains(r.item.id), "repeat \(r.item.id)")
                seen.insert(r.item.id)
            }
        }
        #expect(seen.count == gearCount)
        // Everything owned: gifts are all food, one extra kind.
        s.debugGiveGift()
        let last = s.openGift()!
        #expect(last.allSatisfy { $0.item.category == .food })
        #expect((3...4).contains(last.count))
    }

    @Test func rarityWeightsFavorCommon() {
        var rng = SplitMix64(seed: 7)
        let items = Catalog.bundled.items(in: .food)
        var counts: [Rarity: Int] = [:]
        for _ in 0..<5000 { counts[RewardEngine.weightedPick(items, rng: &rng)!.rarity, default: 0] += 1 }
        #expect(counts[.common, default: 0] > counts[.rare, default: 0])
        #expect(counts[.rare, default: 0] > counts[.legendary, default: 0])
    }

    // MARK: Feeding → poop → anger

    @Test func feedingUsesFoodAndPoopsLater() {
        let s = makeStore()
        #expect(s.feed("food_apple") == .ate)
        #expect(s.state.food["food_apple"] == 1)
        #expect(s.mood == .happy)
        #expect(s.state.poops.isEmpty)

        clock.advance(s.rules.digestDelay - 1); s.tick()
        #expect(s.state.poops.isEmpty)
        clock.advance(1); s.tick()
        #expect((1...3).contains(s.state.poops.count))
        #expect(s.state.digesting.isEmpty)
        #expect(s.mood == .uneasy)
    }

    @Test func mealsMakeOneToThreePilesAroundThePet() {
        var rules = Rules.oneMealFills
        rules.starterFood = ["food_apple": 200]
        let s = makeStore(rules: rules)
        var counts: Set<Int> = []
        for _ in 0..<60 {
            let before = s.state.poops.count
            s.feed("food_apple")
            clock.advance(rules.digestDelay); s.tick()
            counts.insert(s.state.poops.count - before)
            if s.state.poops.count > 12 { for p in s.state.poops { s.clean(p.id) } }
        }
        #expect(counts == [1, 2, 3])
    }

    @Test func pileSpotsSurroundThePetButAvoidItsBody() {
        var rng = SplitMix64(seed: 3)
        let spots = (0..<2000).map { _ in Poop.randomSpot(using: &rng) }
        for s in spots {
            #expect(abs(s.dx) <= Poop.maxDx)
            #expect((Poop.frontDy...Poop.backDy).contains(s.dy))
            #expect(abs(s.dx) >= Poop.bodyHalfWidth || s.dy <= -0.15, "on the pet: \(s)")
        }
        #expect(spots.contains { $0.dx < -0.5 }, "left")
        #expect(spots.contains { $0.dx > 0.5 }, "right")
        #expect(spots.contains { abs($0.dx) < 0.3 && $0.dy < -0.2 }, "in front")
        #expect(spots.contains { $0.dy > 0.1 }, "behind")
    }

    @Test func oldPoopFormatStillLoads() throws {
        let json = #"{"poops": [{"id": "6F9619FF-8B86-D011-B42D-00C04FC964FF", "droppedAt": 0, "x": 0.5, "y": 0.9}]}"#
        let s = try JSONDecoder().decode(GameState.self, from: Data(json.utf8))
        #expect(s.poops.count == 1)
    }

    // MARK: Tricks

    @Test func tricksUnlockAndPerform() {
        let s = makeStore()
        #expect(s.tricks.map(\.id) == ["act_jump", "act_art"])
        #expect(s.perform("act_jump") == .performed)
        #expect(s.perform("act_rocket") == .locked)
        #expect(s.perform("food_apple") == .locked)
        #expect(s.state.tricksPerformed == 1)
        s.debugUnlockAll(.action)
        #expect(s.perform("act_rocket") == .performed)
    }

    @Test func angryPetRefusesTricks() {
        let s = makeStore()
        s.feed("food_apple")
        clock.advance(s.rules.digestDelay + s.rules.angerDelay); s.tick()
        #expect(s.perform("act_jump") == .angry)
        for p in s.state.poops { s.clean(p.id) }
        #expect(s.perform("act_jump") == .performed)
    }

    @Test func tricksCannotBeEquipped() throws {
        let s = makeStore()
        let jump = try #require(s.catalog["act_jump"])
        s.equip(jump); s.toggle(jump)
        #expect(s.state.equipped["action"] == nil)
    }

    @Test func offeredPoopIsSometimesEatenSometimesNot() {
        var rules = Rules.oneMealFills
        rules.starterFood = ["food_apple": 200]
        rules.angerDelay = 10_000_000
        let s = makeStore(rules: rules)
        var outcomes: [PoopOffer] = []
        for _ in 0..<40 {
            if s.state.poops.isEmpty { s.feed("food_apple"); clock.advance(rules.digestDelay); s.tick() }
            let p = s.state.poops[0]
            let before = s.state.poops.count
            let r = s.offerPoop(p.id)
            outcomes.append(r)
            if r == .ate {
                #expect(s.state.poops.count == before - 1)
                #expect(s.state.digesting.isEmpty, "eating poop must not make more poop")
            } else {
                #expect(s.state.poops.count == before, "refused poop stays")
            }
            clock.advance(rules.digestDelay); s.tick()
        }
        #expect(outcomes.contains(.ate) && outcomes.contains(.refused))
        #expect(s.state.poopsEaten == outcomes.filter { $0 == .ate }.count)
    }

    @Test func angryPetNeverEatsPoop() {
        let s = makeStore()
        s.feed("food_apple")
        clock.advance(s.rules.digestDelay + s.rules.angerDelay); s.tick()
        for _ in 0..<20 { #expect(s.offerPoop(s.state.poops[0].id) == .refused) }
    }

    @Test func soundManifestMatchesTheCatalog() throws {
        let url = try #require(Bundle.main.url(forResource: "Sounds", withExtension: "json"))
        let manifest = try JSONDecoder().decode([String: [String]].self, from: Data(contentsOf: url))
        for (kind, files) in manifest {
            #expect(Sounds.Kind(rawValue: kind) != nil, "unknown sound kind \(kind)")
            for f in files {
                let parts = f.split(separator: ".")
                #expect(Bundle.main.url(forResource: String(parts[0]), withExtension: String(parts[1])) != nil, "missing \(f)")
            }
        }
        // Farts come only from the fart kinds.
        for (kind, files) in manifest where !["fart", "bigFart", "germFart"].contains(kind) {
            #expect(!files.contains { $0.lowercased().contains("fart") }, "\(kind) has a fart clip")
        }
        #expect(manifest["music"] == nil)
        for t in Catalog.bundled.items(in: .action) where t.sound != nil {
            #expect(manifest[t.sound!] != nil, "\(t.id) uses unknown sound \(t.sound!)")
        }
        #expect(Catalog.bundled["act_rocket"]?.sound == "whoosh")
        #expect(Bundle.main.url(forResource: "music_flowerbed_fields", withExtension: "m4a") != nil)
        #expect(Bundle.main.url(forResource: "music_jump_brushing", withExtension: "m4a") != nil)
        #expect(Bundle.main.url(forResource: "music_crystal_cave", withExtension: "m4a") != nil)
        // Each room (and the lobby) ships a distinct, playable theme.
        let rooms: [Exhibit.Wing?] = [nil] + Exhibit.Wing.allCases.map { Optional($0) }
        let tracks = rooms.map { Sounds.Track.museumTrack(for: $0) }
        #expect(Set(tracks).count == rooms.count)
        #expect(Sounds.Track.museumTrack(for: .shells).rawValue == "music_crystal_cave.m4a")
        for track in tracks {
            let name = (track.rawValue as NSString).deletingPathExtension
            let url = try #require(Bundle.main.url(forResource: name, withExtension: "m4a"))
            let player = try AVAudioPlayer(contentsOf: url)
            #expect(player.duration > 10)
            #expect(player.prepareToPlay())
        }
    }

    @Test func everyFifthBrushIsARainbowBoxWithANewPlaceAndTrick() throws {
        let s = makeStore()
        #expect(s.brushesUntilRainbow == 5)
        for i in 1...4 {
            s.completeBrushing()
            #expect(s.brushesUntilRainbow == 5 - i)
            #expect(!s.nextGiftIsRainbow)
        }
        s.completeBrushing()
        #expect(s.state.pendingRainbowGifts == 1)
        #expect(s.state.pendingGifts == 4)
        #expect(s.brushesUntilRainbow == 5)
        #expect(s.nextGiftIsRainbow, "the Rainbow Box opens first")
        let r = try #require(s.openGift())
        #expect(r.contains { $0.item.category == .location }, "no new place")
        let trick = try #require(r.first { $0.item.category == .action }, "no new trick")
        #expect(trick.item.id != "act_jump", "the starter trick isn't new")
        #expect(s.isUnlocked(trick.item))
        #expect(s.state.pendingRainbowGifts == 0)
        #expect(s.giftsWaiting == 4)
    }

    @Test func rainbowBoxStillWorksWhenEverythingIsUnlocked() throws {
        let s = makeStore()
        for c in ItemCategory.unlockables { s.debugUnlockAll(c) }
        for _ in 0..<5 { s.completeBrushing() }
        let r = try #require(s.openGift())
        #expect(!r.isEmpty)
        #expect(r.allSatisfy { $0.item.category == .food })
    }

    @Test func runningOutRemovesFood() {
        let s = makeStore()
        s.feed("food_carrot")
        #expect(s.state.food["food_carrot"] == nil)
        #expect(s.feed("food_carrot") == .none)
        #expect(s.feed("food_does_not_exist") == .none)
    }

    @Test func fourMealsFillTheTummyThenItPoopsAndEmpties() {
        var rules = Rules.standard
        rules.starterFood = ["food_apple": 10]
        let s = makeStore(rules: rules)
        #expect(s.fullness == 0)
        #expect(s.isHungry)
        for i in 1...3 {
            #expect(s.feed("food_apple") == .ate)
            #expect(abs(s.fullness - 0.25 * Double(i)) < 1e-9)
            #expect(s.state.digesting.isEmpty, "no poop before the tummy is full")
        }
        #expect(s.feed("food_apple") == .ate)
        #expect(s.fullness == 1)
        #expect(s.feed("food_apple") == .full, "a full pet won't eat")
        #expect(s.state.food["food_apple"] == 6)
        clock.advance(rules.digestDelay); s.tick()
        #expect(!s.state.poops.isEmpty, "full tummy → poop")
        #expect(s.fullness == 0, "pooping empties the tummy")
    }

    @Test func mealsSpreadOutStillFillTheTummy() {
        // Real feeding takes a few seconds per meal; the tiny digestion in between mustn't stop it filling up.
        var rules = Rules.standard
        rules.starterFood = ["food_apple": 10]
        let s = makeStore(rules: rules)
        for _ in 0..<4 { s.feed("food_apple"); clock.advance(2) }
        #expect(s.fullness == 1)
        #expect(!s.state.digesting.isEmpty || !s.state.poops.isEmpty, "full tummy should be on its way out")
    }

    /// Today (in the device's time zone) at `hour`.
    func at(hour: Int, minute: Int = 0) -> Date {
        let cal = Calendar.current
        return cal.date(bySettingHour: hour, minute: minute, second: 0, of: cal.startOfDay(for: Date()))!
    }

    @Test func hungryTwiceADayAndFullMeansNoMoreFoodUntilNextMealtime() {
        var rules = Rules.standard
        rules.starterFood = ["food_apple": 20]
        clock.now = at(hour: 8)
        let s = makeStore(rules: rules)
        #expect(s.isHungry)
        for _ in 0..<4 { #expect(s.feed("food_apple") == .ate) }
        clock.advance(rules.digestDelay); s.tick()
        #expect(!s.state.poops.isEmpty)
        #expect(s.fullness == 0, "pooped: belly back to normal")
        #expect(s.tummy(at: clock.now) == 1, "but it's had its fill")
        #expect(s.isSatisfied && !s.isHungry)
        #expect(s.mood != .happy || s.state.poops.isEmpty)
        for p in s.state.poops { s.clean(p.id) }
        #expect(s.mood == .happy)
        // Still morning: no more food.
        clock.now = at(hour: 13, minute: 30)
        #expect(s.feed("food_apple") == .full)
        // Evening mealtime: hungry again.
        clock.now = at(hour: 14, minute: 5)
        #expect(s.isHungry && !s.isSatisfied)
        #expect(s.feed("food_apple") == .ate)
    }

    @Test func halfFedTummyStartsEmptyNextMealtime() {
        var rules = Rules.standard
        rules.starterFood = ["food_apple": 20]
        clock.now = at(hour: 12)
        let s = makeStore(rules: rules)
        s.feed("food_apple"); s.feed("food_apple")
        #expect(s.fullness == 0.5 && s.mood == .happy && !s.isHungry)
        clock.now = at(hour: 15)
        #expect(s.fullness == 0 && s.isHungry)
    }

    @Test func oldSavesStartWithAnEmptyTummy() throws {
        let st = try JSONDecoder().decode(GameState.self, from: Data(#"{"brushCount": 3}"#.utf8))
        #expect(st.fullness == 0 && st.fullnessAt == nil && st.satisfiedAt == nil)
    }

    @Test func uncleanedPoopMakesPetAngryAndRefuseFood() {
        let s = makeStore()
        s.feed("food_apple")
        clock.advance(s.rules.digestDelay); s.tick()
        clock.advance(s.rules.angerDelay - 1)
        #expect(s.mood == .uneasy)
        clock.advance(1)
        #expect(s.mood == .angry)
        #expect(s.feed("food_apple") == .angry)
        #expect(s.state.food["food_apple"] == 1)

        let piles = s.state.poops.count
        for p in s.state.poops { s.clean(p.id) }
        #expect(s.state.poops.isEmpty)
        #expect(s.state.poopsCleaned == piles)
        #expect(s.mood != .angry)
        #expect(s.feed("food_apple") == .ate)
    }

    @Test func angerCountsFromDropNotFromAppOpen() {
        // App closed through digestion and anger: on next launch the poop is already old.
        let s = makeStore()
        s.feed("food_apple")
        clock.advance(s.rules.digestDelay + s.rules.angerDelay)
        s.tick()
        #expect(s.mood == .angry)
    }

    // MARK: Wardrobe

    @Test func equipOnlyUnlockedAndToggleOff() throws {
        let s = makeStore()
        let hat = try #require(s.catalog.items(in: .headgear).first)
        s.toggle(hat)
        #expect(s.equipped(.headgear) == nil, "locked item equipped")

        s.debugGiveGift()
        while !s.isUnlocked(hat) { s.debugGiveGift(); _ = s.openGift() }
        s.toggle(hat)
        #expect(s.equipped(.headgear) == hat)
        s.toggle(hat)
        #expect(s.equipped(.headgear) == nil)
    }

    @Test func equipReplacesSlotAndIgnoresLocked() throws {
        let s = makeStore()
        let hats = s.catalog.items(in: .headgear)
        s.equip(hats[0])
        #expect(s.equipped(.headgear) == nil)
        while !(s.isUnlocked(hats[0]) && s.isUnlocked(hats[1])) { s.debugGiveGift(); _ = s.openGift() }
        s.equip(hats[0]); s.equip(hats[0])
        #expect(s.equipped(.headgear) == hats[0], "equip must not toggle off")
        s.equip(hats[1])
        #expect(s.equipped(.headgear) == hats[1])
    }

    @Test func locationCannotBeRemoved() throws {
        let s = makeStore()
        let bathroom = try #require(s.catalog["loc_bathroom"])
        s.toggle(bathroom)
        #expect(s.equipped(.location) == bathroom)
    }

    // MARK: Persistence

    @Test func stateSurvivesRelaunch() throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("bw-\(UUID()).json")
        defer { try? FileManager.default.removeItem(at: url) }
        let p = Persistence(url: url)

        let a = makeStore(persistence: p)
        a.completeBrushing()
        _ = a.openGift()
        a.feed("food_apple")
        let saved = a.state

        let b = makeStore(persistence: p)
        #expect(b.state == saved)
    }

    @Test func carolsFitThePianosKeys() {
        #expect(Song.all.count >= 5)
        for k in Song.keys { #expect(Bundle.main.url(forResource: "piano_\(k)", withExtension: "wav") != nil, "no sound for \(k)") }
        for song in Song.all {
            #expect(song.steps.count >= 8, "\(song.id) is too short")
            for s in song.steps {
                #expect(Song.keys.contains(s.note), "\(song.id): no key for \(s.note)")
                #expect(Bundle.main.url(forResource: "piano_\(s.note)", withExtension: "wav") != nil, "no sound for \(s.note)")
            }
        }
    }

    @Test func songsFitBigKeysAndWholeBars() {
        let bar = ["jingle_bells": 4.0, "merry_christmas": 3, "deck_the_halls": 4, "silent_night": 3, "joy_to_the_world": 4]
        for song in Song.all {
            #expect((5...8).contains(song.whiteKeys.count), "\(song.id): \(song.whiteKeys)")
            let last = song.steps.last!, length = last.start + last.beats
            #expect(length.truncatingRemainder(dividingBy: bar[song.id]!) == 0, "\(song.id) is \(length) beats")
            // Every note has its key on show.
            let shown = Set(song.whiteKeys + Song.blackKeys.filter { song.whiteKeys.dropLast().contains($0.after) }.map(\.note))
            #expect(song.steps.allSatisfy { shown.contains($0.note) }, "\(song.id)")
        }
    }

    @Test func fallingNotesWaitForTheKey() throws {
        let song = Song("test", "Test", tempo: 60, "C4:a D4*2:b E4:c F4:d")
        #expect(song.steps.map(\.start) == [0, 1, 3, 4])
        let flow = PianoFlow(song)
        func wait(_ s: Double) { for _ in 0..<Int((s * 60).rounded()) { flow.advance(1.0 / 60) } }
        wait(2)
        #expect(abs(flow.beat + 1) < 0.01, "a beat a second, starting 3 beats ahead")
        #expect(!flow.due)
        wait(1)
        #expect(flow.due)
        #expect(flow.play("E4") == nil, "wrong key: nothing happens")
        #expect(flow.play("C4") == .perfect && flow.stars == 1)
        // Nobody plays the next one: the song waits for it, and a late press counts but earns no star.
        wait(5)
        #expect(flow.beat == 1 && flow.step == 1)
        #expect(flow.play("D4") == .fine && flow.stars == 1)
        // Played early: fine too, and the song catches up.
        #expect(flow.play("E4") == .fine)
        wait(0.1)
        #expect(flow.beat < 3)
        wait(1)
        #expect(flow.beat >= 3)
        flow.play("F4")
        #expect(flow.target == nil)
    }

    @Test func aRainbowTummyGrowsThePetToAGiantThenItsSmallAgain() throws {
        var rules = Rules.standard
        rules.rainbowTummyChance = 1
        rules.starterFood = ["food_apple": 1]
        let s = makeStore(rules: rules)
        #expect(s.maybeStartRainbowTummy())
        #expect(!s.maybeStartRainbowTummy(), "already on")
        var sizes: [Double] = []
        for _ in 0..<rules.rainbowTummyMeals {
            #expect(!s.giantReady)
            #expect(s.feed("food_apple") == .ate, "keeps eating, past full")
            sizes.append(s.petScale)
        }
        #expect(s.state.food["food_apple"] == 1, "rainbow bites are free")
        #expect(sizes == sizes.sorted() && sizes[3] == 1 && sizes[8] > 2 && sizes[9] > sizes[8], "fat first, then bigger and bigger")
        #expect(s.giantReady && s.feed("food_apple") == .full)
        #expect(s.state.digesting.isEmpty, "no poop while it grows")
        s.finishGiant()
        #expect(s.petScale == 1 && !s.giantReady && s.isSatisfied)
        clock.advance(60)
        s.tick()
        #expect(!s.state.poops.isEmpty && s.fullness == 0)
        // Decided once a mealtime, and only while hungry.
        #expect(!s.maybeStartRainbowTummy())
        clock.advance(24 * 3600)
        for _ in 0..<5 { if let p = s.state.poops.first { s.clean(p.id) } }
        #expect(s.maybeStartRainbowTummy())
        // Usually it doesn't happen.
        var never = Rules.standard
        never.rainbowTummyChance = 0
        #expect(!makeStore(rules: never).maybeStartRainbowTummy())
    }

    @Test(arguments: ArtLesson.all.map(\.id)) func lessonsCanBeTraced(_ id: String) throws {
        let lesson = try #require(ArtLesson.find(id))
        #expect((4...8).contains(lesson.steps.count))
        let all = lesson.steps.flatMap(\.lines)
        #expect(all.joined().allSatisfy { (3...97).contains($0.x) && (3...97).contains($0.y) }, "off the paper")
        let s = ArtSession(lesson)
        for (i, step) in lesson.steps.enumerated() {
            #expect(s.step == i && !s.coloring)
            for (k, line) in step.lines.enumerated() {
                // A shaky hand.
                for (n, p) in line.enumerated() { s.draw(to: CGPoint(x: p.x + sin(Double(n)) * 3, y: p.y + cos(Double(n) * 1.7) * 3)) }
                #expect(s.lift() == (k == step.lines.count - 1) || s.step == i + 1, "\(step.hint), line \(k)")
            }
        }
        #expect(s.coloring)
        // Kept small, and the same after saving.
        s.draw(to: CGPoint(x: 50, y: 50)); s.lift()
        let data = try JSONEncoder().encode(s.art)
        #expect(data.count < 12_000)
        #expect(try JSONDecoder().decode(Artwork.self, from: data) == s.art)
    }

    @Test func tracingNeedsTheWholeLineAndUndoTakesItBack() throws {
        let s = ArtSession(ArtLesson.find("cube"))
        s.draw(to: CGPoint(x: 14, y: 37)); s.draw(to: CGPoint(x: 62, y: 37)); s.lift()
        #expect(s.step == 0, "one side isn't a square")
        let covered = s.covered[0].count { $0 }
        #expect(covered > 10)
        s.undo()
        #expect(s.covered[0].allSatisfy { !$0 } && s.art.lines.isEmpty && !s.canUndo)
        // Free drawing goes straight to the paints.
        let free = ArtSession(nil)
        #expect(free.coloring)
        free.paint = 3
        free.draw(to: .zero); free.lift()
        #expect(free.art.lines.map(\.paint) == [3])
        // Each line keeps the brush and thickness it was drawn with.
        free.brush = .spray
        free.width = Artwork.widths[3]
        free.draw(to: CGPoint(x: 20, y: 20)); free.lift()
        #expect(free.art.lines.map(\.brush) == [.marker, .spray])
        #expect(free.art.lines.map(\.width) == [Artwork.widths[1], Artwork.widths[3]])
        #expect(try JSONDecoder().decode(Artwork.self, from: JSONEncoder().encode(free.art)) == free.art)
        // Drawings saved before there were tools still open.
        let old = try JSONDecoder().decode(Artwork.self, from: Data(#"{"lines":[{"paint":2,"points":[10,10]},{"points":[5,5]}]}"#.utf8))
        #expect(old.lines.map(\.paint) == [2, nil] && old.lines.allSatisfy { $0.brush == nil && $0.width == nil })
    }

    @Test func aTreasureIsBuriedAfterEveryBrushing() throws {
        let s = makeStore()
        #expect(s.treasureBuried, "the first one is waiting from the start")
        let first = try #require(s.digUpTreasure())
        #expect(s.collection.map(\.id).contains(first.id))
        #expect(!s.treasureBuried)
        #expect(s.digUpTreasure() == nil, "only one until the next brushing")
        s.completeBrushing()
        let second = try #require(s.digUpTreasure())
        #expect(second.id != first.id, "never the same treasure twice")
        // Once everything's found, nothing more is buried.
        for _ in 0..<MoonRock.diggable.count { s.completeBrushing(); _ = s.digUpTreasure() }
        #expect(Set(s.state.treasures) == Set(MoonRock.diggable.map(\.id)), "even without leaving the bathroom")
        s.completeBrushing()
        #expect(!s.treasureBuried)
        for t in MoonRock.diggable { #expect(t.rows.count == 12 && t.rows.allSatisfy { $0.count == 12 }, "\(t.id)") }
    }

    @Test func placesHideTheirOwnKindOfPiece() throws {
        for (place, pieces) in [("loc_beach", MoonRock.shells), ("loc_volcano", MoonRock.fossils), ("loc_bathroom", MoonRock.treasures)] {
            var rules = Rules.standard
            rules.starterUnlocked.append(place)
            rules.starterEquipped[.location] = place
            let s = makeStore(rules: rules)
            for _ in 0..<pieces.count {
                let found = try #require(s.digUpTreasure())
                #expect(pieces.contains { $0.id == found.id }, "\(found.id) in \(place)")
                s.completeBrushing()
            }
            // All of its own found: the other kinds turn up there too.
            let next = try #require(s.digUpTreasure())
            #expect(!pieces.contains { $0.id == next.id })
        }
        // The places named in the code exist.
        let ids = Set(Catalog.bundled.items(in: .location).map(\.id))
        #expect(["loc_beach", "loc_beach_night", "loc_underwater", "loc_pirate_ship", "loc_forest", "loc_forest_night",
                 "loc_volcano", "loc_jungle_ruins", "loc_winter"].allSatisfy(ids.contains))
    }

    @Test func hiddenGemsComeOncePerSpotPerDay() throws {
        let s = makeStore()
        #expect(MoonRock.gems.count == 30)
        #expect(Set(MoonRock.gems.map(\.id)).isDisjoint(with: MoonRock.diggable.map(\.id)), "gems aren't detector treasure")
        for g in MoonRock.gems { #expect(g.rows.count == 12 && g.rows.allSatisfy { $0.count == 12 }, "\(g.id)") }
        #expect(GemSpot.allCases.allSatisfy(s.gemWaiting(at:)))
        let gem = try #require(s.pickGem())
        s.collectGem(gem.id, from: .laser)
        #expect(s.collection.last?.id == gem.id)
        #expect(!s.gemWaiting(at: .laser), "one a day from the laser")
        #expect(s.gemWaiting(at: .piano))
        #expect(s.pickGem().map(\.id) != gem.id)
        clock.advance(86_400)
        #expect(s.gemWaiting(at: .laser), "back the next day")
        // All found: nothing more to give.
        for g in MoonRock.gems { s.collectGem(g.id, from: .ships) }
        #expect(s.state.gems.count == 30)
        #expect(!GemSpot.allCases.contains(where: s.gemWaiting(at:)))
        #expect(s.pickGem() == nil)
    }

    @Test func debugTricksUnlockAndLockAgain() {
        let s = makeStore()
        s.debugUnlockAll(.action)
        #expect(s.tricks.count == s.catalog.items(in: .action).count)
        s.debugLockTricks()
        #expect(s.tricks.map(\.id) == ["act_jump", "act_art"])
    }

    @Test func secretKnockOpensTheDebugMenu() {
        let t0 = Date()
        func taps(_ gaps: [Double]) -> [Date] { gaps.reduce(into: [t0]) { $0.append($0.last!.addingTimeInterval($1)) } }
        #expect(HomeView.isSecretKnock(taps([0.2, 0.2, 0.2, 0.2, 1.0, 1.0])))
        #expect(!HomeView.isSecretKnock(taps([0.2, 0.2, 0.2, 0.2, 0.2, 0.2])), "just fast tapping")
        #expect(!HomeView.isSecretKnock(taps([0.6, 0.2, 0.2, 0.2, 1.0, 1.0])), "first five not fast")
        #expect(!HomeView.isSecretKnock(taps([0.2, 0.2, 0.2, 0.2, 1.0, 3.0])), "last pause too long")
    }

    @Test func alienCandyGoesToThePantry() {
        let s = makeStore()
        for id in s.rules.alienCandies {
            #expect(s.catalog[id]?.category == .food, "\(id) isn't a food")
        }
        let before = s.state.food["food_lollipop", default: 0]
        s.receiveAlienCandy("food_lollipop")
        #expect(s.state.food["food_lollipop"] == before + 1)
        s.receiveAlienCandy("act_jump")  // not a food: ignored
        #expect(s.state.food["act_jump"] == nil)
    }

    /// Holes work out their pixels once; lots of them must stay cheap (this used to lag with many on screen).
    @Test func burnHolesArePrecomputedAndCheap() {
        let start = Date()
        var holes: [BurnHole] = []
        for i in 0..<200 {
            let at = CGPoint(x: CGFloat(i % 20) * 20, y: CGFloat(i / 20) * 40)
            holes.append(BurnHole(at: at, radius: 34, seed: UInt64(i + 1)))
        }
        #expect(Date().timeIntervalSince(start) < 1, "making holes is slow")
        for h in holes {
            #expect(!h.core.isEmpty && !h.char.isEmpty)
            // The burning rim is a thin ring: only that animates.
            #expect(h.rim.count > 20 && h.rim.count < 200)
        }
    }

    @Test func theMoonHasARockAfterEachBrushing() throws {
        let s = makeStore()
        s.landOnMoon()
        #expect(!s.state.onMoon, "can't land on the Moon from Earth")
        s.setInSpace(true)
        s.landOnMoon()
        #expect(s.state.onMoon && s.moonGiftReady)
        let first = try #require(s.openMoonGift())
        #expect(s.openMoonGift() == nil, "one rock per gift")
        #expect(s.state.moonRocks == [first.id])
        // Back again without brushing: no gift yet.
        s.leaveMoon()
        clock.advance(7 * 24 * 3600)
        s.landOnMoon()
        #expect(!s.moonGiftReady)
        // Brushing unlocks the next moon rock until all 20 are found.
        for _ in 1..<s.rules.moonRockCount {
            s.completeBrushing()
            #expect(s.moonGiftReady)
            #expect(s.openMoonGift() != nil)
        }
        #expect(s.moonRocks.count == s.rules.moonRockCount)
        #expect(Set(s.state.moonRocks) == Set(MoonRock.all.map(\.id)))
        // Once all are found, brushing doesn't spawn more moon gifts.
        s.completeBrushing()
        #expect(!s.moonGiftReady)
        // Going home leaves the Moon too.
        s.setInSpace(false)
        #expect(!s.state.onMoon)
        // Every rock design is a 12x12 grid, 20 in all, and every museum piece renders in 3D.
        #expect(MoonRock.all.count == 20)
        for r in MoonRock.all {
            #expect(r.rows.count == 12 && r.rows.allSatisfy { $0.count == 12 }, "\(r.id)")
            #expect(MoonRockStack.hasStack(r.id), "\(r.id) custom 3D stack")
        }
        for r in MoonRock.all + MoonRock.diggable + MoonRock.gems {
            #expect(MoonRockStack.render(rock: r, angle: 0.5) != nil, "\(r.id) 3D render")
        }
    }

    @Test func eatenUpFoodStaysDiscovered() throws {
        var rules = Rules.standard
        rules.starterFood = ["food_apple": 1]
        let s = makeStore(rules: rules)
        let apple = try #require(s.catalog["food_apple"])
        let pizza = try #require(s.catalog.items(in: .food).first { s.state.food[$0.id] == nil })
        #expect(s.isDiscovered(apple))
        #expect(!s.isDiscovered(pizza), "never had it")
        // Eat the only apple: gone from the pantry, but still known.
        #expect(s.feed("food_apple") == .ate)
        #expect(s.state.food["food_apple"] == nil)
        #expect(s.isDiscovered(apple))
        // Anything that arrives later is remembered too.
        s.receiveAlienCandy("food_lollipop")
        #expect(s.state.discovered.contains("food_lollipop"))
        // Older saves start from what they have now.
        let old = try JSONDecoder().decode(GameState.self, from: Data(#"{"food": {"food_carrot": 1}, "unlocked": ["act_jump"]}"#.utf8))
        #expect(old.discovered == ["food_carrot", "act_jump"])
    }

    @Test func petStaysInSpaceUntilSentBack() throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("bw-\(UUID()).json")
        defer { try? FileManager.default.removeItem(at: url) }
        let p = Persistence(url: url)

        let a = makeStore(persistence: p)
        #expect(!a.state.inSpace)
        a.setInSpace(true)
        // Still up there after the app restarts.
        let b = makeStore(persistence: p)
        #expect(b.state.inSpace)
        b.setInSpace(false)
        #expect(!makeStore(persistence: p).state.inSpace)
        // Saves from before space travel load on Earth.
        let old = try JSONDecoder().decode(GameState.self, from: Data(#"{"brushCount": 3}"#.utf8))
        #expect(!old.inSpace)
    }

    @Test func removedThingsAreDroppedFromOldSaves() throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("bw-\(UUID()).json")
        defer { try? FileManager.default.removeItem(at: url) }
        try Data(#"{"version": 2, "unlocked": ["loc_bathroom", "loc_meadow", "act_jump", "act_fart"], "equipped": {"location": "loc_meadow"}}"#.utf8).write(to: url)
        let s = makeStore(persistence: Persistence(url: url))
        #expect(!s.state.unlocked.contains("loc_meadow"))
        #expect(!s.state.unlocked.contains("act_fart"))
        #expect(s.equipped(.location)?.id == "loc_bathroom")
    }

    @Test func oldSavesMoveToTheBathroomOnce() throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("bw-\(UUID()).json")
        defer { try? FileManager.default.removeItem(at: url) }
        try Data(#"{"brushCount": 4, "unlocked": ["loc_beach"], "equipped": {"location": "loc_beach"}}"#.utf8).write(to: url)
        let p = Persistence(url: url)

        let a = makeStore(persistence: p)
        #expect(a.equipped(.location)?.id == "loc_bathroom")
        #expect(a.isUnlocked(a.catalog["loc_beach"]!))
        #expect(a.state.brushCount == 4)
        #expect(a.state.version == GameState.currentVersion)

        // After the upgrade, the player's own choice sticks.
        a.equip(a.catalog["loc_beach"]!)
        let b = makeStore(persistence: p)
        #expect(b.equipped(.location)?.id == "loc_beach")
    }

    @Test func oldSaveFilesWithMissingFieldsStillLoad() throws {
        let json = #"{"brushCount": 5, "food": {"food_apple": 1}}"#
        let s = try JSONDecoder().decode(GameState.self, from: Data(json.utf8))
        #expect(s.brushCount == 5)
        #expect(s.poops.isEmpty)
        #expect(s.pendingGifts == 0)
    }

    @Test func corruptSaveStartsFresh() throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("bw-\(UUID()).json")
        defer { try? FileManager.default.removeItem(at: url); try? FileManager.default.removeItem(at: url.appendingPathExtension("corrupt")) }
        try Data("not json".utf8).write(to: url)
        let s = makeStore(persistence: Persistence(url: url))
        #expect(s.state.brushCount == 0)
        #expect(FileManager.default.fileExists(atPath: url.appendingPathExtension("corrupt").path))
    }
}

struct BrushingPlanTests {
    let plan = BrushingPlan(duration: 120)

    @Test func routeMatchesTheGuide() {
        let r = BrushingPlan.route.map { "\($0.arch == .upper ? "U" : "L") \($0.surface) \(Int($0.from))>\(Int($0.to))" }
        #expect(r == [
            "U outside -1>0", "U chewing 0>-1", "U inside -1>1", "U chewing 1>0", "U outside 0>1",
            "L outside 1>0", "L chewing 0>1", "L inside 1>-1", "L chewing -1>0", "L outside 0>-1",
        ])
    }

    @Test func routeIsContinuous() {
        let r = BrushingPlan.route
        for (a, b) in zip(r, r.dropFirst()) where a.arch == b.arch {
            #expect(a.to == b.from, "jump between \(a.title) and \(b.title)")
        }
    }

    @Test func everySurfaceIsBrushedExactlyOnce() {
        for arch in [BrushingPlan.Arch.upper, .lower] {
            for surface in BrushingPlan.Surface.allCases {
                for u in stride(from: -1.0, through: 1.0, by: 0.1) {
                    let n = BrushingPlan.route.filter { $0.arch == arch && $0.surface == surface && $0.range.contains(u) }.count
                    // The front center is shared by two segments that meet there.
                    #expect(n == 1 || (abs(u) < 1e-9 && surface != .inside), "\(arch) \(surface) at \(u): \(n)")
                }
            }
        }
    }

    @Test func timingAddsUpAndInsideGetsDouble() {
        #expect(plan.starts.first == 0)
        #expect(plan.step(at: 0)?.index == 0)
        #expect(plan.step(at: 9.9)?.index == 0)
        #expect(plan.step(at: 10)?.index == 1)
        #expect(plan.step(at: 20)?.index == 2)
        #expect(plan.step(at: 39.9)?.index == 2)      // inside: 20 s
        #expect(plan.step(at: 40)?.index == 3)
        #expect(plan.step(at: 119.9)?.index == 9)
        #expect(plan.step(at: 120) == nil)
        #expect(plan.step(at: -1) == nil)
    }

    @Test func brushMovesInTheRightDirection() {
        #expect(plan.step(at: 0)!.position == -1)              // outside: back left
        #expect(abs(plan.step(at: 9.99)!.position) < 0.01)      // ...to the middle
        #expect(plan.step(at: 30)!.position == 0)               // inside halfway across
        #expect(plan.step(at: 60)!.segment.arch == .lower)      // bottom teeth from 1:00
    }

    @Test func brushedSurfacesFollowTheBrush() {
        // Upper outside, left side: back molar first, front later.
        #expect(plan.isBrushed(.upper, .outside, at: -1, elapsed: 1))
        #expect(!plan.isBrushed(.upper, .outside, at: -0.2, elapsed: 1))
        #expect(plan.isBrushed(.upper, .outside, at: -0.2, elapsed: 9.5))
        // Right side outside isn't touched until segment 5.
        #expect(!plan.isBrushed(.upper, .outside, at: 0.8, elapsed: 30))
        #expect(plan.isBrushed(.upper, .outside, at: 0.8, elapsed: 59))
        // Lower arch untouched during the upper half.
        #expect(!plan.isBrushed(.lower, .inside, at: 0, elapsed: 59))
        #expect(plan.isBrushed(.lower, .inside, at: 0.5, elapsed: 85))
        // Everything is brushed at the end.
        #expect(plan.isBrushed(.lower, .chewing, at: 0.3, elapsed: 120))
        #expect(plan.progress(at: 60) == 0.5)
    }
}

struct PandaSpriteTests {
    @Test func kungFuPosesFitTheCanvas() {
        for move in [Panda.Move.palm, .kick] {
            for grid in [Panda.armPalm, Panda.bodyKick] {
                #expect(Set(grid.map(\.count)).count == 1, "ragged kung fu grid")
            }
            let layers = Panda.layers(head: Panda.headSparkly, airborne: false, bob: 0, fat: 0, move: move)
            for layer in layers {
                #expect(layer.y >= 0 && layer.y + layer.rows.count <= Panda.height, "\(move) too tall")
                #expect(layer.x >= 0 && layer.x + (layer.rows.map(\.count).max() ?? 0) <= Panda.canvasWidth, "\(move) too wide")
            }
        }
        // Every kung fu trick holds a pose.
        for t in Catalog.bundled.items(in: .action) where ["palm", "kick", "flyingKick"].contains(t.motion ?? "") {
            #expect(PetMotion(rawValue: t.motion!)?.kungFu != nil, "\(t.id) has no pose")
        }
    }

    @Test func gridsAreRectangularAndFit() {
        let heads = [Panda.headSparkly, Panda.headHappy, Panda.headWorried, Panda.headAngry]
        for h in heads {
            #expect(h.count == 17)
            #expect(h.allSatisfy { $0.count == Panda.width })
        }
        // Every mood face has open eyes (pupils); only the feeding grin closes them.
        for mood in [PetMood.happy, .okay, .uneasy, .angry] {
            #expect(Panda.head(for: mood).joined().contains("Z"), "\(mood) eyes closed")
        }
        #expect(!Panda.headHappy.joined().contains("Z"))
        // Blush on every face.
        for h in heads { #expect(h.joined().contains("P")) }
        for b in [Panda.body, Panda.bodyJump] { #expect(b.allSatisfy { $0.count == 16 }) }
        // Fat bodies: each wider than the last, all rows equal, centered under the head (x center 11).
        for (i, f) in Panda.fatBodies.enumerated() {
            let w = f.rows[0].count
            #expect(f.rows.allSatisfy { $0.count == w }, "fat stage \(i) has ragged rows")
            #expect(w == [16, 20, 28, 34][i])
            #expect(f.x * 2 + w == 22, "fat stage \(i) isn't centered")
        }
        // The huge belly is about 3x the normal one; the head never changes size.
        let area = { (r: [String]) in r.joined().filter { $0 != "." }.count }
        #expect(Double(area(Panda.fatBodies[3].rows)) / Double(area(Panda.body)) > 2.5)
        #expect(Panda.fatStage(0) == 0 && Panda.fatStage(0.5) == 1 && Panda.fatStage(0.75) == 2 && Panda.fatStage(1) == 3)
        for airborne in [false, true] {
            for fat in 0...3 {
                for layer in Panda.layers(head: Panda.headSparkly, airborne: airborne, bob: 0, fat: fat) {
                    #expect(layer.y >= 0 && layer.y + layer.rows.count <= Panda.height, "fat \(fat) too tall")
                    #expect(layer.x >= 0 && layer.x + (layer.rows.map(\.count).max() ?? 0) <= Panda.canvasWidth, "fat \(fat) too wide")
                }
            }
        }
    }

    @Test func catalogHasAllPixelSpritesAndFittedWearables() {
        let c = Catalog.bundled
        let wearables = ItemCategory.wearables.flatMap(c.items(in:))
        let foods = c.items(in: .food)
        let tricks = c.items(in: .action)

        #expect(wearables.count == 200)
        #expect(foods.count >= 200)
        #expect(tricks.count == 10)  // Art, Jump, Rocket, three kung fu moves, Laser Eyes, Piano, Treasure Detector and Dance

        for item in wearables + foods + tricks {
            let name = item.sprite ?? ""
            #expect(!name.isEmpty, "missing sprite on \(item.id)")
            #expect(UIImage(named: name) != nil, "missing asset \(name) for \(item.id)")
        }

        for w in wearables {
            let worn = UIImage(named: "worn_\(w.id)")
            #expect(worn != nil, "missing fitted wearable overlay worn_\(w.id)")
            if let worn {
                #expect(Int(worn.size.width * worn.scale) == 28, "unexpected width for worn_\(w.id)")
                #expect(Int(worn.size.height * worn.scale) == 32, "unexpected height for worn_\(w.id)")
            }
        }
    }
}

struct VoiceTests {
    @Test func everyMomentHasRecordings() {
        let v = Voice.shared
        for line in VoiceLine.allCases {
            let clips = v.clips[line.rawValue] ?? []
            #expect(!clips.isEmpty, "no recording for \(line)")
            for c in clips {
                #expect(Voice.url(for: c) != nil, "missing file \(c.file)")
                #expect(!c.text.isEmpty)
            }
        }
        #expect(Set(v.clips.keys) == Set(VoiceLine.allCases.map(\.rawValue)), "voice.json and VoiceLine disagree")
    }

    @Test func actionsAreNotSpeech() {
        #expect(Lines.isAction("*JUMP*"))
        #expect(!Lines.isAction("Хи-хи!"))
    }
}

extension Rules {
    /// One meal fills the tummy, so every meal makes the pet poop (keeps the poop tests simple).
    static var oneMealFills: Rules {
        var r = Rules.standard
        r.fullnessPerMeal = 1
        r.fullUntilNextMealtime = false
        return r
    }
}

@Suite struct GiftContentsTests {
    @Test func normalGiftsNeverGivePlacesOrTricks() {
        var rng = SystemRandomNumberGenerator()
        let state = GameState()
        for _ in 0..<300 {
            let r = RewardEngine.roll(catalog: .bundled, state: state, rules: .standard, rng: &rng)
            #expect(!r.contains { $0.item.category == .location || $0.item.category == .action })
        }
    }

    @Test func rainbowBoxGivesAPlaceAndATrick() {
        var rng = SystemRandomNumberGenerator()
        let r = RewardEngine.rollRainbow(catalog: .bundled, state: GameState(), rules: .standard, rng: &rng)
        #expect(r.contains { $0.item.category == .location })
        #expect(r.contains { $0.item.category == .action })
    }
}

@MainActor
struct LaserAndMuseumTests {
    let clock = Clock()

    func makeStore() -> GameStore {
        let s = GameStore(catalog: .bundled, rules: .standard, persistence: nil, seed: 42, now: { [clock] in clock.now })
        s.debugUnlockAll(.action)
        return s
    }

    func today(at hour: Int, plusDays d: Int = 0) -> Date {
        let cal = Calendar.current
        let day = cal.date(byAdding: .day, value: d, to: cal.startOfDay(for: Date(timeIntervalSince1970: 1_790_000_000)))!
        return cal.date(bySettingHour: hour, minute: 0, second: 0, of: day)!
    }

    @Test func teethComeFirstInTheMorningAndEvening() {
        let s = makeStore()
        clock.now = today(at: 3)
        #expect(!s.mustBrushFirst, "night")
        clock.now = today(at: 8)
        #expect(s.mustBrushFirst)
        s.completeBrushing()
        #expect(!s.mustBrushFirst)
        clock.now = today(at: 15)
        #expect(!s.mustBrushFirst, "afternoon")
        clock.now = today(at: 19)
        #expect(s.mustBrushFirst, "the morning's doesn't count for the evening")
        s.completeBrushing()
        #expect(!s.mustBrushFirst)
        clock.now = today(at: 8, plusDays: 1)
        #expect(s.mustBrushFirst)
    }

    @Test func laserLastsFifteenSecondsThenWaitsForABrushing() {
        clock.now = today(at: 20)
        let s = makeStore()
        #expect(s.laserLeft == 15)
        #expect(s.perform("act_laser") == .performed)
        s.useLaser(6)
        #expect(s.perform("act_laser") == .performed, "still 9 seconds left")
        s.useLaser(20)
        #expect(s.laserLeft == 0)
        #expect(s.perform("act_laser") == .recharging)
        #expect(s.perform("act_jump") == .performed, "only the laser is locked")
        // Waiting alone doesn't recharge it.
        clock.now = today(at: 8, plusDays: 1)
        #expect(s.perform("act_laser") == .recharging)
        // A morning brushing recharges it.
        s.completeBrushing()
        #expect(s.laserLeft == 15)
        #expect(s.perform("act_laser") == .performed)
        // Using it up again and brushing in the evening also recharges it.
        s.useLaser(20)
        #expect(s.perform("act_laser") == .recharging)
        clock.now = today(at: 19, plusDays: 1)
        s.completeBrushing()
        #expect(s.laserLeft == 15)
        #expect(s.perform("act_laser") == .performed)
    }

    @Test func everyPieceHasItsOwnMuseumSlot() throws {
        let s = makeStore()
        #expect(s.exhibits.count == 119)
        #expect(Set(s.exhibits.map(\.id)).count == 119)
        #expect(s.exhibits.allSatisfy { $0.rock == nil })
        #expect(!s.museumHasNews)
        s.collectGem(MoonRock.gems[7].id, from: .laser)
        #expect(s.museumHasNews)
        #expect(s.exhibits.filter { $0.rock != nil }.map(\.id) == [MoonRock.gems[7].id])
        // New until its own room is visited.
        #expect(s.roomsWithNews == [.gems])
        s.visitRoom(.shells)
        #expect(s.roomsWithNews == [.gems])
        s.visitRoom(.gems)
        #expect(!s.museumHasNews && s.roomsWithNews.isEmpty)
        _ = s.digUpTreasure()
        #expect(s.roomsWithNews == [.treasure], "only the room with the new piece")
        // It's remembered, and a save from before this was tracked doesn't mark everything new.
        let data = try JSONEncoder().encode(s.state)
        #expect(try JSONDecoder().decode(GameState.self, from: data) == s.state)
        var old = try #require(try JSONSerialization.jsonObject(with: data) as? [String: Any])
        old["museumSeenPieces"] = nil
        let loaded = try JSONDecoder().decode(GameState.self, from: JSONSerialization.data(withJSONObject: old))
        #expect(loaded.museumSeenPieces == Set(loaded.gems + loaded.treasures))
        // On tables of up to 5, none lost.
        let rooms = Exhibit.Wing.allCases.map { MuseumLayout.room($0, s.exhibits) }
        #expect(rooms.flatMap(\.tables).flatMap(\.slots).map(\.id) == s.exhibits.map(\.id))
        #expect(MuseumLayout.lobby(s.exhibits).doors.map(\.total) == [20, 20, 30, 25, 24])
        for layout in rooms {
        #expect(layout.tables.allSatisfy { (1...MuseumLayout.perTable).contains($0.slots.count) })
        for (i, a) in layout.tables.enumerated() {
            #expect(a.frame.minX >= 0 && a.frame.maxX <= layout.size.width)
            if let d = layout.display { #expect(!a.frame.intersects(d)) }
            for b in layout.tables.dropFirst(i + 1) { #expect(!a.frame.intersects(b.frame), "tables \(a.id) and \(b.id) overlap") }
        }
        }
    }

    @Test(arguments: [nil] + Exhibit.Wing.allCases.map(Optional.some))
    func thePandaCanWalkToEverythingAndOut(of room: Exhibit.Wing?) {
        let exhibits = makeStore().exhibits
        let layout = room.map { MuseumLayout.room($0, exhibits) } ?? .lobby(exhibits)
        #expect(layout.isFree(layout.entrance))
        // Flood-fill the floor from the door in small steps.
        let step: CGFloat = 6
        var seen: Set<[Int]> = [[0, 0]], queue = [[0, 0]], reached: Set<String> = [], doors: Set<Exhibit.Wing> = [], out = false
        while let c = queue.popLast() {
            let p = CGPoint(x: layout.entrance.x + CGFloat(c[0]) * step, y: layout.entrance.y + CGFloat(c[1]) * step)
            if let e = layout.exhibit(near: p) { reached.insert(e.id) }
            if let d = layout.door(entering: p) { doors.insert(d.wing) }
            if layout.atDoor(p) { out = true }
            for d in [[1, 0], [-1, 0], [0, 1], [0, -1]] {
                let n = [c[0] + d[0], c[1] + d[1]]
                let q = CGPoint(x: layout.entrance.x + CGFloat(n[0]) * step, y: layout.entrance.y + CGFloat(n[1]) * step)
                if !seen.contains(n), layout.isFree(q) { seen.insert(n); queue.append(n) }
            }
        }
        #expect(reached.count == exhibits.filter { $0.wing == room }.count, "some slots can't be reached")
        #expect(doors.count == (room == nil ? Exhibit.Wing.allCases.count : 0))
        #expect(out, "can't get back to the door")
        // Tables and displays block the way.
        for f in layout.tables.map(\.frame) + (layout.display.map { [$0] } ?? []) {
            #expect(!layout.isFree(CGPoint(x: f.midX, y: f.maxY - 10)))
        }
    }

    @Test func roomsOpenOffTheLobby() {
        let walk = MuseumWalk(exhibits: makeStore().exhibits)
        #expect(walk.layout.room == nil)
        for wing in Exhibit.Wing.allCases {
            walk.place(in: wing)
            #expect(walk.layout.room == wing && walk.feet == walk.layout.entrance)
            // Back out in front of the same door, not already going in again.
            walk.place(in: nil)
            #expect(walk.nearDoor == wing)
            #expect(walk.layout.isFree(walk.feet) && walk.layout.door(entering: walk.feet) == nil)
        }
    }

    @Test func aTapOnThePadIsOneStepAndHoldingKeepsWalking() {
        let walk = MuseumWalk(exhibits: makeStore().exhibits)
        walk.place(in: .gems)
        func frames(_ n: Int) { for _ in 0..<n { walk.advance(1.0 / 60) } }
        let start = walk.feet
        // Let go before even one frame: still a whole step, then it stops.
        walk.steer(CGVector(dx: 0, dy: -1)); walk.steer(.zero)
        frames(60)
        let one = start.y - walk.feet.y
        #expect(one > 30 && one < 48, "\(one)")
        #expect(!walk.walking)
        // Held: keeps going, and stops at once when let go.
        walk.steer(CGVector(dx: 0, dy: -1)); frames(60)
        #expect(start.y - walk.feet.y > one + 100)
        walk.steer(.zero)
        #expect(!walk.walking)
    }

    @Test func padSnapsToEightDirections() {
        #expect(WalkPad.direction(CGVector(dx: 30, dy: 20)) == CGVector(dx: 1, dy: 0), "anywhere on the arrow is straight")
        #expect(WalkPad.direction(CGVector(dx: 3, dy: 2)) == .zero)
        #expect(WalkPad.direction(CGVector(dx: 50, dy: 4)) == CGVector(dx: 1, dy: 0))
        #expect(WalkPad.direction(CGVector(dx: -3, dy: -50)) == CGVector(dx: 0, dy: -1))
        let d = WalkPad.direction(CGVector(dx: 40, dy: 45))
        #expect(d.dx > 0.6 && d.dy > 0.6)
    }
}

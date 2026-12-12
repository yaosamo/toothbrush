import XCTest

/// Drawer drag-and-drop and scrolling with few and many items, including the second row.
final class DrawerStressUITests: XCTestCase {
    private func meals(_ app: XCUIApplication) -> Int {
        Int(app.descendants(matching: .any)["meals"].label.split(separator: " ").first ?? "") ?? -1
    }

    private func launch(_ extra: [String]) -> XCUIApplication {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = ["-uiTesting"] + extra
        app.launch()
        return app
    }

    private func el(_ app: XCUIApplication, _ id: String) -> XCUIElement { app.descendants(matching: .any)[id] }
    private func tiles(_ app: XCUIApplication) -> XCUIElementQuery {
        app.descendants(matching: .any).matching(NSPredicate(format: "identifier BEGINSWITH 'tile.'"))
    }

    private func drag(_ e: XCUIElement, to t: XCUICoordinate) {
        e.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5))
            .press(forDuration: 0.05, thenDragTo: t, withVelocity: .slow, thenHoldForDuration: 0.1)
    }

    private func petCenter(_ app: XCUIApplication) -> XCUICoordinate {
        el(app, "pet").coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5))
    }

    private func waitFor(_ cond: @escaping () -> Bool, _ msg: String, timeout: TimeInterval = 3) {
        let end = Date().addingTimeInterval(timeout)
        while Date() < end { if cond() { return }; RunLoop.current.run(until: Date().addingTimeInterval(0.1)) }
        XCTFail(msg)
    }

    /// Tiles fully on screen (offscreen ones in the lazy grid have no valid hit point).
    private func visible(_ app: XCUIApplication) -> [XCUIElement] {
        let screen = app.frame
        return tiles(app).allElementsBoundByIndex.filter { !$0.frame.isEmpty && screen.contains($0.frame) }
    }

    /// The tile in the bottom row nearest the left edge.
    private func secondRowTile(_ app: XCUIApplication) -> XCUIElement? {
        let all = visible(app)
        guard let topY = all.map(\.frame.minY).min() else { return nil }
        return all.filter { $0.frame.minY > topY + 20 }.min { $0.frame.minX < $1.frame.minX }
    }

    func testFeedFromSecondRowManyItems() {
        let app = launch(["-allItems"])
        el(app, "open.feed").tap()
        guard let tile = secondRowTile(app) else { return XCTFail("no second row") }
        let before = meals(app)
        drag(tile, to: petCenter(app))
        waitFor({ self.meals(app) == before + 1 }, "second-row drag didn't feed")
    }

}

final class PoopUITests: XCTestCase {
    func testDragPoopOntoPet() {
        let app = XCUIApplication()
        app.launchArguments = ["-uiTesting"]
        app.launch()
        // Make a poop with the debug menu.
        app.buttons["ladybug"].tap()
        app.buttons["Feed (poop now)"].tap()
        let poop = app.descendants(matching: .any).matching(identifier: "poop").firstMatch
        XCTAssertTrue(poop.waitForExistence(timeout: 4), "no poop appeared")
        let pet = app.descendants(matching: .any)["pet"]
        poop.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5))
            .press(forDuration: 0.05, thenDragTo: pet.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)),
                   withVelocity: .slow, thenHoldForDuration: 0.1)
        // Either it ate it (one more meal) or refused out loud.
        let speech = app.descendants(matching: .any)["speech"]
        let mealsEl = app.descendants(matching: .any)["meals"]
        let refused = ["Буэээ", "никогда", "какашка", "Противно", "Нет, нет"]
        let reacted = { mealsEl.label.hasPrefix("1 ") || refused.contains(where: { speech.label.contains($0) }) }
        let end = Date().addingTimeInterval(3)
        while Date() < end, !reacted() { RunLoop.current.run(until: Date().addingTimeInterval(0.2)) }
        XCTAssertTrue(reacted(), "pet didn't react: \(speech.label) / \(mealsEl.label)")
    }
}

final class LockedItemsUITests: XCTestCase {
    func testLockedItemsShowAsSilhouettesAndCantBeUsed() throws {
        let app = XCUIApplication()
        app.launchArguments = ["-uiTesting", "-freshGame"]
        app.launch()
        let any = app.descendants(matching: .any)
        any["open.dress"].tap()
        RunLoop.current.run(until: Date().addingTimeInterval(0.8))
        // Nothing unlocked yet: every hat is there, as "???".
        let hats = any.matching(NSPredicate(format: "identifier BEGINSWITH 'tile.head_'"))
        XCTAssertTrue(hats.firstMatch.waitForExistence(timeout: 3))
        let hat = hats.firstMatch
        XCTAssertTrue(hat.label.contains("???"), hat.label)
        // Dragging a locked hat does nothing.
        hat.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5))
            .press(forDuration: 0.05, thenDragTo: any["pet"].coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)),
                   withVelocity: .slow, thenHoldForDuration: 0.1)
        RunLoop.current.run(until: Date().addingTimeInterval(0.6))
        XCTAssertFalse(any["worn.headgear"].exists, "a locked hat was worn")
        // Tapping explains how to get it.
        hat.tap()
        XCTAssertTrue(any["speech"].label.contains("зуб"), any["speech"].label)  // "brush your teeth to unlock"

        if let dir = ProcessInfo.processInfo.environment["SHOT_DIR"] {
            func shot(_ n: String) throws {
                RunLoop.current.run(until: Date().addingTimeInterval(0.8))
                try app.screenshot().pngRepresentation.write(to: URL(fileURLWithPath: dir).appendingPathComponent(n + ".png"))
            }
            try shot("locked-dress")
            any["drawer.close"].tap(); any["open.feed"].tap(); try shot("locked-feed")
            any["drawer.close"].tap(); any["open.tricks"].tap(); try shot("locked-tricks")
            any["drawer.close"].tap(); any["open.places"].tap(); try shot("locked-places")
        }
    }
}

final class PurrAndRocketUITests: XCTestCase {
    private func shot(_ app: XCUIApplication, _ name: String) {
        guard let dir = ProcessInfo.processInfo.environment["SHOT_DIR"] else { return }
        try? app.screenshot().pngRepresentation.write(to: URL(fileURLWithPath: dir).appendingPathComponent(name + ".png"))
    }

    func testHoldingThePetMakesItPurr() {
        let app = XCUIApplication()
        app.launchArguments = ["-uiTesting"]
        app.launch()
        let pet = app.descendants(matching: .any)["pet"]
        XCTAssertTrue(pet.waitForExistence(timeout: 5))
        // Hold on the panda's face (not on a worn item).
        let face = pet.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.45))
        face.press(forDuration: 1.6)
        let speech = app.descendants(matching: .any)["speech"]
        XCTAssertTrue(speech.label.contains("мур") || speech.label.contains("Хи"), speech.label)  // purring or tickled
    }

    func testRocketGoesToSpaceAndStaysUntilSentBack() {
        let app = XCUIApplication()
        app.launchArguments = ["-uiTesting"]
        app.launch()
        let any = app.descendants(matching: .any)
        let pet = any["pet"]
        XCTAssertTrue(pet.waitForExistence(timeout: 5))
        let restY = pet.frame.midY
        // A pile to float in space (Debug builds: 🐞 menu).
        let bug = app.buttons["ladybug"]
        if bug.waitForExistence(timeout: 3) {
            bug.tap()
            app.buttons["Feed (poop now)"].tap()
            RunLoop.current.run(until: Date().addingTimeInterval(3))
        }
        any["open.tricks"].tap()
        RunLoop.current.run(until: Date().addingTimeInterval(0.8))
        let rocket = any["tile.act_rocket"]
        XCTAssertTrue(rocket.waitForExistence(timeout: 3))
        rocket.tap()
        RunLoop.current.run(until: Date().addingTimeInterval(1.0))
        shot(app, "rocket-launch")
        any["drawer.close"].tap()
        RunLoop.current.run(until: Date().addingTimeInterval(4))
        shot(app, "rocket-in-space")
        // It stays up there: no landing by itself, and the way back is offered.
        let back = any["space.return"]
        XCTAssertTrue(back.waitForExistence(timeout: 3), "no BACK TO EARTH button")
        RunLoop.current.run(until: Date().addingTimeInterval(3))
        XCTAssertTrue(back.exists, "pet came back by itself")
        back.tap()
        RunLoop.current.run(until: Date().addingTimeInterval(3.5))
        shot(app, "rocket-landed")
        XCTAssertFalse(any["space.return"].exists)
        XCTAssertEqual(pet.frame.midY, restY, accuracy: 30, "pet didn't land back")
    }
}

final class MoonUITests: XCTestCase {
    func testMoonTripFindsARockForTheMuseum() {
        let app = XCUIApplication()
        app.launchArguments = ["-uiTesting"]
        app.launch()
        let any = app.descendants(matching: .any)
        func shot(_ name: String) {
            if let dir = ProcessInfo.processInfo.environment["SHOT_DIR"] {
                try? app.screenshot().pngRepresentation.write(to: URL(fileURLWithPath: dir).appendingPathComponent("\(name).png"))
            }
        }
        XCTAssertTrue(any["pet"].waitForExistence(timeout: 5))
        any["open.tricks"].tap()
        let rocket = any["tile.act_rocket"]
        XCTAssertTrue(rocket.waitForExistence(timeout: 3))
        rocket.tap()
        RunLoop.current.run(until: Date().addingTimeInterval(1))
        any["drawer.close"].tap()
        RunLoop.current.run(until: Date().addingTimeInterval(3.5))
        let moon = any["moon"]
        XCTAssertTrue(moon.waitForExistence(timeout: 3), "no moon in space")
        moon.tap()
        XCTAssertTrue(any["moon.surface"].waitForExistence(timeout: 4), "didn't get to the Moon")
        let gift = any["gift.moon"]
        XCTAssertTrue(gift.waitForExistence(timeout: 6), "no moon gift")
        RunLoop.current.run(until: Date().addingTimeInterval(1.2))
        shot("moon-surface")
        gift.tap()
        let place = any["moon.place"]
        XCTAssertTrue(place.waitForExistence(timeout: 3), "no rock shown")
        RunLoop.current.run(until: Date().addingTimeInterval(0.8))
        shot("moon-rock")
        place.tap()
        RunLoop.current.run(until: Date().addingTimeInterval(1))
        let museum = any["museum.entrance"]
        XCTAssertTrue(museum.label.contains("1 of"), "rock isn't in the museum: \(museum.label)")
        XCTAssertEqual(museum.value as? String, "new")
        shot("moon-museum")
        // Home again: the museum stays.
        any["space.return"].tap()
        RunLoop.current.run(until: Date().addingTimeInterval(3.5))
        XCTAssertFalse(any["moon.surface"].exists)
        XCTAssertTrue(museum.label.contains("1 of"), "museum lost it at home")
        shot("moon-home")
    }
}

final class KungFuDummyUITests: XCTestCase {
    func testKungFuBringsOutTheDummy() {
        let app = XCUIApplication()
        app.launchArguments = ["-uiTesting"]
        app.launch()
        let any = app.descendants(matching: .any)
        XCTAssertTrue(any["pet"].waitForExistence(timeout: 5))
        XCTAssertFalse(any["dummy"].exists)
        any["open.tricks"].tap()
        for id in ["act_palm_strike", "act_high_kick", "act_flying_kick"] {
            XCTAssertTrue(any["tile.\(id)"].waitForExistence(timeout: 3))
            any["tile.\(id)"].tap()
            RunLoop.current.run(until: Date().addingTimeInterval(id == "act_flying_kick" ? 0.55 : 0.3))
            if let dir = ProcessInfo.processInfo.environment["SHOT_DIR"] {
                try? app.screenshot().pngRepresentation.write(to: URL(fileURLWithPath: dir).appendingPathComponent("dummy-\(id).png"))
            }
            XCTAssertTrue(any["dummy"].exists, "no training dummy for \(id)")
            RunLoop.current.run(until: Date().addingTimeInterval(1.3))
        }
    }
}

final class PianoUITests: XCTestCase {
    func testPianoGuidesThroughASong() {
        let app = XCUIApplication()
        app.launchArguments = ["-uiTesting"]
        app.launch()
        let any = app.descendants(matching: .any)
        XCTAssertTrue(any["pet"].waitForExistence(timeout: 5))
        any["open.tricks"].tap()
        any["tile.act_piano"].tap()
        let piano = any["piano"]
        XCTAssertTrue(piano.waitForExistence(timeout: 3))
        XCTAssertTrue(any["toy.piano"].exists)
        any["piano.song.joy_to_the_world"].tap()
        XCTAssertEqual(piano.value as? String, "joy_to_the_world:0")
        // A wrong key just plays; the right one moves the guide on.
        any["piano.key.C4"].tap()
        XCTAssertEqual(piano.value as? String, "joy_to_the_world:0")
        XCTAssertEqual(any["piano.key.C5"].value as? String, "next")
        func shot(_ n: String) {
            if let dir = ProcessInfo.processInfo.environment["SHOT_DIR"] {
                try? app.screenshot().pngRepresentation.write(to: URL(fileURLWithPath: dir).appendingPathComponent("piano-\(n).png"))
            }
        }
        shot("0")
        // The first note comes down and waits at its key for as long as it takes.
        RunLoop.current.run(until: Date().addingTimeInterval(3))
        XCTAssertEqual(piano.value as? String, "joy_to_the_world:0", "went on without being played")
        shot("waiting")
        for note in ["C5", "B4", "A4", "G4", "F4", "E4", "D4", "C4"] { any["piano.key.\(note)"].tap() }
        XCTAssertEqual(piano.value as? String, "joy_to_the_world:8")
        shot("8")
        any["piano.song.jingle_bells"].tap()
        RunLoop.current.run(until: Date().addingTimeInterval(1.5))
        shot("jingle")
        any["piano.song.deck_the_halls"].tap()
        RunLoop.current.run(until: Date().addingTimeInterval(1.5))
        shot("deck")
        any["piano.song.free"].tap()
        any["piano.key.B5"].tap()
        XCTAssertEqual(piano.value as? String, "free:0")
        shot("free")
        any["piano.close"].tap()
        XCTAssertTrue(any["open.tricks"].waitForExistence(timeout: 3))
        XCTAssertFalse(piano.exists)
    }
}

final class TreasureUITests: XCTestCase {
    func testDetectorDigsUpTreasureForTheMuseum() {
        let app = XCUIApplication()
        app.launchArguments = ["-uiTesting"]
        app.launch()
        let any = app.descendants(matching: .any)
        func shot(_ n: String) {
            if let dir = ProcessInfo.processInfo.environment["SHOT_DIR"] {
                try? app.screenshot().pngRepresentation.write(to: URL(fileURLWithPath: dir).appendingPathComponent("treasure-\(n).png"))
            }
        }
        XCTAssertTrue(any["pet"].waitForExistence(timeout: 5))
        any["open.tricks"].tap()
        any["tile.act_detector"].tap()
        XCTAssertTrue(any["detector.off"].waitForExistence(timeout: 3))
        let spot = any["detector.spot"]
        XCTAssertTrue(spot.waitForExistence(timeout: 3), "nothing buried")
        // Sweep in from far away, holding near it, then onto it.
        let s = spot.frame, w = app.frame.width
        let origin = app.coordinate(withNormalizedOffset: .zero)
        let far = origin.withOffset(CGVector(dx: s.midX < w / 2 ? w - 30 : 30, dy: s.midY))
        let near = origin.withOffset(CGVector(dx: s.midX + (s.midX < w / 2 ? 70 : -70), dy: s.midY))
        far.press(forDuration: 0.6, thenDragTo: near, withVelocity: 120, thenHoldForDuration: 0.6)
        shot("0-near")
        near.press(forDuration: 0.3, thenDragTo: origin.withOffset(CGVector(dx: s.midX, dy: s.midY)), withVelocity: 120, thenHoldForDuration: 0.2)
        XCTAssertTrue(any["moon.place"].waitForExistence(timeout: 4), "no treasure dug up")
        shot("1-found")
        any["moon.place"].tap()
        XCTAssertTrue(any["museum.entrance"].label.contains("1 of"), any["museum.entrance"].label)
        shot("2-museum")
        XCTAssertFalse(any["detector.off"].exists, "detector stays on after digging")
    }
}

final class HiddenGemUITests: XCTestCase {
    func testLaserHoleHidesAGemToPickUp() {
        let app = XCUIApplication()
        app.launchArguments = ["-uiTesting", "-fast", "-laserSeconds", "120"]
        app.launch()
        let any = app.descendants(matching: .any)
        XCTAssertTrue(any["pet"].waitForExistence(timeout: 5))
        any["open.tricks"].tap()
        any["tile.act_laser"].tap()
        if any["drawer.close"].exists { any["drawer.close"].tap() }
        XCTAssertTrue(any["laser.off"].waitForExistence(timeout: 3))
        // A few zaps at the wall: the third finds a gem behind it.
        for dx in [0.12, 0.2, 0.28] {
            app.coordinate(withNormalizedOffset: CGVector(dx: dx, dy: 0.3)).tap()
            RunLoop.current.run(until: Date().addingTimeInterval(0.35))
        }
        let gem = any["gem.loose"]
        XCTAssertTrue(gem.waitForExistence(timeout: 3), "no gem in the hole")
        if let dir = ProcessInfo.processInfo.environment["SHOT_DIR"] {
            try? app.screenshot().pngRepresentation.write(to: URL(fileURLWithPath: dir).appendingPathComponent("gem-hole.png"))
        }
        let id = gem.value as? String ?? ""
        gem.tap()
        XCTAssertTrue(any["moon.place"].waitForExistence(timeout: 3), "no gem reveal")
        any["moon.place"].tap()
        XCTAssertFalse(id.isEmpty)
        XCTAssertTrue(any["museum.entrance"].label.contains("1 of"), "gem not in the museum")
        // One a day from the laser: more zaps don't bring another.
        for dx in [0.15, 0.25, 0.35, 0.45] {
            app.coordinate(withNormalizedOffset: CGVector(dx: dx, dy: 0.32)).tap()
            RunLoop.current.run(until: Date().addingTimeInterval(0.3))
        }
        XCTAssertFalse(any["gem.loose"].exists)
    }
}

final class ShipsUITests: XCTestCase {
    func testLaserBringsShipsToBlast() {
        let app = XCUIApplication()
        app.launchArguments = ["-uiTesting", "-laserSeconds", "120"]
        app.launch()
        let any = app.descendants(matching: .any)
        func shot(_ name: String) {
            if let dir = ProcessInfo.processInfo.environment["SHOT_DIR"] {
                try? app.screenshot().pngRepresentation.write(to: URL(fileURLWithPath: dir).appendingPathComponent("\(name).png"))
            }
        }
        XCTAssertTrue(any["pet"].waitForExistence(timeout: 5))
        let wave = any["ships"]
        func alive() -> Int { Int(wave.value as? String ?? "") ?? 0 }
        any["open.tricks"].tap()
        XCTAssertTrue(any["tile.act_laser"].waitForExistence(timeout: 3))
        RunLoop.current.run(until: Date().addingTimeInterval(3))
        XCTAssertFalse(wave.exists, "ships before the laser is on")
        any["tile.act_laser"].tap()
        RunLoop.current.run(until: Date().addingTimeInterval(0.6))
        any["drawer.close"].tap()
        XCTAssertTrue(wave.waitForExistence(timeout: 4), "laser on, but no ships came")
        RunLoop.current.run(until: Date().addingTimeInterval(4))  // let them settle into formation
        shot("ships-formation")
        let before = alive()
        XCTAssertGreaterThan(before, 0)
        // Zap straight across the formation's top row (it sways, so sweep a few spots).
        for x in stride(from: 0.15, through: 0.85, by: 0.1) {
            app.coordinate(withNormalizedOffset: CGVector(dx: x, dy: 0.205)).tap()
        }
        RunLoop.current.run(until: Date().addingTimeInterval(0.15))
        shot("ships-boom")
        XCTAssertLessThan(alive(), before, "the laser didn't blow up a ship")
        // Each zap adds a hole; none are removed.
        let target = any["laser.target"]
        let holes = Int(target.value as? String ?? "") ?? 0
        XCTAssertGreaterThan(holes, 0)
        app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.12)).tap()
        RunLoop.current.run(until: Date().addingTimeInterval(0.3))
        XCTAssertEqual(target.value as? String, "\(holes + 1)", "holes were removed")
        // Laser off: the ships go.
        any["laser.off"].tap()
        RunLoop.current.run(until: Date().addingTimeInterval(0.8))
        XCTAssertFalse(wave.exists, "ships still there with the laser off")
    }
}

final class SpaceVisitUITests: XCTestCase {
    func testAlienBringsCandyInSpace() {
        let app = XCUIApplication()
        app.launchArguments = ["-uiTesting", "-fast"]
        app.launch()
        let any = app.descendants(matching: .any)
        XCTAssertTrue(any["pet"].waitForExistence(timeout: 5))
        any["open.tricks"].tap()
        let rocket = any["tile.act_rocket"]
        XCTAssertTrue(rocket.waitForExistence(timeout: 3))
        rocket.tap()
        RunLoop.current.run(until: Date().addingTimeInterval(1))
        any["drawer.close"].tap()
        XCTAssertTrue(any["alien"].waitForExistence(timeout: 30), "no alien came")
        RunLoop.current.run(until: Date().addingTimeInterval(2.4))
        if let dir = ProcessInfo.processInfo.environment["SHOT_DIR"] {
            try? app.screenshot().pngRepresentation.write(to: URL(fileURLWithPath: dir).appendingPathComponent("space-alien.png"))
        }
        let speech = any["speech"]
        let got = NSPredicate(format: "label CONTAINS 'FROM AN ALIEN'")
        expectation(for: got, evaluatedWith: speech)
        waitForExpectations(timeout: 4)
    }
}

final class ProfilesUITests: XCTestCase {
    func testAddAPlayerAndSwitchBack() {
        let app = XCUIApplication()
        app.launchArguments = ["-uiTesting"]
        app.launch()
        let any = app.descendants(matching: .any)
        any["profile.chip"].tap()
        XCTAssertTrue(any["profile.add"].waitForExistence(timeout: 3))
        if let dir = ProcessInfo.processInfo.environment["SHOT_DIR"] {
            try? app.screenshot().pngRepresentation.write(to: URL(fileURLWithPath: dir).appendingPathComponent("profiles.png"))
        }
        any["profile.add"].tap()
        let field = app.textFields.firstMatch
        XCTAssertTrue(field.waitForExistence(timeout: 3))
        field.typeText("Mia")
        app.buttons["OK"].tap()
        XCTAssertTrue(any["profile.chip"].waitForExistence(timeout: 3))
        XCTAssertTrue(any["profile.chip"].label.contains("Mia"), any["profile.chip"].label)
        // Switch back to Player 1.
        any["profile.chip"].tap()
        any["profile.card.Player 1"].tap()
        XCTAssertTrue(any["profile.chip"].label.contains("Player 1"))
    }

    func testRainbowCountdownAndBox() {
        let app = XCUIApplication()
        app.launchArguments = ["-uiTesting"]
        app.launch()
        let any = app.descendants(matching: .any)
        XCTAssertTrue(any["rainbow.countdown"].waitForExistence(timeout: 3))
        XCTAssertTrue(any["rainbow.countdown"].label.contains("5"), any["rainbow.countdown"].label)
        app.buttons["ladybug"].tap()
        app.buttons["Add rainbow box"].tap()
        let box = any["gift.rainbow"]
        XCTAssertTrue(box.waitForExistence(timeout: 3))
        if let dir = ProcessInfo.processInfo.environment["SHOT_DIR"] {
            RunLoop.current.run(until: Date().addingTimeInterval(1))
            try? app.screenshot().pngRepresentation.write(to: URL(fileURLWithPath: dir).appendingPathComponent("rainbow-home.png"))
            box.tap()
            RunLoop.current.run(until: Date().addingTimeInterval(1.2))
            try? app.screenshot().pngRepresentation.write(to: URL(fileURLWithPath: dir).appendingPathComponent("rainbow-open.png"))
        }
    }
}

final class StreakCalendarUITests: XCTestCase {
    func testStreakShowsTodayAndOpensTheCalendar() {
        let app = XCUIApplication()
        app.launchArguments = ["-uiTesting"]
        app.launch()
        let any = app.descendants(matching: .any)
        XCTAssertFalse(any["brush.pill"].exists, "the brush sensor pill should be gone from the top bar")
        app.buttons["ladybug"].tap()
        app.buttons["Finish brushing now"].tap()
        let streak = any["streak"]
        XCTAssertTrue(streak.waitForExistence(timeout: 3))
        XCTAssertTrue(streak.label.contains("Streak 1"), streak.label)
        let morning = Calendar.current.component(.hour, from: Date()) < 14
        XCTAssertTrue(streak.label.contains(morning ? "morning done" : "night done"), streak.label)
        streak.tap()
        XCTAssertTrue(any["calendar"].waitForExistence(timeout: 3))
        if let dir = ProcessInfo.processInfo.environment["SHOT_DIR"] {
            RunLoop.current.run(until: Date().addingTimeInterval(0.6))
            try? app.screenshot().pngRepresentation.write(to: URL(fileURLWithPath: dir).appendingPathComponent("calendar.png"))
        }
    }
}

final class TummyUITests: XCTestCase {
    func testFeedingFillsTheTummyMakesItFatThenItPoops() {
        let app = XCUIApplication()
        app.launchArguments = ["-uiTesting"]
        app.launch()
        let any = app.descendants(matching: .any)
        let tummy = any["tummy"]
        XCTAssertTrue(tummy.waitForExistence(timeout: 5))
        XCTAssertTrue(tummy.label.contains("0%"), tummy.label)
        func shot(_ n: String) {
            guard let dir = ProcessInfo.processInfo.environment["SHOT_DIR"] else { return }
            try? app.screenshot().pngRepresentation.write(to: URL(fileURLWithPath: dir).appendingPathComponent(n + ".png"))
        }
        shot("tummy-0")
        any["open.feed"].tap()
        RunLoop.current.run(until: Date().addingTimeInterval(0.8))
        let pet = any["pet"].coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5))
        let tiles = any.matching(NSPredicate(format: "identifier BEGINSWITH 'tile.'"))
        for i in 1...4 {
            tiles.firstMatch.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5))
                .press(forDuration: 0.05, thenDragTo: pet, withVelocity: .slow, thenHoldForDuration: 0.1)
            RunLoop.current.run(until: Date().addingTimeInterval(i == 4 ? 0.3 : 0.6))
            if i == 2 { XCTAssertTrue(tummy.label.contains("50%"), tummy.label); shot("tummy-50") }
            if i == 3 { shot("tummy-75") }
            if i == 4 { shot("tummy-100") }
        }
        XCTAssertTrue(tummy.label.contains("100%"), tummy.label)
        any["drawer.close"].tap()
        RunLoop.current.run(until: Date().addingTimeInterval(0.7))
        // About to poop: then it's empty again.
        XCTAssertTrue(any["poop"].waitForExistence(timeout: 5), "a full tummy should poop")
        RunLoop.current.run(until: Date().addingTimeInterval(1.2))
        // Pooped: back to normal size, but it's had its fill until the next mealtime.
        XCTAssertTrue(tummy.label.contains("100%") && tummy.label.contains("satisfied"), tummy.label)
        shot("tummy-pooped")
    }
}

final class MuseumUITests: XCTestCase {
    private func shot(_ app: XCUIApplication, _ n: String) {
        if let dir = ProcessInfo.processInfo.environment["SHOT_DIR"] {
            try? app.screenshot().pngRepresentation.write(to: URL(fileURLWithPath: dir).appendingPathComponent("\(n).png"))
        }
    }

    func testPandaWalksTheMuseumAndLeavesByTheDoor() {
        let app = XCUIApplication()
        app.launchArguments = ["-uiTesting", "-museum"]
        app.launch()
        let any = app.descendants(matching: .any)
        XCTAssertTrue(any["museum.entrance"].waitForExistence(timeout: 5))
        RunLoop.current.run(until: Date().addingTimeInterval(2.5))
        shot(app, "museum-entrance")
        any["museum.entrance"].tap()
        let pad = any["museum.pad"], panda = any["museum.panda"]
        XCTAssertTrue(pad.waitForExistence(timeout: 4), "didn't get in")
        RunLoop.current.run(until: Date().addingTimeInterval(0.6))
        shot(app, "museum-inside")
        func at() -> CGPoint {
            let p = (panda.value as? String ?? "0,0").split(separator: ",").compactMap { Double($0) }
            return CGPoint(x: p[0], y: p[1])
        }
        func go(_ dx: Double, _ dy: Double, _ t: Double) {
            pad.coordinate(withNormalizedOffset: CGVector(dx: 0.5 + dx * 0.35, dy: 0.5 + dy * 0.35)).press(forDuration: t)
        }
        // A quick tap on an arrow is a whole step.
        let door = at()
        pad.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.15)).tap()
        RunLoop.current.run(until: Date().addingTimeInterval(0.4))
        XCTAssertLessThan(at().y, door.y - 20, "a tap didn't take a step")
        // Every door leads to its own room.
        let room = any["museum.room"]
        for (wing, name) in [("moon", "MOON ROOM"), ("treasure", "TREASURE VAULT"), ("gems", "CRYSTAL CAVE"), ("fossils", "DINO DIG"), ("shells", "UNDER THE SEA")] {
            XCTAssertEqual(any["museum.door.\(wing)"].value as? String, "new")
            any["museum.door.\(wing)"].tap()
            RunLoop.current.run(until: Date().addingTimeInterval(0.8))
            XCTAssertEqual(room.label, name)
            shot(app, "room-\(wing)")
            if wing != "shells" {
                go(0, -1, 0.5)
                RunLoop.current.run(until: Date().addingTimeInterval(0.2))
                shot(app, "room-\(wing)-in")
                let tour = ProcessInfo.processInfo.environment["SHOT_DIR"] != nil
                if tour {
                    go(0, -1, 4)
                    shot(app, "room-\(wing)-far")
                }
                go(0, 1, tour ? 5 : 2)
                RunLoop.current.run(until: Date().addingTimeInterval(0.8))
                XCTAssertNotEqual(any["museum.door.\(wing)"].value as? String, "new", "still new after a visit")
                if wing == "treasure" { shot(app, "lobby-news") }
                XCTAssertEqual(room.label, "MUSEUM", "holding down left the museum, or didn't leave the room")
            }
        }
        // Now in the seashell room.
        let start = at()
        go(0, -1, 0.3)
        XCTAssertLessThan(at().y, start.y - 30, "didn't walk up")
        XCTAssertEqual(at().x, start.x, accuracy: 2)
        // Left, to the front of the first gem table, until something is under its nose.
        go(-1, 0, 0.6)
        go(0, -1, 1)
        let look = any["museum.look"]
        for _ in 0..<6 where !look.isEnabled { go(-1, 0, 0.15) }
        XCTAssertTrue(look.isEnabled, "nothing to look at \(at())")
        shot(app, "museum-table")
        look.tap()
        XCTAssertTrue(any["rock.closeup"].waitForExistence(timeout: 2), "no close-up")
        RunLoop.current.run(until: Date().addingTimeInterval(0.5))
        shot(app, "museum-closeup")
        any["rock.close"].tap()
        RunLoop.current.run(until: Date().addingTimeInterval(0.6))
        // Up to the far wall, back out to the lobby, and walk in through the same door.
        for _ in 0..<12 where at().x < start.x - 3 { go(1, 0, 0.1) }
        go(0, -1, 4)
        RunLoop.current.run(until: Date().addingTimeInterval(0.3))
        shot(app, "museum-far-end")
        for _ in 0..<8 where room.label != "MUSEUM" { go(0, 1, 1.5); RunLoop.current.run(until: Date().addingTimeInterval(0.6)) }
        XCTAssertEqual(room.label, "MUSEUM")
        shot(app, "museum-lobby")
        go(0, -1, 0.6)
        RunLoop.current.run(until: Date().addingTimeInterval(0.6))
        XCTAssertEqual(room.label, "UNDER THE SEA", "didn't walk in")
        go(0, 1, 2)
        RunLoop.current.run(until: Date().addingTimeInterval(0.6))
        // To the middle of the lobby and out of the front door.
        go(0, 1, 0.3)
        for _ in 0..<20 where at().x > 206 { go(-1, 0, 0.1) }
        for _ in 0..<8 where pad.exists { go(0, 1, 2) }
        XCTAssertTrue(pad.waitForNonExistence(timeout: 3), "didn't leave by the door \(at())")
        RunLoop.current.run(until: Date().addingTimeInterval(1.5))
        XCTAssertNotEqual(any["museum.entrance"].value as? String, "new", "seen it all now")
        shot(app, "museum-left")
        // The pet is itself again: drawers and tricks work.
        any["open.tricks"].tap()
        XCTAssertTrue(any["tile.act_jump"].waitForExistence(timeout: 3))
    }

    func testEmptyMuseumHintsWhereToLook() {
        let app = XCUIApplication()
        app.launchArguments = ["-uiTesting", "-freshGame"]
        app.launch()
        let any = app.descendants(matching: .any)
        XCTAssertTrue(any["museum.entrance"].waitForExistence(timeout: 5))
        any["museum.entrance"].tap()
        XCTAssertTrue(any["museum.pad"].waitForExistence(timeout: 4))
        RunLoop.current.run(until: Date().addingTimeInterval(0.5))
        shot(app, "museum-empty")
        any["museum.close"].tap()
        XCTAssertTrue(any["museum.pad"].waitForNonExistence(timeout: 3))
    }
}

final class LaserChargeUITests: XCTestCase {
    func testLaserRunsOutAndLocks() {
        let app = XCUIApplication()
        app.launchArguments = ["-uiTesting", "-laserSeconds", "4"]
        app.launch()
        let any = app.descendants(matching: .any)
        XCTAssertTrue(any["pet"].waitForExistence(timeout: 5))
        any["open.tricks"].tap()
        let laser = any["tile.act_laser"]
        XCTAssertTrue(laser.waitForExistence(timeout: 3))
        laser.tap()
        RunLoop.current.run(until: Date().addingTimeInterval(5))
        any["drawer.close"].tap()
        let off = any["laser.off"]
        XCTAssertTrue(off.waitForExistence(timeout: 2), "it ran down behind the drawer")
        if let dir = ProcessInfo.processInfo.environment["SHOT_DIR"] {
            try? app.screenshot().pngRepresentation.write(to: URL(fileURLWithPath: dir).appendingPathComponent("laser-on.png"))
        }
        XCTAssertTrue(off.waitForNonExistence(timeout: 8), "the laser never ran out")
        any["open.tricks"].tap()
        XCTAssertTrue(laser.waitForExistence(timeout: 3))
        RunLoop.current.run(until: Date().addingTimeInterval(0.6))
        laser.tap()
        RunLoop.current.run(until: Date().addingTimeInterval(0.5))
        if let dir = ProcessInfo.processInfo.environment["SHOT_DIR"] {
            try? app.screenshot().pngRepresentation.write(to: URL(fileURLWithPath: dir).appendingPathComponent("laser-empty.png"))
        }
        XCTAssertTrue(any["speech"].label.contains("empty"), any["speech"].label)
        any["drawer.close"].tap()
        RunLoop.current.run(until: Date().addingTimeInterval(0.6))
        XCTAssertFalse(off.exists, "an empty laser came on")
    }
}

final class TractorBoomUITests: XCTestCase {
    func testBrokenTractorBlowsUpAndANewOneComes() {
        let app = XCUIApplication()
        app.launchArguments = ["-uiTesting", "-fast", "-tractorBooms"]
        app.launch()
        let any = app.descendants(matching: .any)
        let tractor = any["tractor"]
        XCTAssertTrue(tractor.waitForExistence(timeout: 12), "no tractor came")
        let boom = NSPredicate(format: "value == 'boom'")
        XCTAssertEqual(XCTWaiter.wait(for: [XCTNSPredicateExpectation(predicate: boom, object: tractor)], timeout: 9), .completed, "it didn't blow up")
        XCTAssertTrue(tractor.waitForNonExistence(timeout: 8), "the wreck stays")
        XCTAssertTrue(tractor.waitForExistence(timeout: 25), "no new tractor")
        XCTAssertNotEqual(tractor.value as? String, "boom")
    }
}

final class RainbowTummyUITests: XCTestCase {
    func testFeedingARainbowTummyMakesAGiantSeenFromSpace() {
        let app = XCUIApplication()
        app.launchArguments = ["-uiTesting", "-rainbowTummy"]
        app.launch()
        let any = app.descendants(matching: .any)
        func shot(_ n: String) {
            guard let dir = ProcessInfo.processInfo.environment["SHOT_DIR"] else { return }
            try? app.screenshot().pngRepresentation.write(to: URL(fileURLWithPath: dir).appendingPathComponent("rainbow-\(n).png"))
        }
        let tummy = any["tummy"]
        XCTAssertTrue(tummy.waitForExistence(timeout: 5))
        let rainbow = NSPredicate(format: "label BEGINSWITH 'Rainbow'")
        XCTAssertEqual(XCTWaiter.wait(for: [XCTNSPredicateExpectation(predicate: rainbow, object: tummy)], timeout: 5), .completed)
        shot("start")
        any["open.feed"].tap()
        RunLoop.current.run(until: Date().addingTimeInterval(0.8))
        // A point on its tummy, which stays put as it grows.
        let pet = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.49))
        let tiles = any.matching(NSPredicate(format: "identifier BEGINSWITH 'tile.'"))
        for i in 1...10 {
            tiles.firstMatch.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5))
                .press(forDuration: 0.05, thenDragTo: pet, withVelocity: .slow, thenHoldForDuration: 0.1)
            RunLoop.current.run(until: Date().addingTimeInterval(0.7))
            if i == 6 || i == 9 { shot("\(i)") }
        }
        let shrink = any["giant.shrink"]
        XCTAssertTrue(any["giant"].waitForExistence(timeout: 5), "no giant: \(tummy.label)")
        shot("zoom")
        XCTAssertTrue(shrink.waitForExistence(timeout: 8))
        RunLoop.current.run(until: Date().addingTimeInterval(4))
        shot("giant")
        any["giant"].tap()
        shrink.tap()
        XCTAssertTrue(any["giant"].waitForNonExistence(timeout: 5))
        XCTAssertTrue(tummy.label.hasPrefix("Tummy"), "still rainbow")
        RunLoop.current.run(until: Date().addingTimeInterval(0.6))
        shot("after")
        XCTAssertTrue(any["open.tricks"].waitForExistence(timeout: 3))
    }
}

final class ArtUITests: XCTestCase {
    func testDrawingColoringAndKeepingACube() {
        let app = XCUIApplication()
        app.launchArguments = ["-uiTesting"]
        app.launch()
        let any = app.descendants(matching: .any)
        func shot(_ n: String) {
            guard let dir = ProcessInfo.processInfo.environment["SHOT_DIR"] else { return }
            try? app.screenshot().pngRepresentation.write(to: URL(fileURLWithPath: dir).appendingPathComponent("art-\(n).png"))
        }
        XCTAssertTrue(any["open.tricks"].waitForExistence(timeout: 5))
        any["open.tricks"].tap()
        any["tile.act_art"].tap()
        let cube = any["art.lesson.cube"]
        XCTAssertTrue(cube.waitForExistence(timeout: 4))
        RunLoop.current.run(until: Date().addingTimeInterval(0.5))
        shot("picker")
        cube.tap()
        let paper = any["art.canvas"]
        XCTAssertTrue(paper.waitForExistence(timeout: 3))
        RunLoop.current.run(until: Date().addingTimeInterval(0.6))
        func at(_ x: Double, _ y: Double) -> XCUICoordinate { paper.coordinate(withNormalizedOffset: CGVector(dx: x / 100, dy: y / 100)) }
        func line(_ a: (Double, Double), _ b: (Double, Double)) { at(a.0, a.1).press(forDuration: 0.02, thenDragTo: at(b.0, b.1), withVelocity: .default, thenHoldForDuration: 0.05) }
        line((14, 37), (62, 37)); line((62, 37), (62, 85))
        XCTAssertEqual(paper.value as? String, "step 0")
        shot("square")
        line((62, 85), (14, 85)); line((14, 85), (14, 37))
        XCTAssertEqual(paper.value as? String, "step 1")
        line((14, 37), (37, 14)); line((62, 37), (85, 14)); line((62, 85), (85, 62))
        XCTAssertEqual(paper.value as? String, "step 2")
        shot("join")
        line((37, 14), (85, 14)); line((85, 14), (85, 62))
        line((68, 74), (68, 36)); line((74, 68), (74, 30)); line((80, 62), (80, 24))
        XCTAssertEqual(paper.value as? String, "color")
        any["art.paint.5"].tap()
        for y in stride(from: 43.0, to: 84, by: 12) { line((19, y), (57, y)) }
        shot("color")
        any["art.done"].tap()
        XCTAssertTrue(any["art.more"].waitForExistence(timeout: 3))
        RunLoop.current.run(until: Date().addingTimeInterval(1.5))
        shot("done")
        any["art.more"].tap()
        XCTAssertTrue(cube.waitForExistence(timeout: 3))
        XCTAssertEqual(cube.value as? String, "drawn")
        any["art.close"].tap()
        XCTAssertTrue(any["open.tricks"].waitForExistence(timeout: 3))
    }

    func testFreeDrawingHasBrushesAndThickness() {
        let app = XCUIApplication()
        app.launchArguments = ["-uiTesting"]
        app.launch()
        let any = app.descendants(matching: .any)
        XCTAssertTrue(any["open.tricks"].waitForExistence(timeout: 5))
        any["open.tricks"].tap()
        any["tile.act_art"].tap()
        XCTAssertTrue(any["art.lesson.free"].waitForExistence(timeout: 4))
        RunLoop.current.run(until: Date().addingTimeInterval(0.5))
        any["art.lesson.free"].tap()
        let paper = any["art.canvas"]
        XCTAssertTrue(paper.waitForExistence(timeout: 3))
        RunLoop.current.run(until: Date().addingTimeInterval(0.6))
        var y = 0.08
        for (b, brush) in ["marker", "crayon", "spray"].enumerated() {
            any["art.brush.\(brush)"].tap()
            XCTAssertTrue(any["art.brush.\(brush)"].isSelected)
            for w in 0..<4 {
                any["art.width.\(w)"].tap()
                any["art.paint.\([0, 6, 3][b])"].tap()
                paper.coordinate(withNormalizedOffset: CGVector(dx: 0.12, dy: y))
                    .press(forDuration: 0.02, thenDragTo: paper.coordinate(withNormalizedOffset: CGVector(dx: 0.88, dy: y + 0.02)), withVelocity: .default, thenHoldForDuration: 0.05)
                y += [0.04, 0.07, 0.1, 0.1][w]
            }
        }
        if let dir = ProcessInfo.processInfo.environment["SHOT_DIR"] {
            try? app.screenshot().pngRepresentation.write(to: URL(fileURLWithPath: dir).appendingPathComponent("free-draw.png"))
        }
        any["art.done"].tap()
        XCTAssertTrue(any["art.more"].waitForExistence(timeout: 3))
    }
}

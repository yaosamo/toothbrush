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

    func testFeedFromSecondRowFewItems() {
        let app = launch(["-fewItems"])
        el(app, "open.feed").tap()
        // Two foods: one per row.
        guard let tile = secondRowTile(app) else { return XCTFail("no second row with 2 items") }
        let before = meals(app)
        drag(tile, to: petCenter(app))
        waitFor({ self.meals(app) == before + 1 }, "second-row drag didn't feed (few items)")
    }

    func testScrollRepeatedlyThenDragManyItems() {
        let app = launch(["-allItems"])
        el(app, "open.feed").tap()
        let scroll = el(app, "drawer.scroll")
        for i in 0..<3 {
            let before = visible(app).map(\.identifier)
            // Swipe on the second row half too.
            let y: CGFloat = i % 2 == 0 ? 0.3 : 0.8
            scroll.coordinate(withNormalizedOffset: CGVector(dx: 0.8, dy: y))
                .press(forDuration: 0.02, thenDragTo: scroll.coordinate(withNormalizedOffset: CGVector(dx: 0.15, dy: y)),
                       withVelocity: .slow, thenHoldForDuration: 0)
            RunLoop.current.run(until: Date().addingTimeInterval(0.6))
            let after = visible(app).map(\.identifier)
            XCTAssertNotEqual(before, after, "swipe \(i) didn't scroll")
        }
        guard let tile = secondRowTile(app) else { return XCTFail("no tile after scrolling") }
        let before = meals(app)
        drag(tile, to: petCenter(app))
        waitFor({ self.meals(app) == before + 1 }, "drag after scrolling didn't feed")
    }

    func testScrollAfterADrag() {
        let app = launch(["-allItems"])
        el(app, "open.feed").tap()
        let mealsBefore = meals(app)
        drag(tiles(app).firstMatch, to: petCenter(app))
        waitFor({ self.meals(app) == mealsBefore + 1 }, "first drag")
        RunLoop.current.run(until: Date().addingTimeInterval(0.5))
        let before = visible(app).map(\.identifier)
        el(app, "drawer.scroll").swipeLeft()
        RunLoop.current.run(until: Date().addingTimeInterval(0.6))
        let after = visible(app).map(\.identifier)
        XCTAssertNotEqual(before, after, "couldn't scroll after dragging an item")
    }

    func testDressSecondRowAndTabSwitchScroll() {
        let app = launch(["-allItems"])
        el(app, "open.dress").tap()
        // Let the drawer finish sliding up before tapping a tab, then make sure it switched.
        RunLoop.current.run(until: Date().addingTimeInterval(0.8))
        el(app, "tab.accessory").tap()
        waitFor({ self.visible(app).first?.identifier.hasPrefix("tile.acc_") == true }, "gear tab didn't open")
        guard let tile = secondRowTile(app) else { return XCTFail("no second row in gear") }
        drag(tile, to: petCenter(app))
        XCTAssertTrue(el(app, "worn.accessory").waitForExistence(timeout: 2), "second-row gear not worn")
        el(app, "tab.headgear").tap()
        let before = visible(app).map(\.identifier)
        el(app, "drawer.scroll").swipeLeft()
        RunLoop.current.run(until: Date().addingTimeInterval(0.6))
        let after = visible(app).map(\.identifier)
        XCTAssertNotEqual(before, after, "hats didn't scroll after switching tabs")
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
    func testMoonTripFindsARockForTheShelf() {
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
        let shelf = app.descendants(matching: .any).matching(NSPredicate(format: "identifier BEGINSWITH 'shelf.'"))
        RunLoop.current.run(until: Date().addingTimeInterval(1))
        XCTAssertEqual(shelf.count, 1, "rock isn't on the shelf")
        shot("moon-shelf")
        // Tap it on the shelf for a close-up, spin it, put it back.
        shelf.firstMatch.tap()
        let closeUp = any["rock.closeup"]
        XCTAssertTrue(closeUp.waitForExistence(timeout: 2), "no close-up")
        closeUp.tap()
        RunLoop.current.run(until: Date().addingTimeInterval(0.5))
        shot("moon-closeup")
        any["rock.close"].tap()
        RunLoop.current.run(until: Date().addingTimeInterval(0.6))
        XCTAssertFalse(closeUp.exists, "close-up didn't close")
        // Home again: the shelf stays.
        any["space.return"].tap()
        RunLoop.current.run(until: Date().addingTimeInterval(3.5))
        XCTAssertFalse(any["moon.surface"].exists)
        XCTAssertEqual(shelf.count, 1, "shelf gone at home")
        shot("moon-home")
    }
}

final class ShipsUITests: XCTestCase {
    func testLaserBlowsUpShipsInSpace() {
        let app = XCUIApplication()
        app.launchArguments = ["-uiTesting", "-fast"]
        app.launch()
        let any = app.descendants(matching: .any)
        func shot(_ name: String) {
            if let dir = ProcessInfo.processInfo.environment["SHOT_DIR"] {
                try? app.screenshot().pngRepresentation.write(to: URL(fileURLWithPath: dir).appendingPathComponent("\(name).png"))
            }
        }
        XCTAssertTrue(any["pet"].waitForExistence(timeout: 5))
        any["open.tricks"].tap()
        XCTAssertTrue(any["tile.act_rocket"].waitForExistence(timeout: 3))
        any["tile.act_rocket"].tap()
        // Tricks wait until the pet has arrived in space.
        RunLoop.current.run(until: Date().addingTimeInterval(3.5))
        any["tile.act_laser"].tap()
        RunLoop.current.run(until: Date().addingTimeInterval(0.6))
        any["drawer.close"].tap()
        let ships = app.descendants(matching: .any).matching(identifier: "ship")
        XCTAssertTrue(ships.firstMatch.waitForExistence(timeout: 15), "no ships came")
        RunLoop.current.run(until: Date().addingTimeInterval(4))  // let them settle into formation
        shot("ships-formation")
        let before = ships.count
        XCTAssertGreaterThan(before, 0)
        let f = ships.element(boundBy: 0).frame
        app.coordinate(withNormalizedOffset: .zero).withOffset(CGVector(dx: f.midX, dy: f.midY)).press(forDuration: 0.8)
        RunLoop.current.run(until: Date().addingTimeInterval(0.15))
        shot("ships-boom")
        XCTAssertLessThan(ships.count, before, "the laser didn't blow up the ship")
    }
}

final class LaserUITests: XCTestCase {
    func testLaserBurnsHolesUntilSwitchedOff() {
        let app = XCUIApplication()
        app.launchArguments = ["-uiTesting"]
        app.launch()
        let any = app.descendants(matching: .any)
        XCTAssertTrue(any["pet"].waitForExistence(timeout: 5))
        any["open.tricks"].tap()
        let laser = any["tile.act_laser"]
        XCTAssertTrue(laser.waitForExistence(timeout: 3), "no Laser Eyes in the drawer")
        laser.tap()
        RunLoop.current.run(until: Date().addingTimeInterval(0.6))
        any["drawer.close"].tap()
        let off = any["laser.off"]
        XCTAssertTrue(off.waitForExistence(timeout: 3), "no LASER OFF button")
        func shot(_ name: String) {
            if let dir = ProcessInfo.processInfo.environment["SHOT_DIR"] {
                try? app.screenshot().pngRepresentation.write(to: URL(fileURLWithPath: dir).appendingPathComponent("\(name).png"))
            }
        }
        // Beside the pet too (its invisible fat-belly margins used to swallow these), and up on the wall.
        let target = any["laser.target"]
        for (i, (x, y)) in [(0.15, 0.5), (0.85, 0.55), (0.2, 0.3), (0.8, 0.27)].enumerated() {
            app.coordinate(withNormalizedOffset: CGVector(dx: x, dy: y)).tap()
            RunLoop.current.run(until: Date().addingTimeInterval(0.35))
            XCTAssertEqual(target.value as? String, "\(i + 1)", "tap \(i) at (\(x), \(y)) burned no hole")
        }
        // Hold, then drag: cuts a burning line across the wall and burns deeper where it lingers.
        app.coordinate(withNormalizedOffset: CGVector(dx: 0.12, dy: 0.18))
            .press(forDuration: 0.7, thenDragTo: app.coordinate(withNormalizedOffset: CGVector(dx: 0.88, dy: 0.36)),
                   withVelocity: .slow, thenHoldForDuration: 0.6)
        XCTAssertEqual(target.value as? String, "5")
        shot("laser-beam")
        // Lots more burns: none of the old ones go away.
        for i in 0..<20 {
            app.coordinate(withNormalizedOffset: CGVector(dx: 0.1 + 0.08 * Double(i % 10), dy: i < 10 ? 0.14 : 0.26)).tap()
        }
        RunLoop.current.run(until: Date().addingTimeInterval(0.6))
        XCTAssertEqual(target.value as? String, "25", "burns were removed")
        RunLoop.current.run(until: Date().addingTimeInterval(3.5))
        shot("laser-holes")
        off.tap()
        RunLoop.current.run(until: Date().addingTimeInterval(0.8))
        XCTAssertFalse(off.exists, "laser still on")
        shot("laser-off")
    }
}

final class TractorUITests: XCTestCase {
    func testTappingTheTractorPopsAWheelie() {
        let app = XCUIApplication()
        app.launchArguments = ["-uiTesting", "-fast"]
        app.launch()
        let tractor = app.descendants(matching: .any)["tractor"]
        XCTAssertTrue(tractor.waitForExistence(timeout: 15), "no tractor came")
        // Let it get on screen, then tap it where it is.
        RunLoop.current.run(until: Date().addingTimeInterval(1.5))
        tractor.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
        RunLoop.current.run(until: Date().addingTimeInterval(0.35))
        if let dir = ProcessInfo.processInfo.environment["SHOT_DIR"] {
            try? app.screenshot().pngRepresentation.write(to: URL(fileURLWithPath: dir).appendingPathComponent("tractor-wheelie.png"))
        }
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

final class KungFuUITests: XCTestCase {
    func testKungFuTricksPlay() {
        let app = XCUIApplication()
        app.launchArguments = ["-uiTesting"]
        app.launch()
        let any = app.descendants(matching: .any)
        any["open.tricks"].tap()
        for (id, name) in [("act_palm_strike", "PALM STRIKE"), ("act_high_kick", "HIGH KICK"), ("act_flying_kick", "FLYING KICK")] {
            let tile = any["tile.\(id)"]
            XCTAssertTrue(tile.waitForExistence(timeout: 3), "no \(id) in the drawer")
            tile.tap()
            RunLoop.current.run(until: Date().addingTimeInterval(0.45))
            if let dir = ProcessInfo.processInfo.environment["SHOT_DIR"] {
                try? app.screenshot().pngRepresentation.write(to: URL(fileURLWithPath: dir).appendingPathComponent("kungfu-\(id).png"))
            }
            XCTAssertTrue(any["speech"].label.contains(name), any["speech"].label)
            RunLoop.current.run(until: Date().addingTimeInterval(1.2))
        }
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

final class SpeechBubbleUITests: XCTestCase {
    func testBubbleGreetsThenGoesAway() {
        let app = XCUIApplication()
        app.launchArguments = ["-uiTesting"]
        app.launch()
        let speech = app.descendants(matching: .any)["speech"]
        XCTAssertTrue(speech.waitForExistence(timeout: 5))
        let shown = Date().addingTimeInterval(3)
        while Date() < shown, speech.label.trimmingCharacters(in: .whitespaces).isEmpty {
            RunLoop.current.run(until: Date().addingTimeInterval(0.2))
        }
        XCTAssertFalse(speech.label.trimmingCharacters(in: .whitespaces).isEmpty, "no greeting")
        RunLoop.current.run(until: Date().addingTimeInterval(5))
        XCTAssertTrue(speech.label.trimmingCharacters(in: .whitespaces).isEmpty, "bubble stayed: \(speech.label)")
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

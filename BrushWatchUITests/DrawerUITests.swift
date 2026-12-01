import XCTest

/// Drives the drawers with real touches: scrolling, dragging items onto the pet and off it.
/// The app runs with `-uiTesting`: an in-memory game with everything unlocked and plenty of food.
final class DrawerUITests: XCTestCase {
    private func meals() -> Int {
        Int(app.descendants(matching: .any)["meals"].label.split(separator: " ").first ?? "") ?? -1
    }

    var app: XCUIApplication!

    override func setUp() {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = ["-uiTesting"]
        app.launch()
    }

    private func el(_ id: String) -> XCUIElement { app.descendants(matching: .any)[id] }
    private func tiles() -> XCUIElementQuery {
        app.descendants(matching: .any).matching(NSPredicate(format: "identifier BEGINSWITH 'tile.'"))
    }
    private var speech: String { el("speech").label }

    private func open(_ drawer: String) {
        el("open.\(drawer)").tap()
        XCTAssertTrue(el("drawer.\(drawer)").waitForExistence(timeout: 2))
    }

    private func drag(_ element: XCUIElement, to target: XCUICoordinate) {
        element.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5))
            .press(forDuration: 0.05, thenDragTo: target, withVelocity: .slow, thenHoldForDuration: 0.1)
    }

    private func center(_ element: XCUIElement) -> XCUICoordinate {
        element.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5))
    }

    private func screen(_ x: CGFloat, _ y: CGFloat) -> XCUICoordinate {
        app.coordinate(withNormalizedOffset: CGVector(dx: x, dy: y))
    }

    private func waitFor(_ condition: @escaping () -> Bool, timeout: TimeInterval = 3, _ message: String) {
        let deadline = Date().addingTimeInterval(timeout)
        while Date() < deadline {
            if condition() { return }
            RunLoop.current.run(until: Date().addingTimeInterval(0.1))
        }
        XCTFail(message)
    }

    func testOpenAndCloseEachDrawer() {
        for d in ["feed", "dress", "tricks", "places"] {
            open(d)
            XCTAssertFalse(el("open.feed").isHittable, "buttons should hide behind the drawer")
            el("drawer.close").tap()
            XCTAssertTrue(el("open.\(d)").waitForExistence(timeout: 2))
            waitFor({ !self.el("drawer.\(d)").exists }, "\(d) drawer didn't close")
        }
    }

    func testFeedByDraggingFoodOntoPet() {
        open("feed")
        let food = tiles().firstMatch
        XCTAssertTrue(food.waitForExistence(timeout: 2))
        let before = meals()
        drag(food, to: center(el("pet")))
        waitFor({ self.meals() == before + 1 }, "pet didn't eat")
    }

    func testDroppingFoodAwayFromPetDoesNothing() {
        open("feed")
        let food = tiles().firstMatch
        let before = meals()
        drag(food, to: screen(0.1, 0.2))
        RunLoop.current.run(until: Date().addingTimeInterval(0.6))
        XCTAssertEqual(meals(), before, "dropping away from the pet shouldn't feed it")
        XCTAssertTrue(food.exists)
    }

    func testDrawerScrollsSideways() {
        open("feed")
        let first = tiles().firstMatch
        XCTAssertTrue(first.waitForExistence(timeout: 2))
        let before = first.frame.minX
        el("drawer.scroll").swipeLeft()
        waitFor({ !first.exists || first.frame.minX < before - 50 }, "drawer didn't scroll")
    }

    func testWearByDraggingThenTakeOffByDraggingOff() {
        open("dress")
        el("tab.headgear").tap()
        let hat = tiles().firstMatch
        XCTAssertTrue(hat.waitForExistence(timeout: 2))
        drag(hat, to: center(el("pet")))
        let worn = el("worn.headgear")
        XCTAssertTrue(worn.waitForExistence(timeout: 2), "hat not worn")

        drag(worn, to: screen(0.12, 0.25))
        waitFor({ !self.el("worn.headgear").exists }, "hat still on after dragging it off")
        XCTAssertTrue(speech.contains("Took off"), speech)
    }

    func testDraggingWornItemBackOntoPetKeepsIt() {
        open("dress")
        el("tab.accessory").tap()
        drag(tiles().firstMatch, to: center(el("pet")))
        let worn = el("worn.accessory")
        XCTAssertTrue(worn.waitForExistence(timeout: 2))
        drag(worn, to: center(el("pet")))
        RunLoop.current.run(until: Date().addingTimeInterval(0.6))
        XCTAssertTrue(el("worn.accessory").exists, "dropping back on the pet should keep it on")
    }

    func testTapWornTileTakesItOff() {
        open("dress")
        el("tab.shirt").tap()
        let shirt = tiles().firstMatch
        drag(shirt, to: center(el("pet")))
        XCTAssertTrue(el("worn.shirt").waitForExistence(timeout: 2))
        shirt.tap()
        waitFor({ !self.el("worn.shirt").exists }, "tapping the ON tile should take it off")
    }

    func testTrickByTap() {
        open("tricks")
        el("tile.act_jump").tap()
        waitFor({ self.speech.contains("JUMP") }, "no trick: \(speech)")
    }

    func testPlaceByTap() {
        open("places")
        let beach = el("tile.loc_beach")
        XCTAssertTrue(beach.waitForExistence(timeout: 2))
        beach.tap()
        waitFor({ self.speech.contains("Beach") }, "didn't move: \(speech)")
        waitFor({ beach.label.contains("HERE") }, "beach not marked HERE: \(beach.label)")
    }

    func testTakeOffPantsByDraggingFromThePetsLegs() {
        open("dress")
        el("tab.bottoms").tap()
        drag(tiles().firstMatch, to: center(el("pet")))
        let pants = el("worn.bottoms")
        XCTAssertTrue(pants.waitForExistence(timeout: 2))
        drag(pants, to: screen(0.88, 0.2))
        waitFor({ !self.el("worn.bottoms").exists }, "pants still on")
    }

    /// Saves screenshots of each drawer when SHOT_DIR is set (TEST_RUNNER_SHOT_DIR=... xcodebuild test).
    func testScreenshots() throws {
        guard let dir = ProcessInfo.processInfo.environment["SHOT_DIR"] else { throw XCTSkip("SHOT_DIR not set") }
        func shot(_ name: String) {
            RunLoop.current.run(until: Date().addingTimeInterval(0.8))
            try? app.screenshot().pngRepresentation.write(to: URL(fileURLWithPath: dir).appendingPathComponent(name + ".png"))
        }
        shot("0-home")
        open("feed"); shot("1-feed")
        el("drawer.close").tap(); open("dress")
        el("tab.headgear").tap()
        drag(tiles().firstMatch, to: center(el("pet")))
        el("tab.accessory").tap()
        drag(tiles().element(boundBy: 1), to: center(el("pet")))
        shot("2-dress")
        el("drawer.close").tap(); open("tricks"); shot("3-tricks")
        el("drawer.close").tap(); open("places"); shot("4-places")
        el("drawer.close").tap()
        el("open.brush").tap()
        _ = el("brushing.startManual").waitForExistence(timeout: 8)
        shot("5-brushing-waiting")
        el("brushing.startManual").tap()
        RunLoop.current.run(until: Date().addingTimeInterval(2))
        shot("5-brushing")
        for i in 0..<6 {
            // A burst while the brush sweeps, to catch germs mid-exit.
            RunLoop.current.run(until: Date().addingTimeInterval(0.5))
            try? app.screenshot().pngRepresentation.write(to: URL(fileURLWithPath: dir).appendingPathComponent("6-brushing-\(i).png"))
        }
    }
}

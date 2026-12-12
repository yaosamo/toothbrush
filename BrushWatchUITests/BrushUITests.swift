import XCTest

/// The brush turning on starts brushing by itself. Uses the simulated brush.
/// (Pausing while the brush is off is covered by SessionClockTests.)
final class BrushUITests: XCTestCase {
    func testBrushTurningOnStartsBrushing() {
        let app = XCUIApplication()
        app.launchArguments = ["-uiTesting", "-simulateBrushing"]
        app.launch()

        let timer = app.descendants(matching: .any)["brushing.timer"]
        XCTAssertTrue(timer.waitForExistence(timeout: 8), "brushing didn't open when the brush turned on")
        // Running straight away: no "turn on your brush" prompt, and the clock moves.
        XCTAssertFalse(app.descendants(matching: .any)["brushing.prompt"].exists)
        let first = timer.label
        RunLoop.current.run(until: Date().addingTimeInterval(1.5))
        XCTAssertNotEqual(first, timer.label, "timer isn't running")

        // Close it: back home.
        app.descendants(matching: .any)["brushing.close"].tap()
        XCTAssertTrue(app.descendants(matching: .any)["open.brush"].waitForExistence(timeout: 3))
    }

    /// Screenshots through a fast (12 s) session, one per route stretch, when SHOT_DIR is set.
    func testRouteScreenshots() throws {
        guard let dir = ProcessInfo.processInfo.environment["SHOT_DIR"] else { throw XCTSkip("SHOT_DIR not set") }
        let app = XCUIApplication()
        app.launchArguments = ["-uiTesting", "-fast"]
        app.launch()
        app.descendants(matching: .any)["open.brush"].tap()
        let start = app.descendants(matching: .any)["brushing.startManual"]
        XCTAssertTrue(start.waitForExistence(timeout: 10))
        try app.screenshot().pngRepresentation.write(to: URL(fileURLWithPath: dir).appendingPathComponent("route-waiting.png"))
        start.tap()
        let title = app.descendants(matching: .any)["brushing.step"]
        try app.screenshot().pngRepresentation.write(to: URL(fileURLWithPath: dir).appendingPathComponent("route-00.png"))
        try "Opening shot\n".data(using: .utf8)!.write(to: URL(fileURLWithPath: dir).appendingPathComponent("route-00.txt"))
        var seen: [String] = []
        let end = Date().addingTimeInterval(13)
        while Date() < end, title.exists {
            let t = title.label
            if !seen.contains(t) {
                seen.append(t)
                RunLoop.current.run(until: Date().addingTimeInterval(0.45))
                let name = String(format: "route-%02d", seen.count)
                try app.screenshot().pngRepresentation.write(to: URL(fileURLWithPath: dir).appendingPathComponent(name + ".png"))
                try (t + "\n").data(using: .utf8)!.write(to: URL(fileURLWithPath: dir).appendingPathComponent(name + ".txt"))
            }
            // Gentle polling: hammering the accessibility tree while it redraws every frame can crash the snapshotter.
            RunLoop.current.run(until: Date().addingTimeInterval(0.35))
        }
    }
}

final class BrushPromptUITests: XCTestCase {
    func testOpensWaitingForTheBrushAndStartsWithoutOne() {
        let app = XCUIApplication()
        app.launchArguments = ["-uiTesting", "-fast"]
        app.launch()
        app.descendants(matching: .any)["open.brush"].tap()
        let prompt = app.descendants(matching: .any)["brushing.prompt"]
        XCTAssertTrue(prompt.waitForExistence(timeout: 8))
        let indicator = app.descendants(matching: .any)["brushing.indicator"]
        XCTAssertTrue(indicator.label.contains("No brush paired"), indicator.label)
        // Waiting: the clock doesn't move.
        let timer = app.descendants(matching: .any)["brushing.timer"]
        let first = timer.label
        RunLoop.current.run(until: Date().addingTimeInterval(1.5))
        XCTAssertEqual(first, timer.label, "timer ran before the brush turned on")
        app.descendants(matching: .any)["brushing.startManual"].tap()
        RunLoop.current.run(until: Date().addingTimeInterval(1.5))
        XCTAssertNotEqual(first, timer.label, "Start without brush didn't start")
        XCTAssertFalse(prompt.exists)
    }

    func testTeethFirstThenEverythingOpens() {
        let app = XCUIApplication()
        app.launchArguments = ["-uiTesting", "-fast", "-brushFirst"]
        app.launch()
        let any = app.descendants(matching: .any)
        let first = any["brush.first"], tile = any.matching(NSPredicate(format: "identifier BEGINSWITH 'tile.'")).firstMatch
        XCTAssertTrue(first.waitForExistence(timeout: 5))
        for b in ["open.feed", "open.tricks"] {
            any[b].tap()
            XCTAssertFalse(tile.waitForExistence(timeout: 1), "\(b) opened before brushing")
        }
        if let dir = ProcessInfo.processInfo.environment["SHOT_DIR"] {
            try? app.screenshot().pngRepresentation.write(to: URL(fileURLWithPath: dir).appendingPathComponent("teeth-first.png"))
        }
        any["open.brush"].tap()
        XCTAssertTrue(any["brushing.startManual"].waitForExistence(timeout: 10))
        any["brushing.startManual"].tap()
        // Twelve seconds of brushing, then the gift.
        let gift = app.buttons["Get my gift"]
        XCTAssertTrue(gift.waitForExistence(timeout: 40))
        gift.tap()
        XCTAssertTrue(any["open.feed"].waitForExistence(timeout: 5))
        RunLoop.current.run(until: Date().addingTimeInterval(1.5))
        XCTAssertFalse(first.exists)
        any["open.feed"].tap()
        XCTAssertTrue(tile.waitForExistence(timeout: 4), "still waiting after brushing")
    }

    /// Even angry about poop, the pet asks for clean teeth while it's time to brush.
    func testAsksForTeethBeforePoop() {
        let app = XCUIApplication()
        app.launchArguments = ["-uiTesting", "-brushFirst"]
        app.launch()
        let any = app.descendants(matching: .any)
        XCTAssertTrue(any["brush.first"].waitForExistence(timeout: 5))
        app.buttons["ladybug"].tap()
        app.buttons["Feed (poop now)"].tap()
        XCTAssertTrue(any.matching(identifier: "poop").firstMatch.waitForExistence(timeout: 4))
        // Let what it says about pooping finish.
        RunLoop.current.run(until: Date().addingTimeInterval(8))
        app.buttons["ladybug"].tap()
        app.buttons["Make poops old (angry)"].tap()
        var heard: Set<String> = []
        let end = Date().addingTimeInterval(5)
        while Date() < end {
            let t = any["speech"].label.trimmingCharacters(in: .whitespaces)
            if !t.isEmpty { heard.insert(t) }
            RunLoop.current.run(until: Date().addingTimeInterval(0.2))
        }
        XCTAssertTrue(heard.contains { $0.contains("зуб") }, "\(heard)")
        XCTAssertFalse(heard.contains { $0.lowercased().contains("убра") || $0.contains("бери") }, "\(heard)")
    }

    func testStreakShowsBrushCount() {
        let app = XCUIApplication()
        app.launchArguments = ["-uiTesting"]
        app.launch()
        let streak = app.descendants(matching: .any)["streak"]
        XCTAssertTrue(streak.waitForExistence(timeout: 5))
        XCTAssertTrue(streak.label.contains("Streak 0"), streak.label)
    }
}

final class KingGermUITests: XCTestCase {
    func testKingGermIsBeatenOnTheLastStretch() {
        let app = XCUIApplication()
        app.launchArguments = ["-uiTesting", "-fast"]
        app.launch()
        let any = app.descendants(matching: .any)
        any["open.brush"].tap()
        let start = any["brushing.startManual"]
        XCTAssertTrue(start.waitForExistence(timeout: 10))
        start.tap()
        let king = any["brushing.king"]
        XCTAssertEqual(king.value as? String, "alive")
        let dir = ProcessInfo.processInfo.environment["SHOT_DIR"]
        var shot = 0
        let end = Date().addingTimeInterval(16)
        while Date() < end, king.value as? String != "defeated" {
            if let dir, Date() > end.addingTimeInterval(-9) {
                try? app.screenshot().pngRepresentation.write(to: URL(fileURLWithPath: dir).appendingPathComponent("king-\(shot).png"))
                shot += 1
            }
            RunLoop.current.run(until: Date().addingTimeInterval(0.4))
        }
        XCTAssertEqual(king.value as? String, "defeated", "King Germ wasn't beaten")
        if let dir { try? app.screenshot().pngRepresentation.write(to: URL(fileURLWithPath: dir).appendingPathComponent("king-won.png")) }
    }
}

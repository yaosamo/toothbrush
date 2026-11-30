import XCTest

/// The brush turning on starts brushing by itself. Uses the simulated brush.
/// (Pausing while the brush is off is covered by SessionClockTests.)
final class BrushUITests: XCTestCase {
    func testBrushTurningOnStartsBrushing() {
        let app = XCUIApplication()
        app.launchArguments = ["-uiTesting", "-simulateBrushing"]
        app.launch()

        let status = app.descendants(matching: .any)["brushing.status"]
        XCTAssertTrue(status.waitForExistence(timeout: 8), "brushing didn't open when the brush turned on")
        XCTAssertTrue(status.label.contains("Brush is on"), status.label)

        // Back home, the pill shows the brush is still running.
        app.buttons["Stop"].tap()
        let pill = app.descendants(matching: .any)["brush.pill"]
        XCTAssertTrue(pill.waitForExistence(timeout: 3))
        XCTAssertTrue(pill.label.contains("ON"), pill.label)
    }

    /// Screenshots through a fast (12 s) session, one per route stretch, when SHOT_DIR is set.
    func testRouteScreenshots() throws {
        guard let dir = ProcessInfo.processInfo.environment["SHOT_DIR"] else { throw XCTSkip("SHOT_DIR not set") }
        let app = XCUIApplication()
        app.launchArguments = ["-uiTesting", "-fast"]
        app.launch()
        app.descendants(matching: .any)["open.brush"].tap()
        let title = app.descendants(matching: .any)["brushing.title"]
        let hint = app.descendants(matching: .any)["brushing.hint"]
        XCTAssertTrue(title.waitForExistence(timeout: 10))
        try app.screenshot().pngRepresentation.write(to: URL(fileURLWithPath: dir).appendingPathComponent("route-00.png"))
        try "Opening shot\n".data(using: .utf8)!.write(to: URL(fileURLWithPath: dir).appendingPathComponent("route-00.txt"))
        var seen: [String] = []
        let end = Date().addingTimeInterval(13)
        while Date() < end, title.exists {
            let t = title.label + " | " + hint.label
            if !seen.contains(t) {
                seen.append(t)
                RunLoop.current.run(until: Date().addingTimeInterval(0.45))
                let name = String(format: "route-%02d", seen.count)
                try app.screenshot().pngRepresentation.write(to: URL(fileURLWithPath: dir).appendingPathComponent(name + ".png"))
                try (t + "\n").data(using: .utf8)!.write(to: URL(fileURLWithPath: dir).appendingPathComponent(name + ".txt"))
            }
            RunLoop.current.run(until: Date().addingTimeInterval(0.1))
        }
    }
}

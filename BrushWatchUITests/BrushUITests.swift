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
}

import XCTest

final class CuePulseDemoUITests: XCTestCase {
    func testSequentialPlaybackRemainsScrollable() {
        let app = XCUIApplication()
        app.launch()

        let chime = app.buttons["cue-chime"]
        let sparkle = app.buttons["cue-sparkle"]
        XCTAssertTrue(chime.waitForExistence(timeout: 5))
        XCTAssertTrue(sparkle.exists)

        chime.tap()
        sleep(1)
        sparkle.tap()

        let palette = app.scrollViews["cue-palette"]
        XCTAssertTrue(palette.exists)
        palette.swipeUp()
        palette.swipeUp()
        palette.swipeUp()

        XCTAssertTrue(app.buttons["cue-ready"].waitForExistence(timeout: 2))
        XCTAssertTrue(app.buttons["cue-ready"].isHittable)
    }
}

import XCTest

final class CuePulseDemoUITests: XCTestCase {
    @MainActor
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

        palette.swipeUp()
        palette.swipeUp()

        let examples = app.descendants(matching: .any)["swift-examples"]
        XCTAssertTrue(examples.waitForExistence(timeout: 2))
        XCTAssertTrue(app.staticTexts["CuePulse.play(.sparkle)"].exists)

        let screenshot = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        screenshot.name = "iPhone 6.9 Swift Examples"
        screenshot.lifetime = .keepAlways
        add(screenshot)
    }
}

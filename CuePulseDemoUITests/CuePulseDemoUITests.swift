import XCTest

final class CuePulseDemoUITests: XCTestCase {
    @MainActor
    func testPlayAllStopsWhenAppLeavesForeground() {
        let app = XCUIApplication()
        app.launch()
        let playAll = app.buttons["play-all-cues"]
        XCTAssertTrue(playAll.waitForExistence(timeout: 5))
        playAll.tap()
        let disabled = XCTNSPredicateExpectation(
            predicate: NSPredicate(format: "enabled == false"), object: playAll)
        XCTAssertEqual(XCTWaiter.wait(for: [disabled], timeout: 3), .completed)
        XCUIDevice.shared.press(.home)
        app.activate()
        let enabled = XCTNSPredicateExpectation(
            predicate: NSPredicate(format: "enabled == true"), object: playAll)
        XCTAssertEqual(XCTWaiter.wait(for: [enabled], timeout: 3), .completed)
        playAll.tap()
        let disabledAgain = XCTNSPredicateExpectation(
            predicate: NSPredicate(format: "enabled == false"), object: playAll)
        XCTAssertEqual(XCTWaiter.wait(for: [disabledAgain], timeout: 3), .completed)
    }

    @MainActor
    func testAccessibilityTextUsesSingleColumn() {
        let app = XCUIApplication()
        app.launchArguments = ["-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityXXXL"]
        app.launch()
        let palette = app.scrollViews["cue-palette"]
        let chime = app.buttons["cue-chime"]
        XCTAssertTrue(palette.waitForExistence(timeout: 5))
        for _ in 0..<4 {
            if chime.isHittable { break }
            palette.swipeUp()
        }
        XCTAssertTrue(chime.exists)
        let sparkle = app.buttons["cue-sparkle"]
        XCTAssertTrue(sparkle.exists)
        XCTAssertEqual(chime.frame.minX, sparkle.frame.minX, accuracy: 2)
        XCTAssertGreaterThan(sparkle.frame.minY, chime.frame.minY)
    }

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

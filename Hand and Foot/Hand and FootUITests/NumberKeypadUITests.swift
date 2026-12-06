//
//  NumberKeypadUITests.swift
//  Hand and FootUITests
//

import XCTest

/// Tapping a numeric field must bring up the number keypad on the first tap.
final class NumberKeypadUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testKeypadAppearsOnFirstTapOfNumericField() throws {
        let app = XCUIApplication()
        app.launch()

        let field = app.textFields.firstMatch
        XCTAssertTrue(field.waitForExistence(timeout: 10), "No numeric text field on the score screen")
        XCTAssertFalse(app.buttons["7"].exists, "Keypad should be hidden before any field has focus")

        field.tap()

        XCTAssertTrue(app.buttons["7"].waitForExistence(timeout: 2), "Keypad did not appear after the first tap")
    }

    /// The value is right-aligned, so this taps directly on the existing "0" text,
    /// which starts a text selection as well as giving the field focus.
    @MainActor
    func testKeypadAppearsWhenTappingOnExistingText() throws {
        let app = XCUIApplication()
        app.launch()

        let field = app.textFields.firstMatch
        XCTAssertTrue(field.waitForExistence(timeout: 10))
        XCTAssertEqual(field.value as? String, "0")

        field.coordinate(withNormalizedOffset: CGVector(dx: 0.9, dy: 0.5)).tap()
        XCTAssertTrue(app.buttons["7"].waitForExistence(timeout: 2), "Keypad did not appear after tapping on the existing text")

        // Close it and tap the text again while the value is still selected.
        app.buttons["Close keypad"].tap()
        XCTAssertTrue(app.buttons["7"].waitForNonExistence(timeout: 2), "Keypad did not close")
        field.coordinate(withNormalizedOffset: CGVector(dx: 0.9, dy: 0.5)).doubleTap()
        XCTAssertTrue(app.buttons["7"].waitForExistence(timeout: 2), "Keypad did not appear after double-tapping the existing text")
    }

    @MainActor
    func testKeypadEntersValueAndReappearsAfterDismiss() throws {
        let app = XCUIApplication()
        app.launch()

        let field = app.textFields.firstMatch
        XCTAssertTrue(field.waitForExistence(timeout: 10))

        field.tap()
        XCTAssertTrue(app.buttons["7"].waitForExistence(timeout: 2), "Keypad did not appear after the first tap")
        app.buttons["7"].tap()
        app.buttons["5"].tap()
        XCTAssertEqual(field.value as? String, "75")

        // Coming back to the first field after the keypad is closed shows it again.
        app.buttons["Close keypad"].tap()
        XCTAssertTrue(app.buttons["7"].waitForNonExistence(timeout: 2), "Keypad did not close")
        field.tap()
        XCTAssertTrue(app.buttons["7"].waitForExistence(timeout: 2), "Keypad did not reappear on the next tap")
    }
}

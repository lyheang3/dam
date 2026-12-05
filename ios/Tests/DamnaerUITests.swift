import XCTest

final class DamnaerUITests: XCTestCase {
    @MainActor
    func testDiscoverAddsOnlyAffordableStop() {
        let app = XCUIApplication()
        app.launch()
        app.buttons["plan"].tap()
        setBudget("10", in: app)
        app.buttons["discover"].tap()
        XCTAssertFalse(app.staticTexts["Garden Coffee Corner"].exists)
        XCTAssertTrue(app.staticTexts["Riverside Iced Coffee"].exists)
        let evidence = XCTAttachment(screenshot: app.screenshot())
        evidence.name = "Damnaer Discover fits the budget"
        evidence.lifetime = .keepAlways
        add(evidence)
        app.buttons["add-Riverside Iced Coffee"].tap()
        XCTAssertTrue(app.staticTexts["estimate"].waitForExistence(timeout: 3))
        XCTAssertEqual(app.staticTexts["estimate"].label, "$10")
        XCTAssertEqual(app.staticTexts["time"].label, "4h 10m")
    }

    @MainActor
    func testBudgetChangeAndNoFit() {
        let app = XCUIApplication()
        app.launch()
        app.buttons["plan"].tap()
        XCTAssertEqual(app.staticTexts["estimate"].label, "$22.50")
        XCTAssertEqual(app.staticTexts["time"].label, "4h 15m")
        setBudget("10", in: app)
        XCTAssertEqual(app.staticTexts["estimate"].label, "$8")
        XCTAssertEqual(app.staticTexts["time"].label, "3h 45m")
        XCTAssertTrue(app.staticTexts["swap"].label.contains("Community craft gallery"))
        let evidence = XCTAttachment(screenshot: app.screenshot())
        evidence.name = "Damnaer budget comparison"
        evidence.lifetime = .keepAlways
        add(evidence)
        setBudget("0", in: app)
        XCTAssertTrue(app.staticTexts["plan-error"].waitForExistence(timeout: 3))
        XCTAssertFalse(app.staticTexts["estimate"].exists)
        setBudget("10", in: app)
        XCTAssertTrue(app.staticTexts["estimate"].waitForExistence(timeout: 3))
        XCTAssertEqual(app.staticTexts["estimate"].label, "$8")
    }

    @MainActor
    private func setBudget(_ value: String, in app: XCUIApplication) {
        let field = app.textFields["budget"]
        field.tap()
        app.buttons["Clear budget"].tap()
        field.typeText(value)
        let finish = app.buttons["finish-budget"]
        XCTAssertTrue(finish.waitForExistence(timeout: 3))
        finish.tap()
    }
}

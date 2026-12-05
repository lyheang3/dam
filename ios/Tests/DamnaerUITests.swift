import XCTest

final class DamnaerUITests: XCTestCase {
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
        XCTAssertTrue(app.staticTexts["plan-error"].exists)
        XCTAssertFalse(app.staticTexts["estimate"].exists)
    }

    @MainActor
    private func setBudget(_ value: String, in app: XCUIApplication) {
        let field = app.textFields["budget"]
        field.tap()
        app.buttons["Clear budget"].tap()
        field.typeText(value)
        if app.buttons["Done"].exists { app.buttons["Done"].tap() }
        app.buttons["plan"].tap()
    }
}

import XCTest

/// Drives the whole editing flow at human speed. Used both as an end-to-end
/// smoke test and to record the product demo video.
@MainActor
final class DemoWalkthroughUITests: XCTestCase {
    private var app: XCUIApplication!

    override func setUp() async throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = ["-DuoShelfUseTemporaryStore", "-DuoShelfSkipPhotosWrite", "-AppleLanguages", "(en)"]
        app.launch()
    }

    func testFullWalkthrough() throws {
        pause(2)

        // 1. Arrange the starter door: move the note, pinch and twist the heart.
        let note = element("element.note")
        drag(note, by: CGVector(dx: 30, dy: -200))
        let heart = element("element.sticker.couple.heart")
        heart.pinch(withScale: 1.25, velocity: 0.8)
        pause(0.6)
        heart.rotate(0.4, withVelocity: 1)
        pause(1)

        // 2. Add a sticker from the bottom drawer.
        tap("addButton")
        tap("drawer.sticker.desk.headphones")
        pause(1.2)

        // 3. Add a grid note and write on it.
        tap("addButton")
        app.buttons["Notes"].tap()
        pause(0.6)
        tap("drawer.paper.grid")
        pause(1)
        let notes = app.descendants(matching: .any).matching(identifier: "element.note")
        notes.element(boundBy: notes.count - 1).coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).doubleTap()
        let field = app.descendants(matching: .any)["noteText"]
        XCTAssertTrue(field.waitForExistence(timeout: 5))
        field.tap()
        field.typeText("Coffee at 3pm")
        pause(1)
        app.buttons["Done"].tap()
        pause(1.2)

        // 4. Change the cabinet skin.
        tap("addButton")
        app.buttons["Skins"].tap()
        pause(0.6)
        tap("drawer.skin.walnut")
        pause(1.2)
        tap("drawer.done")
        pause(1)

        // 5. Open the cabinet and pick a prop from the shelf: it flies to the door.
        tap("doorToggle")
        pause(1.5)
        app.buttons["Prop Shelf"].tap()
        pause(1.5)
        tap("prop.pets.cat")
        pause(1.8)

        // 6. Back inside: align shelves to the icon grid.
        tap("doorToggle")
        pause(1)
        app.buttons["Home Scene"].tap()
        tap("alignmentToggle")
        pause(0.8)
        app.buttons["Large Icons"].tap()
        pause(1)
        app.buttons["Standard Icons"].tap()
        app.sliders.element(boundBy: 0).adjust(toNormalizedSliderPosition: 0.75)
        pause(0.8)
        app.sliders.element(boundBy: 1).adjust(toNormalizedSliderPosition: 0.7)
        pause(1)

        // 7. Undo the last change.
        tap("undoButton")
        pause(1)
        tap("alignmentToggle")
        tap("doorToggle")
        pause(1.5)

        // 8. Try a Pro skin for free.
        tap("addButton")
        app.buttons["Skins"].tap()
        tap("drawer.skin.gold24k")
        pause(1.2)
        tap("drawer.done")
        pause(1.2)

        // 9. Save: Live needs Pro → paywall → fall back to free stills → setup guide.
        tap("saveButton")
        pause(1.2)
        tap("export.tier.livePhoto")
        pause(0.8)
        tap("export.save")
        pause(2)
        tap("paywall.useFree")
        pause(2.5)
        tap("guide.done")
        pause(1.5)

        // 10. Switch to iPhone Duo proportions.
        tap("deviceMenu")
        app.buttons["iPhone Duo"].tap()
        pause(1.5)
        tap("doorToggle")
        pause(1.8)
        tap("doorToggle")
        pause(1)

        // 11. Local works archive.
        tap("projectsButton")
        pause(2)
        app.buttons["Close"].tap()
        pause(1)
    }

    // MARK: - Helpers

    private func element(_ identifier: String) -> XCUIElement {
        let match = app.descendants(matching: .any)[identifier].firstMatch
        XCTAssertTrue(match.waitForExistence(timeout: 5), "Missing \(identifier)")
        return match
    }

    private func tap(_ identifier: String) {
        element(identifier).tap()
    }

    private func drag(_ element: XCUIElement, by offset: CGVector) {
        let start = element.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5))
        start.press(forDuration: 0.05, thenDragTo: start.withOffset(offset))
        pause(1)
    }

    private func pause(_ seconds: TimeInterval) {
        Thread.sleep(forTimeInterval: seconds)
    }
}

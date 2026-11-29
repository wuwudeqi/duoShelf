import XCTest

/// Draws on a sticky note with two inks and saves screenshots for review.
@MainActor
final class NoteDoodleUITests: XCTestCase {
    func testDoodleOnNote() throws {
        let app = XCUIApplication()
        app.launchArguments = ["-DuoShelfUseTemporaryStore", "-AppleLanguages", "(en)"]
        app.launch()

        let note = app.descendants(matching: .any)["element.note"].firstMatch
        XCTAssertTrue(note.waitForExistence(timeout: 5))
        note.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).doubleTap()

        let preview = app.descendants(matching: .any)["notePreview"].firstMatch
        XCTAssertTrue(preview.waitForExistence(timeout: 5))
        app.buttons["Draw"].tap()

        // A charcoal underline and a red heart-ish loop.
        stroke(on: preview, from: CGVector(dx: 0.15, dy: 0.62), to: CGVector(dx: 0.85, dy: 0.66))
        app.buttons["Red ink"].tap()
        app.buttons["Bold pen"].tap()
        stroke(on: preview, from: CGVector(dx: 0.55, dy: 0.75), to: CGVector(dx: 0.8, dy: 0.9))
        stroke(on: preview, from: CGVector(dx: 0.2, dy: 0.78), to: CGVector(dx: 0.45, dy: 0.92))
        save(name: "doodle_editor")

        app.buttons["Done"].tap()
        Thread.sleep(forTimeInterval: 1)
        save(name: "doodle_canvas")
    }

    private func stroke(on element: XCUIElement, from start: CGVector, to end: CGVector) {
        let a = element.coordinate(withNormalizedOffset: start)
        let b = element.coordinate(withNormalizedOffset: end)
        a.press(forDuration: 0.05, thenDragTo: b)
    }

    private func save(name: String) {
        let data = XCUIScreen.main.screenshot().pngRepresentation
        try? data.write(to: URL(fileURLWithPath: "/tmp/duoshelf_\(name).png"))
        let attachment = XCTAttachment(data: data, uniformTypeIdentifier: "public.png")
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}

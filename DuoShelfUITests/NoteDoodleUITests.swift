import XCTest

/// Verifies Note Studio freehand doodling and interactive checklist todos.
@MainActor
final class NoteDoodleUITests: XCTestCase {
    func testDoodleOnNote() throws {
        let app = launchApp()
        openFirstNoteEditor(in: app)

        let preview = app.descendants(matching: .any)["notePreview"].firstMatch
        XCTAssertTrue(preview.waitForExistence(timeout: 5))
        tapButton(in: app, matchingAnyOf: ["Draw", "涂鸦", "塗鴉", "手描き", "그리기"])

        // A charcoal underline and a red heart-ish loop.
        stroke(on: preview, from: CGVector(dx: 0.15, dy: 0.62), to: CGVector(dx: 0.85, dy: 0.66))
        tapButton(in: app, matchingAnyOf: ["Red ink", "红色墨水", "紅色墨水", "レッドインク", "빨간색 잉크"])
        tapButton(in: app, matchingAnyOf: ["Bold pen", "粗笔尖", "粗筆尖", "太ペン", "굵은 펜"])
        stroke(on: preview, from: CGVector(dx: 0.55, dy: 0.75), to: CGVector(dx: 0.8, dy: 0.9))
        stroke(on: preview, from: CGVector(dx: 0.2, dy: 0.78), to: CGVector(dx: 0.45, dy: 0.92))
        save(name: "doodle_editor")

        tapButton(in: app, matchingAnyOf: ["Done", "完成", "完了", "완료"])
        Thread.sleep(forTimeInterval: 1)
        save(name: "doodle_canvas")
    }

    func testNoteTodoChecklist() throws {
        let app = launchApp()
        openFirstNoteEditor(in: app)

        let todoInput = app.descendants(matching: .any)["noteTodoInput"].firstMatch
        XCTAssertTrue(todoInput.waitForExistence(timeout: 5))
        todoInput.tap()
        todoInput.typeText("Export Duo wallpapers")

        let addButton = app.descendants(matching: .any)["noteTodoAddButton"].firstMatch
        XCTAssertTrue(addButton.waitForExistence(timeout: 5))
        addButton.tap()

        // Toggle the first existing checklist row and save back to canvas.
        let toggleCandidates = [
            "Mark complete",
            "Mark incomplete",
            "标记为已完成",
            "标记为未完成",
            "標記為已完成",
            "標記為未完成",
            "完了にする",
            "未完了に戻す",
            "완료로 표시",
            "미완료로 표시",
        ]
        tapButton(in: app, matchingAnyOf: toggleCandidates)
        let doneButton = app.buttons["noteEditor.done"].firstMatch
        XCTAssertTrue(doneButton.waitForExistence(timeout: 3))
        doneButton.tap()
        XCTAssertTrue(app.descendants(matching: .any)["element.note"].firstMatch.waitForExistence(timeout: 5))
    }

    // MARK: - Helpers

    private func launchApp() -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-DuoShelfUseTemporaryStore", "-AppleLanguages", "(en)"]
        app.launch()
        return app
    }

    private func openFirstNoteEditor(in app: XCUIApplication) {
        let note = app.descendants(matching: .any)["element.note"].firstMatch
        XCTAssertTrue(note.waitForExistence(timeout: 5))
        note.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).doubleTap()
    }

    private func tapButton(in app: XCUIApplication, matchingAnyOf labels: [String]) {
        for label in labels {
            let button = app.buttons[label].firstMatch
            if button.waitForExistence(timeout: 1.5) {
                button.tap()
                return
            }
        }
        XCTFail("Missing button matching any of: \(labels.joined(separator: ", "))")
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

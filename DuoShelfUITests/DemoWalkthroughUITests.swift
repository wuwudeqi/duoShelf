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
        pause(1.5)

        // 1. Arrange the Cream White starter door: move the note, pinch and twist the heart.
        let note = element("element.note")
        drag(note, by: CGVector(dx: 30, dy: -160))
        let heart = element("element.sticker.couple.heart")
        heart.pinch(withScale: 1.25, velocity: 0.8)
        pause(0.5)
        heart.rotate(0.4, withVelocity: 1)
        pause(0.8)

        // 2. Add a sticker from the bottom drawer.
        tap("addButton")
        tap("drawer.sticker.desk.headphones")
        pause(1)

        // 3. Add a grid note, write text, and append a checklist todo.
        tap("addButton")
        tapButton(matchingAnyOf: ["Notes", "便签", "便籤", "メモ", "메모"])
        pause(0.5)
        tap("drawer.paper.grid")
        pause(0.8)
        let notes = app.descendants(matching: .any).matching(identifier: "element.note")
        notes.element(boundBy: notes.count - 1).coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).doubleTap()
        let field = element("noteText")
        field.tap()
        field.typeText("Coffee at 3pm")
        let todoInput = element("noteTodoInput")
        todoInput.tap()
        todoInput.typeText("Pick up oat latte")
        tap("noteTodoAddButton")
        tapButton(matchingAnyOf: ["Done", "完成", "完了", "완료"])
        pause(1)

        // 4. Change the cabinet skin from Cream White to Walnut.
        tap("addButton")
        tapButton(matchingAnyOf: ["Skins", "皮肤", "皮膚", "スキン", "스킨"])
        pause(0.5)
        tap("drawer.skin.walnut")
        pause(0.8)
        tap("drawer.done")
        pause(0.8)

        // 5. Open the cabinet ("Close Door" while inside) and fly a prop back to Cover.
        let doorToggle = element("doorToggle")
        doorToggle.tap()
        pause(1.2)
        XCTAssertTrue(
            doorToggle.label.contains("Close Door")
                || doorToggle.label.contains("合上柜门")
                || doorToggle.label.contains("合上櫃門")
                || doorToggle.label.contains("ドアを閉じる")
                || doorToggle.label.contains("문 닫기"),
            "Expected Close Door label when inside, got: \(doorToggle.label)"
        )
        tapButton(matchingAnyOf: ["Prop Shelf", "道具架", "アイテム棚", "소품 선반"])
        pause(1)
        tap("prop.pets.cat")
        pause(1.5)

        // 6. Back inside: align shelves & toggle 10% calibration grid, then undo.
        verifyInsideAlignmentAndUndo()

        // 7. Try a Pro skin, verify Live paywall fallback -> setup guide.
        verifyProExportFlow()

        // 8. Switch to iPhone Duo proportions and verify works archive.
        verifyDuoAndProjectsArchive()
    }

    func testThemePacksAndPresetsBrowser() throws {
        pause(1.2)

        // Open ThemePacks & Presets from the bottom drawer.
        tap("addButton")
        tapButton(matchingAnyOf: ["Presets", "预设", "預設", "プリセット", "프리셋"])
        pause(0.6)

        // Cycle across all 3 bundled ThemePacks (Shelf, Retro Fridge, Tokyo Desk).
        tap("themepack.retro-fridge")
        XCTAssertTrue(element("drawer.preset.retro-fridge.mintEnamel.mintFridgeDoor").exists)

        tap("themepack.tokyo-desk")
        XCTAssertTrue(element("drawer.preset.tokyo-desk.shimokitazawaCrate.shimokitazawaVinyl").exists)

        tap("themepack.shelf")
        tap("drawer.preset.shelf.creamWhite.couplePostcard")
        pause(1)

        // Applying a preset keeps the workspace interactive and supports Undo.
        XCTAssertTrue(element("undoButton").isEnabled)
        XCTAssertTrue(element("element.photo").exists)
    }

    func testLiveSweepStandByAndShareVideoEntry() throws {
        pause(1.2)

        // 1. Trigger real-time Cover Live Light Sweep preview.
        tap("liveSweepPreviewButton")
        pause(0.8)

        // 2. Open V1.2 StandBy Horizontal Desk Frame via Workspace Tools menu.
        tap("workspaceToolsMenu")
        tapButton(matchingAnyOf: [
            "StandBy Desk Frame",
            "待机横向桌摆",
            "待機橫向桌擺",
            "スタンバイデスクフレーム",
            "스탠바이 데스크 프레임",
        ])
        pause(0.8)
        tap("standby.nightModeToggle")
        pause(0.5)
        tap("standby.close")
        pause(0.8)

        // 3. Verify 3D Share Showcase Video entry from Export sheet.
        tap("saveButton")
        pause(0.8)
        tap("export.shareVideo")
        pause(1)
        tapButton(matchingAnyOf: ["Close", "关闭", "關閉", "閉じる", "닫기"])
        pause(0.6)
        tapButton(matchingAnyOf: ["Close", "关闭", "關閉", "閉じる", "닫기"])
    }

    // MARK: - Sub-Flows

    private func verifyInsideAlignmentAndUndo() {
        tap("doorToggle")
        pause(0.8)
        tapButton(matchingAnyOf: ["Home Scene", "主屏效果", "主畫面效果", "ホーム表示", "홈 화면"])
        tap("alignmentToggle")
        pause(0.6)
        tapButton(matchingAnyOf: ["Large Icons", "大图标", "大圖示", "大アイコン", "큰 아이콘"])
        pause(0.6)
        tapButton(matchingAnyOf: ["Standard Icons", "标准图标", "標準圖示", "標準アイコン", "표준 아이콘"])
        tap("alignment.calibrationGridToggle")
        pause(0.5)
        app.sliders.element(boundBy: 0).adjust(toNormalizedSliderPosition: 0.75)
        pause(0.5)
        app.sliders.element(boundBy: 1).adjust(toNormalizedSliderPosition: 0.7)
        pause(0.6)
        tap("alignment.calibrationGridToggle")
        tap("undoButton")
        pause(0.6)
        tap("alignmentToggle")
        tap("doorToggle")
        pause(1)
    }

    private func verifyProExportFlow() {
        tap("addButton")
        tapButton(matchingAnyOf: ["Skins", "皮肤", "皮膚", "スキン", "스킨"])
        tap("drawer.skin.gold24k")
        pause(0.8)
        tap("drawer.done")
        pause(0.8)

        tap("saveButton")
        pause(1)
        XCTAssertTrue(element("export.shareVideo").exists)
        tap("export.tier.livePhoto")
        pause(0.6)
        tap("export.save")
        pause(1.5)
        tap("paywall.useFree")
        pause(2)
        tap("guide.done")
        pause(1)
    }

    private func verifyDuoAndProjectsArchive() {
        tap("deviceMenu")
        app.buttons["iPhone Duo"].tap()
        pause(1)
        tap("doorToggle")
        pause(1.2)
        tap("doorToggle")
        pause(0.8)

        tap("projectsButton")
        pause(1)
        XCTAssertTrue(element("projects.themePacksButton").exists)
        tapButton(matchingAnyOf: ["Close", "关闭", "關閉", "閉じる", "닫기"])
        pause(0.6)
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

    private func tapButton(matchingAnyOf labels: [String]) {
        for label in labels {
            let button = app.buttons[label].firstMatch
            if button.waitForExistence(timeout: 1.5) {
                button.tap()
                return
            }
        }
        XCTFail("Missing button matching any of: \(labels.joined(separator: ", "))")
    }

    private func drag(_ element: XCUIElement, by offset: CGVector) {
        let start = element.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5))
        start.press(forDuration: 0.05, thenDragTo: start.withOffset(offset))
        pause(0.8)
    }

    private func pause(_ seconds: TimeInterval) {
        Thread.sleep(forTimeInterval: seconds)
    }
}

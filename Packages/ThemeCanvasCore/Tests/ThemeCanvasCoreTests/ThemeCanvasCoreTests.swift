import Foundation
import Testing
@testable import ThemeCanvasCore

@Suite("Canvas model")
struct CanvasModelTests {
    @Test func transformClampsCenterAndScale() {
        let transform = ElementTransform(center: NormPoint(x: 1.4, y: -0.2), scale: 10)
        #expect(transform.center == NormPoint(x: 1, y: 0))
        #expect(transform.scale == ElementTransform.scaleRange.upperBound)
    }

    @Test func transformOperationsCompose() {
        let moved = ElementTransform()
            .translated(dx: 0.1, dy: -0.2)
            .scaled(by: 2)
            .rotated(by: .pi / 2)
        #expect(abs(moved.center.x - 0.6) < 1e-9)
        #expect(abs(moved.center.y - 0.3) < 1e-9)
        #expect(moved.scale == 2)
        #expect(moved.rotation == .pi / 2)
    }

    @Test func projectRoundTripsThroughJSON() throws {
        var project = ProjectPresets.starter()
        project.cover.append(CanvasElement(content: .photo(PhotoContent(assetName: "a.jpg", aspectRatio: 0.75))))
        project.inside = InsideState(
            decorItems: [CanvasElement(content: .note(NoteContent(
                paper: .grid,
                strokes: [DoodleStroke(ink: .vintageRed, width: .bold, points: [NormPoint(x: 0, y: 0), NormPoint(x: 1, y: 1)])]
            )))],
            homeDimming: 0.3,
            iconGridMode: .large,
            shelfYOffset: 0.01
        )

        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let decoded = try decoder.decode(DuoProject.self, from: encoder.encode(project))

        #expect(decoded.cover == project.cover)
        #expect(decoded.inside == project.inside)
        #expect(decoded.schemaVersion == DuoProject.currentSchemaVersion)
    }

    @Test func insideStateClampsValues() {
        let state = InsideState(homeDimming: 2, shelfYOffset: -1)
        #expect(state.homeDimming == InsideState.dimmingRange.upperBound)
        #expect(state.shelfYOffset == InsideState.shelfOffsetRange.lowerBound)
    }

    @Test func referencedAssetsIncludeBothLayers() {
        var project = DuoProject(name: "Test")
        project.cover = [CanvasElement(content: .photo(PhotoContent(assetName: "front.jpg", aspectRatio: 1)))]
        project.inside.decorItems = [CanvasElement(content: .photo(PhotoContent(assetName: "back.jpg", aspectRatio: 1)))]
        #expect(project.referencedAssetNames == ["front.jpg", "back.jpg"])
    }

    @Test func stickerCatalogIDsAreUnique() {
        let ids = StickerCatalog.all.map(\.id)
        #expect(Set(ids).count == ids.count)
        #expect(StickerCatalog.definition(for: "couple.heart") != nil)
        #expect(StickerCatalog.all.count == 36)
        for collection in StickerCollection.allCases {
            #expect(StickerCatalog.stickers(in: collection).count == 9)
        }
    }

    #if canImport(AppKit)
    @Test func everyStickerArtworkExistsInBundle() {
        for sticker in StickerCatalog.all {
            guard let name = sticker.assetName else { continue }
            #expect(Bundle.module.image(forResource: name) != nil, "Missing artwork \(name)")
        }
    }

    @Test func everySeamlessTextureExistsInBundle() {
        for texture in TextureAsset.allCases {
            #expect(Bundle.module.image(forResource: texture.rawValue) != nil, "Missing texture \(texture.rawValue)")
        }
    }

    @Test func everyBackdropExistsInBundle() {
        for name in BackdropCatalog.allAssetNames {
            #expect(Bundle.module.image(forResource: name) != nil, "Missing backdrop \(name)")
        }
    }
    #endif
}

@Suite("Undo history")
struct UndoHistoryTests {
    @Test func undoAndRedoRestoreStates() {
        var history = UndoHistory<Int>()
        history.record(1)
        history.record(2)
        #expect(history.undo(from: 3) == 2)
        #expect(history.undo(from: 2) == 1)
        #expect(history.undo(from: 1) == nil)
        #expect(history.redo(from: 1) == 2)
        #expect(history.redo(from: 2) == 3)
        #expect(!history.canRedo)
    }

    @Test func recordingClearsRedo() {
        var history = UndoHistory<Int>()
        history.record(1)
        _ = history.undo(from: 2)
        #expect(history.canRedo)
        history.record(1)
        #expect(!history.canRedo)
    }

    @Test func historyRespectsLimit() {
        var history = UndoHistory<Int>(limit: 3)
        for value in 0..<10 { history.record(value) }
        #expect(history.undoStack == [7, 8, 9])
    }

    @Test func duplicateConsecutiveStatesAreSkipped() {
        var history = UndoHistory<Int>()
        history.record(1)
        history.record(1)
        #expect(history.undoStack == [1])
    }
}

@Suite("Shelf layout")
struct ShelfLayoutTests {
    let grid = DeviceProfile.iPhoneStandard.insideScreen.homeGrid

    @Test func oneShelfPerRowInIncreasingOrder() {
        let surfaces = ShelfLayout.shelfSurfaces(for: grid, mode: .standard)
        #expect(surfaces.count == grid.rows)
        #expect(zip(surfaces, surfaces.dropFirst()).allSatisfy { $0 < $1 })
        #expect(surfaces.allSatisfy { $0 > 0 && $0 < grid.dockTop })
    }

    @Test func offsetShiftsEveryShelf() {
        let base = ShelfLayout.shelfSurfaces(for: grid, mode: .standard)
        let shifted = ShelfLayout.shelfSurfaces(for: grid, mode: .standard, offset: 0.01)
        for (a, b) in zip(base, shifted) {
            #expect(abs((b - a) - 0.01) < 1e-9)
        }
    }

    @Test func shelvesSitBelowIconsInBothModes() {
        for mode in IconGridMode.allCases {
            let surfaces = ShelfLayout.shelfSurfaces(for: grid, mode: mode)
            for (row, surface) in surfaces.enumerated() {
                let iconBottom = grid.firstRowTop + Double(row) * grid.rowPitch + grid.iconHeight
                #expect(surface > iconBottom)
            }
        }
    }

    @Test func everyProfileProducesValidShelves() {
        for profile in DeviceProfile.all {
            for layer in CanvasLayer.allCases {
                let screen = profile.screen(for: layer)
                let surfaces = ShelfLayout.shelfSurfaces(for: screen.homeGrid, mode: .large)
                #expect(surfaces.last ?? 1 < screen.homeGrid.dockTop, "\(profile.id) \(layer)")
            }
        }
    }
}

@Suite("Pro gate")
struct ProGateTests {
    @Test func freeProjectNeedsNoPurchaseForStills() {
        #expect(!ProGate.requiresPro(ProjectPresets.starter(skin: .creamWhite), quality: .stillImages))
    }

    @Test func spatial3DIsFreeButNeedsIOS26() {
        #expect(!ProGate.requiresPro(ProjectPresets.starter(skin: .creamWhite), quality: .spatial3D))
        #expect(!ExportQuality.spatial3D.isAvailable(onMajorOSVersion: 18))
        #expect(ExportQuality.spatial3D.isAvailable(onMajorOSVersion: 26))
        #expect(ExportQuality.stillImages.isAvailable(onMajorOSVersion: 17))
    }

    @Test func livePhotoAlwaysNeedsPro() {
        #expect(ProGate.requiresPro(ProjectPresets.starter(skin: .creamWhite), quality: .livePhoto))
    }

    @Test func showcaseDensityReturnsSpaciousShelves() {
        let grid = DeviceProfile.iPhoneStandard.insideScreen.homeGrid
        let showcase = ShelfLayout.shelfSurfaces(for: grid, mode: .standard, density: .showcase)
        let full = ShelfLayout.shelfSurfaces(for: grid, mode: .standard, density: .appGrid)
        #expect(showcase.count == 3)
        #expect(full.count == 6)
    }

    @Test func proSkinOrStickerNeedsPro() {
        #expect(ProGate.requiresPro(ProjectPresets.starter(skin: .gold24k), quality: .stillImages))
        var project = ProjectPresets.starter()
        project.inside.decorItems = [CanvasElement(content: .sticker(StickerContent(stickerID: "retro.crown")))]
        #expect(ProGate.requiresPro(project, quality: .stillImages))
    }
}

@Suite("File project store")
struct FileProjectStoreTests {
    private func makeStore() -> FileProjectStore {
        let root = FileManager.default.temporaryDirectory.appending(path: "DuoShelfTests-\(UUID().uuidString)")
        return FileProjectStore(rootURL: root)
    }

    @Test func savesListsAndDeletesProjects() async throws {
        let store = makeStore()
        var older = DuoProject(name: "Older")
        older.updatedAt = Date(timeIntervalSince1970: 1_000)
        var newer = DuoProject(name: "Newer")
        newer.updatedAt = Date(timeIntervalSince1970: 2_000)
        try await store.save(older)
        try await store.save(newer)

        let listed = try await store.listProjects()
        #expect(listed.map(\.name) == ["Newer", "Older"])

        try await store.delete(projectID: older.id)
        #expect(try await store.listProjects().map(\.id) == [newer.id])
    }

    @Test func unreferencedAssetsAreRemovedOnSave() async throws {
        let store = makeStore()
        var project = DuoProject(name: "Photos")
        let kept = try await store.saveAsset(Data([1]), fileExtension: "jpg", projectID: project.id)
        let dropped = try await store.saveAsset(Data([2]), fileExtension: "jpg", projectID: project.id)
        project.cover = [CanvasElement(content: .photo(PhotoContent(assetName: kept, aspectRatio: 1)))]
        try await store.save(project)

        let fm = FileManager.default
        #expect(fm.fileExists(atPath: store.assetURL(named: kept, projectID: project.id).path(percentEncoded: false)))
        #expect(!fm.fileExists(atPath: store.assetURL(named: dropped, projectID: project.id).path(percentEncoded: false)))
    }

    @Test func emptyStoreListsNothing() async throws {
        #expect(try await makeStore().listProjects().isEmpty)
    }
}

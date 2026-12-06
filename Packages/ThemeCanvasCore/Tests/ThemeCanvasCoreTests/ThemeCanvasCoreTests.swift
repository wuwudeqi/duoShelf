import CoreGraphics
import Foundation
import ImageIO
import Testing
import UniformTypeIdentifiers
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

@Suite("ThemePack & presets")
struct ThemePackTests {
    @Test func allThreeThemePacksDecodeFromBundle() async throws {
        let packs = try await BundledThemePackProvider.shared.loadPacks()
        #expect(packs.map(\.id) == ["shelf", "retro-fridge", "tokyo-desk"])
        #expect(ProjectPresets.packs.map(\.id) == packs.map(\.id))

        let shelf = try #require(packs.first { $0.id == "shelf" })
        #expect(!shelf.isPro)
        #expect(shelf.releaseTier == "V1.0")
        #expect(Set(shelf.skins.map(\.baseSkinID)) == Set(SkinID.allCases))
        #expect(shelf.presets.count == 24)

        let fridge = try #require(packs.first { $0.id == "retro-fridge" })
        #expect(fridge.isPro && fridge.releaseTier == "V1.1")
        #expect(fridge.presets.count == 3)
        #expect(!fridge.stickerTags.isEmpty)

        let tokyo = try #require(packs.first { $0.id == "tokyo-desk" })
        #expect(tokyo.isPro && tokyo.releaseTier == "V1.2")
        #expect(tokyo.presets.count == 3)
        #expect(!tokyo.stickerTags.isEmpty)

        let allPresetIDs = packs.flatMap(\.presets).map(\.id)
        #expect(Set(allPresetIDs).count == allPresetIDs.count)

        let validStickerIDs = Set(StickerCatalog.all.map(\.id))
        for pack in packs {
            for skin in pack.skins {
                #expect(skin.palette.doorBaseHex.hasPrefix("#"))
                #expect(skin.palette.ledGlowHex.hasPrefix("#"))
            }
            for preset in pack.presets {
                #expect(!preset.cover.isEmpty)
                #expect(!preset.inside.decorItems.isEmpty)
                for element in preset.cover + preset.inside.decorItems {
                    if case let .sticker(sticker) = element.content {
                        #expect(validStickerIDs.contains(sticker.stickerID), "Unknown sticker \(sticker.stickerID)")
                    }
                }
            }
        }
    }

    @Test func everySkinHasThreeToFivePresetsAndFreeDefaultStarter() {
        #expect(ProjectPresets.allPresets.count == 30)
        for skin in SkinID.allCases {
            let list = ProjectPresets.presets(for: skin)
            #expect((3...5).contains(list.count), "Expected 3-5 presets for \(skin), got \(list.count)")
            #expect(list.contains { $0.isDefault })
            #expect(list.allSatisfy { $0.baseSkin == skin })
            if !skin.isPro {
                for preset in list {
                    #expect(!ProGate.requiresPro(preset.makeProject(), quality: .stillImages))
                }
            }
        }

        let starterA = ProjectPresets.starter()
        let starterB = ProjectPresets.starter()
        #expect(starterA.skin == .creamWhite)
        #expect(!ProGate.requiresPro(starterA, quality: .stillImages))
        #expect(starterA.id != starterB.id)
        #expect(starterA.cover.first?.id != starterB.cover.first?.id)
    }

    @Test func packLookupErrorsAndLocalization() async throws {
        let provider = BundledThemePackProvider.shared
        let fridge = try await provider.pack(id: "retro-fridge")
        #expect(fridge.localizedName(for: Locale(identifier: "zh_CN")) == "复古薄荷冰箱")
        #expect(fridge.localizedName(for: Locale(identifier: "zh_TW")) == "復古薄荷冰箱")
        #expect(fridge.localizedName(for: Locale(identifier: "ja_JP")) == "レトロミント冷蔵庫")
        #expect(fridge.localizedName(for: Locale(identifier: "ko_KR")) == "레트로 민트 냉장고")

        await #expect(throws: ThemePackError.packNotFound("does-not-exist")) {
            _ = try await provider.pack(id: "does-not-exist")
        }
    }
}

@Suite("Feature flags & sticker generation")
struct FeatureFlagsAndStickerGeneratorTests {
    @Test func featureFlagDefaultsAndOverrides() async {
        let service = LocalFeatureFlagService(overrides: [.cloudSync: true])
        #expect(await service.isEnabled(.spatial3DExport))
        #expect(await service.isEnabled(.cloudSync))
        #expect(!(await service.isEnabled(.aiStickerGeneration)))

        await service.setOverride(false, for: .livePhotoExport)
        #expect(!(await service.isEnabled(.livePhotoExport)))
        let all = await service.allFlags()
        #expect(all.count == FeatureFlag.allCases.count)

        await service.resetOverrides()
        #expect(await service.isEnabled(.livePhotoExport))
        #expect(!(await service.isEnabled(.cloudSync)))
    }

    @Test func localStubStickerGeneratorMatchesAndValidates() async throws {
        let freeStub = LocalStubStickerGenerator(allowProCatalogMatches: false)
        let generator: any StickerGenerator = freeStub
        #expect(await generator.isAvailable)

        let coffee = try await freeStub.generate(StickerGenerationRequest(prompt: "Iced coffee cup"))
        #expect(coffee.stickerID == "desk.coffee")
        #expect(coffee.isStub && coffee.fallbackAssetName != nil)

        let vinylOnFree = try await freeStub.generate(StickerGenerationRequest(prompt: "vinyl record", preferredCollection: .retro))
        #expect(StickerCatalog.definition(for: vinylOnFree.stickerID)?.isPro == false)

        let proStub = LocalStubStickerGenerator(allowProCatalogMatches: true)
        let vinylOnPro = try await proStub.generate(StickerGenerationRequest(prompt: "vinyl record"))
        #expect(vinylOnPro.stickerID == "desk.vinyl")

        await #expect(throws: StickerGenerationError.emptyPrompt) {
            _ = try await freeStub.generate(StickerGenerationRequest(prompt: "   \n "))
        }
    }
}

@Suite("Widgets & shared todos")
struct WidgetAndTodoTests {
    @Test func legacyNoteContentDecodesWithoutTodosKey() throws {
        let legacyJSON = Data(#"{"paper":"kraft","fastener":"tape","text":"Legacy note","strokes":[]}"#.utf8)
        let decoded = try JSONDecoder().decode(NoteContent.self, from: legacyJSON)
        #expect(decoded.paper == .kraft)
        #expect(decoded.fastener == .tape)
        #expect(decoded.text == "Legacy note")
        #expect(decoded.todos.isEmpty)

        let modern = NoteContent(
            paper: .grid,
            fastener: .magnet,
            text: "Tasks",
            todos: [NoteTodoItem(text: "Ship V1.1", isCompleted: false)]
        )
        let roundTripped = try JSONDecoder().decode(NoteContent.self, from: JSONEncoder().encode(modern))
        #expect(roundTripped == modern)
    }

    @Test func atomicToggleTodoPersistsAndSyncsWidgetSnapshot() async throws {
        let root = FileManager.default.temporaryDirectory.appending(path: "DuoShelfTodoTests-\(UUID().uuidString)")
        let store = FileProjectStore(rootURL: root)

        let todo = NoteTodoItem(text: "Matcha latte", isCompleted: false)
        let noteElement = CanvasElement(content: .note(NoteContent(text: "Morning", todos: [todo])))
        let project = DuoProject(name: "Widget Test", skin: .creamWhite, inside: InsideState(decorItems: [noteElement]))
        try await store.save(project)

        let snapshot = WidgetSharedSnapshot.make(from: project, device: .iPhone15ProMax, includeOuterHomeBase: true)
        try await store.saveWidgetSnapshot(snapshot)
        #expect(store.cleanInsideBaseURL(projectID: project.id).lastPathComponent == "clean_inside_base.jpg")
        #expect(store.cleanOuterHomeBaseURL(projectID: project.id).lastPathComponent == "clean_outer_home_base.jpg")

        let toggled = try await store.toggleTodo(projectID: project.id, elementID: noteElement.id, todoID: todo.id)
        guard case let .note(updatedNote) = toggled.inside.decorItems.first?.content else {
            Issue.record("Expected note element")
            return
        }
        #expect(updatedNote.todos.first?.isCompleted == true)

        let reloadedProject = try #require(try await store.loadProject(id: project.id))
        #expect(reloadedProject.inside.decorItems == toggled.inside.decorItems)

        let reloadedSnapshot = try #require(try await store.loadWidgetSnapshot())
        #expect(reloadedSnapshot.note?.todos.first?.isCompleted == true)

        let missingID = UUID()
        await #expect(throws: ProjectStoreError.todoNotFound(missingID)) {
            _ = try await store.toggleTodo(projectID: project.id, elementID: noteElement.id, todoID: missingID)
        }
    }

    @Test func widgetSnapshotRoundTripAndCropRects() async throws {
        let root = FileManager.default.temporaryDirectory.appending(path: "DuoShelfWidgetTests-\(UUID().uuidString)")
        let store = FileProjectStore(rootURL: root)
        #expect(try await store.loadWidgetSnapshot() == nil)

        let project = ProjectPresets.starter(skin: .creamWhite)
        let snapshot = WidgetSharedSnapshot.make(from: project, device: .iPhoneDuo, includeOuterHomeBase: true)
        try await store.saveWidgetSnapshot(snapshot)
        let loaded = try #require(try await store.loadWidgetSnapshot())
        #expect(loaded.projectID == project.id)
        #expect(loaded.deviceProfile == .iPhoneDuo)

        for device in DeviceProfile.all {
            for useOuter in [false, true] {
                for slot in WidgetSlotPosition.allCases {
                    let rect = slot.cropRect(for: device, useOuterScreen: useOuter)
                    #expect(rect.minX >= 0 && rect.minY >= 0 && rect.maxX <= 1.000_001 && rect.maxY <= 1.000_001)
                    #expect(rect.width > 0 && rect.height > 0)
                }
                let topL = WidgetSlotPosition.topLeft.cropRect(for: device, useOuterScreen: useOuter)
                let topR = WidgetSlotPosition.topRight.cropRect(for: device, useOuterScreen: useOuter)
                let topW = WidgetSlotPosition.topWide.cropRect(for: device, useOuterScreen: useOuter)
                let midL = WidgetSlotPosition.middleLeft.cropRect(for: device, useOuterScreen: useOuter)
                let botL = WidgetSlotPosition.bottomLeft.cropRect(for: device, useOuterScreen: useOuter)
                #expect(topL.maxX < topR.minX)
                #expect(topW.width > topL.width * 1.8)
                #expect(topL.minY < midL.minY && midL.minY < botL.minY)
            }
        }
    }
}

@Suite("Live Photo metadata & calibration")
struct LivePhotoAndCalibrationTests {
    @Test func livePhotoConstantsAndZeroJumpSweepCurve() {
        #expect(LivePhotoMetadataSpec.makerAppleAssetIdentifierKey == "17")
        #expect(LivePhotoMetadataSpec.quickTimeContentIdentifierKey == "com.apple.quicktime.content.identifier")
        #expect(LivePhotoMetadataSpec.stillImageTimeKey == "com.apple.quicktime.still-image-time")
        #expect(LivePhotoMetadataSpec.targetFPS == 60)
        #expect(LivePhotoMetadataSpec.durationSeconds == 1.8)
        #expect(LivePhotoMetadataSpec.frameCount == 108)

        for invalid in [-1.0, -0.001, 0.0, 1.0, 1.001, 2.0, .nan, .infinity] {
            #expect(LiveSweepCurve.intensity(at: invalid) == 0.0)
        }
        #expect(abs(LiveSweepCurve.intensity(at: 0.5) - 1.0) < 1e-12)
        #expect(abs(LiveSweepCurve.intensity(at: 0.25) - LiveSweepCurve.intensity(at: 0.75)) < 1e-12)
        #expect(LivePhotoMetadataValidator.validateZeroJumpCurve())

        for profile in DeviceProfile.all {
            let size = LivePhotoMetadataSpec.videoPixelSize(for: profile.coverScreen)
            #expect(Int(size.width).isMultiple(of: 2) && Int(size.height).isMultiple(of: 2))
        }
    }

    @Test func livePhotoMetadataValidatorReadsImageIOStillFile() throws {
        let expectedID = UUID().uuidString
        let url = FileManager.default.temporaryDirectory.appending(path: "duoshelf_meta_\(expectedID).jpg")
        defer { try? FileManager.default.removeItem(at: url) }

        let ctx = try #require(CGContext(
            data: nil, width: 8, height: 8, bitsPerComponent: 8, bytesPerRow: 32,
            space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ))
        let cgImage = try #require(ctx.makeImage())
        let dest = try #require(CGImageDestinationCreateWithURL(url as CFURL, UTType.jpeg.identifier as CFString, 1, nil))
        let props: [CFString: Any] = [
            kCGImagePropertyMakerAppleDictionary: [LivePhotoMetadataSpec.makerAppleAssetIdentifierKey: expectedID],
        ]
        CGImageDestinationAddImage(dest, cgImage, props as CFDictionary)
        #expect(CGImageDestinationFinalize(dest))

        #expect(LivePhotoMetadataValidator.extractStillAssetIdentifier(from: url) == expectedID)
        let ok = LivePhotoMetadataValidator.validatePair(
            stillURL: url, movieContentIdentifier: expectedID, hasStillImageTimeTrack: true
        )
        #expect(ok.isValid && ok.issues.isEmpty)

        let bad = LivePhotoMetadataValidator.validatePair(
            stillURL: url, movieContentIdentifier: "OTHER-ID", hasStillImageTimeTrack: false
        )
        #expect(!bad.isValid)
        #expect(bad.issues.contains(.mismatchedAssetIdentifier))
        #expect(bad.issues.contains(.missingStillImageTimeTrack))
    }

    @Test func deviceProfileDetectMatchesAllDevicesAndOrientations() {
        #expect(DeviceProfile.detect(screenSizeInPixels: CGSize(width: 1290, height: 2796)) == .iPhone15ProMax)
        #expect(DeviceProfile.detect(screenSizeInPixels: CGSize(width: 2796, height: 1290)) == .iPhone15ProMax)
        #expect(DeviceProfile.detect(screenSizeInPixels: CGSize(width: 1179, height: 2556)) == .iPhoneStandard)
        #expect(DeviceProfile.detect(screenSizeInPixels: CGSize(width: 1320, height: 2868)) == .iPhoneMax)
        #expect(DeviceProfile.detect(screenSizeInPixels: CGSize(width: 1398, height: 2034)) == .iPhoneDuo)
        #expect(DeviceProfile.detect(screenSizeInPixels: CGSize(width: 2853, height: 2007)) == .iPhoneDuo)
        #expect(DeviceProfile.detect(screenSizeInPixels: CGSize(width: 2007, height: 2853)) == .iPhoneDuo)
        #expect(!DeviceProfile.isUnfoldedDuo(screenSizeInPixels: CGSize(width: 1398, height: 2034)))
        #expect(DeviceProfile.isUnfoldedDuo(screenSizeInPixels: CGSize(width: 2853, height: 2007)))
        #expect(DeviceProfile.detect(screenSizeInPixels: .zero) == .iPhone15ProMax)
    }

    @Test func calibrationGridSpecCoversAllProfilesIncludingDuo() {
        let specs = CalibrationGridSpec.allDisplaySpecs
        #expect(specs.count == 5)

        let duoOuter = CalibrationGridSpec.make(for: .iPhoneDuo, layer: .cover)
        #expect(duoOuter.pixelWidth == 1398 && duoOuter.pixelHeight == 2034)
        #expect(duoOuter.centerFoldAxisX == nil)

        let duoUnfolded = CalibrationGridSpec.make(for: .iPhoneDuo, layer: .inside)
        #expect(duoUnfolded.pixelWidth == 2853 && duoUnfolded.pixelHeight == 2007)
        #expect(duoUnfolded.centerFoldAxisX == 0.5)

        for spec in specs {
            #expect(spec.horizontalLines.count == 9)
            #expect(spec.verticalLines.count == 9)
            #expect(spec.horizontalLines.first?.percentage == 10 && spec.horizontalLines.last?.percentage == 90)
            #expect(spec.dynamicIslandCutout.maxY < spec.clockSafeZone.minY)
            #expect(spec.clockSafeZone.maxY < spec.bottomControlsSafeZone.minY)
            #expect(spec.standardIconShelfYs.last ?? 1 < spec.dockSurfaceY)
            #expect(spec.largeIconShelfYs.last ?? 1 < spec.dockSurfaceY)
        }
    }
}

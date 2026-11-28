import Foundation
import Observation
import os
import ThemeCanvasCore
import UIKit

/// What the inside layer currently shows while editing.
enum InsideMode: String, CaseIterable, Identifiable {
    /// The clean home screen scene that gets exported.
    case homeScene
    /// The prop shelf: pick stickers and send them to the cover.
    case propShelf

    var id: Self { self }
}

/// Editing session for one project.
@MainActor
@Observable
final class EditorModel {
    private(set) var project: DuoProject
    var activeLayer: CanvasLayer = .cover
    var insideMode: InsideMode = .homeScene
    var selectedElementID: UUID?
    var device: DeviceProfile = .iPhone15ProMax
    /// Increments on every committed change; drives haptic feedback.
    private(set) var changeCount = 0

    private var history = UndoHistory<DuoProject>()
    private let library: ProjectLibrary
    private var saveTask: Task<Void, Never>?
    private let logger = Logger(subsystem: "app.duoshelf", category: "Editor")

    init(project: DuoProject, library: ProjectLibrary) {
        self.project = project
        self.library = library
    }

    var canUndo: Bool { history.canUndo }
    var canRedo: Bool { history.canRedo }

    func elements(in layer: CanvasLayer) -> [CanvasElement] {
        project.elements(in: layer)
    }

    func assetURL(named name: String) -> URL {
        library.store.assetURL(named: name, projectID: project.id)
    }

    // MARK: - Layer navigation

    func toggleLayer() {
        activeLayer = activeLayer == .cover ? .inside : .cover
        selectedElementID = nil
    }

    /// The layer new items go to: the cover, or the home scene decorations.
    var insertionLayer: CanvasLayer {
        activeLayer == .inside && insideMode == .homeScene ? .inside : .cover
    }

    // MARK: - Element editing

    /// Spots below the lock screen clock where new items land, cycled so
    /// consecutive additions don't pile up on top of each other.
    private static let spawnSlots: [NormPoint] = [
        NormPoint(x: 0.30, y: 0.45), NormPoint(x: 0.70, y: 0.42),
        NormPoint(x: 0.35, y: 0.70), NormPoint(x: 0.68, y: 0.68),
        NormPoint(x: 0.50, y: 0.56), NormPoint(x: 0.25, y: 0.86),
        NormPoint(x: 0.74, y: 0.86),
    ]

    func add(_ content: ElementContent, to layer: CanvasLayer? = nil) {
        let target = layer ?? insertionLayer
        let existing = elements(in: target)
        let slot = Self.spawnSlots[existing.count % Self.spawnSlots.count]
        let element = CanvasElement(
            content: content,
            transform: ElementTransform(
                center: NormPoint(x: slot.x + Double.random(in: -0.03...0.03), y: slot.y + Double.random(in: -0.03...0.03)),
                rotation: Double.random(in: -0.12...0.12)
            ),
            baseWidth: target == .inside ? content.defaultBaseWidth * 0.7 : nil
        )
        mutate { $0.setElements(existing + [element], in: target) }
        selectedElementID = element.id
    }

    /// Picks a sticker from the prop shelf: it flies onto the cover door.
    func sendStickerToCover(_ stickerID: String) {
        add(.sticker(StickerContent(stickerID: stickerID)), to: .cover)
        activeLayer = .cover
    }

    func addPhoto(data: Data) async {
        guard let prepared = PhotoPreparer.prepare(data) else {
            logger.error("Could not decode imported photo")
            return
        }
        do {
            let name = try await library.store.saveAsset(prepared.jpeg, fileExtension: "jpg", projectID: project.id)
            add(.photo(PhotoContent(assetName: name, frame: .polaroid, aspectRatio: prepared.aspectRatio)))
        } catch {
            logger.error("Failed to save photo: \(error.localizedDescription)")
        }
    }

    func updateTransform(of id: UUID, to transform: ElementTransform) {
        updateElement(id) { $0.transform = transform }
    }

    func updateContent(of id: UUID, to content: ElementContent) {
        updateElement(id) { $0.content = content }
    }

    func delete(_ id: UUID) {
        for layer in CanvasLayer.allCases where elements(in: layer).contains(where: { $0.id == id }) {
            mutate { $0.setElements($0.elements(in: layer).filter { $0.id != id }, in: layer) }
        }
        if selectedElementID == id { selectedElementID = nil }
    }

    func bringToFront(_ id: UUID) {
        for layer in CanvasLayer.allCases {
            var items = elements(in: layer)
            guard let index = items.firstIndex(where: { $0.id == id }), index != items.count - 1 else { continue }
            let element = items.remove(at: index)
            items.append(element)
            mutate { $0.setElements(items, in: layer) }
        }
    }

    func element(withID id: UUID) -> CanvasElement? {
        (project.cover + project.inside.decorItems).first { $0.id == id }
    }

    // MARK: - Project settings

    func setSkin(_ skin: SkinID) {
        guard skin != project.skin else { return }
        mutate { $0.skin = skin }
    }

    /// Swaps Pro content for free content so the work can be saved without
    /// purchasing. Undoable.
    func convertToFreeVersion() {
        let isFree: (CanvasElement) -> Bool = { element in
            guard case let .sticker(sticker) = element.content else { return true }
            return !(StickerCatalog.definition(for: sticker.stickerID)?.isPro ?? false)
        }
        mutate { project in
            if project.skin.isPro { project.skin = .creamWhite }
            project.cover = project.cover.filter(isFree)
            project.inside.decorItems = project.inside.decorItems.filter(isFree)
        }
    }

    func setIconGridMode(_ mode: IconGridMode) {
        mutate { $0.inside.iconGridMode = mode }
    }

    func setShelfDensity(_ density: ShelfDensity) {
        mutate { $0.inside.shelfDensity = density }
    }

    func setShelfOffset(_ offset: Double) {
        mutate(recordUndo: false) { $0.inside.shelfYOffset = offset }
    }

    func setHomeDimming(_ dimming: Double) {
        mutate(recordUndo: false) { $0.inside.homeDimming = dimming }
    }

    /// Records an undo step before a continuous adjustment (slider drag) begins.
    func beginContinuousChange() {
        history.record(project)
    }

    // MARK: - Undo / redo

    func undo() {
        guard let previous = history.undo(from: project) else { return }
        apply(previous)
    }

    func redo() {
        guard let next = history.redo(from: project) else { return }
        apply(next)
    }

    // MARK: - Persistence

    /// Saves immediately, e.g. before switching projects.
    func flushSave() {
        saveTask?.cancel()
        let snapshot = project
        Task { await library.save(snapshot) }
    }

    // MARK: - Private

    private func updateElement(_ id: UUID, _ change: (inout CanvasElement) -> Void) {
        for layer in CanvasLayer.allCases {
            var items = elements(in: layer)
            guard let index = items.firstIndex(where: { $0.id == id }) else { continue }
            change(&items[index])
            guard items != elements(in: layer) else { return }
            mutate { $0.setElements(items, in: layer) }
            return
        }
    }

    private func mutate(recordUndo: Bool = true, _ change: (inout DuoProject) -> Void) {
        var updated = project
        change(&updated)
        guard updated != project else { return }
        if recordUndo { history.record(project) }
        updated.updatedAt = Date()
        project = updated
        changeCount += 1
        scheduleSave()
    }

    private func apply(_ snapshot: DuoProject) {
        project = snapshot
        project.updatedAt = Date()
        if let selectedElementID, element(withID: selectedElementID) == nil {
            self.selectedElementID = nil
        }
        changeCount += 1
        scheduleSave()
    }

    private func scheduleSave() {
        saveTask?.cancel()
        let snapshot = project
        saveTask = Task { [library] in
            try? await Task.sleep(for: .milliseconds(600))
            guard !Task.isCancelled else { return }
            await library.save(snapshot)
        }
    }
}

/// Downscales and compresses imported photos before storing them.
enum PhotoPreparer {
    static let maxPixelLength: CGFloat = 2048

    struct Prepared {
        let jpeg: Data
        let aspectRatio: Double
    }

    static func prepare(_ data: Data) -> Prepared? {
        guard let image = UIImage(data: data), image.size.width > 0, image.size.height > 0 else { return nil }
        let longest = max(image.size.width, image.size.height)
        let scale = min(1, maxPixelLength / longest)
        let target = CGSize(width: image.size.width * scale, height: image.size.height * scale)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let resized = UIGraphicsImageRenderer(size: target, format: format).image { _ in
            image.draw(in: CGRect(origin: .zero, size: target))
        }
        guard let jpeg = resized.jpegData(compressionQuality: 0.85) else { return nil }
        return Prepared(jpeg: jpeg, aspectRatio: target.width / target.height)
    }
}

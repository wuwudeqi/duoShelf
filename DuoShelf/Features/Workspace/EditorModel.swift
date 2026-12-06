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

/// Visual state driving the spring fly-in arc when sending a sticker from Prop Shelf to Cover.
struct FlyingStickerEffect: Identifiable, Equatable {
    let id = UUID()
    let stickerID: String
    let startPoint: NormPoint
    let endPoint: NormPoint
}

/// Transient feedback banner displayed at the top of the workspace.
struct WorkspaceToast: Identifiable, Equatable {
    enum Kind: Equatable {
        case returnedToPropLibrary
        case stickerSentToCover
        case presetApplied(String)
        case photoReplaced
    }

    let id = UUID()
    let kind: Kind
}

/// Resolves the physical device profile from the active window scene bounds.
@MainActor
enum DeviceProfileDetector {
    static func detectCurrentDevice() -> DeviceProfile {
        guard let pixelSize = currentScreenPixelSize() else {
            return .iPhone15ProMax
        }
        return DeviceProfile.detect(screenSizeInPixels: pixelSize)
    }

    static func currentScreenBounds() -> CGSize? {
        activeWindowScene()?.screen.bounds.size
    }

    static func currentScreenPixelSize() -> CGSize? {
        activeWindowScene()?.screen.nativeBounds.size
    }

    private static func activeWindowScene() -> UIWindowScene? {
        let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        return scenes.first { $0.activationState == .foregroundActive } ?? scenes.first
    }
}

/// Editing session for one project.
@MainActor
@Observable
final class EditorModel {
    private(set) var project: DuoProject
    var activeLayer: CanvasLayer = .cover
    var insideMode: InsideMode = .homeScene
    var selectedElementID: UUID?
    var device: DeviceProfile
    var hasManualDeviceOverride = false
    /// Increments on every committed change; drives haptic feedback.
    private(set) var changeCount = 0
    /// Increments on fly-back removal for dedicated haptic feedback.
    private(set) var flyBackTrigger = 0
    /// Brief landing pulse highlight on an element flown onto Cover.
    private(set) var recentlyLandedElementID: UUID?
    /// Active spring fly-in arc visual from Prop Shelf onto Cover.
    private(set) var activeFlyIn: FlyingStickerEffect?
    /// Cover elements currently performing a fly-back animation before removal.
    private(set) var dismissingElementIDs: Set<UUID> = []
    /// Subtle workspace feedback toast.
    private(set) var toast: WorkspaceToast?

    private var history = UndoHistory<DuoProject>()
    private let library: ProjectLibrary
    private var saveTask: Task<Void, Never>?
    private var flyInTask: Task<Void, Never>?
    private var landingPulseTask: Task<Void, Never>?
    private var toastTask: Task<Void, Never>?
    private let logger = Logger(subsystem: "app.duoshelf", category: "Editor")

    init(project: DuoProject, library: ProjectLibrary, initialDevice: DeviceProfile? = nil) {
        self.project = project
        self.library = library
        let resolvedDevice = initialDevice ?? DeviceProfileDetector.detectCurrentDevice()
        self.device = resolvedDevice
        if initialDevice == nil,
           let pixels = DeviceProfileDetector.currentScreenPixelSize(),
           DeviceProfile.isUnfoldedDuo(screenSizeInPixels: pixels) {
            self.activeLayer = .inside
        }
    }

    var canUndo: Bool { history.canUndo }
    var canRedo: Bool { history.canRedo }

    func elements(in layer: CanvasLayer) -> [CanvasElement] {
        project.elements(in: layer)
    }

    func assetURL(named name: String) -> URL {
        library.store.assetURL(named: name, projectID: project.id)
    }

    // MARK: - Device & Layer navigation

    func selectDevice(_ profile: DeviceProfile) {
        guard profile != device else { return }
        device = profile
        hasManualDeviceOverride = true
        syncWidgetAfterExport()
    }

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

    @discardableResult
    func add(_ content: ElementContent, to layer: CanvasLayer? = nil) -> UUID {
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
        return element.id
    }

    /// Picks a sticker from the prop shelf: it flies smoothly onto the cover door
    /// with a spring arc and brief landing highlight.
    func sendStickerToCover(_ stickerID: String, from origin: NormPoint? = nil) {
        let addedID = add(.sticker(StickerContent(stickerID: stickerID)), to: .cover)
        let destination = element(withID: addedID)?.transform.center ?? NormPoint(x: 0.5, y: 0.56)
        activeFlyIn = FlyingStickerEffect(
            stickerID: stickerID,
            startPoint: origin ?? NormPoint(x: 0.5, y: 0.66),
            endPoint: destination
        )
        recentlyLandedElementID = addedID
        activeLayer = .cover
        showToast(.stickerSentToCover)

        flyInTask?.cancel()
        flyInTask = Task { [weak self] in
            try? await Task.sleep(for: .milliseconds(540))
            guard !Task.isCancelled else { return }
            self?.activeFlyIn = nil
        }

        landingPulseTask?.cancel()
        landingPulseTask = Task { [weak self] in
            try? await Task.sleep(for: .milliseconds(980))
            guard !Task.isCancelled else { return }
            if self?.recentlyLandedElementID == addedID {
                self?.recentlyLandedElementID = nil
            }
        }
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

    /// Swaps a photo's image asset while preserving its transform, base width, and frame style.
    func replacePhoto(of id: UUID, data: Data) async {
        guard let existing = element(withID: id), case var .photo(photo) = existing.content else { return }
        guard let prepared = PhotoPreparer.prepare(data) else {
            logger.error("Could not decode replacement photo")
            return
        }
        do {
            let name = try await library.store.saveAsset(prepared.jpeg, fileExtension: "jpg", projectID: project.id)
            photo.assetName = name
            photo.aspectRatio = prepared.aspectRatio
            updateContent(of: id, to: .photo(photo))
            showToast(.photoReplaced)
        } catch {
            logger.error("Failed to save replacement photo: \(error.localizedDescription)")
        }
    }

    func updateTransform(of id: UUID, to transform: ElementTransform) {
        updateElement(id) { $0.transform = transform }
    }

    func updateContent(of id: UUID, to content: ElementContent) {
        updateElement(id) { $0.content = content }
    }

    func toggleTodo(elementID: UUID, todoID: UUID) {
        updateElement(elementID) { element in
            guard case var .note(note) = element.content,
                  let index = note.todos.firstIndex(where: { $0.id == todoID })
            else { return }
            note.todos[index].isCompleted.toggle()
            element.content = .note(note)
        }
        flushSave()
    }

    func appendTodo(to elementID: UUID, text: String) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        updateElement(elementID) { element in
            guard case var .note(note) = element.content else { return }
            note.todos.append(NoteTodoItem(text: trimmed))
            element.content = .note(note)
        }
        flushSave()
    }

    func delete(_ id: UUID) {
        for layer in CanvasLayer.allCases where elements(in: layer).contains(where: { $0.id == id }) {
            mutate { $0.setElements($0.elements(in: layer).filter { $0.id != id }, in: layer) }
        }
        if selectedElementID == id { selectedElementID = nil }
    }

    /// Removes an element; when deleted from Cover, plays a brief shrink/arc
    /// fly-back-to-prop-library animation with haptic feedback and toast before removal.
    func deleteWithFeedback(_ id: UUID) {
        guard !dismissingElementIDs.contains(id) else { return }
        let isOnCover = project.cover.contains { $0.id == id }
        guard isOnCover else {
            delete(id)
            return
        }
        if selectedElementID == id { selectedElementID = nil }
        dismissingElementIDs.insert(id)
        flyBackTrigger += 1
        showToast(.returnedToPropLibrary)

        Task { [weak self] in
            try? await Task.sleep(for: .milliseconds(280))
            guard let self else { return }
            self.delete(id)
            self.dismissingElementIDs.remove(id)
        }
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

    func sendToBack(_ id: UUID) {
        for layer in CanvasLayer.allCases {
            var items = elements(in: layer)
            guard let index = items.firstIndex(where: { $0.id == id }), index != 0 else { continue }
            let element = items.remove(at: index)
            items.insert(element, at: 0)
            mutate { $0.setElements(items, in: layer) }
        }
    }

    func element(withID id: UUID) -> CanvasElement? {
        (project.cover + project.inside.decorItems).first { $0.id == id }
    }

    // MARK: - Project settings & presets

    func setSkin(_ skin: SkinID) {
        guard skin != project.skin else { return }
        mutate { $0.skin = skin }
    }

    /// Applies a ThemePack preset to the current work with full Undo support.
    func applyPreset(_ preset: ThemePackPresetSpec, locale: Locale = .current) {
        let generated = preset.makeProject(name: project.name)
        mutate { current in
            current.skin = generated.skin
            current.cover = generated.cover
            current.inside = generated.inside
        }
        selectedElementID = nil
        showToast(.presetApplied(preset.localizedName(for: locale)))
    }

    func rename(to rawName: String) {
        let trimmed = rawName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, trimmed != project.name else { return }
        mutate(recordUndo: false) { $0.name = trimmed }
        flushSave()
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

    // MARK: - Persistence & Widget Sync

    /// Saves immediately, e.g. before switching projects or backgrounding.
    func flushSave() {
        saveTask?.cancel()
        let snapshot = project
        let targetDevice = device
        Task { await library.save(snapshot, device: targetDevice) }
    }

    /// Refreshes the shared widget snapshot and WidgetKit timelines after export.
    func syncWidgetAfterExport() {
        let snapshot = project
        let targetDevice = device
        Task { await library.syncWidgetSnapshot(for: snapshot, device: targetDevice) }
    }

    /// Reloads the active project from disk when an external extension (such as
    /// a Home Screen widget todo toggle) updated `project.json` while inactive.
    func syncFromDiskIfNewer() async {
        guard let newer = await library.reloadProjectIfNewer(project) else { return }
        project = newer
        if let selectedElementID, element(withID: selectedElementID) == nil {
            self.selectedElementID = nil
        }
    }

    // MARK: - Private

    private func showToast(_ kind: WorkspaceToast.Kind) {
        let newToast = WorkspaceToast(kind: kind)
        toast = newToast
        toastTask?.cancel()
        toastTask = Task { [weak self] in
            try? await Task.sleep(for: .milliseconds(1900))
            guard !Task.isCancelled else { return }
            if self?.toast?.id == newToast.id {
                self?.toast = nil
            }
        }
    }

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
        let targetDevice = device
        saveTask = Task { [library] in
            try? await Task.sleep(for: .milliseconds(600))
            guard !Task.isCancelled else { return }
            await library.save(snapshot, device: targetDevice)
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

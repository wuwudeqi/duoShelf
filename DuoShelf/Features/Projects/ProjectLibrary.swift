import Foundation
import Observation
import os
import ThemeCanvasCore
import WidgetKit

/// All saved works, backed by a `ProjectStore`.
@MainActor
@Observable
final class ProjectLibrary {
    let store: any ProjectStore
    private(set) var projects: [DuoProject] = []
    private(set) var isLoaded = false

    private let logger = Logger(subsystem: "app.duoshelf", category: "ProjectLibrary")

    init(store: any ProjectStore) {
        self.store = store
    }

    func load() async {
        guard !isLoaded else { return }
        do {
            projects = try await store.listProjects()
        } catch {
            logger.error("Failed to list projects: \(error.localizedDescription)")
        }
        if projects.isEmpty {
            let starter = ProjectPresets.starter()
            projects = [starter]
            await persist(starter)
        }
        isLoaded = true
    }

    func save(_ project: DuoProject, device: DeviceProfile? = nil) async {
        upsertInMemory(project)
        await persist(project)
        if let device {
            await syncWidgetSnapshot(for: project, device: device)
        }
    }

    func syncWidgetSnapshot(
        for project: DuoProject,
        device: DeviceProfile,
        includeOuterHomeBase: Bool? = nil
    ) async {
        let outerURL = StorageLocation.cleanOuterHomeBaseURL(
            projectID: project.id,
            appGroupID: AppEnvironment.appGroupID
        )
        let hasOuterBase = includeOuterHomeBase
            ?? FileManager.default.fileExists(atPath: outerURL.path(percentEncoded: false))
        let snapshot = WidgetSharedSnapshot.make(
            from: project,
            device: device,
            includeOuterHomeBase: hasOuterBase
        )
        do {
            try await store.saveWidgetSnapshot(snapshot)
            WidgetCenter.shared.reloadAllTimelines()
        } catch {
            logger.error("Failed to save widget snapshot: \(error.localizedDescription)")
        }
    }

    /// Reloads a project from disk if an external extension (such as an interactive
    /// Home Screen widget) saved a newer version while the app was inactive.
    func reloadProjectIfNewer(_ current: DuoProject) async -> DuoProject? {
        do {
            guard let diskProject = try await store.loadProject(id: current.id),
                  diskProject.updatedAt > current.updatedAt
            else { return nil }
            upsertInMemory(diskProject)
            return diskProject
        } catch {
            logger.error("Failed to reload project from disk: \(error.localizedDescription)")
            return nil
        }
    }

    func createProject(skin: SkinID = .creamWhite) async -> DuoProject {
        let project = ProjectPresets.starter(name: String(localized: "Shelf \(projects.count + 1)"), skin: skin)
        await save(project)
        return project
    }

    func createProject(from preset: ThemePackPresetSpec, locale: Locale = .current) async -> DuoProject {
        let project = preset.makeProject(name: preset.localizedName(for: locale))
        await save(project)
        return project
    }

    @discardableResult
    func rename(_ project: DuoProject, to rawName: String, device: DeviceProfile? = nil) async -> DuoProject? {
        let trimmed = rawName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, trimmed != project.name else { return nil }
        var updated = project
        updated.name = trimmed
        updated.updatedAt = Date()
        await save(updated, device: device)
        return updated
    }

    func duplicate(_ project: DuoProject) async -> DuoProject {
        let newID = UUID()
        var assetMap: [String: String] = [:]
        let clonedCover = await cloneElements(
            project.cover,
            fromProjectID: project.id,
            toProjectID: newID,
            assetMap: &assetMap
        )
        let clonedDecor = await cloneElements(
            project.inside.decorItems,
            fromProjectID: project.id,
            toProjectID: newID,
            assetMap: &assetMap
        )
        let clonedInside = InsideState(
            decorItems: clonedDecor,
            homeDimming: project.inside.homeDimming,
            iconGridMode: project.inside.iconGridMode,
            shelfYOffset: project.inside.shelfYOffset,
            shelfDensity: project.inside.shelfDensity
        )
        let copyName = String(localized: "\(project.name) Copy")
        let duplicate = DuoProject(
            id: newID,
            name: copyName,
            skin: project.skin,
            cover: clonedCover,
            inside: clonedInside,
            createdAt: Date()
        )
        await save(duplicate)
        return duplicate
    }

    func delete(_ project: DuoProject) async {
        projects.removeAll { $0.id == project.id }
        do {
            try await store.delete(projectID: project.id)
        } catch {
            logger.error("Failed to delete project: \(error.localizedDescription)")
        }
    }

    // MARK: - Private

    private func upsertInMemory(_ project: DuoProject) {
        if let index = projects.firstIndex(where: { $0.id == project.id }) {
            projects[index] = project
        } else {
            projects.insert(project, at: 0)
        }
        projects.sort { $0.updatedAt > $1.updatedAt }
    }

    private func persist(_ project: DuoProject) async {
        do {
            try await store.save(project)
        } catch {
            logger.error("Failed to save project: \(error.localizedDescription)")
        }
    }

    private func cloneElements(
        _ elements: [CanvasElement],
        fromProjectID sourceID: UUID,
        toProjectID targetID: UUID,
        assetMap: inout [String: String]
    ) async -> [CanvasElement] {
        var result: [CanvasElement] = []
        result.reserveCapacity(elements.count)
        for element in elements {
            let content = await cloneContent(
                element.content,
                fromProjectID: sourceID,
                toProjectID: targetID,
                assetMap: &assetMap
            )
            result.append(CanvasElement(content: content, transform: element.transform, baseWidth: element.baseWidth))
        }
        return result
    }

    private func cloneContent(
        _ content: ElementContent,
        fromProjectID sourceID: UUID,
        toProjectID targetID: UUID,
        assetMap: inout [String: String]
    ) async -> ElementContent {
        switch content {
        case var .photo(photo):
            if photo.assetName != "sample.polaroid" {
                if let mapped = assetMap[photo.assetName] {
                    photo.assetName = mapped
                } else {
                    let sourceURL = store.assetURL(named: photo.assetName, projectID: sourceID)
                    if let data = try? Data(contentsOf: sourceURL) {
                        let ext = sourceURL.pathExtension.isEmpty ? "jpg" : sourceURL.pathExtension
                        if let saved = try? await store.saveAsset(data, fileExtension: ext, projectID: targetID) {
                            assetMap[photo.assetName] = saved
                            photo.assetName = saved
                        }
                    }
                }
            }
            return .photo(photo)
        case let .note(note):
            let strokes = note.strokes.map { DoodleStroke(ink: $0.ink, width: $0.width, points: $0.points) }
            let todos = note.todos.map { NoteTodoItem(text: $0.text, isCompleted: $0.isCompleted) }
            return .note(NoteContent(
                paper: note.paper,
                fastener: note.fastener,
                text: note.text,
                strokes: strokes,
                todos: todos
            ))
        default:
            return content
        }
    }
}

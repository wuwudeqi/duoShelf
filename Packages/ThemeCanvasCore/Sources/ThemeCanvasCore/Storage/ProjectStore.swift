import Foundation

/// Errors thrown by `ProjectStore` atomic operations.
public enum ProjectStoreError: Error, LocalizedError, Equatable, Sendable {
    case projectNotFound(UUID)
    case elementNotFound(UUID)
    case todoNotFound(UUID)

    public var errorDescription: String? {
        switch self {
        case let .projectNotFound(id):
            "Project \(id.uuidString) could not be found."
        case let .elementNotFound(id):
            "Note element \(id.uuidString) could not be found."
        case let .todoNotFound(id):
            "Todo item \(id.uuidString) could not be found."
        }
    }
}

/// Persists projects and their image assets.
///
/// V1.0 ships a local file implementation. A cloud-backed implementation can
/// conform to the same protocol later without touching the editor.
public protocol ProjectStore: Sendable {
    func listProjects() async throws -> [DuoProject]
    func save(_ project: DuoProject) async throws
    func delete(projectID: UUID) async throws
    /// Stores image data for a project and returns the asset file name.
    func saveAsset(_ data: Data, fileExtension: String, projectID: UUID) async throws -> String
    func assetURL(named name: String, projectID: UUID) -> URL

    // V1.1 shared widget & interactive todo helpers (defaulted for backward compatibility).
    func loadProject(id projectID: UUID) async throws -> DuoProject?
    func toggleTodo(projectID: UUID, elementID: UUID, todoID: UUID) async throws -> DuoProject
    func saveWidgetSnapshot(_ snapshot: WidgetSharedSnapshot) async throws
    func loadWidgetSnapshot() async throws -> WidgetSharedSnapshot?
}

public extension ProjectStore {
    func loadProject(id projectID: UUID) async throws -> DuoProject? {
        try await listProjects().first { $0.id == projectID }
    }

    func toggleTodo(projectID: UUID, elementID: UUID, todoID: UUID) async throws -> DuoProject {
        guard var project = try await loadProject(id: projectID) else {
            throw ProjectStoreError.projectNotFound(projectID)
        }
        try FileProjectStore.mutateTodo(in: &project, elementID: elementID, todoID: todoID)
        project.updatedAt = Date()
        try await save(project)
        return project
    }

    func saveWidgetSnapshot(_ snapshot: WidgetSharedSnapshot) async throws {}

    func loadWidgetSnapshot() async throws -> WidgetSharedSnapshot? { nil }
}

public enum StorageLocation {
    public static let defaultAppGroupID = "group.app.duoshelf.shared"

    /// Projects live in the App Group container so widgets can read them later.
    /// Falls back to Application Support when the container is unavailable
    /// (for example an unsigned simulator build).
    public static func projectsDirectory(appGroupID: String?) -> URL {
        if let appGroupID, !appGroupID.isEmpty,
           let container = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: appGroupID) {
            return container.appending(path: "Projects", directoryHint: .isDirectory)
        }
        return URL.applicationSupportDirectory.appending(path: "Projects", directoryHint: .isDirectory)
    }

    public static func widgetSnapshotURL(appGroupID: String?) -> URL {
        projectsDirectory(appGroupID: appGroupID)
            .appending(path: FileProjectStore.widgetSnapshotFileName)
    }

    public static func cleanInsideBaseURL(projectID: UUID, appGroupID: String?) -> URL {
        projectsDirectory(appGroupID: appGroupID)
            .appending(path: projectID.uuidString, directoryHint: .isDirectory)
            .appending(path: FileProjectStore.cleanInsideBaseFileName)
    }

    public static func cleanOuterHomeBaseURL(projectID: UUID, appGroupID: String?) -> URL {
        projectsDirectory(appGroupID: appGroupID)
            .appending(path: projectID.uuidString, directoryHint: .isDirectory)
            .appending(path: FileProjectStore.cleanOuterHomeBaseFileName)
    }
}

/// Stores each project in its own folder:
///
///     <root>/widget_snapshot.json
///     <root>/<project-id>/project.json
///     <root>/<project-id>/clean_inside_base.jpg
///     <root>/<project-id>/clean_outer_home_base.jpg
///     <root>/<project-id>/assets/<asset-name>
public actor FileProjectStore: ProjectStore {
    public static let widgetSnapshotFileName = "widget_snapshot.json"
    public static let cleanInsideBaseFileName = "clean_inside_base.jpg"
    public static let cleanOuterHomeBaseFileName = "clean_outer_home_base.jpg"

    nonisolated public let rootURL: URL
    private let fileManager = FileManager.default

    public init(rootURL: URL) {
        self.rootURL = rootURL
    }

    private static let encoder: JSONEncoder = {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return encoder
    }()

    private static let decoder: JSONDecoder = {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }()

    public func listProjects() async throws -> [DuoProject] {
        guard fileManager.fileExists(atPath: rootURL.path(percentEncoded: false)) else { return [] }
        let folders = try fileManager.contentsOfDirectory(
            at: rootURL,
            includingPropertiesForKeys: [.isDirectoryKey],
            options: [.skipsHiddenFiles]
        )
        var projects: [DuoProject] = []
        for folder in folders {
            let file = folder.appending(path: "project.json")
            guard let data = try? Data(contentsOf: file),
                  let project = try? Self.decoder.decode(DuoProject.self, from: data),
                  project.schemaVersion <= DuoProject.currentSchemaVersion
            else { continue }
            projects.append(project)
        }
        return projects.sorted { $0.updatedAt > $1.updatedAt }
    }

    public func loadProject(id projectID: UUID) async throws -> DuoProject? {
        let file = projectFolder(projectID).appending(path: "project.json")
        guard fileManager.fileExists(atPath: file.path(percentEncoded: false)) else { return nil }
        let data = try Data(contentsOf: file)
        let project = try Self.decoder.decode(DuoProject.self, from: data)
        guard project.schemaVersion <= DuoProject.currentSchemaVersion else { return nil }
        return project
    }

    public func save(_ project: DuoProject) async throws {
        let folder = projectFolder(project.id)
        try fileManager.createDirectory(at: folder, withIntermediateDirectories: true)
        let data = try Self.encoder.encode(project)
        try data.write(to: folder.appending(path: "project.json"), options: .atomic)
        try removeUnreferencedAssets(of: project)
    }

    public func delete(projectID: UUID) async throws {
        let folder = projectFolder(projectID)
        if fileManager.fileExists(atPath: folder.path(percentEncoded: false)) {
            try fileManager.removeItem(at: folder)
        }
    }

    public func saveAsset(_ data: Data, fileExtension: String, projectID: UUID) async throws -> String {
        let folder = assetsFolder(projectID)
        try fileManager.createDirectory(at: folder, withIntermediateDirectories: true)
        let name = "\(UUID().uuidString).\(fileExtension)"
        try data.write(to: folder.appending(path: name), options: .atomic)
        return name
    }

    nonisolated public func assetURL(named name: String, projectID: UUID) -> URL {
        assetsFolder(projectID).appending(path: name)
    }

    // MARK: - V1.1 Shared Widget Snapshot & Clean Base Locators

    nonisolated public func widgetSnapshotURL() -> URL {
        rootURL.appending(path: Self.widgetSnapshotFileName)
    }

    nonisolated public func cleanInsideBaseURL(projectID: UUID) -> URL {
        projectFolder(projectID).appending(path: Self.cleanInsideBaseFileName)
    }

    nonisolated public func cleanOuterHomeBaseURL(projectID: UUID) -> URL {
        projectFolder(projectID).appending(path: Self.cleanOuterHomeBaseFileName)
    }

    public func saveWidgetSnapshot(_ snapshot: WidgetSharedSnapshot) async throws {
        try fileManager.createDirectory(at: rootURL, withIntermediateDirectories: true)
        let data = try Self.encoder.encode(snapshot)
        try data.write(to: widgetSnapshotURL(), options: .atomic)
    }

    public func loadWidgetSnapshot() async throws -> WidgetSharedSnapshot? {
        let url = widgetSnapshotURL()
        guard fileManager.fileExists(atPath: url.path(percentEncoded: false)) else { return nil }
        let data = try Data(contentsOf: url)
        return try Self.decoder.decode(WidgetSharedSnapshot.self, from: data)
    }

    /// Atomically toggles a single `NoteTodoItem` inside a saved project and
    /// keeps `widget_snapshot.json` synchronized if it references the same note.
    public func toggleTodo(projectID: UUID, elementID: UUID, todoID: UUID) async throws -> DuoProject {
        guard var project = try await loadProject(id: projectID) else {
            throw ProjectStoreError.projectNotFound(projectID)
        }
        let updatedNote = try Self.mutateTodo(in: &project, elementID: elementID, todoID: todoID)
        let now = Date()
        project.updatedAt = now
        try await save(project)

        if var snapshot = try? await loadWidgetSnapshot(),
           snapshot.projectID == projectID {
            let matchesActiveElement = snapshot.activeNoteElementID == elementID
            let containsTodo = snapshot.note?.todos.contains { $0.id == todoID } ?? false
            if matchesActiveElement || containsTodo {
                snapshot.activeNoteElementID = elementID
                snapshot.note = updatedNote
                snapshot.updatedAt = now
                try? await saveWidgetSnapshot(snapshot)
            }
        }
        return project
    }

    // MARK: - Internal helpers

    @discardableResult
    nonisolated static func mutateTodo(
        in project: inout DuoProject,
        elementID: UUID,
        todoID: UUID
    ) throws -> NoteContent {
        if let updated = try toggleTodoInArray(&project.cover, elementID: elementID, todoID: todoID) {
            return updated
        }
        if let updated = try toggleTodoInArray(&project.inside.decorItems, elementID: elementID, todoID: todoID) {
            return updated
        }
        throw ProjectStoreError.elementNotFound(elementID)
    }

    nonisolated private static func toggleTodoInArray(
        _ elements: inout [CanvasElement],
        elementID: UUID,
        todoID: UUID
    ) throws -> NoteContent? {
        guard let elementIndex = elements.firstIndex(where: { $0.id == elementID }) else {
            return nil
        }
        guard case var .note(noteContent) = elements[elementIndex].content else {
            throw ProjectStoreError.elementNotFound(elementID)
        }
        guard let todoIndex = noteContent.todos.firstIndex(where: { $0.id == todoID }) else {
            throw ProjectStoreError.todoNotFound(todoID)
        }
        noteContent.todos[todoIndex].isCompleted.toggle()
        elements[elementIndex].content = .note(noteContent)
        return noteContent
    }

    // MARK: - Private

    nonisolated private func projectFolder(_ id: UUID) -> URL {
        rootURL.appending(path: id.uuidString, directoryHint: .isDirectory)
    }

    nonisolated private func assetsFolder(_ id: UUID) -> URL {
        projectFolder(id).appending(path: "assets", directoryHint: .isDirectory)
    }

    /// Deletes photos that are no longer used by the project.
    private func removeUnreferencedAssets(of project: DuoProject) throws {
        let folder = assetsFolder(project.id)
        guard let files = try? fileManager.contentsOfDirectory(atPath: folder.path(percentEncoded: false)) else { return }
        let referenced = project.referencedAssetNames
        for file in files where !referenced.contains(file) {
            try fileManager.removeItem(at: folder.appending(path: file))
        }
    }
}

import Foundation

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
}

public enum StorageLocation {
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
}

/// Stores each project in its own folder:
///
///     <root>/<project-id>/project.json
///     <root>/<project-id>/assets/<asset-name>
public actor FileProjectStore: ProjectStore {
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

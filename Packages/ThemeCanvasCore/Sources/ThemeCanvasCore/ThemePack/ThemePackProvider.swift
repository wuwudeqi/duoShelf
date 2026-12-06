import Foundation

/// Source of ThemePack manifests.
///
/// V1.x bundles manifests locally via `BundledThemePackProvider`. V2.0 can plug
/// in a remote CDN or CloudKit provider behind the same protocol without
/// modifying the canvas engine or editor.
public protocol ThemePackProvider: Sendable {
    func loadPacks() async throws -> [ThemePackManifest]
    func pack(id: String) async throws -> ThemePackManifest
    func allPresets() async throws -> [ThemePackPresetSpec]
    func presets(for skin: SkinID) async throws -> [ThemePackPresetSpec]
}

public extension ThemePackProvider {
    func pack(id: String) async throws -> ThemePackManifest {
        let packs = try await loadPacks()
        guard let match = packs.first(where: { $0.id == id }) else {
            throw ThemePackError.packNotFound(id)
        }
        return match
    }

    func allPresets() async throws -> [ThemePackPresetSpec] {
        try await loadPacks().flatMap(\.presets)
    }

    func presets(for skin: SkinID) async throws -> [ThemePackPresetSpec] {
        let packs = try await loadPacks()
        if let flagship = packs.first(where: { $0.id == BundledThemePackProvider.flagshipPackID }) {
            let flagshipMatches = flagship.presets(for: skin)
            if !flagshipMatches.isEmpty {
                return flagshipMatches
            }
        }
        return packs.flatMap { $0.presets(for: skin) }
    }
}

/// Loads manifest-driven ThemePacks bundled as JSON files inside `Bundle.module`
/// under `ThemePacks/<pack-id>/manifest.json`.
public final class BundledThemePackProvider: ThemePackProvider, Sendable {
    public static let flagshipPackID = "shelf"
    public static let retroFridgePackID = "retro-fridge"
    public static let tokyoDeskPackID = "tokyo-desk"
    public static let knownPackOrder: [String] = [
        flagshipPackID,
        retroFridgePackID,
        tokyoDeskPackID,
    ]

    public static let shared = BundledThemePackProvider()

    private let bundle: Bundle
    private let subdirectory: String

    public init(bundle: Bundle? = nil, subdirectory: String = "ThemePacks") {
        self.bundle = bundle ?? .module
        self.subdirectory = subdirectory
    }

    public func loadPacks() async throws -> [ThemePackManifest] {
        try loadPacksSync()
    }

    public func pack(id: String) async throws -> ThemePackManifest {
        try packSync(id: id)
    }

    /// Synchronous loader suitable for SwiftUI initializers and `ProjectPresets`.
    public func loadPacksSync() throws -> [ThemePackManifest] {
        let manifestURLs = discoverManifestURLs()
        guard !manifestURLs.isEmpty else {
            throw ThemePackError.resourceDirectoryMissing
        }

        let decoder = Self.makeDecoder()
        var decoded: [ThemePackManifest] = []
        decoded.reserveCapacity(manifestURLs.count)
        for (packID, url) in manifestURLs {
            do {
                let data = try Data(contentsOf: url)
                let manifest = try decoder.decode(ThemePackManifest.self, from: data)
                guard manifest.schemaVersion <= ThemePackManifest.currentSchemaVersion else {
                    throw ThemePackError.invalidManifest(
                        packID: packID,
                        reason: "Unsupported schemaVersion \(manifest.schemaVersion)"
                    )
                }
                decoded.append(manifest)
            } catch let error as ThemePackError {
                throw error
            } catch {
                throw ThemePackError.invalidManifest(
                    packID: packID,
                    reason: error.localizedDescription
                )
            }
        }
        return decoded.sorted(by: Self.packSortOrder)
    }

    public func packSync(id: String) throws -> ThemePackManifest {
        if let directURL = bundle.url(
            forResource: "manifest",
            withExtension: "json",
            subdirectory: "\(subdirectory)/\(id)"
        ) {
            let data = try Data(contentsOf: directURL)
            return try Self.makeDecoder().decode(ThemePackManifest.self, from: data)
        }
        let packs = try loadPacksSync()
        guard let match = packs.first(where: { $0.id == id }) else {
            throw ThemePackError.packNotFound(id)
        }
        return match
    }

    private func discoverManifestURLs() -> [(String, URL)] {
        var found: [String: URL] = [:]
        let fm = FileManager.default

        if let root = bundle.resourceURL?.appending(path: subdirectory, directoryHint: .isDirectory),
           let entries = try? fm.contentsOfDirectory(
               at: root,
               includingPropertiesForKeys: [.isDirectoryKey],
               options: [.skipsHiddenFiles]
           ) {
            for folder in entries {
                let manifestURL = folder.appending(path: "manifest.json")
                if fm.fileExists(atPath: manifestURL.path(percentEncoded: false)) {
                    found[folder.lastPathComponent] = manifestURL
                }
            }
        }

        // Fallback lookup by known pack IDs if directory enumeration is unavailable.
        if found.isEmpty {
            for packID in Self.knownPackOrder {
                if let url = bundle.url(
                    forResource: "manifest",
                    withExtension: "json",
                    subdirectory: "\(subdirectory)/\(packID)"
                ) {
                    found[packID] = url
                }
            }
        }

        return found
            .map { ($0.key, $0.value) }
            .sorted { lhs, rhs in
                Self.orderRank(for: lhs.0) < Self.orderRank(for: rhs.0)
                    || (Self.orderRank(for: lhs.0) == Self.orderRank(for: rhs.0) && lhs.0 < rhs.0)
            }
    }

    private static func makeDecoder() -> JSONDecoder {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }

    private static func orderRank(for packID: String) -> Int {
        knownPackOrder.firstIndex(of: packID) ?? knownPackOrder.count
    }

    private static func packSortOrder(_ lhs: ThemePackManifest, _ rhs: ThemePackManifest) -> Bool {
        let leftRank = orderRank(for: lhs.id)
        let rightRank = orderRank(for: rhs.id)
        if leftRank != rightRank {
            return leftRank < rightRank
        }
        return lhs.id < rhs.id
    }
}

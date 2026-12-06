import Foundation

/// Color and material parameters declared by a `ThemePack` skin so packs can
/// introduce new surface aesthetics without changing the core canvas engine.
public struct ThemePackPaletteTokens: Codable, Hashable, Sendable {
    public let doorBaseHex: String
    public let doorAccentHex: String
    public let interiorBaseHex: String
    public let interiorAccentHex: String
    public let shelfHex: String
    public let ledGlowHex: String
    public let materialKind: String
    public let doorOpacity: Double

    public init(
        doorBaseHex: String,
        doorAccentHex: String,
        interiorBaseHex: String,
        interiorAccentHex: String,
        shelfHex: String,
        ledGlowHex: String,
        materialKind: String,
        doorOpacity: Double = 1.0
    ) {
        self.doorBaseHex = doorBaseHex
        self.doorAccentHex = doorAccentHex
        self.interiorBaseHex = interiorBaseHex
        self.interiorAccentHex = interiorAccentHex
        self.shelfHex = shelfHex
        self.ledGlowHex = ledGlowHex
        self.materialKind = materialKind
        self.doorOpacity = doorOpacity
    }
}

/// Skin specification declared inside a ThemePack's `manifest.json`.
public struct ThemePackSkinSpec: Identifiable, Codable, Hashable, Sendable {
    public let id: String
    /// Underlying core `SkinID` used by the rendering engine.
    public let baseSkinID: SkinID
    public let name: String
    public let localizedNames: [String: String]
    public let isPro: Bool
    public let palette: ThemePackPaletteTokens
    public let coverAssetName: String?
    public let insideAssetName: String?

    public init(
        id: String,
        baseSkinID: SkinID,
        name: String,
        localizedNames: [String: String] = [:],
        isPro: Bool,
        palette: ThemePackPaletteTokens,
        coverAssetName: String? = nil,
        insideAssetName: String? = nil
    ) {
        self.id = id
        self.baseSkinID = baseSkinID
        self.name = name
        self.localizedNames = localizedNames
        self.isPro = isPro
        self.palette = palette
        self.coverAssetName = coverAssetName
        self.insideAssetName = insideAssetName
    }

    public func localizedName(for locale: Locale = .current) -> String {
        ThemePackLocaleResolver.resolve(localizedNames, fallback: name, locale: locale)
    }
}

/// Curated preset specification declared inside a ThemePack's `manifest.json`.
public struct ThemePackPresetSpec: Identifiable, Codable, Hashable, Sendable {
    public let id: String
    public let packID: String
    public let skinID: String
    public let baseSkin: SkinID
    public let name: String
    public let localizedNames: [String: String]
    public let subtitle: String
    public let localizedSubtitles: [String: String]
    public let tags: [String]
    public let isDefault: Bool
    public let cover: [CanvasElement]
    public let inside: InsideState

    public init(
        id: String,
        packID: String,
        skinID: String,
        baseSkin: SkinID,
        name: String,
        localizedNames: [String: String] = [:],
        subtitle: String = "",
        localizedSubtitles: [String: String] = [:],
        tags: [String] = [],
        isDefault: Bool = false,
        cover: [CanvasElement],
        inside: InsideState
    ) {
        self.id = id
        self.packID = packID
        self.skinID = skinID
        self.baseSkin = baseSkin
        self.name = name
        self.localizedNames = localizedNames
        self.subtitle = subtitle
        self.localizedSubtitles = localizedSubtitles
        self.tags = tags
        self.isDefault = isDefault
        self.cover = cover
        self.inside = inside
    }

    public func localizedName(for locale: Locale = .current) -> String {
        ThemePackLocaleResolver.resolve(localizedNames, fallback: name, locale: locale)
    }

    public func localizedSubtitle(for locale: Locale = .current) -> String {
        ThemePackLocaleResolver.resolve(localizedSubtitles, fallback: subtitle, locale: locale)
    }

    /// Instantiates a fresh `DuoProject` with newly generated element identifiers.
    public func makeProject(name overrideName: String? = nil, skin overrideSkin: SkinID? = nil) -> DuoProject {
        let freshCover = cover.map(Self.cloneElement)
        let freshDecor = inside.decorItems.map(Self.cloneElement)
        let freshInside = InsideState(
            decorItems: freshDecor,
            homeDimming: inside.homeDimming,
            iconGridMode: inside.iconGridMode,
            shelfYOffset: inside.shelfYOffset,
            shelfDensity: inside.shelfDensity
        )
        return DuoProject(
            name: overrideName ?? name,
            skin: overrideSkin ?? baseSkin,
            cover: freshCover,
            inside: freshInside
        )
    }

    private static func cloneElement(_ element: CanvasElement) -> CanvasElement {
        let clonedContent: ElementContent
        switch element.content {
        case let .note(note):
            let freshStrokes = note.strokes.map { stroke in
                DoodleStroke(ink: stroke.ink, width: stroke.width, points: stroke.points)
            }
            let freshTodos = note.todos.map { todo in
                NoteTodoItem(text: todo.text, isCompleted: todo.isCompleted)
            }
            clonedContent = .note(NoteContent(
                paper: note.paper,
                fastener: note.fastener,
                text: note.text,
                strokes: freshStrokes,
                todos: freshTodos
            ))
        default:
            clonedContent = element.content
        }
        return CanvasElement(
            content: clonedContent,
            transform: element.transform,
            baseWidth: element.baseWidth
        )
    }
}

/// Top-level `manifest.json` schema for a DuoShelf ThemePack.
public struct ThemePackManifest: Identifiable, Codable, Hashable, Sendable {
    public static let currentSchemaVersion = 1

    public let schemaVersion: Int
    public let id: String
    public let version: String
    public let name: String
    public let localizedNames: [String: String]
    public let tagline: String
    public let localizedTaglines: [String: String]
    public let isPro: Bool
    public let releaseTier: String
    public let defaultSkinID: String
    public let stickerTags: [String]
    public let featuredStickerIDs: [String]
    public let supportedFrames: [PhotoFrameStyle]
    public let skins: [ThemePackSkinSpec]
    public let presets: [ThemePackPresetSpec]

    public init(
        schemaVersion: Int = Self.currentSchemaVersion,
        id: String,
        version: String,
        name: String,
        localizedNames: [String: String] = [:],
        tagline: String,
        localizedTaglines: [String: String] = [:],
        isPro: Bool,
        releaseTier: String,
        defaultSkinID: String,
        stickerTags: [String] = [],
        featuredStickerIDs: [String] = [],
        supportedFrames: [PhotoFrameStyle] = PhotoFrameStyle.allCases,
        skins: [ThemePackSkinSpec],
        presets: [ThemePackPresetSpec]
    ) {
        self.schemaVersion = schemaVersion
        self.id = id
        self.version = version
        self.name = name
        self.localizedNames = localizedNames
        self.tagline = tagline
        self.localizedTaglines = localizedTaglines
        self.isPro = isPro
        self.releaseTier = releaseTier
        self.defaultSkinID = defaultSkinID
        self.stickerTags = stickerTags
        self.featuredStickerIDs = featuredStickerIDs
        self.supportedFrames = supportedFrames
        self.skins = skins
        self.presets = presets
    }

    public func localizedName(for locale: Locale = .current) -> String {
        ThemePackLocaleResolver.resolve(localizedNames, fallback: name, locale: locale)
    }

    public func localizedTagline(for locale: Locale = .current) -> String {
        ThemePackLocaleResolver.resolve(localizedTaglines, fallback: tagline, locale: locale)
    }

    public func skin(id: String) -> ThemePackSkinSpec? {
        skins.first { $0.id == id }
    }

    public func presets(for skin: SkinID) -> [ThemePackPresetSpec] {
        presets.filter { $0.baseSkin == skin }
    }

    public func presets(forSkinID skinID: String) -> [ThemePackPresetSpec] {
        presets.filter { $0.skinID == skinID }
    }
}

/// Errors thrown while loading or validating ThemePack manifests.
public enum ThemePackError: Error, LocalizedError, Equatable, Sendable {
    case resourceDirectoryMissing
    case packNotFound(String)
    case invalidManifest(packID: String, reason: String)

    public var errorDescription: String? {
        switch self {
        case .resourceDirectoryMissing:
            "ThemePacks resource directory was not found in the bundle."
        case let .packNotFound(packID):
            "ThemePack '\(packID)' could not be found."
        case let .invalidManifest(packID, reason):
            "ThemePack '\(packID)' has an invalid manifest: \(reason)"
        }
    }
}

enum ThemePackLocaleResolver {
    static func resolve(_ map: [String: String], fallback: String, locale: Locale) -> String {
        guard !map.isEmpty else { return fallback }
        let normalizedID = locale.identifier.replacingOccurrences(of: "_", with: "-")
        if let exact = map[normalizedID] { return exact }

        let lower = normalizedID.lowercased()
        if lower.hasPrefix("zh") {
            let isTraditional = lower.contains("hant")
                || lower.contains("-tw")
                || lower.contains("-hk")
                || lower.contains("-mo")
            let key = isTraditional ? "zh-Hant" : "zh-Hans"
            if let match = map[key] { return match }
        }

        if let languageCode = locale.language.languageCode?.identifier,
           let match = map[languageCode] {
            return match
        }
        return map["en"] ?? fallback
    }
}

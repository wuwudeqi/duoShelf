import Foundation

/// The two spaces of every DuoShelf work.
public enum CanvasLayer: String, Codable, CaseIterable, Sendable {
    /// Lock screen / outer display: the decorated cabinet door.
    case cover
    /// Home screen / inner display: the shelf cabinet behind the door.
    case inside
}

public enum SkinID: String, Codable, CaseIterable, Sendable {
    case creamWhite
    case walnut
    case matteBlack
    case gold24k
    case acrylic
    case cyberGradient

    public var isPro: Bool {
        switch self {
        case .creamWhite, .walnut: false
        case .matteBlack, .gold24k, .acrylic, .cyberGradient: true
        }
    }
}

/// How the iOS home screen draws app icons. Shelves follow the icon rows.
public enum IconGridMode: String, Codable, CaseIterable, Sendable {
    /// Icons with labels underneath.
    case standard
    /// iOS 18+ large icons without labels.
    case large
}

/// How many shelves the inside cabinet renders.
public enum ShelfDensity: String, Codable, CaseIterable, Sendable {
    /// 3 spacious architectural shelves with strong breathing room (DuoFridge vibe).
    case showcase
    /// Full icon-aligned rows (5-6 shelves) so every home screen app icon stands on a board.
    case appGrid
}

public struct InsideState: Codable, Hashable, Sendable {
    public static let dimmingRange: ClosedRange<Double> = 0...0.6
    public static let shelfOffsetRange: ClosedRange<Double> = -0.03...0.03

    /// Light decorations the user placed on the home screen shelves.
    /// This is the only element content exported with the home wallpaper.
    public var decorItems: [CanvasElement]
    /// Darkening applied over the home wallpaper so icons stay readable.
    public var homeDimming: Double
    public var iconGridMode: IconGridMode
    /// Manual vertical shelf correction, as a fraction of the canvas height.
    public var shelfYOffset: Double
    /// Spacious 3-shelf showcase vs full app-icon-row grid.
    public var shelfDensity: ShelfDensity

    public init(
        decorItems: [CanvasElement] = [],
        homeDimming: Double = 0.1,
        iconGridMode: IconGridMode = .standard,
        shelfYOffset: Double = 0,
        shelfDensity: ShelfDensity = .appGrid
    ) {
        self.decorItems = decorItems
        self.homeDimming = min(max(homeDimming, Self.dimmingRange.lowerBound), Self.dimmingRange.upperBound)
        self.iconGridMode = iconGridMode
        self.shelfYOffset = min(max(shelfYOffset, Self.shelfOffsetRange.lowerBound), Self.shelfOffsetRange.upperBound)
        self.shelfDensity = shelfDensity
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        decorItems = try container.decodeIfPresent([CanvasElement].self, forKey: .decorItems) ?? []
        let rawDim = try container.decodeIfPresent(Double.self, forKey: .homeDimming) ?? 0.1
        homeDimming = min(max(rawDim, Self.dimmingRange.lowerBound), Self.dimmingRange.upperBound)
        iconGridMode = try container.decodeIfPresent(IconGridMode.self, forKey: .iconGridMode) ?? .standard
        let rawOff = try container.decodeIfPresent(Double.self, forKey: .shelfYOffset) ?? 0
        shelfYOffset = min(max(rawOff, Self.shelfOffsetRange.lowerBound), Self.shelfOffsetRange.upperBound)
        shelfDensity = try container.decodeIfPresent(ShelfDensity.self, forKey: .shelfDensity) ?? .appGrid
    }
}

/// A saved DuoShelf work. Persisted as `project.json` inside its own folder.
public struct DuoProject: Identifiable, Codable, Hashable, Sendable {
    public static let currentSchemaVersion = 1

    public var schemaVersion: Int
    public var id: UUID
    public var name: String
    public var createdAt: Date
    public var updatedAt: Date
    public var skin: SkinID
    public var cover: [CanvasElement]
    public var inside: InsideState

    public init(
        id: UUID = UUID(),
        name: String,
        skin: SkinID = .creamWhite,
        cover: [CanvasElement] = [],
        inside: InsideState = InsideState(),
        createdAt: Date = Date()
    ) {
        self.schemaVersion = Self.currentSchemaVersion
        self.id = id
        self.name = name
        self.createdAt = createdAt
        self.updatedAt = createdAt
        self.skin = skin
        self.cover = cover
        self.inside = inside
    }

    /// Editable elements of a layer. For the inside layer these are the
    /// home screen decorations.
    public func elements(in layer: CanvasLayer) -> [CanvasElement] {
        switch layer {
        case .cover: cover
        case .inside: inside.decorItems
        }
    }

    public mutating func setElements(_ elements: [CanvasElement], in layer: CanvasLayer) {
        switch layer {
        case .cover: cover = elements
        case .inside: inside.decorItems = elements
        }
    }

    /// File names of every photo referenced by the project.
    public var referencedAssetNames: Set<String> {
        var names = Set<String>()
        for element in cover + inside.decorItems {
            if case let .photo(photo) = element.content {
                names.insert(photo.assetName)
            }
        }
        return names
    }
}

import Foundation
import SwiftUI

public enum StickerCollection: String, CaseIterable, Sendable {
    case couple
    case pets
    case desk
    case retro
}

/// A sticker the user can place: a lit, cut-out clay figurine from the
/// sticker asset catalog. Items still waiting for artwork fall back to an
/// SF Symbol.
public struct StickerDefinition: Identifiable, Hashable, Sendable {
    public let id: String
    public let collection: StickerCollection
    public let isPro: Bool
    /// Image name in `Stickers.xcassets`, or nil while artwork is pending.
    public let assetName: String?
    /// Placeholder symbol used when `assetName` is nil.
    public let fallbackSymbol: String

    public init(id: String, collection: StickerCollection, isPro: Bool, assetName: String?, fallbackSymbol: String) {
        self.id = id
        self.collection = collection
        self.isPro = isPro
        self.assetName = assetName
        self.fallbackSymbol = fallbackSymbol
    }

    /// The sticker artwork, ready to be made resizable.
    public var image: Image {
        if let assetName {
            Image(assetName, bundle: .module)
        } else {
            Image(systemName: fallbackSymbol)
        }
    }

    public var hasArtwork: Bool { assetName != nil }
}

public enum StickerCatalog {
    private static func make(
        _ collection: StickerCollection, _ key: String, pro: Bool = false, artwork: Bool = true, symbol: String = "questionmark"
    ) -> StickerDefinition {
        StickerDefinition(
            id: "\(collection.rawValue).\(key)",
            collection: collection,
            isPro: pro,
            assetName: artwork ? "sticker_\(collection.rawValue)_\(key)" : nil,
            fallbackSymbol: symbol
        )
    }

    public static let all: [StickerDefinition] = [
        make(.couple, "heart"),
        make(.couple, "letter"),
        make(.couple, "cherries"),
        make(.couple, "bear"),
        make(.couple, "cloud"),
        make(.couple, "ticket", artwork: false, symbol: "ticket.fill"),
        make(.couple, "lock", pro: true),
        make(.couple, "rings", pro: true),
        make(.couple, "gift", pro: true),

        make(.pets, "paw"),
        make(.pets, "cat"),
        make(.pets, "kitten"),
        make(.pets, "bone"),
        make(.pets, "fish"),
        make(.pets, "yarn"),
        make(.pets, "bowl"),
        make(.pets, "corgi", pro: true),
        make(.pets, "hamster", pro: true),

        make(.desk, "coffee"),
        make(.desk, "headphones"),
        make(.desk, "gamepad"),
        make(.desk, "succulent"),
        make(.desk, "lamp"),
        make(.desk, "keycap"),
        make(.desk, "floppy", artwork: false, symbol: "sdcard.fill"),
        make(.desk, "camera", pro: true),
        make(.desk, "vinyl", pro: true),

        make(.retro, "mushroom"),
        make(.retro, "rainbow"),
        make(.retro, "smiley"),
        make(.retro, "bolt"),
        make(.retro, "music"),
        make(.retro, "tape"),
        make(.retro, "star", artwork: false, symbol: "star.fill"),
        make(.retro, "crown", pro: true),
        make(.retro, "cassette", pro: true),
    ]

    private static let byID: [String: StickerDefinition] = Dictionary(
        uniqueKeysWithValues: all.map { ($0.id, $0) }
    )

    public static func definition(for id: String) -> StickerDefinition? {
        byID[id]
    }

    public static func stickers(in collection: StickerCollection) -> [StickerDefinition] {
        all.filter { $0.collection == collection }
    }
}

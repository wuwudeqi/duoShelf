import Foundation

public enum StickerCollection: String, CaseIterable, Sendable {
    case couple
    case pets
    case desk
    case retro
}

/// A sticker the user can place. Stage 1 uses SF Symbols as placeholders;
/// they will be replaced by lit, cut-out PNG artwork from the ThemePack.
public struct StickerDefinition: Identifiable, Hashable, Sendable {
    public let id: String
    public let symbolName: String
    public let collection: StickerCollection
    public let isPro: Bool
    /// sRGB tint as 0xRRGGBB.
    public let tint: UInt32

    public init(id: String, symbolName: String, collection: StickerCollection, isPro: Bool, tint: UInt32) {
        self.id = id
        self.symbolName = symbolName
        self.collection = collection
        self.isPro = isPro
        self.tint = tint
    }
}

public enum StickerCatalog {
    public static let all: [StickerDefinition] = [
        StickerDefinition(id: "couple.heart", symbolName: "heart.fill", collection: .couple, isPro: false, tint: 0xE5484D),
        StickerDefinition(id: "couple.envelope", symbolName: "envelope.fill", collection: .couple, isPro: false, tint: 0xD9A05B),
        StickerDefinition(id: "couple.sparkles", symbolName: "sparkles", collection: .couple, isPro: false, tint: 0xF2C14E),
        StickerDefinition(id: "couple.gift", symbolName: "gift.fill", collection: .couple, isPro: true, tint: 0xC2185B),
        StickerDefinition(id: "pets.paw", symbolName: "pawprint.fill", collection: .pets, isPro: false, tint: 0x8D6E63),
        StickerDefinition(id: "pets.cat", symbolName: "cat.fill", collection: .pets, isPro: false, tint: 0x5D4037),
        StickerDefinition(id: "pets.dog", symbolName: "dog.fill", collection: .pets, isPro: false, tint: 0xA1887F),
        StickerDefinition(id: "pets.fish", symbolName: "fish.fill", collection: .pets, isPro: true, tint: 0x29B6F6),
        StickerDefinition(id: "desk.headphones", symbolName: "headphones", collection: .desk, isPro: false, tint: 0x37474F),
        StickerDefinition(id: "desk.gamepad", symbolName: "gamecontroller.fill", collection: .desk, isPro: false, tint: 0x5C6BC0),
        StickerDefinition(id: "desk.coffee", symbolName: "cup.and.saucer.fill", collection: .desk, isPro: false, tint: 0x6D4C41),
        StickerDefinition(id: "desk.camera", symbolName: "camera.fill", collection: .desk, isPro: true, tint: 0x263238),
        StickerDefinition(id: "retro.star", symbolName: "star.fill", collection: .retro, isPro: false, tint: 0xFFB300),
        StickerDefinition(id: "retro.leaf", symbolName: "leaf.fill", collection: .retro, isPro: false, tint: 0x43A047),
        StickerDefinition(id: "retro.music", symbolName: "music.note", collection: .retro, isPro: false, tint: 0x7E57C2),
        StickerDefinition(id: "retro.crown", symbolName: "crown.fill", collection: .retro, isPro: true, tint: 0xFFA000),
    ]

    private static let byID: [String: StickerDefinition] = Dictionary(
        uniqueKeysWithValues: all.map { ($0.id, $0) }
    )

    public static func definition(for id: String) -> StickerDefinition? {
        byID[id]
    }
}

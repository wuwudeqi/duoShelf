import Foundation

/// Visual treatment requested when generating a custom sticker cutout.
public enum StickerGenerationStyle: String, Codable, CaseIterable, Hashable, Sendable {
    case clay3D
    case enamelPin
    case washiCutout
    case retroBadge
    case pixelCharm
}

/// Input parameters for a sticker generation request (V2.0 AI / Image Playground seam).
public struct StickerGenerationRequest: Identifiable, Codable, Hashable, Sendable {
    public let id: UUID
    public let prompt: String
    public let style: StickerGenerationStyle
    public let preferredCollection: StickerCollection?
    public let packID: String?

    public init(
        id: UUID = UUID(),
        prompt: String,
        style: StickerGenerationStyle = .clay3D,
        preferredCollection: StickerCollection? = nil,
        packID: String? = nil
    ) {
        self.id = id
        self.prompt = prompt
        self.style = style
        self.preferredCollection = preferredCollection
        self.packID = packID
    }
}

/// Output produced by a `StickerGenerator`.
public struct StickerGenerationResult: Codable, Hashable, Sendable {
    public let requestID: UUID
    public let stickerID: String
    public let suggestedCollection: StickerCollection
    public let imageData: Data?
    public let fallbackAssetName: String?
    public let fallbackSymbol: String
    public let isStub: Bool
    public let createdAt: Date

    public init(
        requestID: UUID,
        stickerID: String,
        suggestedCollection: StickerCollection,
        imageData: Data? = nil,
        fallbackAssetName: String?,
        fallbackSymbol: String,
        isStub: Bool,
        createdAt: Date = Date()
    ) {
        self.requestID = requestID
        self.stickerID = stickerID
        self.suggestedCollection = suggestedCollection
        self.imageData = imageData
        self.fallbackAssetName = fallbackAssetName
        self.fallbackSymbol = fallbackSymbol
        self.isStub = isStub
        self.createdAt = createdAt
    }
}

public enum StickerGenerationError: Error, LocalizedError, Equatable, Sendable {
    case emptyPrompt
    case featureDisabled
    case generationUnavailable(String)

    public var errorDescription: String? {
        switch self {
        case .emptyPrompt:
            "Sticker prompt cannot be empty."
        case .featureDisabled:
            "AI sticker generation is currently disabled."
        case let .generationUnavailable(reason):
            "Sticker generation unavailable: \(reason)"
        }
    }
}

/// Generates transparent cutout stickers from a prompt.
///
/// V1.x ships `LocalStubStickerGenerator` (zero network / zero backend). V2.0
/// can substitute an on-device or cloud AI implementation without editing the
/// canvas model or editor.
public protocol StickerGenerator: Sendable {
    var isAvailable: Bool { get async }
    func generate(_ request: StickerGenerationRequest) async throws -> StickerGenerationResult
}

/// Deterministic offline stub that maps prompts onto existing bundled
/// `StickerCatalog` definitions so UI previews and tests work with zero backend.
public struct LocalStubStickerGenerator: StickerGenerator, Sendable {
    private static let keywordMap: [(keyword: String, stickerID: String)] = [
        ("coffee", "desk.coffee"),
        ("latte", "desk.coffee"),
        ("matcha", "desk.coffee"),
        ("cat", "pets.cat"),
        ("kitten", "pets.kitten"),
        ("paw", "pets.paw"),
        ("corgi", "pets.corgi"),
        ("dog", "pets.bone"),
        ("heart", "couple.heart"),
        ("love", "couple.heart"),
        ("cherry", "couple.cherries"),
        ("bear", "couple.bear"),
        ("vinyl", "desk.vinyl"),
        ("record", "desk.vinyl"),
        ("camera", "desk.camera"),
        ("plant", "desk.succulent"),
        ("music", "retro.music"),
        ("cassette", "retro.cassette"),
        ("star", "retro.star"),
        ("rainbow", "retro.rainbow"),
        ("game", "desk.gamepad"),
        ("headphone", "desk.headphones"),
    ]

    public let allowProCatalogMatches: Bool

    public init(allowProCatalogMatches: Bool = false) {
        self.allowProCatalogMatches = allowProCatalogMatches
    }

    public var isAvailable: Bool {
        true
    }

    public func generate(_ request: StickerGenerationRequest) async throws -> StickerGenerationResult {
        let trimmed = request.prompt.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            throw StickerGenerationError.emptyPrompt
        }

        let definition = matchDefinition(for: trimmed, preferredCollection: request.preferredCollection)
        return StickerGenerationResult(
            requestID: request.id,
            stickerID: definition.id,
            suggestedCollection: definition.collection,
            imageData: nil,
            fallbackAssetName: definition.assetName,
            fallbackSymbol: definition.fallbackSymbol,
            isStub: true
        )
    }

    private func matchDefinition(for prompt: String, preferredCollection: StickerCollection?) -> StickerDefinition {
        let lower = prompt.lowercased()
        for entry in Self.keywordMap where lower.contains(entry.keyword) {
            if let def = StickerCatalog.definition(for: entry.stickerID),
               allowProCatalogMatches || !def.isPro {
                return def
            }
        }

        let candidates: [StickerDefinition]
        if let preferredCollection {
            let inCollection = StickerCatalog.stickers(in: preferredCollection)
            let filtered = allowProCatalogMatches ? inCollection : inCollection.filter { !$0.isPro }
            candidates = filtered.isEmpty ? inCollection : filtered
        } else {
            candidates = allowProCatalogMatches
                ? StickerCatalog.all
                : StickerCatalog.all.filter { !$0.isPro }
        }

        let stableHash = lower.unicodeScalars.reduce(0) { ($0 &* 31) &+ Int($1.value) }
        let index = abs(stableHash) % max(candidates.count, 1)
        return candidates[index]
    }
}

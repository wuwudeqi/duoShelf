import Foundation

/// Source of truth for whether the user owns DuoShelf Pro.
///
/// V1.0 uses StoreKit 2 on device. A server-verified implementation can be
/// added later behind the same protocol.
public protocol EntitlementService: Sendable {
    func isProUnlocked() async -> Bool
}

/// Fixed entitlement for previews, tests and early development builds.
public struct FixedEntitlementService: EntitlementService {
    public let unlocked: Bool

    public init(unlocked: Bool) {
        self.unlocked = unlocked
    }

    public func isProUnlocked() async -> Bool {
        unlocked
    }
}

public enum ExportQuality: String, Sendable {
    case stillImages
    case livePhoto
}

/// Decides when the paywall appears. Free users may try every Pro item on
/// the canvas; the paywall is shown only when they save a wallpaper that
/// uses Pro content.
public enum ProGate {
    public static func requiresPro(_ project: DuoProject, quality: ExportQuality) -> Bool {
        if quality == .livePhoto || project.skin.isPro {
            return true
        }
        return (project.cover + project.inside.decorItems).contains { element in
            guard case let .sticker(sticker) = element.content else { return false }
            return StickerCatalog.definition(for: sticker.stickerID)?.isPro ?? false
        }
    }
}

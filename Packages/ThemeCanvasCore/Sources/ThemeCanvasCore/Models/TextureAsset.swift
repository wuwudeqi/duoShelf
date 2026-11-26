import SwiftUI

/// Seamless textures bundled inside `ThemeCanvasCore` (wood & note papers).
public enum TextureAsset: String, CaseIterable, Sendable {
    case walnut = "texture_walnut"
    case kraft = "texture_kraft"
    case grid = "texture_grid"
    case receipt = "texture_receipt"

    public var image: Image {
        Image(rawValue, bundle: .module)
    }
}

import SwiftUI

/// Full-bleed CGI backdrops bundled in `ThemeCanvasCore` for skins that use
/// pre-rendered 3D cavities or covers.
public enum BackdropCatalog {
    public static func coverImage(for skin: SkinID) -> Image? {
        guard let name = coverAssetName(for: skin) else { return nil }
        return Image(name, bundle: .module)
    }

    public static func insideImage(for skin: SkinID, isWide: Bool = false) -> Image? {
        if isWide, skin == .creamWhite {
            return Image("backdrop_creamWhite_inside_wide", bundle: .module)
        }
        guard let name = insideAssetName(for: skin) else { return nil }
        return Image(name, bundle: .module)
    }

    public static func coverAssetName(for skin: SkinID) -> String? {
        switch skin {
        case .creamWhite: "backdrop_creamWhite_cover"
        case .walnut: "backdrop_walnut_cover"
        case .matteBlack: "backdrop_matteBlack_cover"
        case .acrylic: "backdrop_acrylic_cover"
        case .cyberGradient: "backdrop_cyberGradient_cover"
        case .gold24k: nil
        }
    }

    public static func insideAssetName(for skin: SkinID) -> String? {
        "backdrop_\(skin.rawValue)_inside"
    }

    public static var allAssetNames: [String] {
        SkinID.allCases.compactMap { coverAssetName(for: $0) }
            + SkinID.allCases.compactMap { insideAssetName(for: $0) }
    }
}

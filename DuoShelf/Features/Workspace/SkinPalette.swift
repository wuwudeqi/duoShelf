import SwiftUI
import ThemeCanvasCore

/// Stage 1 flat palettes. Stage 2 replaces these with programmatic Metal
/// materials, keeping the same entry point.
struct SkinPalette {
    let doorTop: Color
    let doorBottom: Color
    let interiorTop: Color
    let interiorBottom: Color
    let board: Color
    let boardEdge: Color
    let lightStrip: Color
    let frame: Color
    let usesLightForeground: Bool
}

extension SkinID {
    var palette: SkinPalette {
        switch self {
        case .creamWhite:
            SkinPalette(
                doorTop: Color(hex: 0xF6EFE3), doorBottom: Color(hex: 0xE9DFCD),
                interiorTop: Color(hex: 0xFBF7F0), interiorBottom: Color(hex: 0xEFE6D6),
                board: Color(hex: 0xE4D6BE), boardEdge: Color(hex: 0xC9B79A),
                lightStrip: Color(hex: 0xFFF4DA), frame: Color(hex: 0xD8CAB2), usesLightForeground: false
            )
        case .walnut:
            SkinPalette(
                doorTop: Color(hex: 0x7A5236), doorBottom: Color(hex: 0x5A3B26),
                interiorTop: Color(hex: 0xF3E6D3), interiorBottom: Color(hex: 0xE2CFB4),
                board: Color(hex: 0x8B5E3C), boardEdge: Color(hex: 0x5E3D25),
                lightStrip: Color(hex: 0xFFE2B0), frame: Color(hex: 0x4A2F1D), usesLightForeground: true
            )
        case .matteBlack:
            SkinPalette(
                doorTop: Color(hex: 0x2A2A2C), doorBottom: Color(hex: 0x141415),
                interiorTop: Color(hex: 0x3A3A3D), interiorBottom: Color(hex: 0x232325),
                board: Color(hex: 0x4A4A4E), boardEdge: Color(hex: 0x1C1C1E),
                lightStrip: Color(hex: 0xFFF1D6), frame: Color(hex: 0x0E0E0F), usesLightForeground: true
            )
        case .gold24k:
            SkinPalette(
                doorTop: Color(hex: 0xF3D27A), doorBottom: Color(hex: 0xB8862B),
                interiorTop: Color(hex: 0x2B2418), interiorBottom: Color(hex: 0x1A150D),
                board: Color(hex: 0xD9AE4F), boardEdge: Color(hex: 0x8C6420),
                lightStrip: Color(hex: 0xFFE7A8), frame: Color(hex: 0x9C7326), usesLightForeground: false
            )
        case .acrylic:
            SkinPalette(
                doorTop: Color(hex: 0xE8F1F8), doorBottom: Color(hex: 0xC9DCEB),
                interiorTop: Color(hex: 0xF4F8FB), interiorBottom: Color(hex: 0xDCE7F0),
                board: Color(hex: 0xFFFFFF).opacity(0.75), boardEdge: Color(hex: 0x9FB8CC),
                lightStrip: Color(hex: 0xFFFFFF), frame: Color(hex: 0xB7CCDD), usesLightForeground: false
            )
        case .cyberGradient:
            SkinPalette(
                doorTop: Color(hex: 0x3A1C71), doorBottom: Color(hex: 0x0F0C29),
                interiorTop: Color(hex: 0x1B1035), interiorBottom: Color(hex: 0x0B0820),
                board: Color(hex: 0x2E1F5E), boardEdge: Color(hex: 0xFF3CAC),
                lightStrip: Color(hex: 0x2BD2FF), frame: Color(hex: 0x784BA0), usesLightForeground: true
            )
        }
    }

    var displayName: LocalizedStringKey {
        switch self {
        case .creamWhite: "Cream White"
        case .walnut: "Walnut"
        case .matteBlack: "Matte Black"
        case .gold24k: "24K Gold"
        case .acrylic: "Clear Acrylic"
        case .cyberGradient: "Cyber Gradient"
        }
    }
}

extension Color {
    init(hex: UInt32) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255
        )
    }
}

/// The unified "anti-ugly" drop shadow: one light source from the top.
struct UnifiedShadow: ViewModifier {
    var depth: CGFloat = 1

    func body(content: Content) -> some View {
        content
            .shadow(color: .black.opacity(0.18), radius: 1.5 * depth, x: 0, y: 1 * depth)
            .shadow(color: .black.opacity(0.14), radius: 8 * depth, x: 0, y: 6 * depth)
    }
}

extension View {
    func unifiedShadow(depth: CGFloat = 1) -> some View {
        modifier(UnifiedShadow(depth: depth))
    }
}

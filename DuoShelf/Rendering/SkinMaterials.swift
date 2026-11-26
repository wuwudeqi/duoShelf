import SwiftUI
import ThemeCanvasCore

/// Which shader branch draws a surface. Values match `cabinetMaterial` in
/// CabinetMaterial.metal.
enum MaterialKind: Float {
    case matte = 0
    case wood = 1
    case brushedMetal = 2
    case acrylic = 3
    case cyber = 4
}

/// Parameters for one painted surface of the cabinet.
struct MaterialSpec {
    let kind: MaterialKind
    /// Body color.
    let base: Color
    /// Grain color (wood), highlight (metal / acrylic) or neon (cyber).
    let accent: Color
    var opacity: Double = 1
}

/// Each skin is a matched set: door outside + cabinet inside.
extension SkinID {
    var doorMaterial: MaterialSpec {
        switch self {
        case .creamWhite: MaterialSpec(kind: .matte, base: Color(hex: 0xF4ECDD), accent: Color(hex: 0xFFF8EC))
        case .walnut: MaterialSpec(kind: .wood, base: Color(hex: 0x7A5236), accent: Color(hex: 0x3E2615))
        case .matteBlack: MaterialSpec(kind: .matte, base: Color(hex: 0x232325), accent: Color(hex: 0x3A3A3E))
        case .gold24k: MaterialSpec(kind: .brushedMetal, base: Color(hex: 0xC59A3F), accent: Color(hex: 0xFFF0C2))
        case .acrylic: MaterialSpec(kind: .acrylic, base: Color(hex: 0xD9E6EF), accent: Color(hex: 0xFFFFFF), opacity: 0.96)
        case .cyberGradient: MaterialSpec(kind: .cyber, base: Color(hex: 0x4A1F86), accent: Color(hex: 0xFF3CAC))
        }
    }

    var interiorMaterial: MaterialSpec {
        switch self {
        case .creamWhite: MaterialSpec(kind: .matte, base: Color(hex: 0xF6F0E4), accent: Color(hex: 0xFFF6E2))
        case .walnut: MaterialSpec(kind: .matte, base: Color(hex: 0xEADBC4), accent: Color(hex: 0xFFE9C4))
        case .matteBlack: MaterialSpec(kind: .matte, base: Color(hex: 0x2C2C2F), accent: Color(hex: 0x5A4A35))
        case .gold24k: MaterialSpec(kind: .matte, base: Color(hex: 0x2A1F17), accent: Color(hex: 0x4A3522))
        case .acrylic: MaterialSpec(kind: .acrylic, base: Color(hex: 0xEEF3F7), accent: Color(hex: 0xFFFFFF))
        case .cyberGradient: MaterialSpec(kind: .cyber, base: Color(hex: 0x1B1040), accent: Color(hex: 0x2BD2FF))
        }
    }

    var boardMaterial: MaterialSpec {
        switch self {
        case .creamWhite: MaterialSpec(kind: .matte, base: Color(hex: 0xE4D6BE), accent: Color(hex: 0xF2E8D6))
        case .walnut: MaterialSpec(kind: .wood, base: Color(hex: 0x8B5E3C), accent: Color(hex: 0x4E3020))
        case .matteBlack: MaterialSpec(kind: .matte, base: Color(hex: 0x48484C), accent: Color(hex: 0x5C5C60))
        case .gold24k: MaterialSpec(kind: .brushedMetal, base: Color(hex: 0xC9A04A), accent: Color(hex: 0xFFEAB0))
        case .acrylic: MaterialSpec(kind: .acrylic, base: Color(hex: 0xF6FAFC), accent: Color(hex: 0xFFFFFF), opacity: 0.8)
        case .cyberGradient: MaterialSpec(kind: .cyber, base: Color(hex: 0x2E1F5E), accent: Color(hex: 0xFF3CAC))
        }
    }

    var frameMaterial: MaterialSpec {
        switch self {
        case .creamWhite: MaterialSpec(kind: .matte, base: Color(hex: 0xDCCDB4), accent: Color(hex: 0xEADFCB))
        case .walnut: MaterialSpec(kind: .wood, base: Color(hex: 0x5A3B26), accent: Color(hex: 0x2E1C10))
        case .matteBlack: MaterialSpec(kind: .matte, base: Color(hex: 0x111113), accent: Color(hex: 0x2A2A2D))
        case .gold24k: MaterialSpec(kind: .brushedMetal, base: Color(hex: 0xA97F2E), accent: Color(hex: 0xF5DC98))
        case .acrylic: MaterialSpec(kind: .acrylic, base: Color(hex: 0xC4D5E2), accent: Color(hex: 0xFFFFFF))
        case .cyberGradient: MaterialSpec(kind: .cyber, base: Color(hex: 0x3A1C71), accent: Color(hex: 0xFF3CAC))
        }
    }
}

/// A rectangle painted with a cabinet material. `sweep` is 0 for stills and
/// animates 0...1 for the Live Photo light sweep.
struct MaterialSurface: View {
    let spec: MaterialSpec
    var sweep: Double = 0

    var body: some View {
        GeometryReader { proxy in
            Rectangle()
                .fill(spec.base)
                .colorEffect(
                    ShaderLibrary.cabinetMaterial(
                        .float2(Float(proxy.size.width), Float(proxy.size.height)),
                        .float(spec.kind.rawValue),
                        .color(spec.base),
                        .color(spec.accent),
                        .float(Float(sweep))
                    )
                )
                .opacity(spec.opacity)
        }
    }
}

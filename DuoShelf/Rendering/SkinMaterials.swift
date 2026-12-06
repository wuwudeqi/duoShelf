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

/// Distinct light-sweep animation character per cabinet skin (PRD §2.3).
enum LiveSweepStyle: Sendable {
    /// Sharp refractive multi-band specular sweep + micro-glint (`gold24k`, `acrylic`).
    case refractiveSpecular
    /// Soft warm angled morning-light glide (`matteBlack`, `walnut`).
    case morningLightGlide
    /// Dual-tone cyan/magenta neon scanline pulse (`cyberGradient`).
    case cyberNeonPulse
    /// Soft champagne-silk diagonal sheen across pebbled leather (`creamWhite`).
    case champagneSilk
}

/// Zero-jump Live Photo sweep curve utilities.
/// Strictly returns `0` at both ends (`index == 0`, `index == frameCount - 1`,
/// `sweep <= 0`, `sweep >= 1`) so Lock Screen wake playback has zero jump.
enum CoverSweepCurve {
    /// Smoothstepped sweep travel progress for frame `index` out of `frameCount`.
    static func progress(forFrame index: Int, frameCount: Int) -> Double {
        guard frameCount > 2, index > 0, index < frameCount - 1 else { return 0 }
        let linear = Double(index) / Double(frameCount - 1)
        return linear * linear * (3 - 2 * linear)
    }

    /// Hann-window intensity envelope (`sin²(π·t)`): zero value and zero slope
    /// at both `sweep <= 0` and `sweep >= 1`, peaking smoothly at `sweep == 0.5`.
    static func envelope(at sweep: Double) -> Double {
        guard sweep > 0, sweep < 1 else { return 0 }
        let sine = sin(sweep * .pi)
        return sine * sine
    }
}

/// Physical shelf finish used by `PerspectiveShelfPlank` so shelves blend
/// seamlessly into each skin's CGI 3D cabinet interior.
enum ShelfMaterialStyle: Sendable {
    case warmPlaster
    case oiledWalnut
    case matteAnodized
    case brushedGold
    case frostedGlass
    case cyberNeon
}

/// Parameters for one painted surface of the cabinet.
struct MaterialSpec {
    let kind: MaterialKind
    let base: Color
    let accent: Color
    var opacity: Double = 1
}

/// 3D architectural lighting and depth palette for one skin.
struct Cabinet3DTheme {
    let wallNear: Color
    let wallFar: Color
    let ceilingColor: Color
    let floorNear: Color
    let floorFar: Color
    let backWallTop: Color
    let backWallBottom: Color
    let ledCore: Color
    let ledGlow: Color
    let shelfTopNear: Color
    let shelfTopFar: Color
    let shelfFrontTop: Color
    let shelfFrontBottom: Color
    let shelfHighlight: Color
    let underShelfGlow: Color
    let underShelfGlowOpacity: Double
    let aoStrength: Double
    let aoColor: Color
    let bezelOuter: Color
    let bezelInner: Color
    let handleMetalLight: Color
    let handleMetalDark: Color
    let isFrostedDoor: Bool
    let usesWoodTexture: Bool
    let shelfStyle: ShelfMaterialStyle
    let shelfFrontInset: Double
    let shelfBackInset: Double
}

extension SkinID {
    var liveSweepStyle: LiveSweepStyle {
        switch self {
        case .gold24k, .acrylic: .refractiveSpecular
        case .matteBlack, .walnut: .morningLightGlide
        case .cyberGradient: .cyberNeonPulse
        case .creamWhite: .champagneSilk
        }
    }

    var doorMaterial: MaterialSpec {
        switch self {
        case .creamWhite: MaterialSpec(kind: .matte, base: Color(hex: 0xF5EFE2), accent: Color(hex: 0xFFFBF2))
        case .walnut: MaterialSpec(kind: .wood, base: Color(hex: 0x7A5236), accent: Color(hex: 0x3E2615))
        case .matteBlack: MaterialSpec(kind: .matte, base: Color(hex: 0x202124), accent: Color(hex: 0x42444A))
        case .gold24k: MaterialSpec(kind: .brushedMetal, base: Color(hex: 0xC89D42), accent: Color(hex: 0xFFF2C6))
        case .acrylic: MaterialSpec(kind: .acrylic, base: Color(hex: 0xDCEEF9), accent: Color(hex: 0xFFFFFF), opacity: 0.72)
        case .cyberGradient: MaterialSpec(kind: .cyber, base: Color(hex: 0x4A1F86), accent: Color(hex: 0xFF3CAC))
        }
    }

    var interiorMaterial: MaterialSpec {
        switch self {
        case .creamWhite: MaterialSpec(kind: .matte, base: Color(hex: 0xF5EEE1), accent: Color(hex: 0xFFF7E6))
        case .walnut: MaterialSpec(kind: .matte, base: Color(hex: 0xE8D8C0), accent: Color(hex: 0xFFEBC8))
        case .matteBlack: MaterialSpec(kind: .matte, base: Color(hex: 0x222327), accent: Color(hex: 0x5C4B36))
        case .gold24k: MaterialSpec(kind: .matte, base: Color(hex: 0x261B13), accent: Color(hex: 0x523B24))
        case .acrylic: MaterialSpec(kind: .acrylic, base: Color(hex: 0xD2E8F7), accent: Color(hex: 0xFFFFFF))
        case .cyberGradient: MaterialSpec(kind: .cyber, base: Color(hex: 0x150D33), accent: Color(hex: 0x2BD2FF))
        }
    }

    var boardMaterial: MaterialSpec {
        switch self {
        case .creamWhite: MaterialSpec(kind: .matte, base: Color(hex: 0xE7DAC4), accent: Color(hex: 0xF7EFE0))
        case .walnut: MaterialSpec(kind: .wood, base: Color(hex: 0x7D5132), accent: Color(hex: 0x472A17))
        case .matteBlack: MaterialSpec(kind: .matte, base: Color(hex: 0x3C3E44), accent: Color(hex: 0x5B5E66))
        case .gold24k: MaterialSpec(kind: .brushedMetal, base: Color(hex: 0xCCA149), accent: Color(hex: 0xFFF0BE))
        case .acrylic: MaterialSpec(kind: .acrylic, base: Color(hex: 0xEAF6FF), accent: Color(hex: 0xFFFFFF), opacity: 0.85)
        case .cyberGradient: MaterialSpec(kind: .cyber, base: Color(hex: 0x2A1B57), accent: Color(hex: 0xFF3CAC))
        }
    }

    var frameMaterial: MaterialSpec {
        switch self {
        case .creamWhite: MaterialSpec(kind: .matte, base: Color(hex: 0xDDD0BA), accent: Color(hex: 0xEFE6D6))
        case .walnut: MaterialSpec(kind: .wood, base: Color(hex: 0x583721), accent: Color(hex: 0x2E1A0E))
        case .matteBlack: MaterialSpec(kind: .matte, base: Color(hex: 0x101113), accent: Color(hex: 0x2E3035))
        case .gold24k: MaterialSpec(kind: .brushedMetal, base: Color(hex: 0xAD822D), accent: Color(hex: 0xF9E29E))
        case .acrylic: MaterialSpec(kind: .acrylic, base: Color(hex: 0xB8D4E8), accent: Color(hex: 0xFFFFFF))
        case .cyberGradient: MaterialSpec(kind: .cyber, base: Color(hex: 0x3A1C71), accent: Color(hex: 0xFF3CAC))
        }
    }

    var theme3D: Cabinet3DTheme {
        switch self {
        case .creamWhite:
            Cabinet3DTheme(
                wallNear: Color(hex: 0xEDE3D2), wallFar: Color(hex: 0xCFC1AB),
                ceilingColor: Color(hex: 0xF8F2E7), floorNear: Color(hex: 0xE6DAC6), floorFar: Color(hex: 0xC8B9A1),
                backWallTop: Color(hex: 0xFAF4E8), backWallBottom: Color(hex: 0xE3D6C1),
                ledCore: Color(hex: 0xFFFDF7), ledGlow: Color(hex: 0xFFE8BC),
                shelfTopNear: Color(hex: 0xF3E6D1), shelfTopFar: Color(hex: 0xD2BC9C),
                shelfFrontTop: Color(hex: 0xE9D9C0), shelfFrontBottom: Color(hex: 0xC1A886),
                shelfHighlight: Color(hex: 0xFFFBF2).opacity(0.88),
                underShelfGlow: Color(hex: 0xFFE6BA), underShelfGlowOpacity: 0.24,
                aoStrength: 0.34, aoColor: Color(hex: 0x594025),
                bezelOuter: Color(hex: 0xF6EFE2), bezelInner: Color(hex: 0xC4B49A),
                handleMetalLight: Color(hex: 0xF3E6CC), handleMetalDark: Color(hex: 0xB69D76),
                isFrostedDoor: false, usesWoodTexture: false,
                shelfStyle: .warmPlaster, shelfFrontInset: 0.042, shelfBackInset: 0.135
            )
        case .walnut:
            Cabinet3DTheme(
                wallNear: Color(hex: 0x6A4329), wallFar: Color(hex: 0x351E10),
                ceilingColor: Color(hex: 0x4A2D1A), floorNear: Color(hex: 0x5C3922), floorFar: Color(hex: 0x2F1A0D),
                backWallTop: Color(hex: 0xF0E2CC), backWallBottom: Color(hex: 0xCCB596),
                ledCore: Color(hex: 0xFFF8E5), ledGlow: Color(hex: 0xFFD48A),
                shelfTopNear: Color(hex: 0x7A4B2A), shelfTopFar: Color(hex: 0x3B200F),
                shelfFrontTop: Color(hex: 0x6D4123), shelfFrontBottom: Color(hex: 0x2B1609),
                shelfHighlight: Color(hex: 0xFFE0A8).opacity(0.62),
                underShelfGlow: Color(hex: 0xFFD07E), underShelfGlowOpacity: 0.50,
                aoStrength: 0.54, aoColor: Color(hex: 0x170B04),
                bezelOuter: Color(hex: 0x6E472C), bezelInner: Color(hex: 0x2C180C),
                handleMetalLight: Color(hex: 0xF0D290), handleMetalDark: Color(hex: 0x8F6B32),
                isFrostedDoor: false, usesWoodTexture: true,
                shelfStyle: .oiledWalnut, shelfFrontInset: 0.056, shelfBackInset: 0.145
            )
        case .matteBlack:
            Cabinet3DTheme(
                wallNear: Color(hex: 0x2D2F34), wallFar: Color(hex: 0x111214),
                ceilingColor: Color(hex: 0x232529), floorNear: Color(hex: 0x26282C), floorFar: Color(hex: 0x0E0F11),
                backWallTop: Color(hex: 0x2F3136), backWallBottom: Color(hex: 0x141518),
                ledCore: Color(hex: 0xFFF6E3), ledGlow: Color(hex: 0xFFCE85),
                shelfTopNear: Color(hex: 0x363940), shelfTopFar: Color(hex: 0x141519),
                shelfFrontTop: Color(hex: 0x2E3138), shelfFrontBottom: Color(hex: 0x0E0F12),
                shelfHighlight: Color(hex: 0xFFE2B3).opacity(0.46),
                underShelfGlow: Color(hex: 0xFFC572), underShelfGlowOpacity: 0.54,
                aoStrength: 0.66, aoColor: .black,
                bezelOuter: Color(hex: 0x35373D), bezelInner: Color(hex: 0x0A0B0C),
                handleMetalLight: Color(hex: 0x62656E), handleMetalDark: Color(hex: 0x1A1B1E),
                isFrostedDoor: false, usesWoodTexture: false,
                shelfStyle: .matteAnodized, shelfFrontInset: 0.046, shelfBackInset: 0.118
            )
        case .gold24k:
            Cabinet3DTheme(
                wallNear: Color(hex: 0xC99B3D), wallFar: Color(hex: 0x5C4012),
                ceilingColor: Color(hex: 0x8A631D), floorNear: Color(hex: 0xB88A30), floorFar: Color(hex: 0x4A320C),
                backWallTop: Color(hex: 0x332418), backWallBottom: Color(hex: 0x140E09),
                ledCore: Color(hex: 0xFFF9E6), ledGlow: Color(hex: 0xFFDA7A),
                shelfTopNear: Color(hex: 0xE5BA5C), shelfTopFar: Color(hex: 0x6E4C12),
                shelfFrontTop: Color(hex: 0xF8DF95), shelfFrontBottom: Color(hex: 0x7A5312),
                shelfHighlight: Color(hex: 0xFFF9DC).opacity(0.95),
                underShelfGlow: Color(hex: 0xFFD978), underShelfGlowOpacity: 0.58,
                aoStrength: 0.62, aoColor: Color(hex: 0x140B03),
                bezelOuter: Color(hex: 0xF0CE74), bezelInner: Color(hex: 0x6E4D12),
                handleMetalLight: Color(hex: 0xFFF4C7), handleMetalDark: Color(hex: 0x996E1B),
                isFrostedDoor: false, usesWoodTexture: false,
                shelfStyle: .brushedGold, shelfFrontInset: 0.048, shelfBackInset: 0.148
            )
        case .acrylic:
            Cabinet3DTheme(
                wallNear: Color(hex: 0xB8DCF2), wallFar: Color(hex: 0x5E9AC2),
                ceilingColor: Color(hex: 0xEBF7FF), floorNear: Color(hex: 0xC5E2F5), floorFar: Color(hex: 0x69A3C9),
                backWallTop: Color(hex: 0xE8F6FF), backWallBottom: Color(hex: 0x7EB4D8),
                ledCore: Color(hex: 0xFFFFFF), ledGlow: Color(hex: 0xA8E0FF),
                shelfTopNear: Color(hex: 0xEBF8FF).opacity(0.46), shelfTopFar: Color(hex: 0x8CC8EB).opacity(0.22),
                shelfFrontTop: Color(hex: 0xFFFFFF).opacity(0.92), shelfFrontBottom: Color(hex: 0x86C3E6).opacity(0.72),
                shelfHighlight: Color.white,
                underShelfGlow: Color(hex: 0xB8ECFF), underShelfGlowOpacity: 0.56,
                aoStrength: 0.22, aoColor: Color(hex: 0x1C4B6E),
                bezelOuter: Color(hex: 0xEFF8FF), bezelInner: Color(hex: 0x528BB3),
                handleMetalLight: Color(hex: 0xFFFFFF), handleMetalDark: Color(hex: 0x8DB2CC),
                isFrostedDoor: true, usesWoodTexture: false,
                shelfStyle: .frostedGlass, shelfFrontInset: 0.042, shelfBackInset: 0.145
            )
        case .cyberGradient:
            Cabinet3DTheme(
                wallNear: Color(hex: 0x3B1D73), wallFar: Color(hex: 0x0E0826),
                ceilingColor: Color(hex: 0x1D164A), floorNear: Color(hex: 0x2D165C), floorFar: Color(hex: 0x0B061E),
                backWallTop: Color(hex: 0x1C1447), backWallBottom: Color(hex: 0x09061A),
                ledCore: Color(hex: 0xD6FAFF), ledGlow: Color(hex: 0x2BD2FF),
                shelfTopNear: Color(hex: 0x2A1854).opacity(0.88), shelfTopFar: Color(hex: 0x0D0722).opacity(0.92),
                shelfFrontTop: Color(hex: 0x3A1D6E), shelfFrontBottom: Color(hex: 0x14092B),
                shelfHighlight: Color(hex: 0x5CF2FF).opacity(0.96),
                underShelfGlow: Color(hex: 0xFF2FA8), underShelfGlowOpacity: 0.76,
                aoStrength: 0.64, aoColor: Color(hex: 0x060212),
                bezelOuter: Color(hex: 0x6236B8), bezelInner: Color(hex: 0x140A33),
                handleMetalLight: Color(hex: 0x5CE6FF), handleMetalDark: Color(hex: 0xA0268C),
                isFrostedDoor: false, usesWoodTexture: false,
                shelfStyle: .cyberNeon, shelfFrontInset: 0.052, shelfBackInset: 0.145
            )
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

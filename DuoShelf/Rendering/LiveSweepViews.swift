import SwiftUI
import ThemeCanvasCore

/// Per-skin custom Live Photo light sweep overlay (PRD §2.3).
/// Strictly invisible when `sweep <= 0` or `sweep >= 1` so start/end Live Photo
/// frames match the static rest state pixel-for-pixel.
struct SkinLiveSweepView: View {
    let skin: SkinID
    let sweep: Double

    var body: some View {
        let envelope = CoverSweepCurve.envelope(at: sweep)
        if envelope > 0 {
            switch skin.liveSweepStyle {
            case .refractiveSpecular:
                RefractiveSpecularSweep(
                    sweep: sweep,
                    envelope: envelope,
                    isGold: skin == .gold24k
                )
            case .morningLightGlide:
                MorningLightGlideSweep(
                    sweep: sweep,
                    envelope: envelope,
                    isWalnut: skin == .walnut
                )
            case .cyberNeonPulse:
                CyberNeonScanlineSweep(sweep: sweep, envelope: envelope)
            case .champagneSilk:
                ChampagneSilkSheenSweep(sweep: sweep, envelope: envelope)
            }
        }
    }
}

// MARK: - 1. Gold 24K & Acrylic: Sharp Refractive Multi-Band Specular + Micro-Glints

private struct RefractiveSpecularSweep: View {
    let sweep: Double
    let envelope: Double
    let isGold: Bool

    private struct GlintAnchor: Sendable {
        let x: Double
        let y: Double
        let trigger: Double
        let scale: Double
    }

    private static let goldGlints: [GlintAnchor] = [
        GlintAnchor(x: 0.24, y: 0.22, trigger: 0.27, scale: 1.0),
        GlintAnchor(x: 0.62, y: 0.40, trigger: 0.49, scale: 1.25),
        GlintAnchor(x: 0.42, y: 0.68, trigger: 0.62, scale: 0.9),
        GlintAnchor(x: 0.78, y: 0.76, trigger: 0.78, scale: 1.05),
    ]

    private static let acrylicGlints: [GlintAnchor] = [
        GlintAnchor(x: 0.28, y: 0.18, trigger: 0.26, scale: 1.05),
        GlintAnchor(x: 0.56, y: 0.46, trigger: 0.50, scale: 1.2),
        GlintAnchor(x: 0.74, y: 0.62, trigger: 0.68, scale: 0.95),
        GlintAnchor(x: 0.34, y: 0.80, trigger: 0.74, scale: 0.85),
    ]

    var body: some View {
        let primary = isGold ? Color(hex: 0xFFF9DC) : Color.white
        let secondary = isGold ? Color(hex: 0xF5C754) : Color(hex: 0xA8E8FF)
        let fringe = isGold ? Color(hex: 0xFFE394) : Color(hex: 0xD8B4FF)
        let travel = sweep * 1.65 - 0.35
        let glints = isGold ? Self.goldGlints : Self.acrylicGlints

        GeometryReader { proxy in
            let w = proxy.size.width
            let h = proxy.size.height

            ZStack {
                // Prismatic / warm leading refractive edge ahead of the core band
                LinearGradient(
                    colors: [.clear, fringe.opacity(0.32 * envelope), .clear],
                    startPoint: UnitPoint(x: travel - 0.14, y: travel - 0.22),
                    endPoint: UnitPoint(x: travel + 0.04, y: travel - 0.04)
                )

                // Sharp primary specular core band
                LinearGradient(
                    colors: [
                        .clear,
                        primary.opacity(0.22 * envelope),
                        primary.opacity((isGold ? 0.86 : 0.78) * envelope),
                        primary.opacity(0.22 * envelope),
                        .clear,
                    ],
                    startPoint: UnitPoint(x: travel - 0.09, y: travel - 0.14),
                    endPoint: UnitPoint(x: travel + 0.09, y: travel + 0.04)
                )

                // Crisp parallel harmonic trailing ribbon
                LinearGradient(
                    colors: [
                        .clear,
                        secondary.opacity(0.55 * envelope),
                        .clear,
                    ],
                    startPoint: UnitPoint(x: travel - 0.22, y: travel - 0.27),
                    endPoint: UnitPoint(x: travel - 0.12, y: travel - 0.17)
                )

                // Micro-glint 4-point star sparkles flaring as the sweep passes each anchor
                ForEach(Array(glints.enumerated()), id: \.offset) { _, anchor in
                    let delta = (sweep - anchor.trigger) / 0.085
                    let flare = exp(-delta * delta) * envelope
                    if flare > 0.02 {
                        let starSize = max(min(w, h) * 0.075 * anchor.scale, 18)
                        MicroGlintStar(color: primary, halo: secondary, intensity: flare)
                            .frame(width: starSize, height: starSize)
                            .position(x: w * anchor.x, y: h * anchor.y)
                    }
                }
            }
            .blendMode(.plusLighter)
        }
        .allowsHitTesting(false)
    }
}

private struct MicroGlintStar: View {
    let color: Color
    let halo: Color
    let intensity: Double

    var body: some View {
        ZStack {
            Circle()
                .fill(RadialGradient(
                    colors: [color.opacity(0.85 * intensity), halo.opacity(0.35 * intensity), .clear],
                    center: .center, startRadius: 0, endRadius: 16
                ))
            FourPointGlintShape()
                .fill(color.opacity(0.95 * intensity))
                .scaleEffect(0.7 + 0.35 * intensity)
            Circle()
                .fill(Color.white.opacity(0.95 * intensity))
                .scaleEffect(0.18)
        }
    }
}

private struct FourPointGlintShape: Shape {
    func path(in rect: CGRect) -> Path {
        let cx = rect.midX
        let cy = rect.midY
        let rx = rect.width * 0.5
        let ry = rect.height * 0.5
        let innerX = rect.width * 0.075
        let innerY = rect.height * 0.075

        var path = Path()
        path.move(to: CGPoint(x: cx, y: cy - ry))
        path.addQuadCurve(to: CGPoint(x: cx + rx, y: cy), control: CGPoint(x: cx + innerX, y: cy - innerY))
        path.addQuadCurve(to: CGPoint(x: cx, y: cy + ry), control: CGPoint(x: cx + innerX, y: cy + innerY))
        path.addQuadCurve(to: CGPoint(x: cx - rx, y: cy), control: CGPoint(x: cx - innerX, y: cy + innerY))
        path.addQuadCurve(to: CGPoint(x: cx, y: cy - ry), control: CGPoint(x: cx - innerX, y: cy - innerY))
        path.closeSubpath()
        return path
    }
}

// MARK: - 2. Matte Black & Walnut: Soft Warm Angled Morning-Light Glide

private struct MorningLightGlideSweep: View {
    let sweep: Double
    let envelope: Double
    let isWalnut: Bool

    var body: some View {
        let warmCore = isWalnut ? Color(hex: 0xFFEBC8) : Color(hex: 0xFFE3B8)
        let amberWash = isWalnut ? Color(hex: 0xF2B563) : Color(hex: 0xE8AC65)
        let strength = isWalnut ? 0.44 : 0.36
        let shift = sweep * 1.35 - 0.2

        ZStack {
            // Broad feathered golden-hour sunlight wash drifting at a morning angle
            LinearGradient(
                colors: [
                    .clear,
                    amberWash.opacity(strength * 0.45 * envelope),
                    warmCore.opacity(strength * envelope),
                    amberWash.opacity(strength * 0.35 * envelope),
                    .clear,
                ],
                startPoint: UnitPoint(x: shift - 0.42, y: shift * 0.55 - 0.32),
                endPoint: UnitPoint(x: shift + 0.36, y: shift * 0.55 + 0.28)
            )
            .blendMode(.screen)

            // Gentle secondary sunbeam shaft for organic architectural depth
            LinearGradient(
                colors: [
                    .clear,
                    warmCore.opacity(strength * 0.38 * envelope),
                    .clear,
                ],
                startPoint: UnitPoint(x: shift - 0.14, y: shift * 0.55 - 0.24),
                endPoint: UnitPoint(x: shift + 0.14, y: shift * 0.55 + 0.12)
            )
            .blendMode(.plusLighter)
        }
        .allowsHitTesting(false)
    }
}

// MARK: - 3. Cyber Gradient: Dual-Tone Cyan / Magenta Neon Scanline Pulse

private struct CyberNeonScanlineSweep: View {
    let sweep: Double
    let envelope: Double

    var body: some View {
        let cyan = Color(hex: 0x2BD2FF)
        let magenta = Color(hex: 0xFF3CAC)
        let leadY = sweep * 1.24 - 0.12
        let trailY = leadY - 0.085

        ZStack {
            // Leading electric cyan pulse band
            LinearGradient(
                colors: [
                    .clear,
                    cyan.opacity(0.28 * envelope),
                    cyan.opacity(0.82 * envelope),
                    Color.white.opacity(0.55 * envelope),
                    cyan.opacity(0.22 * envelope),
                    .clear,
                ],
                startPoint: UnitPoint(x: 0.42, y: leadY - 0.08),
                endPoint: UnitPoint(x: 0.58, y: leadY + 0.06)
            )

            // Trailing neon magenta harmonic echo wave
            LinearGradient(
                colors: [
                    .clear,
                    magenta.opacity(0.32 * envelope),
                    magenta.opacity(0.72 * envelope),
                    magenta.opacity(0.18 * envelope),
                    .clear,
                ],
                startPoint: UnitPoint(x: 0.58, y: trailY - 0.07),
                endPoint: UnitPoint(x: 0.42, y: trailY + 0.07)
            )

            // Fine horizontal holographic scanlines localized strictly inside the active pulse
            Canvas { ctx, size in
                let bandTop = max(0, (trailY - 0.09) * size.height)
                let bandBottom = min(size.height, (leadY + 0.08) * size.height)
                guard bandBottom > bandTop else { return }

                let step = max(size.height / 180, 4)
                var y = floor(bandTop / step) * step
                while y <= bandBottom {
                    let normY = y / max(size.height, 1)
                    let distLead = abs(normY - leadY) / 0.075
                    let distTrail = abs(normY - trailY) / 0.075
                    let cyanStrength = exp(-distLead * distLead) * envelope
                    let magentaStrength = exp(-distTrail * distTrail) * envelope

                    if cyanStrength > 0.04 {
                        let rect = CGRect(x: 0, y: y, width: size.width, height: max(step * 0.28, 1.2))
                        ctx.fill(Path(rect), with: .color(cyan.opacity(0.45 * cyanStrength)))
                    }
                    if magentaStrength > 0.04 {
                        let rect = CGRect(x: 0, y: y + step * 0.45, width: size.width, height: max(step * 0.24, 1.0))
                        ctx.fill(Path(rect), with: .color(magenta.opacity(0.40 * magentaStrength)))
                    }
                    y += step
                }
            }
        }
        .blendMode(.plusLighter)
        .allowsHitTesting(false)
    }
}

// MARK: - 4. Cream White: Soft Champagne-Silk Diagonal Sheen Across Pebbled Leather

private struct ChampagneSilkSheenSweep: View {
    let sweep: Double
    let envelope: Double

    var body: some View {
        let pearl = Color(hex: 0xFFFDF7)
        let champagne = Color(hex: 0xF5E0B8)
        let travel = sweep * 1.45 - 0.25

        ZStack {
            // Broad warm champagne-silk reflection wave
            LinearGradient(
                colors: [
                    .clear,
                    champagne.opacity(0.26 * envelope),
                    pearl.opacity(0.38 * envelope),
                    champagne.opacity(0.22 * envelope),
                    .clear,
                ],
                startPoint: UnitPoint(x: travel - 0.34, y: travel - 0.26),
                endPoint: UnitPoint(x: travel + 0.28, y: travel + 0.24)
            )
            .blendMode(.screen)

            // Delicate inner pearl-silk fold highlight
            LinearGradient(
                colors: [
                    .clear,
                    pearl.opacity(0.24 * envelope),
                    .clear,
                ],
                startPoint: UnitPoint(x: travel - 0.10, y: travel - 0.08),
                endPoint: UnitPoint(x: travel + 0.12, y: travel + 0.10)
            )
            .blendMode(.plusLighter)
        }
        .allowsHitTesting(false)
    }
}

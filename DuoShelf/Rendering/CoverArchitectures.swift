import SwiftUI
import ThemeCanvasCore

/// Dispatches each skin to its own distinct physical "closed / folded" cover
/// architecture: cute journal, walnut slatted desk wall, Rimowa-style gear case,
/// 24K gold jewelry box, frosted acrylic collectibles case, and sci-fi cyber deck.
struct CoverArchitectureView: View {
    let skin: SkinID
    let grid: HomeGridMetrics
    let iconMode: IconGridMode
    let offset: Double
    var sweep: Double = 0

    var body: some View {
        if let cgiCover = BackdropCatalog.coverImage(for: skin) {
            CGICoverBackdropView(image: cgiCover, skin: skin, sweep: sweep)
        } else {
            switch skin {
            case .creamWhite:
                CuteJournalCover(skin: skin, sweep: sweep)
            case .walnut:
                WalnutSlatsCover(skin: skin, sweep: sweep)
            case .matteBlack:
                LuggageCaseCover(skin: skin, sweep: sweep)
            case .gold24k:
                JewelryBoxCover(skin: skin, sweep: sweep)
            case .acrylic:
                FrostedShowcaseCover(skin: skin, grid: grid, iconMode: iconMode, offset: offset, sweep: sweep)
            case .cyberGradient:
                CyberDeckCover(skin: skin, grid: grid, iconMode: iconMode, offset: offset, sweep: sweep)
            }
        }
    }
}

/// Renders a full-bleed Midjourney CGI cover backdrop with a subtle outer
/// rim and Live Photo light sweep overlay.
private struct CGICoverBackdropView: View {
    let image: Image
    let skin: SkinID
    let sweep: Double

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                image
                    .resizable()
                    .interpolation(.high)
                    .scaledToFill()
                    .frame(width: proxy.size.width, height: proxy.size.height)
                    .clipped()

                // Live Photo diagonal specular light sweep (strictly 0 when sweep == 0)
                if sweep > 0 && sweep < 1 {
                    let envelope = sin(sweep * .pi)
                    LinearGradient(
                        colors: [.clear, skin.theme3D.ledGlow.opacity(0.45 * envelope), .clear],
                        startPoint: UnitPoint(x: sweep * 1.4 - 0.5, y: sweep * 1.4 - 0.5),
                        endPoint: UnitPoint(x: sweep * 1.4 + 0.1, y: sweep * 1.4 + 0.1)
                    )
                    .blendMode(.plusLighter)
                }

                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.18), lineWidth: 1.5)
            }
        }
        .allowsHitTesting(false)
    }
}

// MARK: - 1. Cute Cream Journal (可爱手账本)

private struct CuteJournalCover: View {
    let skin: SkinID
    let sweep: Double

    var body: some View {
        GeometryReader { proxy in
            let w = proxy.size.width
            let h = proxy.size.height
            let spineW = w * 0.095
            ZStack(alignment: .leading) {
                MaterialSurface(spec: skin.doorMaterial, sweep: sweep)

                // Soft book spine on the left with stitched seam
                LinearGradient(
                    colors: [Color(hex: 0xDFD0B8), Color(hex: 0xEFE5D3), Color(hex: 0xD3C1A5)],
                    startPoint: .leading, endPoint: .trailing
                )
                .frame(width: spineW)
                .overlay(alignment: .trailing) {
                    Rectangle().fill(Color.black.opacity(0.14)).frame(width: 1.5)
                }

                // Dashed hand-stitched border around cover
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .strokeBorder(
                        Color(hex: 0xC6B296),
                        style: StrokeStyle(lineWidth: 1.4, dash: [6, 5])
                    )
                    .padding(.leading, spineW + w * 0.04)
                    .padding(.trailing, w * 0.045)
                    .padding(.vertical, h * 0.035)

                // Cute pastel elastic band on the right side
                Rectangle()
                    .fill(LinearGradient(
                        colors: [Color(hex: 0xF3B7A8), Color(hex: 0xE69A89)],
                        startPoint: .leading, endPoint: .trailing
                    ))
                    .frame(width: w * 0.042, height: h)
                    .shadow(color: .black.opacity(0.18), radius: 3, x: -2, y: 0)
                    .position(x: w * 0.87, y: h * 0.5)

                // Cute round leather clasp tab on right edge
                HStack(spacing: 0) {
                    Circle()
                        .fill(Color(hex: 0xFFF7EA))
                        .frame(width: w * 0.036, height: w * 0.036)
                        .shadow(color: .black.opacity(0.18), radius: 2, y: 1)
                }
                .frame(width: w * 0.12, height: h * 0.055)
                .background(
                    UnevenRoundedRectangle(topLeadingRadius: 14, bottomLeadingRadius: 14)
                        .fill(Color(hex: 0xEFA898))
                        .shadow(color: .black.opacity(0.22), radius: 4, x: -2, y: 2)
                )
                .position(x: w - w * 0.06, y: h * 0.5)
            }
        }
        .allowsHitTesting(false)
    }
}

// MARK: - 2. Walnut Slatted Desk Wall (胡桃木实木格栅桌搭墙)

private struct WalnutSlatsCover: View {
    let skin: SkinID
    let sweep: Double

    var body: some View {
        GeometryReader { proxy in
            let w = proxy.size.width
            let h = proxy.size.height
            let slatCount = 13
            ZStack(alignment: .top) {
                MaterialSurface(spec: skin.doorMaterial, sweep: sweep)
                TextureAsset.walnut.image
                    .resizable(resizingMode: .tile)
                    .opacity(0.75)
                    .blendMode(.overlay)

                // Upper acoustic wood slats (clean architectural backdrop for lock screen clock)
                HStack(spacing: w * 0.018) {
                    ForEach(0..<slatCount, id: \.self) { _ in
                        RoundedRectangle(cornerRadius: 2)
                            .fill(LinearGradient(
                                colors: [Color(hex: 0x8F603D), Color(hex: 0x5B3821)],
                                startPoint: .leading, endPoint: .trailing
                            ))
                            .shadow(color: .black.opacity(0.55), radius: 2, x: 2, y: 2)
                    }
                }
                .padding(.horizontal, w * 0.04)
                .frame(height: h * 0.34)
                .background(Color(hex: 0x1E120A))
                .overlay(alignment: .bottom) {
                    // Horizontal brass divider rail
                    Rectangle()
                        .fill(LinearGradient(
                            colors: [Color(hex: 0xF3D48B), Color(hex: 0x9C752D)],
                            startPoint: .top, endPoint: .bottom
                        ))
                        .frame(height: 4)
                        .shadow(color: .black.opacity(0.45), radius: 4, y: 3)
                }

                // Small satin brass nameplate at bottom-right
                RoundedRectangle(cornerRadius: 4)
                    .fill(LinearGradient(
                        colors: [Color(hex: 0xF5D993), Color(hex: 0xA88034)],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    ))
                    .frame(width: w * 0.16, height: h * 0.018)
                    .shadow(color: .black.opacity(0.35), radius: 2, y: 1)
                    .position(x: w * 0.82, y: h * 0.93)
            }
        }
        .allowsHitTesting(false)
    }
}

// MARK: - 3. Matte Black Aluminum Gear Case (哑光黑铝镁登机箱)

private struct LuggageCaseCover: View {
    let skin: SkinID
    let sweep: Double

    var body: some View {
        GeometryReader { proxy in
            let w = proxy.size.width
            let h = proxy.size.height
            let grooveCount = 8
            ZStack {
                MaterialSurface(spec: skin.doorMaterial, sweep: sweep)

                // Iconic vertical grooved aluminum ribs
                HStack(spacing: w * 0.055) {
                    ForEach(0..<grooveCount, id: \.self) { _ in
                        Capsule()
                            .fill(LinearGradient(
                                colors: [Color.black.opacity(0.65), Color.white.opacity(0.09), Color.black.opacity(0.45)],
                                startPoint: .leading, endPoint: .trailing
                            ))
                            .frame(width: max(w * 0.032, 6))
                    }
                }
                .padding(.vertical, h * 0.055)

                // Four riveted aluminum corner bumpers
                LuggageCornerBumpers(size: proxy.size)

                // Two brushed dark-chrome side latches on right edge
                ForEach([0.28, 0.72], id: \.self) { yFrac in
                    RoundedRectangle(cornerRadius: 4)
                        .fill(LinearGradient(
                            colors: [Color(hex: 0x626670), Color(hex: 0x24262B), Color(hex: 0x4A4D55)],
                            startPoint: .top, endPoint: .bottom
                        ))
                        .overlay(RoundedRectangle(cornerRadius: 4).strokeBorder(.white.opacity(0.25), lineWidth: 0.8))
                        .frame(width: w * 0.048, height: h * 0.075)
                        .shadow(color: .black.opacity(0.55), radius: 4, x: -2, y: 2)
                        .position(x: w - w * 0.024, y: h * yFrac)
                }

                // Outer metallic chassis bevel
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .strokeBorder(
                        LinearGradient(
                            colors: [.white.opacity(0.28), .black.opacity(0.7)],
                            startPoint: .topLeading, endPoint: .bottomTrailing
                        ),
                        lineWidth: 5
                    )
            }
        }
        .allowsHitTesting(false)
    }
}

private struct LuggageCornerBumpers: View {
    let size: CGSize

    var body: some View {
        let bSize = size.width * 0.16
        ZStack {
            bumper(bSize).position(x: bSize * 0.45, y: bSize * 0.45)
            bumper(bSize).rotationEffect(.degrees(90)).position(x: size.width - bSize * 0.45, y: bSize * 0.45)
            bumper(bSize).rotationEffect(.degrees(180)).position(x: size.width - bSize * 0.45, y: size.height - bSize * 0.45)
            bumper(bSize).rotationEffect(.degrees(270)).position(x: bSize * 0.45, y: size.height - bSize * 0.45)
        }
    }

    private func bumper(_ s: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: 16, style: .continuous)
            .fill(LinearGradient(
                colors: [Color(hex: 0x4E5159), Color(hex: 0x1D1E22)],
                startPoint: .topLeading, endPoint: .bottomTrailing
            ))
            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(.white.opacity(0.2), lineWidth: 1))
            .overlay(alignment: .bottomTrailing) {
                Circle().fill(Color.white.opacity(0.35)).frame(width: 5, height: 5).padding(9)
            }
            .frame(width: s, height: s)
            .shadow(color: .black.opacity(0.45), radius: 4, x: 2, y: 2)
    }
}

// MARK: - 4. 24K Gold Luxury Jewelry Box (轻奢24K金首饰盒)

private struct JewelryBoxCover: View {
    let skin: SkinID
    let sweep: Double

    var body: some View {
        GeometryReader { proxy in
            let w = proxy.size.width
            let h = proxy.size.height
            ZStack {
                MaterialSurface(spec: skin.doorMaterial, sweep: sweep)

                // Art-Deco double recessed gold filigree frame
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .strokeBorder(Color(hex: 0xFFF2C2).opacity(0.75), lineWidth: 1.5)
                    .padding(w * 0.06)
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .strokeBorder(Color(hex: 0x6E4B10).opacity(0.55), lineWidth: 1.5)
                    .padding(w * 0.088)

                // Subtle diamond-shaped corner accents
                ForEach([0.09, 0.91], id: \.self) { xF in
                    ForEach([0.055, 0.945], id: \.self) { yF in
                        Rectangle()
                            .fill(Color(hex: 0xFFF5D1))
                            .frame(width: 7, height: 7)
                            .rotationEffect(.degrees(45))
                            .shadow(color: Color(hex: 0x5E3E09).opacity(0.6), radius: 2, y: 1)
                            .position(x: w * xF, y: h * yF)
                    }
                }

                // Luxury jewel box clasp at the bottom-center rim
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(LinearGradient(
                        colors: [Color(hex: 0xFFF7D6), Color(hex: 0xC69632), Color(hex: 0x7A5512)],
                        startPoint: .top, endPoint: .bottom
                    ))
                    .overlay {
                        Circle()
                            .fill(Color(hex: 0x2B1D12))
                            .frame(width: 10, height: 10)
                            .overlay(Circle().strokeBorder(Color(hex: 0xFFF3C4), lineWidth: 1.2))
                    }
                    .frame(width: w * 0.18, height: h * 0.032)
                    .shadow(color: .black.opacity(0.35), radius: 5, y: 3)
                    .position(x: w * 0.5, y: h * 0.945)

                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .strokeBorder(
                        LinearGradient(
                            colors: [Color(hex: 0xFFF6D4), Color(hex: 0x8C6317)],
                            startPoint: .topLeading, endPoint: .bottomTrailing
                        ),
                        lineWidth: 5
                    )
            }
        }
        .allowsHitTesting(false)
    }
}

// MARK: - 5. Frosted Acrylic Collectibles Case (摩登半透明磨砂盲盒箱)

private struct FrostedShowcaseCover: View {
    let skin: SkinID
    let grid: HomeGridMetrics
    let iconMode: IconGridMode
    let offset: Double
    let sweep: Double

    var body: some View {
        let theme = skin.theme3D
        GeometryReader { proxy in
            let w = proxy.size.width
            let h = proxy.size.height
            ZStack {
                Cabinet3DCavityView(skin: skin, grid: grid, iconMode: iconMode, offset: offset)
                    .blur(radius: 11)
                    .saturation(1.15)
                MaterialSurface(spec: skin.doorMaterial, sweep: sweep)
                    .opacity(0.52)

                // Crisp diagonal glass reflection streak
                LinearGradient(
                    colors: [.white.opacity(0.45), .white.opacity(0.06), .clear, .white.opacity(0.24)],
                    startPoint: .topLeading, endPoint: .bottomTrailing
                )

                // Minimal magnetic clear-case pull knob on right edge
                Circle()
                    .fill(RadialGradient(
                        colors: [.white, Color(hex: 0xB6D5EA), Color(hex: 0x7DA8C7)],
                        center: .topLeading, startRadius: 1, endRadius: 16
                    ))
                    .overlay(Circle().strokeBorder(.white.opacity(0.85), lineWidth: 1.2))
                    .frame(width: w * 0.075, height: w * 0.075)
                    .shadow(color: Color(hex: 0x2F6B94).opacity(0.35), radius: 5, x: -2, y: 3)
                    .position(x: w * 0.90, y: h * 0.5)

                // Polished chrome / acrylic beveled edge
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .strokeBorder(
                        LinearGradient(
                            colors: [.white.opacity(0.85), theme.bezelInner.opacity(0.65)],
                            startPoint: .topLeading, endPoint: .bottomTrailing
                        ),
                        lineWidth: 5
                    )
            }
        }
        .allowsHitTesting(false)
    }
}

// MARK: - 6. Sci-Fi Cyber Deck Shell (科幻折叠机甲终端)

private struct CyberDeckCover: View {
    let skin: SkinID
    let grid: HomeGridMetrics
    let iconMode: IconGridMode
    let offset: Double
    let sweep: Double

    var body: some View {
        GeometryReader { proxy in
            let w = proxy.size.width
            let h = proxy.size.height
            ZStack {
                // Dark translucent cyber viewport peeking into the glowing neon chamber
                Cabinet3DCavityView(skin: skin, grid: grid, iconMode: iconMode, offset: offset)
                    .blur(radius: 14)
                    .opacity(0.48)
                MaterialSurface(spec: skin.doorMaterial, sweep: sweep)
                    .opacity(0.78)

                // Chamfered sci-fi armor inner frame
                ChamferedRectShape(cut: w * 0.085)
                    .stroke(
                        LinearGradient(
                            colors: [Color(hex: 0x2BD2FF), Color(hex: 0xFF3CAC)],
                            startPoint: .topLeading, endPoint: .bottomTrailing
                        ),
                        lineWidth: 2
                    )
                    .shadow(color: Color(hex: 0x2BD2FF).opacity(0.65), radius: 6)
                    .padding(w * 0.055)

                // Top cyan energy status bar + 3 LED indicator dots
                HStack(spacing: 6) {
                    Capsule().fill(Color(hex: 0x2BD2FF)).frame(width: w * 0.16, height: 3.5)
                        .shadow(color: Color(hex: 0x2BD2FF), radius: 5)
                    Spacer()
                    ForEach(0..<3, id: \.self) { idx in
                        Circle()
                            .fill(idx == 0 ? Color(hex: 0xFF3CAC) : Color(hex: 0x2BD2FF).opacity(0.75))
                            .frame(width: 5, height: 5)
                            .shadow(color: idx == 0 ? Color(hex: 0xFF3CAC) : Color(hex: 0x2BD2FF), radius: 4)
                    }
                }
                .padding(.horizontal, w * 0.12)
                .position(x: w * 0.5, y: h * 0.055)

                // Bottom magenta neon pulse bar
                Capsule()
                    .fill(Color(hex: 0xFF3CAC))
                    .frame(width: w * 0.32, height: 3.5)
                    .shadow(color: Color(hex: 0xFF3CAC), radius: 6)
                    .position(x: w * 0.5, y: h * 0.945)
            }
        }
        .allowsHitTesting(false)
    }
}

private struct ChamferedRectShape: Shape {
    let cut: CGFloat

    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX + cut, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX - cut, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.minY + cut))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - cut))
        p.addLine(to: CGPoint(x: rect.maxX - cut, y: rect.maxY))
        p.addLine(to: CGPoint(x: rect.minX + cut, y: rect.maxY))
        p.addLine(to: CGPoint(x: rect.minX, y: rect.maxY - cut))
        p.addLine(to: CGPoint(x: rect.minX, y: rect.minY + cut))
        p.closeSubpath()
        return p
    }
}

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
            case .creamWhite: CuteJournalCover(skin: skin, sweep: sweep)
            case .walnut: WalnutSlatsCover(skin: skin, sweep: sweep)
            case .matteBlack: LuggageCaseCover(skin: skin, sweep: sweep)
            case .gold24k: JewelryBoxCover(skin: skin, sweep: sweep)
            case .acrylic: FrostedShowcaseCover(skin: skin, grid: grid, iconMode: iconMode, offset: offset, sweep: sweep)
            case .cyberGradient: CyberDeckCover(skin: skin, grid: grid, iconMode: iconMode, offset: offset, sweep: sweep)
            }
        }
    }
}

/// Renders a full-bleed Midjourney CGI cover backdrop with a subtle outer rim and Live Photo sweep.
private struct CGICoverBackdropView: View {
    let image: Image
    let skin: SkinID
    let sweep: Double

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                image.resizable().interpolation(.high).scaledToFill()
                    .frame(width: proxy.size.width, height: proxy.size.height)
                    .clipped()
                LiveSweepOverlay(color: skin.theme3D.ledGlow, sweep: sweep, intensity: 0.45)
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.18), lineWidth: 1.5)
            }
        }
        .allowsHitTesting(false)
    }
}

/// Diagonal specular light sweep used on Live Photo exports (strictly 0 when sweep == 0).
private struct LiveSweepOverlay: View {
    let color: Color
    let sweep: Double
    var intensity: Double = 0.45

    var body: some View {
        if sweep > 0 && sweep < 1 {
            let envelope = sin(sweep * .pi)
            LinearGradient(
                colors: [.clear, color.opacity(intensity * envelope), .clear],
                startPoint: UnitPoint(x: sweep * 1.4 - 0.5, y: sweep * 1.4 - 0.5),
                endPoint: UnitPoint(x: sweep * 1.4 + 0.1, y: sweep * 1.4 + 0.1)
            )
            .blendMode(.plusLighter)
        }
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
            let spineW = w * 0.105

            ZStack(alignment: .leading) {
                MaterialSurface(spec: skin.doorMaterial, sweep: sweep)
                LinearGradient(
                    colors: [Color(hex: 0xFFFDF8).opacity(0.42), .clear, Color(hex: 0x9E8462).opacity(0.18)],
                    startPoint: .topLeading, endPoint: .bottomTrailing
                )
                RadialGradient(
                    colors: [Color.white.opacity(0.22), .clear, Color(hex: 0x7A6040).opacity(0.14)],
                    center: UnitPoint(x: 0.45, y: 0.36), startRadius: w * 0.08, endRadius: h * 0.72
                )

                journalSpine(spineW: spineW, height: h)
                stitchedBorder(spineW: spineW, w: w, h: h)
                elasticBand(w: w, h: h)
                leatherClasp(w: w, h: h)
                LiveSweepOverlay(color: Color(hex: 0xFFF4DC), sweep: sweep, intensity: 0.35)

                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .strokeBorder(
                        LinearGradient(
                            colors: [.white.opacity(0.68), Color(hex: 0xD2BE9E).opacity(0.5), Color(hex: 0x9B8465).opacity(0.45)],
                            startPoint: .topLeading, endPoint: .bottomTrailing
                        ),
                        lineWidth: 2.5
                    )
            }
        }
        .allowsHitTesting(false)
    }

    private func journalSpine(spineW: CGFloat, height: CGFloat) -> some View {
        HStack(spacing: 0) {
            Rectangle()
                .fill(LinearGradient(
                    colors: [Color(hex: 0xC8B497), Color(hex: 0xF3E9D8), Color(hex: 0xE8DAC4), Color(hex: 0xCBB79A)],
                    startPoint: .leading, endPoint: .trailing
                ))
                .frame(width: spineW, height: height)
                .overlay {
                    LinearGradient(
                        colors: [.white.opacity(0.28), .clear, Color(hex: 0x6B5438).opacity(0.2)],
                        startPoint: .top, endPoint: .bottom
                    )
                }
            Rectangle()
                .fill(LinearGradient(
                    colors: [Color(hex: 0x7E674A).opacity(0.48), Color(hex: 0x7E674A).opacity(0.12), .clear],
                    startPoint: .leading, endPoint: .trailing
                ))
                .frame(width: 5, height: height)
            Rectangle().fill(Color.white.opacity(0.55)).frame(width: 1.5, height: height)
        }
        .shadow(color: Color(hex: 0x6E563B).opacity(0.14), radius: 6, x: 4, y: 0)
    }

    @ViewBuilder
    private func stitchedBorder(spineW: CGFloat, w: CGFloat, h: CGFloat) -> some View {
        let lead = spineW + w * 0.042
        let trail = w * 0.046
        let vert = h * 0.036

        RoundedRectangle(cornerRadius: 19, style: .continuous)
            .strokeBorder(Color(hex: 0x9C8364).opacity(0.2), lineWidth: 2.2)
            .padding(.leading, lead - 2).padding(.trailing, trail - 2).padding(.vertical, vert - 2)

        RoundedRectangle(cornerRadius: 18, style: .continuous)
            .strokeBorder(Color(hex: 0x6E573B).opacity(0.28), style: StrokeStyle(lineWidth: 1.6, lineCap: .round, dash: [5.5, 5.5]))
            .offset(x: 0.6, y: 0.9)
            .padding(.leading, lead).padding(.trailing, trail).padding(.vertical, vert)

        RoundedRectangle(cornerRadius: 18, style: .continuous)
            .strokeBorder(Color(hex: 0xC8B08F), style: StrokeStyle(lineWidth: 1.35, lineCap: .round, dash: [5.5, 5.5]))
            .padding(.leading, lead).padding(.trailing, trail).padding(.vertical, vert)
    }

    private func elasticBand(w: CGFloat, h: CGFloat) -> some View {
        Rectangle()
            .fill(LinearGradient(
                colors: [Color(hex: 0xD98777), Color(hex: 0xF5B9AA), Color(hex: 0xEEAA9A), Color(hex: 0xD28070)],
                startPoint: .leading, endPoint: .trailing
            ))
            .overlay {
                LinearGradient(
                    colors: [Color(hex: 0x7A3D31).opacity(0.28), .clear, .clear, Color(hex: 0x7A3D31).opacity(0.32)],
                    startPoint: .top, endPoint: .bottom
                )
            }
            .overlay(alignment: .leading) { Rectangle().fill(Color.white.opacity(0.26)).frame(width: 1) }
            .frame(width: w * 0.044, height: h)
            .shadow(color: Color(hex: 0x5E3828).opacity(0.26), radius: 5, x: -3.5, y: 0)
            .position(x: w * 0.872, y: h * 0.5)
    }

    private func leatherClasp(w: CGFloat, h: CGFloat) -> some View {
        let tabW = w * 0.135
        let tabH = h * 0.058
        let snapSize = w * 0.044
        let tabShape = UnevenRoundedRectangle(topLeadingRadius: tabH * 0.48, bottomLeadingRadius: tabH * 0.48)

        return ZStack(alignment: .leading) {
            tabShape
                .fill(LinearGradient(
                    colors: [Color(hex: 0xF6BFB0), Color(hex: 0xE79E8D), Color(hex: 0xD48675)],
                    startPoint: .top, endPoint: .bottom
                ))
                .overlay {
                    tabShape.strokeBorder(Color(hex: 0xFFF0E6).opacity(0.55), style: StrokeStyle(lineWidth: 0.9, dash: [3.5, 3]))
                        .padding(3.5)
                }
                .overlay { tabShape.strokeBorder(Color.white.opacity(0.35), lineWidth: 1) }
                .shadow(color: Color(hex: 0x5A3628).opacity(0.32), radius: 6, x: -3, y: 3)

            Circle()
                .fill(RadialGradient(
                    colors: [.white, Color(hex: 0xFFF4DF), Color(hex: 0xD8BE94)],
                    center: .topLeading, startRadius: 1, endRadius: snapSize * 0.72
                ))
                .overlay(Circle().strokeBorder(Color(hex: 0xC69D59).opacity(0.85), lineWidth: 1.2))
                .frame(width: snapSize, height: snapSize)
                .shadow(color: Color(hex: 0x5A3628).opacity(0.32), radius: 2.5, x: -1, y: 1.5)
                .padding(.leading, tabW * 0.22)
        }
        .frame(width: tabW, height: tabH)
        .position(x: w - tabW * 0.5, y: h * 0.5)
    }
}

// MARK: - 2. Walnut Slatted Desk Wall (Fallback)

private struct WalnutSlatsCover: View {
    let skin: SkinID
    let sweep: Double

    var body: some View {
        GeometryReader { proxy in
            let w = proxy.size.width
            let h = proxy.size.height
            ZStack(alignment: .top) {
                MaterialSurface(spec: skin.doorMaterial, sweep: sweep)
                TextureAsset.walnut.image.resizable(resizingMode: .tile).opacity(0.75).blendMode(.overlay)
                HStack(spacing: w * 0.018) {
                    ForEach(0..<13, id: \.self) { _ in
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
                    Rectangle()
                        .fill(LinearGradient(colors: [Color(hex: 0xF3D48B), Color(hex: 0x9C752D)], startPoint: .top, endPoint: .bottom))
                        .frame(height: 4)
                        .shadow(color: .black.opacity(0.45), radius: 4, y: 3)
                }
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

// MARK: - 3. Matte Black Aluminum Gear Case (Fallback)

private struct LuggageCaseCover: View {
    let skin: SkinID
    let sweep: Double

    var body: some View {
        GeometryReader { proxy in
            let w = proxy.size.width
            let h = proxy.size.height
            ZStack {
                MaterialSurface(spec: skin.doorMaterial, sweep: sweep)
                HStack(spacing: w * 0.055) {
                    ForEach(0..<8, id: \.self) { _ in
                        Capsule()
                            .fill(LinearGradient(
                                colors: [.black.opacity(0.65), .white.opacity(0.09), .black.opacity(0.45)],
                                startPoint: .leading, endPoint: .trailing
                            ))
                            .frame(width: max(w * 0.032, 6))
                    }
                }
                .padding(.vertical, h * 0.055)
                LuggageCornerBumpers(size: proxy.size)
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
        let s = size.width * 0.16
        ZStack {
            bumper(s).position(x: s * 0.45, y: s * 0.45)
            bumper(s).rotationEffect(.degrees(90)).position(x: size.width - s * 0.45, y: s * 0.45)
            bumper(s).rotationEffect(.degrees(180)).position(x: size.width - s * 0.45, y: size.height - s * 0.45)
            bumper(s).rotationEffect(.degrees(270)).position(x: s * 0.45, y: size.height - s * 0.45)
        }
    }

    private func bumper(_ s: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: 16, style: .continuous)
            .fill(LinearGradient(colors: [Color(hex: 0x4E5159), Color(hex: 0x1D1E22)], startPoint: .topLeading, endPoint: .bottomTrailing))
            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(.white.opacity(0.2), lineWidth: 1))
            .overlay(alignment: .bottomTrailing) { Circle().fill(.white.opacity(0.35)).frame(width: 5, height: 5).padding(9) }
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
                anisotropicGoldSheen(size: proxy.size)
                artDecoMolding(w: w)
                artDecoCorners(w: w, h: h)

                // Subtle lid seam hairline near bottom rim
                Rectangle()
                    .fill(LinearGradient(
                        colors: [.clear, Color(hex: 0x4A3008).opacity(0.55), Color(hex: 0x4A3008).opacity(0.55), .clear],
                        startPoint: .leading, endPoint: .trailing
                    ))
                    .frame(width: w * 0.82, height: 1)
                    .position(x: w * 0.5, y: h * 0.942)

                jewelryClasp(w: w, h: h)
                LiveSweepOverlay(color: Color(hex: 0xFFF7D1), sweep: sweep, intensity: 0.55)
                outerGoldBezel(w: w)
            }
        }
        .allowsHitTesting(false)
    }

    @ViewBuilder
    private func anisotropicGoldSheen(size: CGSize) -> some View {
        LinearGradient(
            colors: [
                Color(hex: 0x5C3D0C).opacity(0.35), Color(hex: 0xFFF5C8).opacity(0.38), .clear,
                Color(hex: 0x7A5414).opacity(0.28), Color(hex: 0xFFE9A0).opacity(0.32), Color(hex: 0x4A3008).opacity(0.42),
            ],
            startPoint: .topLeading, endPoint: .bottomTrailing
        )
        RadialGradient(
            colors: [Color(hex: 0xFFF8D6).opacity(0.26), .clear, Color(hex: 0x3D2605).opacity(0.28)],
            center: UnitPoint(x: 0.35, y: 0.25), startRadius: size.width * 0.05, endRadius: size.height * 0.78
        )
    }

    @ViewBuilder
    private func artDecoMolding(w: CGFloat) -> some View {
        let outerPad = w * 0.058
        RoundedRectangle(cornerRadius: 21, style: .continuous)
            .strokeBorder(
                LinearGradient(
                    colors: [Color(hex: 0xFFF9DC).opacity(0.9), Color(hex: 0xA87A24).opacity(0.65), Color(hex: 0xFFF0B8).opacity(0.75)],
                    startPoint: .topLeading, endPoint: .bottomTrailing
                ),
                lineWidth: 2
            )
            .padding(outerPad)
        RoundedRectangle(cornerRadius: 17, style: .continuous)
            .strokeBorder(Color(hex: 0x3B2508).opacity(0.68), lineWidth: 2.6)
            .padding(outerPad + 3)
        RoundedRectangle(cornerRadius: 14, style: .continuous)
            .strokeBorder(
                LinearGradient(
                    colors: [Color(hex: 0x6E4B10).opacity(0.75), Color(hex: 0xFFF3C4).opacity(0.85)],
                    startPoint: .topLeading, endPoint: .bottomTrailing
                ),
                lineWidth: 1.4
            )
            .padding(w * 0.088)
    }

    @ViewBuilder
    private func artDecoCorners(w: CGFloat, h: CGFloat) -> some View {
        ForEach([0.092, 0.908], id: \.self) { xF in
            ForEach([0.054, 0.946], id: \.self) { yF in
                ZStack {
                    Rectangle().fill(Color(hex: 0x4A3008).opacity(0.65)).frame(width: 10, height: 10).rotationEffect(.degrees(45))
                    Rectangle()
                        .fill(LinearGradient(
                            colors: [Color(hex: 0xFFFBE0), Color(hex: 0xC99835)],
                            startPoint: .topLeading, endPoint: .bottomTrailing
                        ))
                        .frame(width: 7, height: 7)
                        .rotationEffect(.degrees(45))
                }
                .shadow(color: Color(hex: 0x3D2605).opacity(0.55), radius: 2, y: 1)
                .position(x: w * xF, y: h * yF)
            }
        }
    }

    private func jewelryClasp(w: CGFloat, h: CGFloat) -> some View {
        let claspW = w * 0.21
        let claspH = h * 0.036
        let jewelD = min(claspH * 0.56, 13)

        return ZStack {
            RoundedRectangle(cornerRadius: 9, style: .continuous)
                .fill(LinearGradient(
                    colors: [Color(hex: 0xFFF9DC), Color(hex: 0xD8A844), Color(hex: 0x8F6418), Color(hex: 0xB8892B)],
                    startPoint: .top, endPoint: .bottom
                ))
                .overlay {
                    RoundedRectangle(cornerRadius: 9, style: .continuous)
                        .strokeBorder(
                            LinearGradient(
                                colors: [Color(hex: 0xFFFDF0), Color(hex: 0x5E3E09)],
                                startPoint: .topLeading, endPoint: .bottomTrailing
                            ),
                            lineWidth: 1.2
                        )
                }
                .shadow(color: Color(hex: 0x261704).opacity(0.52), radius: 6, y: 3)

            Circle()
                .fill(RadialGradient(
                    colors: [Color(hex: 0x6B5238), Color(hex: 0x24170D), Color(hex: 0x0E0905)],
                    center: .topLeading, startRadius: 0.5, endRadius: jewelD * 0.65
                ))
                .overlay(alignment: .topLeading) {
                    Circle().fill(.white.opacity(0.75)).frame(width: jewelD * 0.26, height: jewelD * 0.26)
                        .offset(x: jewelD * 0.22, y: jewelD * 0.2)
                }
                .overlay(Circle().strokeBorder(Color(hex: 0xFFF3C4), lineWidth: 1.25))
                .frame(width: jewelD, height: jewelD)
        }
        .frame(width: claspW, height: claspH)
        .position(x: w * 0.5, y: h * 0.942)
    }

    @ViewBuilder
    private func outerGoldBezel(w: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: 28, style: .continuous)
            .strokeBorder(
                LinearGradient(
                    colors: [Color(hex: 0xFFF8D8), Color(hex: 0xC89836), Color(hex: 0x6E4A0E)],
                    startPoint: .topLeading, endPoint: .bottomTrailing
                ),
                lineWidth: max(w * 0.016, 5)
            )
        RoundedRectangle(cornerRadius: 27, style: .continuous)
            .strokeBorder(Color(hex: 0xFFFBE6).opacity(0.65), lineWidth: 1)
            .padding(1)
    }
}

// MARK: - 5. Frosted Acrylic Collectibles Case (Fallback)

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
                Cabinet3DCavityView(skin: skin, grid: grid, iconMode: iconMode, offset: offset).blur(radius: 11).saturation(1.15)
                MaterialSurface(spec: skin.doorMaterial, sweep: sweep).opacity(0.52)
                LinearGradient(
                    colors: [.white.opacity(0.45), .white.opacity(0.06), .clear, .white.opacity(0.24)],
                    startPoint: .topLeading, endPoint: .bottomTrailing
                )
                Circle()
                    .fill(RadialGradient(
                        colors: [.white, Color(hex: 0xB6D5EA), Color(hex: 0x7DA8C7)],
                        center: .topLeading, startRadius: 1, endRadius: 16
                    ))
                    .overlay(Circle().strokeBorder(.white.opacity(0.85), lineWidth: 1.2))
                    .frame(width: w * 0.075, height: w * 0.075)
                    .shadow(color: Color(hex: 0x2F6B94).opacity(0.35), radius: 5, x: -2, y: 3)
                    .position(x: w * 0.90, y: h * 0.5)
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

// MARK: - 6. Sci-Fi Cyber Deck Shell (Fallback)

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
                Cabinet3DCavityView(skin: skin, grid: grid, iconMode: iconMode, offset: offset).blur(radius: 14).opacity(0.48)
                MaterialSurface(spec: skin.doorMaterial, sweep: sweep).opacity(0.78)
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
                HStack(spacing: 6) {
                    Capsule().fill(Color(hex: 0x2BD2FF)).frame(width: w * 0.16, height: 3.5).shadow(color: Color(hex: 0x2BD2FF), radius: 5)
                    Spacer()
                    ForEach(0..<3, id: \.self) { idx in
                        let c = idx == 0 ? Color(hex: 0xFF3CAC) : Color(hex: 0x2BD2FF).opacity(0.75)
                        Circle().fill(c).frame(width: 5, height: 5).shadow(color: c, radius: 4)
                    }
                }
                .padding(.horizontal, w * 0.12)
                .position(x: w * 0.5, y: h * 0.055)
                Capsule().fill(Color(hex: 0xFF3CAC)).frame(width: w * 0.32, height: 3.5)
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

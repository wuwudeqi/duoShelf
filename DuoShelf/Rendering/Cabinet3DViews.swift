import SwiftUI
import ThemeCanvasCore

/// One-point perspective 3D showcase cabinet interior with angled side walls,
/// recessed ceiling LED light strip, beveled 3D shelf decks and ambient occlusion.
struct Cabinet3DCavityView: View {
    let skin: SkinID
    let grid: HomeGridMetrics
    let iconMode: IconGridMode
    let offset: Double
    var showCenterDivider: Bool = false

    var body: some View {
        let theme = skin.theme3D
        let cgiInside = BackdropCatalog.insideImage(for: skin)
        GeometryReader { proxy in
            let size = proxy.size
            let insetX = size.width * 0.088
            let topY = size.height * 0.052
            let bottomY = size.height * 0.042
            let backRect = CGRect(x: insetX, y: topY, width: size.width - insetX * 2, height: size.height - topY - bottomY)

            ZStack(alignment: .topLeading) {
                if let cgiInside {
                    cgiInside
                        .resizable()
                        .interpolation(.high)
                        .scaledToFill()
                        .frame(width: size.width, height: size.height)
                        .clipped()
                } else {
                    backWall(theme: theme, rect: backRect, total: size)
                    angledWalls(theme: theme, backRect: backRect, size: size)
                    ceilingLight(theme: theme, backRect: backRect, size: size)
                }
                shelvesLayer(theme: theme, backRect: backRect, size: size, usesCGI: cgiInside != nil)
                if showCenterDivider {
                    centerDivider(theme: theme, size: size)
                }
                if cgiInside == nil {
                    outerChassisRim(theme: theme, size: size)
                } else {
                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .strokeBorder(
                            LinearGradient(
                                colors: [theme.shelfHighlight.opacity(0.32), .white.opacity(0.08), .black.opacity(0.24)],
                                startPoint: .topLeading, endPoint: .bottomTrailing
                            ),
                            lineWidth: 1.5
                        )
                }
            }
        }
        .allowsHitTesting(false)
    }

    // MARK: - Procedural Fallback Walls & Lighting

    @ViewBuilder
    private func backWall(theme: Cabinet3DTheme, rect: CGRect, total: CGSize) -> some View {
        ZStack {
            LinearGradient(colors: [theme.backWallTop, theme.backWallBottom], startPoint: .top, endPoint: .bottom)
            if theme.usesWoodTexture {
                TextureAsset.walnut.image.resizable(resizingMode: .tile).opacity(0.14).blendMode(.multiply)
            }
            VStack(spacing: 3) {
                ForEach(0..<3, id: \.self) { _ in
                    Capsule().fill(Color.black.opacity(theme.aoStrength * 0.45)).frame(width: rect.width * 0.22, height: 2.2)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .padding(.top, total.height * 0.032)
            RadialGradient(
                colors: [.clear, .black.opacity(theme.aoStrength * 0.65)],
                center: .center, startRadius: rect.width * 0.28, endRadius: max(rect.width, rect.height) * 0.72
            )
        }
        .frame(width: rect.width, height: rect.height)
        .position(x: rect.midX, y: rect.midY)
    }

    @ViewBuilder
    private func angledWalls(theme: Cabinet3DTheme, backRect: CGRect, size: CGSize) -> some View {
        let leftQuad = QuadShape(
            tl: .zero, tr: CGPoint(x: backRect.minX, y: backRect.minY),
            br: CGPoint(x: backRect.minX, y: backRect.maxY), bl: CGPoint(x: 0, y: size.height)
        )
        let rightQuad = QuadShape(
            tl: CGPoint(x: backRect.maxX, y: backRect.minY), tr: CGPoint(x: size.width, y: 0),
            br: CGPoint(x: size.width, y: size.height), bl: CGPoint(x: backRect.maxX, y: backRect.maxY)
        )
        leftQuad
            .fill(LinearGradient(colors: [theme.wallNear, theme.wallFar], startPoint: .leading, endPoint: .trailing))
            .overlay {
                if theme.usesWoodTexture {
                    TextureAsset.walnut.image.resizable(resizingMode: .tile).opacity(0.32).blendMode(.multiply).clipShape(leftQuad)
                }
            }
        rightQuad
            .fill(LinearGradient(colors: [theme.wallFar, theme.wallNear], startPoint: .leading, endPoint: .trailing))
            .overlay {
                if theme.usesWoodTexture {
                    TextureAsset.walnut.image.resizable(resizingMode: .tile).opacity(0.32).blendMode(.multiply).clipShape(rightQuad)
                }
            }
        sideWallGlows(theme: theme, backRect: backRect, size: size)
        QuadShape(
            tl: .zero, tr: CGPoint(x: size.width, y: 0),
            br: CGPoint(x: backRect.maxX, y: backRect.minY), bl: CGPoint(x: backRect.minX, y: backRect.minY)
        )
        .fill(LinearGradient(colors: [theme.bezelOuter, theme.ceilingColor], startPoint: .top, endPoint: .bottom))
        QuadShape(
            tl: CGPoint(x: backRect.minX, y: backRect.maxY), tr: CGPoint(x: backRect.maxX, y: backRect.maxY),
            br: CGPoint(x: size.width, y: size.height), bl: CGPoint(x: 0, y: size.height)
        )
        .fill(LinearGradient(colors: [theme.floorFar, theme.floorNear], startPoint: .top, endPoint: .bottom))
        Path { p in
            p.move(to: CGPoint(x: backRect.minX, y: backRect.minY))
            p.addLine(to: CGPoint(x: backRect.minX, y: backRect.maxY))
            p.move(to: CGPoint(x: backRect.maxX, y: backRect.minY))
            p.addLine(to: CGPoint(x: backRect.maxX, y: backRect.maxY))
        }
        .stroke(Color.black.opacity(theme.aoStrength * 0.55), lineWidth: 1)
    }

    @ViewBuilder
    private func sideWallGlows(theme: Cabinet3DTheme, backRect: CGRect, size: CGSize) -> some View {
        let stripW = max(size.width * 0.012, 3)
        let grad = LinearGradient(colors: [theme.ledGlow.opacity(0.65), theme.ledGlow.opacity(0.08)], startPoint: .top, endPoint: .bottom)
        grad.frame(width: stripW, height: size.height * 0.88).blur(radius: 3)
            .position(x: backRect.minX * 0.48, y: size.height * 0.48)
        grad.frame(width: stripW, height: size.height * 0.88).blur(radius: 3)
            .position(x: size.width - backRect.minX * 0.48, y: size.height * 0.48)
    }

    @ViewBuilder
    private func ceilingLight(theme: Cabinet3DTheme, backRect: CGRect, size: CGSize) -> some View {
        LinearGradient(colors: [theme.ledGlow.opacity(0.72), theme.ledGlow.opacity(0.18), .clear], startPoint: .top, endPoint: .bottom)
            .frame(width: size.width, height: size.height * 0.24)
        Capsule()
            .fill(theme.ledCore)
            .frame(width: backRect.width * 0.78, height: max(size.height * 0.011, 5))
            .shadow(color: theme.ledGlow, radius: 10, x: 0, y: 4)
            .shadow(color: theme.ledCore.opacity(0.9), radius: 3, x: 0, y: 1)
            .position(x: size.width / 2, y: backRect.minY * 0.62)
    }

    // MARK: - 3D Perspective Shelves

    @ViewBuilder
    private func shelvesLayer(theme: Cabinet3DTheme, backRect: CGRect, size: CGSize, usesCGI: Bool) -> some View {
        let surfaces = ShelfLayout.shelfSurfaces(for: grid, mode: iconMode, offset: offset)
        let dockY = ShelfLayout.dockSurface(for: grid, offset: offset)
        let frontInset = usesCGI ? size.width * theme.shelfFrontInset : size.width * 0.026
        let backInset = usesCGI ? size.width * theme.shelfBackInset : backRect.minX
        let lipH = max(size.height * 0.0125, 5)
        let deckDepth = max(size.height * 0.022, 8)

        ForEach(Array(surfaces.enumerated()), id: \.offset) { _, surface in
            PerspectiveShelfPlank(
                theme: theme, frontY: surface * size.height, deckDepth: deckDepth, lipHeight: lipH,
                frontLeftX: frontInset, frontRightX: size.width - frontInset,
                backLeftX: backInset, backRightX: size.width - backInset
            )
        }
        PerspectiveShelfPlank(
            theme: theme, frontY: dockY * size.height, deckDepth: deckDepth * 1.25, lipHeight: lipH * 1.32,
            frontLeftX: frontInset, frontRightX: size.width - frontInset,
            backLeftX: backInset, backRightX: size.width - backInset
        )
    }

    // MARK: - Duo Unfolded Center Divider & Outer Rim

    private func centerDivider(theme: Cabinet3DTheme, size: CGSize) -> some View {
        Rectangle()
            .fill(LinearGradient(colors: [theme.bezelInner, theme.bezelOuter, theme.bezelInner], startPoint: .leading, endPoint: .trailing))
            .frame(width: max(size.width * 0.028, 10), height: size.height)
            .shadow(color: .black.opacity(0.45), radius: 8)
            .position(x: size.width / 2, y: size.height / 2)
    }

    private func outerChassisRim(theme: Cabinet3DTheme, size: CGSize) -> some View {
        RoundedRectangle(cornerRadius: 28, style: .continuous)
            .strokeBorder(
                LinearGradient(
                    colors: [theme.bezelOuter, theme.bezelInner, theme.bezelOuter.opacity(0.85)],
                    startPoint: .topLeading, endPoint: .bottomTrailing
                ),
                lineWidth: max(size.width * 0.026, 7)
            )
            .overlay {
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.32), lineWidth: 1.2)
                    .padding(1)
            }
    }
}

/// One 3D shelf plank physically tuned per skin material: translucent glass with
/// center specular light bead (acrylic), 24K brushed metallic bevel (gold24k),
/// warm museum under-glow (walnut/matteBlack), crisp dual-tone neon rim
/// (cyberGradient), and soft warm diffuse shadow (creamWhite).
private struct PerspectiveShelfPlank: View {
    let theme: Cabinet3DTheme
    let frontY: CGFloat
    let deckDepth: CGFloat
    let lipHeight: CGFloat
    let frontLeftX: CGFloat
    let frontRightX: CGFloat
    let backLeftX: CGFloat
    let backRightX: CGFloat

    var body: some View {
        let backY = frontY - deckDepth
        let frontWidth = frontRightX - frontLeftX
        let centerX = (frontLeftX + frontRightX) / 2
        let topDeck = QuadShape(
            tl: CGPoint(x: backLeftX, y: backY), tr: CGPoint(x: backRightX, y: backY),
            br: CGPoint(x: frontRightX, y: frontY), bl: CGPoint(x: frontLeftX, y: frontY)
        )

        ZStack(alignment: .topLeading) {
            ambientOcclusionShadow
            underShelfLighting(centerX: centerX)
            topDeckLayer(topDeck: topDeck, backY: backY)
            frontLipLayer(frontWidth: frontWidth, centerX: centerX)
        }
    }

    @ViewBuilder
    private var ambientOcclusionShadow: some View {
        QuadShape(
            tl: CGPoint(x: frontLeftX, y: frontY + lipHeight * 0.65),
            tr: CGPoint(x: frontRightX, y: frontY + lipHeight * 0.65),
            br: CGPoint(x: backRightX, y: frontY + lipHeight + deckDepth * 2.15),
            bl: CGPoint(x: backLeftX, y: frontY + lipHeight + deckDepth * 2.15)
        )
        .fill(LinearGradient(
            colors: [theme.aoColor.opacity(theme.aoStrength * 0.72), theme.aoColor.opacity(theme.aoStrength * 0.22), .clear],
            startPoint: .top, endPoint: .bottom
        ))

        QuadShape(
            tl: CGPoint(x: frontLeftX, y: frontY + lipHeight * 0.85),
            tr: CGPoint(x: frontRightX, y: frontY + lipHeight * 0.85),
            br: CGPoint(x: backRightX + (frontRightX - backRightX) * 0.45, y: frontY + lipHeight + deckDepth * 0.55),
            bl: CGPoint(x: backLeftX - (backLeftX - frontLeftX) * 0.45, y: frontY + lipHeight + deckDepth * 0.55)
        )
        .fill(LinearGradient(colors: [theme.aoColor.opacity(theme.aoStrength * 0.92), .clear], startPoint: .top, endPoint: .bottom))
    }

    @ViewBuilder
    private func underShelfLighting(centerX: CGFloat) -> some View {
        let stripWidth = (backRightX - backLeftX) * 0.92
        switch theme.shelfStyle {
        case .oiledWalnut, .matteAnodized:
            Capsule()
                .fill(theme.underShelfGlow.opacity(theme.underShelfGlowOpacity * 0.75))
                .frame(width: stripWidth * 0.96, height: max(lipHeight * 0.55, 2.5))
                .blur(radius: 5)
                .position(x: centerX, y: frontY + lipHeight + 3)
            Capsule()
                .fill(Color(hex: 0xFFF3D4).opacity(theme.underShelfGlowOpacity * 0.9))
                .frame(width: stripWidth * 0.82, height: max(lipHeight * 0.24, 1.4))
                .blur(radius: 1.5)
                .position(x: centerX, y: frontY + lipHeight + 1.2)
        case .cyberNeon:
            Capsule()
                .fill(Color(hex: 0xFF2FA8).opacity(theme.underShelfGlowOpacity * 0.85))
                .frame(width: stripWidth * 1.04, height: max(lipHeight * 0.75, 4))
                .blur(radius: 6)
                .position(x: centerX, y: frontY + lipHeight + 2.5)
            Capsule()
                .fill(Color(hex: 0x5CF2FF).opacity(0.65))
                .frame(width: stripWidth * 0.7, height: 1.8)
                .blur(radius: 2)
                .position(x: centerX, y: frontY + lipHeight + 1.2)
        case .brushedGold:
            Capsule()
                .fill(theme.underShelfGlow.opacity(theme.underShelfGlowOpacity * 0.75))
                .frame(width: stripWidth * 0.94, height: max(lipHeight * 0.6, 3))
                .blur(radius: 4.5)
                .position(x: centerX, y: frontY + lipHeight + 2.2)
        case .frostedGlass:
            Capsule()
                .fill(theme.underShelfGlow.opacity(theme.underShelfGlowOpacity * 0.7))
                .frame(width: stripWidth * 1.02, height: max(lipHeight * 0.65, 3))
                .blur(radius: 5)
                .position(x: centerX, y: frontY + lipHeight + 2.5)
        case .warmPlaster:
            if theme.underShelfGlowOpacity > 0 {
                Capsule()
                    .fill(theme.underShelfGlow.opacity(theme.underShelfGlowOpacity * 0.65))
                    .frame(width: stripWidth * 0.88, height: max(lipHeight * 0.45, 2))
                    .blur(radius: 4)
                    .position(x: centerX, y: frontY + lipHeight + 2)
            }
        }
    }

    @ViewBuilder
    private func topDeckLayer(topDeck: QuadShape, backY: CGFloat) -> some View {
        topDeck.fill(LinearGradient(colors: [theme.shelfTopFar, theme.shelfTopNear], startPoint: .top, endPoint: .bottom))

        switch theme.shelfStyle {
        case .frostedGlass:
            topDeck.fill(LinearGradient(
                colors: [.white.opacity(0.42), .white.opacity(0.08), .clear, .white.opacity(0.28)],
                startPoint: .leading, endPoint: .trailing
            ))
            Path { p in
                p.move(to: CGPoint(x: backLeftX, y: backY + 0.5))
                p.addLine(to: CGPoint(x: backRightX, y: backY + 0.5))
            }
            .stroke(Color.white.opacity(0.38), lineWidth: 0.8)
        case .brushedGold:
            topDeck.fill(LinearGradient(
                colors: [
                    Color(hex: 0x5C3E0C).opacity(0.32), Color(hex: 0xFFF3C4).opacity(0.42),
                    Color(hex: 0xB88728).opacity(0.18), Color(hex: 0xFFF0B8).opacity(0.36),
                    Color(hex: 0x5C3E0C).opacity(0.35),
                ],
                startPoint: .leading, endPoint: .trailing
            ))
        case .oiledWalnut:
            TextureAsset.walnut.image.resizable(resizingMode: .tile).opacity(0.42).blendMode(.multiply).clipShape(topDeck)
            wallContactVignette(topDeck: topDeck, strength: 0.38)
        case .matteAnodized:
            topDeck.fill(LinearGradient(
                colors: [.black.opacity(0.38), Color(hex: 0xFFE6C2).opacity(0.10), .black.opacity(0.38)],
                startPoint: .leading, endPoint: .trailing
            ))
        case .cyberNeon:
            topDeck.fill(LinearGradient(
                colors: [
                    Color(hex: 0x2BD2FF).opacity(0.28), Color(hex: 0x160C30).opacity(0.1),
                    Color(hex: 0xFF2FA8).opacity(0.16), Color(hex: 0x160C30).opacity(0.1),
                    Color(hex: 0x2BD2FF).opacity(0.28),
                ],
                startPoint: .leading, endPoint: .trailing
            ))
        case .warmPlaster:
            wallContactVignette(topDeck: topDeck, strength: 0.18)
        }
    }

    private func wallContactVignette(topDeck: QuadShape, strength: Double) -> some View {
        topDeck.fill(LinearGradient(
            colors: [theme.aoColor.opacity(strength), .clear, .clear, theme.aoColor.opacity(strength)],
            startPoint: .leading, endPoint: .trailing
        ))
    }

    @ViewBuilder
    private func frontLipLayer(frontWidth: CGFloat, centerX: CGFloat) -> some View {
        switch theme.shelfStyle {
        case .frostedGlass:
            frostedGlassLip(frontWidth: frontWidth, centerX: centerX)
        case .brushedGold:
            brushedGoldLip(frontWidth: frontWidth)
        case .cyberNeon:
            cyberNeonLip(frontWidth: frontWidth)
        case .oiledWalnut, .matteAnodized, .warmPlaster:
            standardBevelLip(frontWidth: frontWidth)
        }
    }

    @ViewBuilder
    private func frostedGlassLip(frontWidth: CGFloat, centerX: CGFloat) -> some View {
        Rectangle()
            .fill(LinearGradient(
                colors: [.white.opacity(0.88), Color(hex: 0xBDE5FA).opacity(0.68), Color(hex: 0x76B6DC).opacity(0.75)],
                startPoint: .top, endPoint: .bottom
            ))
            .frame(width: frontWidth, height: lipHeight)
            .overlay(alignment: .top) {
                Rectangle()
                    .fill(LinearGradient(
                        colors: [.white.opacity(0.65), .white, .white.opacity(0.65)],
                        startPoint: .leading, endPoint: .trailing
                    ))
                    .frame(height: 1.3)
            }
            .overlay(alignment: .bottom) {
                Rectangle().fill(Color(hex: 0x3D7BA3).opacity(0.45)).frame(height: 0.9)
            }
            .offset(x: frontLeftX, y: frontY)

        // Center specular light bead inspired by IMG_5660 Row 3 Col 3
        Ellipse()
            .fill(RadialGradient(
                colors: [.white.opacity(0.95), Color(hex: 0xC4EEFF).opacity(0.55), .clear],
                center: .center, startRadius: 0.5, endRadius: frontWidth * 0.14
            ))
            .frame(width: frontWidth * 0.28, height: lipHeight * 2.2)
            .blur(radius: 2)
            .position(x: centerX, y: frontY + lipHeight * 0.45)

        Capsule()
            .fill(Color.white)
            .frame(width: frontWidth * 0.085, height: max(lipHeight * 0.42, 2))
            .shadow(color: Color(hex: 0xB8ECFF), radius: 4)
            .position(x: centerX, y: frontY + lipHeight * 0.42)
    }

    private func brushedGoldLip(frontWidth: CGFloat) -> some View {
        Rectangle()
            .fill(LinearGradient(
                colors: [Color(hex: 0xFFF3C4), Color(hex: 0xE2B651), Color(hex: 0xB58222), Color(hex: 0x6E4A0D)],
                startPoint: .top, endPoint: .bottom
            ))
            .overlay {
                LinearGradient(
                    colors: [
                        Color(hex: 0x5A3A09).opacity(0.35), Color(hex: 0xFFF8DB).opacity(0.55),
                        .clear, Color(hex: 0xFFF3C2).opacity(0.38), Color(hex: 0x5A3A09).opacity(0.42),
                    ],
                    startPoint: .leading, endPoint: .trailing
                )
            }
            .frame(width: frontWidth, height: lipHeight)
            .overlay(alignment: .top) { Rectangle().fill(theme.shelfHighlight).frame(height: 1.35) }
            .overlay(alignment: .bottom) { Rectangle().fill(Color(hex: 0x3D2605).opacity(0.75)).frame(height: 1.1) }
            .offset(x: frontLeftX, y: frontY)
    }

    private func cyberNeonLip(frontWidth: CGFloat) -> some View {
        Rectangle()
            .fill(LinearGradient(colors: [theme.shelfFrontTop, theme.shelfFrontBottom], startPoint: .top, endPoint: .bottom))
            .frame(width: frontWidth, height: lipHeight)
            .overlay(alignment: .top) {
                Rectangle()
                    .fill(LinearGradient(
                        colors: [Color(hex: 0x2BD2FF), Color(hex: 0xA8F7FF), Color(hex: 0x2BD2FF)],
                        startPoint: .leading, endPoint: .trailing
                    ))
                    .frame(height: 1.45)
                    .shadow(color: Color(hex: 0x2BD2FF).opacity(0.9), radius: 3)
            }
            .overlay(alignment: .bottom) { Rectangle().fill(Color(hex: 0xFF2FA8).opacity(0.88)).frame(height: 1.15) }
            .offset(x: frontLeftX, y: frontY)
    }

    private func standardBevelLip(frontWidth: CGFloat) -> some View {
        Rectangle()
            .fill(LinearGradient(colors: [theme.shelfFrontTop, theme.shelfFrontBottom], startPoint: .top, endPoint: .bottom))
            .overlay {
                if theme.usesWoodTexture {
                    TextureAsset.walnut.image.resizable(resizingMode: .tile).opacity(0.28).blendMode(.multiply)
                }
            }
            .frame(width: frontWidth, height: lipHeight)
            .overlay(alignment: .top) {
                Rectangle()
                    .fill(LinearGradient(
                        colors: [theme.shelfHighlight.opacity(0.45), theme.shelfHighlight, theme.shelfHighlight.opacity(0.45)],
                        startPoint: .leading, endPoint: .trailing
                    ))
                    .frame(height: 1.25)
            }
            .overlay(alignment: .bottom) { Rectangle().fill(theme.aoColor.opacity(0.45)).frame(height: 1) }
            .offset(x: frontLeftX, y: frontY)
    }
}

/// High-realism 3D cabinet door surface: thick beveled frame, real walnut
/// texture, or semi-transparent frosted acrylic peeking into the 3D shelves.
struct Cabinet3DDoorSurface: View {
    let skin: SkinID
    let grid: HomeGridMetrics
    let iconMode: IconGridMode
    let offset: Double
    var sweep: Double = 0

    var body: some View {
        let theme = skin.theme3D
        GeometryReader { proxy in
            let size = proxy.size
            let inset = size.width * 0.055
            ZStack {
                if theme.isFrostedDoor {
                    Cabinet3DCavityView(skin: skin, grid: grid, iconMode: iconMode, offset: offset).blur(radius: 13).saturation(1.1)
                    MaterialSurface(spec: skin.doorMaterial, sweep: sweep).opacity(0.55)
                    LinearGradient(
                        colors: [.white.opacity(0.38), .white.opacity(0.05), .clear, .white.opacity(0.22)],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    )
                } else {
                    MaterialSurface(spec: skin.doorMaterial, sweep: sweep)
                    if theme.usesWoodTexture {
                        TextureAsset.walnut.image.resizable(resizingMode: .tile).opacity(0.72).blendMode(.overlay)
                        LinearGradient(
                            colors: [.white.opacity(0.12), .clear, .black.opacity(0.22)],
                            startPoint: .topLeading, endPoint: .bottomTrailing
                        )
                    }
                }

                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .strokeBorder(Color.black.opacity(theme.isFrostedDoor ? 0.14 : 0.24), lineWidth: 2)
                    .padding(inset)
                RoundedRectangle(cornerRadius: 17, style: .continuous)
                    .strokeBorder(Color.white.opacity(theme.isFrostedDoor ? 0.55 : 0.26), lineWidth: 1.2)
                    .padding(inset + 1.5)
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .strokeBorder(
                        LinearGradient(
                            colors: [Color.white.opacity(0.45), theme.bezelInner.opacity(0.65)],
                            startPoint: .topLeading, endPoint: .bottomTrailing
                        ),
                        lineWidth: max(size.width * 0.018, 4)
                    )

                DoorHandle3D(theme: theme, width: size.width * 0.024, height: size.height * 0.115)
                    .position(x: size.width - inset * 1.65, y: size.height * 0.5)
            }
        }
        .allowsHitTesting(false)
    }
}

private struct DoorHandle3D: View {
    let theme: Cabinet3DTheme
    let width: CGFloat
    let height: CGFloat

    var body: some View {
        Capsule()
            .fill(LinearGradient(
                colors: [theme.handleMetalLight, theme.handleMetalDark, theme.handleMetalLight.opacity(0.7)],
                startPoint: .leading, endPoint: .trailing
            ))
            .overlay { Capsule().strokeBorder(Color.white.opacity(0.5), lineWidth: 0.75) }
            .frame(width: width, height: height)
            .shadow(color: .black.opacity(0.35), radius: 5, x: -3, y: 4)
    }
}

/// Arbitrary convex quadrilateral used for perspective walls and shelf decks.
struct QuadShape: Shape {
    let tl: CGPoint
    let tr: CGPoint
    let br: CGPoint
    let bl: CGPoint

    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: tl)
        p.addLine(to: tr)
        p.addLine(to: br)
        p.addLine(to: bl)
        p.closeSubpath()
        return p
    }
}

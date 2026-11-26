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
        GeometryReader { proxy in
            let size = proxy.size
            let insetX = size.width * 0.088
            let topY = size.height * 0.052
            let bottomY = size.height * 0.042
            let backRect = CGRect(
                x: insetX, y: topY,
                width: size.width - insetX * 2,
                height: size.height - topY - bottomY
            )

            ZStack(alignment: .topLeading) {
                if let cgiInside = BackdropCatalog.insideImage(for: skin) {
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
                shelvesLayer(theme: theme, backRect: backRect, size: size)
                if showCenterDivider {
                    centerDivider(theme: theme, size: size)
                }
                if BackdropCatalog.insideImage(for: skin) == nil {
                    outerChassisRim(theme: theme, size: size)
                } else {
                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .strokeBorder(Color.white.opacity(0.2), lineWidth: 1.5)
                }
            }
        }
        .allowsHitTesting(false)
    }

    // MARK: - Back wall

    @ViewBuilder
    private func backWall(theme: Cabinet3DTheme, rect: CGRect, total: CGSize) -> some View {
        ZStack {
            LinearGradient(
                colors: [theme.backWallTop, theme.backWallBottom],
                startPoint: .top, endPoint: .bottom
            )
            if theme.usesWoodTexture {
                TextureAsset.walnut.image
                    .resizable(resizingMode: .tile)
                    .opacity(0.14)
                    .blendMode(.multiply)
            }
            // Subtle architectural vent slots near the upper back wall.
            VStack(spacing: 3) {
                ForEach(0..<3, id: \.self) { _ in
                    Capsule()
                        .fill(Color.black.opacity(theme.aoStrength * 0.45))
                        .frame(width: rect.width * 0.22, height: 2.2)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .padding(.top, total.height * 0.032)

            // Interior corner ambient occlusion.
            RadialGradient(
                colors: [.clear, .black.opacity(theme.aoStrength * 0.65)],
                center: .center,
                startRadius: rect.width * 0.28,
                endRadius: max(rect.width, rect.height) * 0.72
            )
        }
        .frame(width: rect.width, height: rect.height)
        .position(x: rect.midX, y: rect.midY)
    }

    // MARK: - Perspective walls (left, right, ceiling, floor)

    @ViewBuilder
    private func angledWalls(theme: Cabinet3DTheme, backRect: CGRect, size: CGSize) -> some View {
        // Left angled wall
        QuadShape(
            tl: CGPoint(x: 0, y: 0), tr: CGPoint(x: backRect.minX, y: backRect.minY),
            br: CGPoint(x: backRect.minX, y: backRect.maxY), bl: CGPoint(x: 0, y: size.height)
        )
        .fill(LinearGradient(colors: [theme.wallNear, theme.wallFar], startPoint: .leading, endPoint: .trailing))
        .overlay {
            if theme.usesWoodTexture {
                TextureAsset.walnut.image
                    .resizable(resizingMode: .tile)
                    .opacity(0.32)
                    .blendMode(.multiply)
                    .clipShape(QuadShape(
                        tl: CGPoint(x: 0, y: 0), tr: CGPoint(x: backRect.minX, y: backRect.minY),
                        br: CGPoint(x: backRect.minX, y: backRect.maxY), bl: CGPoint(x: 0, y: size.height)
                    ))
            }
        }
        // Right angled wall
        QuadShape(
            tl: CGPoint(x: backRect.maxX, y: backRect.minY), tr: CGPoint(x: size.width, y: 0),
            br: CGPoint(x: size.width, y: size.height), bl: CGPoint(x: backRect.maxX, y: backRect.maxY)
        )
        .fill(LinearGradient(colors: [theme.wallFar, theme.wallNear], startPoint: .leading, endPoint: .trailing))
        .overlay {
            if theme.usesWoodTexture {
                TextureAsset.walnut.image
                    .resizable(resizingMode: .tile)
                    .opacity(0.32)
                    .blendMode(.multiply)
                    .clipShape(QuadShape(
                        tl: CGPoint(x: backRect.maxX, y: backRect.minY), tr: CGPoint(x: size.width, y: 0),
                        br: CGPoint(x: size.width, y: size.height), bl: CGPoint(x: backRect.maxX, y: backRect.maxY)
                    ))
            }
        }
        // Side wall specular light rails (gives strong 3D depth cue)
        sideWallGlows(theme: theme, backRect: backRect, size: size)

        // Ceiling
        QuadShape(
            tl: CGPoint(x: 0, y: 0), tr: CGPoint(x: size.width, y: 0),
            br: CGPoint(x: backRect.maxX, y: backRect.minY), bl: CGPoint(x: backRect.minX, y: backRect.minY)
        )
        .fill(LinearGradient(colors: [theme.bezelOuter, theme.ceilingColor], startPoint: .top, endPoint: .bottom))

        // Floor
        QuadShape(
            tl: CGPoint(x: backRect.minX, y: backRect.maxY), tr: CGPoint(x: backRect.maxX, y: backRect.maxY),
            br: CGPoint(x: size.width, y: size.height), bl: CGPoint(x: 0, y: size.height)
        )
        .fill(LinearGradient(colors: [theme.floorFar, theme.floorNear], startPoint: .top, endPoint: .bottom))

        // Crisp inner corner crease lines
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
        LinearGradient(colors: [theme.ledGlow.opacity(0.65), theme.ledGlow.opacity(0.08)], startPoint: .top, endPoint: .bottom)
            .frame(width: stripW, height: size.height * 0.88)
            .blur(radius: 3)
            .position(x: backRect.minX * 0.48, y: size.height * 0.48)
        LinearGradient(colors: [theme.ledGlow.opacity(0.65), theme.ledGlow.opacity(0.08)], startPoint: .top, endPoint: .bottom)
            .frame(width: stripW, height: size.height * 0.88)
            .blur(radius: 3)
            .position(x: size.width - backRect.minX * 0.48, y: size.height * 0.48)
    }

    // MARK: - Recessed ceiling LED bar

    @ViewBuilder
    private func ceilingLight(theme: Cabinet3DTheme, backRect: CGRect, size: CGSize) -> some View {
        // Broad downward wash illuminating the upper cavity
        LinearGradient(
            colors: [theme.ledGlow.opacity(0.72), theme.ledGlow.opacity(0.18), .clear],
            startPoint: .top, endPoint: .bottom
        )
        .frame(width: size.width, height: size.height * 0.24)

        // Recessed bright LED bar embedded in the ceiling trapezoid
        Capsule()
            .fill(theme.ledCore)
            .frame(width: backRect.width * 0.78, height: max(size.height * 0.011, 5))
            .shadow(color: theme.ledGlow, radius: 10, x: 0, y: 4)
            .shadow(color: theme.ledCore.opacity(0.9), radius: 3, x: 0, y: 1)
            .position(x: size.width / 2, y: backRect.minY * 0.62)
    }

    // MARK: - 3D perspective shelves

    @ViewBuilder
    private func shelvesLayer(theme: Cabinet3DTheme, backRect: CGRect, size: CGSize) -> some View {
        let surfaces = ShelfLayout.shelfSurfaces(for: grid, mode: iconMode, offset: offset)
        let dockY = ShelfLayout.dockSurface(for: grid, offset: offset)
        let rim = size.width * 0.026
        let lipH = max(size.height * 0.013, 5)
        let deckDepth = max(size.height * 0.022, 8)

        ForEach(Array(surfaces.enumerated()), id: \.offset) { _, surface in
            PerspectiveShelfPlank(
                theme: theme,
                frontY: surface * size.height,
                deckDepth: deckDepth,
                lipHeight: lipH,
                frontLeftX: rim,
                frontRightX: size.width - rim,
                backLeftX: backRect.minX,
                backRightX: backRect.maxX
            )
        }

        PerspectiveShelfPlank(
            theme: theme,
            frontY: dockY * size.height,
            deckDepth: deckDepth * 1.25,
            lipHeight: lipH * 1.35,
            frontLeftX: rim,
            frontRightX: size.width - rim,
            backLeftX: backRect.minX,
            backRightX: backRect.maxX
        )
    }

    // MARK: - Duo unfolded center divider & outer rim

    private func centerDivider(theme: Cabinet3DTheme, size: CGSize) -> some View {
        let dividerW = max(size.width * 0.028, 10)
        return Rectangle()
            .fill(LinearGradient(
                colors: [theme.bezelInner, theme.bezelOuter, theme.bezelInner],
                startPoint: .leading, endPoint: .trailing
            ))
            .frame(width: dividerW, height: size.height)
            .shadow(color: .black.opacity(0.45), radius: 8, x: 0, y: 0)
            .position(x: size.width / 2, y: size.height / 2)
    }

    private func outerChassisRim(theme: Cabinet3DTheme, size: CGSize) -> some View {
        let rim = max(size.width * 0.026, 7)
        return RoundedRectangle(cornerRadius: 28, style: .continuous)
            .strokeBorder(
                LinearGradient(
                    colors: [theme.bezelOuter, theme.bezelInner, theme.bezelOuter.opacity(0.85)],
                    startPoint: .topLeading, endPoint: .bottomTrailing
                ),
                lineWidth: rim
            )
            .overlay {
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.32), lineWidth: 1.2)
                    .padding(1)
            }
    }
}

/// One 3D shelf plank: receding trapezoidal top deck, beveled front edge,
/// crisp top specular line, under-shelf glow and soft ambient occlusion shadow.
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

        ZStack(alignment: .topLeading) {
            // Downward ambient occlusion shadow cast onto the back wall
            QuadShape(
                tl: CGPoint(x: backLeftX, y: frontY + lipHeight * 0.5),
                tr: CGPoint(x: backRightX, y: frontY + lipHeight * 0.5),
                br: CGPoint(x: backRightX, y: frontY + lipHeight + deckDepth * 1.9),
                bl: CGPoint(x: backLeftX, y: frontY + lipHeight + deckDepth * 1.9)
            )
            .fill(LinearGradient(
                colors: [Color.black.opacity(theme.aoStrength), .clear],
                startPoint: .top, endPoint: .bottom
            ))

            // Subtle under-shelf accent LED strip
            if theme.underShelfGlowOpacity > 0 {
                Capsule()
                    .fill(theme.underShelfGlow.opacity(theme.underShelfGlowOpacity))
                    .frame(width: (backRightX - backLeftX) * 0.92, height: max(lipHeight * 0.55, 2.5))
                    .blur(radius: 3.5)
                    .position(x: (frontLeftX + frontRightX) / 2, y: frontY + lipHeight + 2)
            }

            // Perspective top deck surface
            let topDeck = QuadShape(
                tl: CGPoint(x: backLeftX, y: backY),
                tr: CGPoint(x: backRightX, y: backY),
                br: CGPoint(x: frontRightX, y: frontY),
                bl: CGPoint(x: frontLeftX, y: frontY)
            )
            topDeck
                .fill(LinearGradient(
                    colors: [theme.shelfTopFar, theme.shelfTopNear],
                    startPoint: .top, endPoint: .bottom
                ))
            if theme.usesWoodTexture {
                TextureAsset.walnut.image
                    .resizable(resizingMode: .tile)
                    .opacity(0.35)
                    .blendMode(.multiply)
                    .clipShape(topDeck)
            }

            // Front thick lip with top-to-bottom shading
            Rectangle()
                .fill(LinearGradient(
                    colors: [theme.shelfFrontTop, theme.shelfFrontBottom],
                    startPoint: .top, endPoint: .bottom
                ))
                .frame(width: frontWidth, height: lipHeight)
                .overlay(alignment: .top) {
                    Rectangle().fill(theme.shelfHighlight).frame(height: 1.2)
                }
                .overlay(alignment: .bottom) {
                    Rectangle().fill(Color.black.opacity(0.35)).frame(height: 1)
                }
                .offset(x: frontLeftX, y: frontY)
        }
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
                    // Modern frosted glass door: blurred 3D cabinet glows behind!
                    Cabinet3DCavityView(skin: skin, grid: grid, iconMode: iconMode, offset: offset)
                        .blur(radius: 13)
                        .saturation(1.1)
                    MaterialSurface(spec: skin.doorMaterial, sweep: sweep)
                        .opacity(0.55)
                    // Diagonal glass reflection sheen
                    LinearGradient(
                        colors: [.white.opacity(0.38), .white.opacity(0.05), .clear, .white.opacity(0.22)],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    )
                } else {
                    MaterialSurface(spec: skin.doorMaterial, sweep: sweep)
                    if theme.usesWoodTexture {
                        TextureAsset.walnut.image
                            .resizable(resizingMode: .tile)
                            .opacity(0.72)
                            .blendMode(.overlay)
                        LinearGradient(
                            colors: [.white.opacity(0.12), .clear, .black.opacity(0.22)],
                            startPoint: .topLeading, endPoint: .bottomTrailing
                        )
                    }
                }

                // Recessed cabinet door panel molding (top-lit groove)
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .strokeBorder(Color.black.opacity(theme.isFrostedDoor ? 0.14 : 0.24), lineWidth: 2)
                    .padding(inset)
                RoundedRectangle(cornerRadius: 17, style: .continuous)
                    .strokeBorder(Color.white.opacity(theme.isFrostedDoor ? 0.55 : 0.26), lineWidth: 1.2)
                    .padding(inset + 1.5)

                // Outer 3D door bevel rim
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .strokeBorder(
                        LinearGradient(
                            colors: [Color.white.opacity(0.45), theme.bezelInner.opacity(0.65)],
                            startPoint: .topLeading, endPoint: .bottomTrailing
                        ),
                        lineWidth: max(size.width * 0.018, 4)
                    )

                // Realistic 3D cylindrical handle on right edge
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
            .overlay {
                Capsule()
                    .strokeBorder(Color.white.opacity(0.5), lineWidth: 0.75)
            }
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

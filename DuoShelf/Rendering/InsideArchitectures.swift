import SwiftUI
import ThemeCanvasCore

/// Dispatches each skin's inside (unfolded / home screen) to its own
/// physically distinct interior architecture:
/// 1. creamWhite    -> Open Spread Journal (page gutter, notebook rules, ribbon bookmark)
/// 2. walnut        -> Asymmetric Studio Walnut Bookshelf (left 6-tier + right double-height alcove)
/// 3. matteBlack    -> Open Rimowa Gear Case (zipper seam + left dividers + right X-straps & buckle)
/// 4. gold24k       -> Modular Velvet Jewelry Tray (espresso velvet pockets framed in 24K gold)
/// 5. acrylic       -> Frameless Ice-Blue Glass Showcase (floating glass shelves, no center pillar)
/// 6. cyberGradient -> Sci-Fi Holographic HUD Bay (neon laser rails, corner ticks, energy conduit)
struct InsideArchitectureView: View {
    let skin: SkinID
    let grid: HomeGridMetrics
    let iconMode: IconGridMode
    let offset: Double
    let density: ShelfDensity
    let isDualBay: Bool

    var body: some View {
        switch skin {
        case .creamWhite:
            CreamJournalInsideView(grid: grid, iconMode: iconMode, offset: offset, density: density, isDualBay: isDualBay)
        case .walnut:
            AsymmetricWalnutShelfView(grid: grid, iconMode: iconMode, offset: offset, density: density, isDualBay: isDualBay)
        case .matteBlack:
            OpenLuggageInteriorView(grid: grid, iconMode: iconMode, offset: offset, density: density, isDualBay: isDualBay)
        case .gold24k:
            VelvetJewelryTrayView(grid: grid, iconMode: iconMode, offset: offset, density: density, isDualBay: isDualBay)
        case .acrylic:
            FramelessGlassShowcaseView(grid: grid, iconMode: iconMode, offset: offset, density: density)
        case .cyberGradient:
            CyberHologramBayView(grid: grid, iconMode: iconMode, offset: offset, density: density, isDualBay: isDualBay)
        }
    }
}

// MARK: - 1. Open Spread Journal (高定奶油 6 孔活页手账本)

private struct OpenJournalSpreadView: View {
    let grid: HomeGridMetrics
    let iconMode: IconGridMode
    let offset: Double
    let density: ShelfDensity
    let isDualBay: Bool

    var body: some View {
        let cgiInside = BackdropCatalog.insideImage(for: .creamWhite)
        GeometryReader { proxy in
            let w = proxy.size.width
            let h = proxy.size.height
            let surfaces = ShelfLayout.shelfSurfaces(for: grid, mode: iconMode, offset: offset, density: density)
            let dockY = ShelfLayout.dockSurface(for: grid, offset: offset)

            ZStack(alignment: .topLeading) {
                if let cgiInside {
                    if isDualBay {
                        // Full 6-ring open spread on iPhone Duo (7:10 native aspect, zero crop)
                        cgiInside
                            .resizable()
                            .interpolation(.high)
                            .frame(width: w, height: h)
                    } else {
                        // On single-screen slab iPhones, frame the right page so the
                        // champagne-gold rings hug the left edge and tabs sit on the right.
                        cgiInside
                            .resizable()
                            .interpolation(.high)
                            .frame(width: w * 1.92, height: h)
                            .offset(x: -w * 0.92)
                            .frame(width: w, height: h, alignment: .leading)
                            .clipped()
                    }
                } else {
                    LinearGradient(
                        colors: [Color(hex: 0xFBF6EB), Color(hex: 0xF3E9D6)],
                        startPoint: .top, endPoint: .bottom
                    )
                }

                // Subtle icon-aligned stationery ruled & dotted guides strictly on the paper areas
                ForEach(Array(surfaces.enumerated()), id: \.offset) { _, yFrac in
                    journalRuleLine(y: yFrac * h, width: w, opacity: 0.34, height: 1.0)
                }
                journalRuleLine(y: dockY * h, width: w, opacity: 0.48, height: 1.25)
            }
        }
        .allowsHitTesting(false)
    }

    @ViewBuilder
    private func journalRuleLine(y: CGFloat, width w: CGFloat, opacity: Double, height: CGFloat) -> some View {
        let ruleColor = Color(hex: 0x9C8668).opacity(opacity)
        if isDualBay {
            // Left page safe paper band (avoids outer leather rim & center 6 rings)
            Path { p in
                p.move(to: CGPoint(x: w * 0.125, y: y))
                p.addLine(to: CGPoint(x: w * 0.435, y: y))
            }
            .stroke(ruleColor, style: StrokeStyle(lineWidth: height, dash: [3, 5]))
            // Right page safe paper band
            Path { p in
                p.move(to: CGPoint(x: w * 0.565, y: y))
                p.addLine(to: CGPoint(x: w * 0.875, y: y))
            }
            .stroke(ruleColor, style: StrokeStyle(lineWidth: height, dash: [3, 5]))
        } else {
            // Single-page safe paper band (clear of left rings & right index tabs)
            Path { p in
                p.move(to: CGPoint(x: w * 0.14, y: y))
                p.addLine(to: CGPoint(x: w * 0.84, y: y))
            }
            .stroke(ruleColor, style: StrokeStyle(lineWidth: height, dash: [3, 5]))
        }
    }
}

private struct BookmarkRibbonShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        p.addLine(to: CGPoint(x: rect.midX, y: rect.maxY - rect.width * 0.55))
        p.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        p.closeSubpath()
        return p
    }
}

// MARK: - 2. Asymmetric Walnut Bookshelf (不对称暖光胡桃木展示柜)

private struct AsymmetricWalnutShelfView: View {
    let grid: HomeGridMetrics
    let iconMode: IconGridMode
    let offset: Double
    let density: ShelfDensity
    let isDualBay: Bool

    var body: some View {
        let theme = SkinID.walnut.theme3D
        GeometryReader { proxy in
            let size = proxy.size
            let surfaces = ShelfLayout.shelfSurfaces(for: grid, mode: iconMode, offset: offset, density: density)
            let dockY = ShelfLayout.dockSurface(for: grid, offset: offset)
            let frontIn = size.width * theme.shelfFrontInset
            let backIn = size.width * theme.shelfBackInset
            let lipH = max(size.height * 0.0125, 5)
            let deckD = max(size.height * 0.022, 8)
            let midX = size.width * 0.5

            ZStack(alignment: .topLeading) {
                if let cgi = BackdropCatalog.insideImage(for: .walnut) {
                    // Stretch-fit preserves the glowing ceiling LED triangle on wide Duo screens.
                    cgi.resizable().interpolation(.high).frame(width: size.width, height: size.height)
                }

                if isDualBay {
                    // Left bay: full shelves; Right bay: skip row 4 for double-height vinyl/object alcove.
                    ForEach(Array(surfaces.enumerated()), id: \.offset) { idx, yFrac in
                        PerspectiveShelfPlank(
                            theme: theme, frontY: yFrac * size.height, deckDepth: deckD, lipHeight: lipH,
                            frontLeftX: frontIn, frontRightX: midX - 6,
                            backLeftX: backIn, backRightX: midX - 6
                        )
                        if idx != 4 {
                            PerspectiveShelfPlank(
                                theme: theme, frontY: yFrac * size.height, deckDepth: deckD, lipHeight: lipH,
                                frontLeftX: midX + 6, frontRightX: size.width - frontIn,
                                backLeftX: midX + 6, backRightX: size.width - backIn
                            )
                        }
                    }
                    // Full-width bottom Dock shelf + sculpted walnut center mullion
                    PerspectiveShelfPlank(
                        theme: theme, frontY: dockY * size.height, deckDepth: deckD * 1.2, lipHeight: lipH * 1.3,
                        frontLeftX: frontIn, frontRightX: size.width - frontIn,
                        backLeftX: backIn, backRightX: size.width - backIn
                    )
                    Rectangle()
                        .fill(LinearGradient(
                            colors: [Color(hex: 0x351E10), Color(hex: 0x7A4D2E), Color(hex: 0x2B170B)],
                            startPoint: .leading, endPoint: .trailing
                        ))
                        .frame(width: max(size.width * 0.022, 10), height: size.height)
                        .shadow(color: .black.opacity(0.45), radius: 8)
                        .position(x: midX, y: size.height * 0.5)
                } else {
                    ForEach(Array(surfaces.enumerated()), id: \.offset) { _, yFrac in
                        PerspectiveShelfPlank(
                            theme: theme, frontY: yFrac * size.height, deckDepth: deckD, lipHeight: lipH,
                            frontLeftX: frontIn, frontRightX: size.width - frontIn,
                            backLeftX: backIn, backRightX: size.width - backIn
                        )
                    }
                    PerspectiveShelfPlank(
                        theme: theme, frontY: dockY * size.height, deckDepth: deckD * 1.2, lipHeight: lipH * 1.3,
                        frontLeftX: frontIn, frontRightX: size.width - frontIn,
                        backLeftX: backIn, backRightX: size.width - backIn
                    )
                }
            }
        }
        .allowsHitTesting(false)
    }
}

// MARK: - 3. Open Rimowa Gear Case (打开的哑光黑登机箱：拉链中框 + 右舱X形绑带)

private struct OpenLuggageInteriorView: View {
    let grid: HomeGridMetrics
    let iconMode: IconGridMode
    let offset: Double
    let density: ShelfDensity
    let isDualBay: Bool

    var body: some View {
        let theme = SkinID.matteBlack.theme3D
        GeometryReader { proxy in
            let size = proxy.size
            let surfaces = ShelfLayout.shelfSurfaces(for: grid, mode: iconMode, offset: offset, density: density)
            let dockY = ShelfLayout.dockSurface(for: grid, offset: offset)
            let frontIn = size.width * theme.shelfFrontInset
            let backIn = size.width * theme.shelfBackInset
            let lipH = max(size.height * 0.012, 4.5)
            let deckD = max(size.height * 0.02, 7)
            let midX = size.width * 0.5

            ZStack(alignment: .topLeading) {
                if let cgi = BackdropCatalog.insideImage(for: .matteBlack) {
                    cgi.resizable().interpolation(.high).frame(width: size.width, height: size.height)
                }

                if isDualBay {
                    // Left bay: precision matte-black gear divider shelves
                    ForEach(Array(surfaces.enumerated()), id: \.offset) { _, yFrac in
                        PerspectiveShelfPlank(
                            theme: theme, frontY: yFrac * size.height, deckDepth: deckD, lipHeight: lipH,
                            frontLeftX: frontIn, frontRightX: midX - 10,
                            backLeftX: backIn, backRightX: midX - 10
                        )
                    }

                    // Right bay: iconic luggage X compression straps + gunmetal quick-release buckle
                    LuggageStrapCompartment(
                        rect: CGRect(
                            x: midX + 12,
                            y: size.height * 0.08,
                            width: size.width - midX - frontIn - 12,
                            height: dockY * size.height - size.height * 0.1
                        )
                    )

                    // Bottom Dock rail + zippered fabric center hinge
                    PerspectiveShelfPlank(
                        theme: theme, frontY: dockY * size.height, deckDepth: deckD * 1.15, lipHeight: lipH * 1.25,
                        frontLeftX: frontIn, frontRightX: size.width - frontIn,
                        backLeftX: backIn, backRightX: size.width - backIn
                    )
                    luggageZipperSpine(width: size.width, height: size.height)
                } else {
                    ForEach(Array(surfaces.enumerated()), id: \.offset) { _, yFrac in
                        PerspectiveShelfPlank(
                            theme: theme, frontY: yFrac * size.height, deckDepth: deckD, lipHeight: lipH,
                            frontLeftX: frontIn, frontRightX: size.width - frontIn,
                            backLeftX: backIn, backRightX: size.width - backIn
                        )
                    }
                    PerspectiveShelfPlank(
                        theme: theme, frontY: dockY * size.height, deckDepth: deckD * 1.15, lipHeight: lipH * 1.25,
                        frontLeftX: frontIn, frontRightX: size.width - frontIn,
                        backLeftX: backIn, backRightX: size.width - backIn
                    )
                }
            }
        }
        .allowsHitTesting(false)
    }

    private func luggageZipperSpine(width: CGFloat, height: CGFloat) -> some View {
        ZStack {
            Rectangle()
                .fill(Color(hex: 0x0C0D10))
                .frame(width: max(width * 0.026, 12), height: height)
                .shadow(color: .black.opacity(0.7), radius: 8)
            Rectangle()
                .stroke(Color.white.opacity(0.28), style: StrokeStyle(lineWidth: 2, dash: [3, 4]))
                .frame(width: 2, height: height)
        }
        .position(x: width * 0.5, y: height * 0.5)
    }
}

private struct LuggageStrapCompartment: View {
    let rect: CGRect

    var body: some View {
        ZStack {
            // Subtle quilted dark EVA compartment border
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(Color.black.opacity(0.22))
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .strokeBorder(Color.white.opacity(0.12), lineWidth: 1)
                )

            // X-shaped woven nylon straps
            Path { p in
                p.move(to: CGPoint(x: 10, y: 12))
                p.addLine(to: CGPoint(x: rect.width - 10, y: rect.height - 12))
                p.move(to: CGPoint(x: rect.width - 10, y: 12))
                p.addLine(to: CGPoint(x: 10, y: rect.height - 12))
            }
            .stroke(Color(hex: 0x22252B), style: StrokeStyle(lineWidth: max(rect.width * 0.065, 16), lineCap: .butt))
            .shadow(color: .black.opacity(0.6), radius: 6, y: 4)

            Path { p in
                p.move(to: CGPoint(x: 10, y: 12))
                p.addLine(to: CGPoint(x: rect.width - 10, y: rect.height - 12))
                p.move(to: CGPoint(x: rect.width - 10, y: 12))
                p.addLine(to: CGPoint(x: 10, y: rect.height - 12))
            }
            .stroke(Color.white.opacity(0.14), style: StrokeStyle(lineWidth: 1.5, dash: [4, 3]))

            // Brushed gunmetal center quick-release buckle
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(LinearGradient(
                    colors: [Color(hex: 0x626670), Color(hex: 0x2A2D34), Color(hex: 0x4E525C)],
                    startPoint: .topLeading, endPoint: .bottomTrailing
                ))
                .overlay(
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .strokeBorder(.white.opacity(0.32), lineWidth: 1)
                )
                .overlay {
                    RoundedRectangle(cornerRadius: 3)
                        .fill(Color(hex: 0x16181C))
                        .frame(width: rect.width * 0.14, height: rect.width * 0.05)
                }
                .frame(width: max(rect.width * 0.24, 48), height: max(rect.width * 0.16, 32))
                .shadow(color: .black.opacity(0.65), radius: 8, y: 4)
        }
        .frame(width: rect.width, height: rect.height)
        .position(x: rect.midX, y: rect.midY)
    }
}

// MARK: - 4. Modular Velvet Jewelry Tray (深咖丝绒 24K 金方格首饰托盘)

private struct VelvetJewelryTrayView: View {
    let grid: HomeGridMetrics
    let iconMode: IconGridMode
    let offset: Double
    let density: ShelfDensity
    let isDualBay: Bool

    var body: some View {
        GeometryReader { proxy in
            let w = proxy.size.width
            let h = proxy.size.height
            let padX = w * 0.068
            let surfaces = ShelfLayout.shelfSurfaces(for: grid, mode: iconMode, offset: offset, density: density)
            let dockY = ShelfLayout.dockSurface(for: grid, offset: offset)
            let goldRail = LinearGradient(
                colors: [Color(hex: 0xFFF4C4), Color(hex: 0xD2A445), Color(hex: 0x7A5512)],
                startPoint: .top, endPoint: .bottom
            )

            ZStack(alignment: .topLeading) {
                if let cgi = BackdropCatalog.insideImage(for: .gold24k) {
                    cgi.resizable().interpolation(.high).frame(width: w, height: h)
                }

                // Subtle velvet recessed pocket grid framed by thin 24K gold walls
                let topEdge = h * 0.075
                let bottomEdge = dockY * h
                let cols = isDualBay ? 3 : 2
                let trayW = w - padX * 2

                // Vertical gold compartment walls
                ForEach(1..<cols, id: \.self) { col in
                    let x = padX + trayW * CGFloat(col) / CGFloat(cols)
                    Rectangle()
                        .fill(LinearGradient(
                            colors: [Color(hex: 0x8F6518), Color(hex: 0xF7DA84), Color(hex: 0x6B480C)],
                            startPoint: .leading, endPoint: .trailing
                        ))
                        .frame(width: 4, height: bottomEdge - topEdge)
                        .shadow(color: .black.opacity(0.55), radius: 5, x: 2, y: 0)
                        .offset(x: x - 2, y: topEdge)
                }

                // Horizontal gold tray dividers aligned to app icon rows
                ForEach(Array(surfaces.enumerated()), id: \.offset) { _, yFrac in
                    Rectangle()
                        .fill(goldRail)
                        .frame(width: trayW, height: 5)
                        .overlay(alignment: .top) { Rectangle().fill(Color(hex: 0xFFF9DC)).frame(height: 1) }
                        .shadow(color: .black.opacity(0.6), radius: 6, y: 4)
                        .offset(x: padX, y: yFrac * h)
                }

                // Dock tray base rail
                Rectangle()
                    .fill(goldRail)
                    .frame(width: trayW, height: 7)
                    .overlay(alignment: .top) { Rectangle().fill(Color(hex: 0xFFF9DC)).frame(height: 1.2) }
                    .shadow(color: .black.opacity(0.65), radius: 8, y: 5)
                    .offset(x: padX, y: bottomEdge)
            }
        }
        .allowsHitTesting(false)
    }
}

// MARK: - 5. Frameless Ice-Blue Glass Showcase (无中柱通透冰蓝玻璃盲盒大柜)

private struct FramelessGlassShowcaseView: View {
    let grid: HomeGridMetrics
    let iconMode: IconGridMode
    let offset: Double
    let density: ShelfDensity

    var body: some View {
        let theme = SkinID.acrylic.theme3D
        GeometryReader { proxy in
            let size = proxy.size
            let surfaces = ShelfLayout.shelfSurfaces(for: grid, mode: iconMode, offset: offset, density: density)
            let dockY = ShelfLayout.dockSurface(for: grid, offset: offset)
            let frontIn = size.width * theme.shelfFrontInset
            let backIn = size.width * theme.shelfBackInset
            let lipH = max(size.height * 0.012, 5)
            let deckD = max(size.height * 0.022, 8)

            ZStack(alignment: .topLeading) {
                if let cgi = BackdropCatalog.insideImage(for: .acrylic) {
                    cgi.resizable().interpolation(.high).frame(width: size.width, height: size.height)
                }
                // Full-width floating translucent glass planks with NO center divider pillar
                ForEach(Array(surfaces.enumerated()), id: \.offset) { _, yFrac in
                    PerspectiveShelfPlank(
                        theme: theme, frontY: yFrac * size.height, deckDepth: deckD, lipHeight: lipH,
                        frontLeftX: frontIn, frontRightX: size.width - frontIn,
                        backLeftX: backIn, backRightX: size.width - backIn
                    )
                }
                PerspectiveShelfPlank(
                    theme: theme, frontY: dockY * size.height, deckDepth: deckD * 1.2, lipHeight: lipH * 1.3,
                    frontLeftX: frontIn, frontRightX: size.width - frontIn,
                    backLeftX: backIn, backRightX: size.width - backIn
                )
            }
        }
        .allowsHitTesting(false)
    }
}

// MARK: - 6. Sci-Fi Holographic HUD Bay (赛博无实体隔板全息光轨战术舱)

private struct CyberHologramBayView: View {
    let grid: HomeGridMetrics
    let iconMode: IconGridMode
    let offset: Double
    let density: ShelfDensity
    let isDualBay: Bool

    var body: some View {
        GeometryReader { proxy in
            let w = proxy.size.width
            let h = proxy.size.height
            let padX = w * 0.06
            let surfaces = ShelfLayout.shelfSurfaces(for: grid, mode: iconMode, offset: offset, density: density)
            let dockY = ShelfLayout.dockSurface(for: grid, offset: offset)
            let cyan = Color(hex: 0x2BD2FF)
            let magenta = Color(hex: 0xFF3CAC)

            ZStack(alignment: .topLeading) {
                if let cgi = BackdropCatalog.insideImage(for: .cyberGradient) {
                    cgi.resizable().interpolation(.high).frame(width: w, height: h)
                }

                // Glowing holographic energy rails (no solid wood/metal boards)
                ForEach(Array(surfaces.enumerated()), id: \.offset) { idx, yFrac in
                    let y = yFrac * h
                    let railColor = idx.isMultiple(of: 2) ? cyan : magenta
                    HStack(spacing: 0) {
                        // Left targeting bracket
                        Rectangle().fill(railColor).frame(width: 10, height: 2.5)
                        // Subtle translucent laser line with center glow
                        LinearGradient(
                            colors: [railColor.opacity(0.85), railColor.opacity(0.28), railColor.opacity(0.85)],
                            startPoint: .leading, endPoint: .trailing
                        )
                        .frame(height: 1.5)
                        // Right targeting bracket
                        Rectangle().fill(railColor).frame(width: 10, height: 2.5)
                    }
                    .frame(width: w - padX * 2)
                    .shadow(color: railColor.opacity(0.9), radius: 6, y: 0)
                    .offset(x: padX, y: y)
                }

                // Dock neon telemetry bar
                Capsule()
                    .fill(LinearGradient(colors: [cyan, magenta, cyan], startPoint: .leading, endPoint: .trailing))
                    .frame(width: w - padX * 2, height: 3)
                    .shadow(color: magenta.opacity(0.9), radius: 8)
                    .offset(x: padX, y: dockY * h)

                // Central vertical energy conduit on Duo unfolded bay
                if isDualBay {
                    Rectangle()
                        .fill(LinearGradient(colors: [cyan.opacity(0.75), magenta.opacity(0.75)], startPoint: .top, endPoint: .bottom))
                        .frame(width: 2, height: h * 0.88)
                        .shadow(color: cyan.opacity(0.85), radius: 8)
                        .position(x: w * 0.5, y: h * 0.5)
                }
            }
        }
        .allowsHitTesting(false)
    }
}

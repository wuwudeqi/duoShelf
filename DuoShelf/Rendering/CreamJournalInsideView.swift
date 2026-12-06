import SwiftUI
import ThemeCanvasCore

/// Editorial-grade luxury cream 6-ring journal interior built on top of the
/// Midjourney CGI binder spread, layered with Hobonichi dot grid, serif headers,
/// stitched Dock pocket, sage-olive silk ribbon, washi tape, and gold paperclip.
struct CreamJournalInsideView: View {
    let grid: HomeGridMetrics
    let iconMode: IconGridMode
    let offset: Double
    let density: ShelfDensity
    let isDualBay: Bool
    var referenceDate: Date = .now

    private var currentSeasonLabel: String {
        switch Calendar.current.component(.month, from: referenceDate) {
        case 3, 4, 5: "SPRING"
        case 6, 7, 8: "SUMMER"
        case 9, 10, 11: "AUTUMN"
        default: "WINTER"
        }
    }

    /// 0 = Monday ... 6 = Sunday, matching `["M", "T", "W", "T", "F", "S", "S"]`.
    private var mondayBasedWeekdayIndex: Int {
        let weekday = Calendar.current.component(.weekday, from: referenceDate)
        return (weekday + 5) % 7
    }

    var body: some View {
        let cgiInside = BackdropCatalog.insideImage(for: .creamWhite, isWide: isDualBay)
        GeometryReader { proxy in
            let w = proxy.size.width
            let h = proxy.size.height
            let surfaces = ShelfLayout.shelfSurfaces(for: grid, mode: iconMode, offset: offset, density: density)
            let dockY = ShelfLayout.dockSurface(for: grid, offset: offset)

            ZStack(alignment: .topLeading) {
                backdropLayer(cgiInside, w: w, h: h)
                dotGridLayer(w: w, h: h)
                editorialHeaders(w: w, h: h)
                stationeryRules(surfaces: surfaces, w: w, h: h)
                dockPocketLayer(dockY: dockY, w: w, h: h)
                if isDualBay {
                    indexTabLabels(w: w, h: h)
                    goldPaperclipAccent(w: w, h: h)
                } else {
                    clipboardMetalClasp(w: w, h: h)
                }
                washiTapeAccent(w: w, h: h)
                silkRibbonBookmark(w: w, h: h)
            }
        }
        .allowsHitTesting(false)
    }

    // MARK: - Base CGI Binder

    @ViewBuilder
    private func backdropLayer(_ image: Image?, w: CGFloat, h: CGFloat) -> some View {
        if isDualBay, let image {
            image
                .resizable()
                .interpolation(.high)
                .frame(width: w, height: h)
        } else {
            // Standard tall iPhone: symmetric luxury leather clipboard journal
            // (zero cramped left rings, full-width centered paper block).
            let leatherMarginX = w * 0.048
            let paperTop = h * 0.068
            let paperBottom = h * 0.036
            let paperW = w - leatherMarginX * 2
            let paperH = h - paperTop - paperBottom

            ZStack(alignment: .topLeading) {
                // Real pebbled cream leather backing board
                if let leather = BackdropCatalog.coverImage(for: .creamWhite) {
                    leather
                        .resizable()
                        .interpolation(.high)
                        .scaledToFill()
                        .frame(width: w, height: h)
                        .clipped()
                        .overlay(Color(hex: 0xEDE4D5).opacity(0.24))
                } else {
                    Color(hex: 0xE6DAC6)
                }

                // Subtle perimeter saddle-stitching around the leather board
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .strokeBorder(
                        Color(hex: 0x9C8466).opacity(0.55),
                        style: StrokeStyle(lineWidth: 1.3, dash: [5, 3.5])
                    )
                    .padding(w * 0.022)

                // Layered paper stack depth under the main sheet
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(Color(hex: 0xDED3C0))
                    .frame(width: paperW, height: paperH)
                    .offset(x: leatherMarginX + 3, y: paperTop + 5)
                    .shadow(color: Color(hex: 0x4A3824).opacity(0.28), radius: 8, y: 4)

                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(Color(hex: 0xEBE2D1))
                    .frame(width: paperW, height: paperH)
                    .offset(x: leatherMarginX + 1.5, y: paperTop + 2.5)

                // Main warm-ivory stationery sheet
                ZStack {
                    LinearGradient(
                        colors: [Color(hex: 0xFAF5EA), Color(hex: 0xF3EBDC)],
                        startPoint: .top, endPoint: .bottom
                    )
                    TextureAsset.kraft.image
                        .resizable(resizingMode: .tile)
                        .opacity(0.06)
                        .blendMode(.multiply)
                }
                .frame(width: paperW, height: paperH)
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .strokeBorder(Color.white.opacity(0.65), lineWidth: 1)
                }
                .offset(x: leatherMarginX, y: paperTop)
            }
        }
    }

    // MARK: - Subtle Paper Dot Grid

    private func dotGridLayer(w: CGFloat, h: CGFloat) -> some View {
        Canvas { ctx, _ in
            let dotColor = Color(hex: 0x8F795E).opacity(0.22)
            let step = max(w * (isDualBay ? 0.022 : 0.044), 10)
            let yStart = h * (isDualBay ? 0.115 : 0.135)
            let yEnd = h * 0.845
            let bands: [(CGFloat, CGFloat)] = isDualBay
                ? [(w * 0.088, w * 0.448), (w * 0.552, w * 0.912)]
                : [(w * 0.105, w * 0.895)]

            for (xStart, xEnd) in bands {
                var y = yStart
                while y <= yEnd {
                    var x = xStart
                    while x <= xEnd {
                        let rect = CGRect(x: x - 0.9, y: y - 0.9, width: 1.8, height: 1.8)
                        ctx.fill(Path(ellipseIn: rect), with: .color(dotColor))
                        x += step
                    }
                    y += step
                }
            }
        }
    }

    // MARK: - Editorial Page Headers

    @ViewBuilder
    private func editorialHeaders(w: CGFloat, h: CGFloat) -> some View {
        let ink = Color(hex: 0x6F5B44)
        let accent = Color(hex: 0xC9765E)
        let headerY = h * (isDualBay ? 0.072 : 0.105)
        let fontSize = max(w * (isDualBay ? 0.0115 : 0.022), 8.5)

        if isDualBay {
            // Left page header
            VStack(alignment: .leading, spacing: max(h * 0.004, 3)) {
                HStack {
                    Text("JOURNAL · NO. 01")
                        .font(.system(size: fontSize, weight: .semibold, design: .serif))
                        .tracking(1.6)
                        .foregroundStyle(ink.opacity(0.78))
                    Spacer()
                    Text(verbatim: currentSeasonLabel)
                        .font(.system(size: fontSize * 0.88, weight: .medium, design: .serif))
                        .tracking(1.2)
                        .foregroundStyle(ink.opacity(0.5))
                }
                Rectangle().fill(ink.opacity(0.32)).frame(height: 0.9)
            }
            .frame(width: w * 0.36)
            .offset(x: w * 0.088, y: headerY)

            // Right page header with weekday dot tracker (leaves right margin clear for ribbon)
            rightPageHeader(width: w * 0.315, fontSize: fontSize, ink: ink, accent: accent, h: h)
                .offset(x: w * 0.552, y: headerY)
        } else {
            rightPageHeader(width: w * 0.69, fontSize: fontSize, ink: ink, accent: accent, h: h)
                .offset(x: w * 0.105, y: headerY)
        }
    }

    private func rightPageHeader(width: CGFloat, fontSize: CGFloat, ink: Color, accent: Color, h: CGFloat) -> some View {
        let days = ["M", "T", "W", "T", "F", "S", "S"]
        return VStack(alignment: .leading, spacing: max(h * 0.004, 3)) {
            HStack(spacing: 4) {
                Text("WEEKLY MEMO")
                    .font(.system(size: fontSize, weight: .semibold, design: .serif))
                    .tracking(1.4)
                    .foregroundStyle(ink.opacity(0.78))
                Spacer()
                HStack(spacing: max(fontSize * 0.32, 2.5)) {
                    ForEach(Array(days.enumerated()), id: \.offset) { idx, letter in
                        let isToday = idx == mondayBasedWeekdayIndex
                        Text(letter)
                            .font(.system(size: fontSize * 0.78, weight: isToday ? .bold : .medium, design: .rounded))
                            .foregroundStyle(isToday ? .white : ink.opacity(0.6))
                            .frame(width: fontSize * 1.35, height: fontSize * 1.35)
                            .background(
                                Circle()
                                    .fill(isToday ? accent.opacity(0.92) : ink.opacity(0.08))
                            )
                    }
                }
            }
            Rectangle().fill(ink.opacity(0.32)).frame(height: 0.9)
        }
        .frame(width: width)
    }

    // MARK: - Icon-Aligned Stationery Rules

    @ViewBuilder
    private func stationeryRules(surfaces: [Double], w: CGFloat, h: CGFloat) -> some View {
        let ruleColor = Color(hex: 0x8E775A).opacity(0.32)
        let bulletSize = max(w * (isDualBay ? 0.0048 : 0.009), 3.6)

        ForEach(Array(surfaces.enumerated()), id: \.offset) { _, yFrac in
            let y = yFrac * h
            if isDualBay {
                singleRuleRow(x: w * 0.088, width: w * 0.36, y: y, bullet: bulletSize, color: ruleColor)
                singleRuleRow(x: w * 0.552, width: w * 0.36, y: y, bullet: bulletSize, color: ruleColor)
            } else {
                singleRuleRow(x: w * 0.105, width: w * 0.79, y: y, bullet: bulletSize, color: ruleColor)
            }
        }
    }

    private func singleRuleRow(x: CGFloat, width: CGFloat, y: CGFloat, bullet: CGFloat, color: Color) -> some View {
        HStack(spacing: bullet * 1.4) {
            Circle()
                .strokeBorder(color.opacity(1.35), lineWidth: 1.0)
                .frame(width: bullet, height: bullet)
            Rectangle()
                .fill(color)
                .frame(height: 0.9)
        }
        .frame(width: width)
        .offset(x: x, y: y - bullet * 0.5)
    }

    // MARK: - Stitched Caramel-Apricot Dock Pocket

    @ViewBuilder
    private func dockPocketLayer(dockY: Double, w: CGFloat, h: CGFloat) -> some View {
        let pocketTop = dockY * h - h * 0.036
        let pocketH = max(h * 0.095, 58)

        if isDualBay {
            pocketSleeve(width: w * 0.375, height: pocketH, label: "NOTES")
                .offset(x: w * 0.082, y: pocketTop)
            pocketSleeve(width: w * 0.375, height: pocketH, label: "DOCK")
                .offset(x: w * 0.545, y: pocketTop)
        } else {
            pocketSleeve(width: w * 0.81, height: pocketH, label: "POCKET · DOCK")
                .offset(x: w * 0.095, y: pocketTop)
        }
    }

    private func pocketSleeve(width: CGFloat, height: CGFloat, label: String) -> some View {
        let radius = max(height * 0.14, 10)
        return ZStack(alignment: .topTrailing) {
            RoundedRectangle(cornerRadius: radius, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color(hex: 0xEBD6BE).opacity(0.72), Color(hex: 0xDFC1A3).opacity(0.84)],
                        startPoint: .top, endPoint: .bottom
                    )
                )
                .overlay {
                    // Subtle stitched top & perimeter seam
                    RoundedRectangle(cornerRadius: max(radius - 3, 6), style: .continuous)
                        .strokeBorder(
                            Color(hex: 0xA88868).opacity(0.55),
                            style: StrokeStyle(lineWidth: 1.0, dash: [4, 3])
                        )
                        .padding(4)
                }
                .overlay(alignment: .top) {
                    // Soft curved thumb-notch shadow hint along top lip
                    Rectangle()
                        .fill(Color.white.opacity(0.45))
                        .frame(height: 1.2)
                        .padding(.horizontal, radius)
                }
                .shadow(color: Color(hex: 0x6B5035).opacity(0.18), radius: 5, y: -1)

            Text(label)
                .font(.system(size: max(height * 0.105, 7.5), weight: .semibold, design: .serif))
                .tracking(1.6)
                .foregroundStyle(Color(hex: 0x7A5E42).opacity(0.52))
                .padding(.top, 8)
                .padding(.trailing, 12)
        }
        .frame(width: width, height: height)
    }

    // MARK: - Physical Stationery Accents

    @ViewBuilder
    private func indexTabLabels(w: CGFloat, h: CGFloat) -> some View {
        // Aligns delicately onto the 3 physical pastel-peach tabs peeking along right edge
        let tabFont = max(w * (isDualBay ? 0.0085 : 0.020), 8.5)
        let tabX = w * (isDualBay ? 0.974 : 0.936)
        let tabYs: [CGFloat] = isDualBay ? [0.072, 0.185, 0.295] : [0.108, 0.205, 0.305]
        let labels = ["01", "02", "03"]

        ForEach(0..<3, id: \.self) { idx in
            Text(labels[idx])
                .font(.system(size: tabFont, weight: .semibold, design: .serif))
                .foregroundStyle(Color(hex: 0x6D4A3A).opacity(0.75))
                .rotationEffect(.degrees(90))
                .position(x: tabX, y: h * tabYs[idx])
        }
    }

    private func washiTapeAccent(w: CGFloat, h: CGFloat) -> some View {
        let tapeW = w * (isDualBay ? 0.095 : 0.19)
        let tapeH = max(h * 0.022, 16)
        let posX = isDualBay ? w * 0.145 : w * 0.19
        let posY = isDualBay ? h * 0.805 : h * 0.805

        return ZStack {
            Rectangle()
                .fill(Color(hex: 0xE29E89).opacity(0.52))
            // Subtle diagonal woven stripes on translucent washi tape
            HStack(spacing: tapeH * 0.42) {
                ForEach(0..<10, id: \.self) { _ in
                    Rectangle()
                        .fill(Color.white.opacity(0.32))
                        .frame(width: max(tapeH * 0.14, 2))
                }
            }
            .rotationEffect(.degrees(28))
            .clipped()
        }
        .frame(width: tapeW, height: tapeH)
        .clipShape(RoundedRectangle(cornerRadius: 2, style: .continuous))
        .shadow(color: Color(hex: 0x7A4B3A).opacity(0.14), radius: 2, y: 1)
        .rotationEffect(.degrees(-9))
        .position(x: posX, y: posY)
    }

    private func goldPaperclipAccent(w: CGFloat, h: CGFloat) -> some View {
        let clipW = max(w * (isDualBay ? 0.018 : 0.036), 14)
        let clipH = clipW * 2.55
        let posX = isDualBay ? w * 0.175 : w * 0.25
        let posY = h * 0.056

        return PaperclipWireShape()
            .stroke(
                LinearGradient(
                    colors: [Color(hex: 0xF3DB9B), Color(hex: 0xB89146), Color(hex: 0xE6C87E)],
                    startPoint: .topLeading, endPoint: .bottomTrailing
                ),
                style: StrokeStyle(lineWidth: max(clipW * 0.115, 1.8), lineCap: .round, lineJoin: .round)
            )
            .frame(width: clipW, height: clipH)
            .shadow(color: Color(hex: 0x4A361C).opacity(0.32), radius: 2.5, x: 1.5, y: 2.5)
            .position(x: posX, y: posY)
    }

    /// Brushed champagne-gold clipboard clasp centered at the top edge for standard tall iPhones.
    private func clipboardMetalClasp(w: CGFloat, h: CGFloat) -> some View {
        let claspW = w * 0.34
        let claspH = max(h * 0.028, 22)
        let archW = claspW * 0.44
        let archH = claspH * 0.82
        let goldGrad = LinearGradient(
            colors: [Color(hex: 0xF5E0A8), Color(hex: 0xC9A258), Color(hex: 0xEED492), Color(hex: 0xA8823B)],
            startPoint: .topLeading, endPoint: .bottomTrailing
        )

        return ZStack(alignment: .top) {
            // Top wire hanging arch
            RoundedRectangle(cornerRadius: archH * 0.48, style: .continuous)
                .strokeBorder(goldGrad, lineWidth: max(claspH * 0.16, 3))
                .frame(width: archW, height: archH)
                .offset(y: -archH * 0.52)

            // Main horizontal brushed brass clamping plate
            RoundedRectangle(cornerRadius: claspH * 0.28, style: .continuous)
                .fill(goldGrad)
                .overlay {
                    RoundedRectangle(cornerRadius: claspH * 0.28, style: .continuous)
                        .strokeBorder(Color.white.opacity(0.45), lineWidth: 1)
                }
                .overlay {
                    HStack {
                        Circle().fill(Color(hex: 0x7A5A22).opacity(0.65)).frame(width: claspH * 0.24, height: claspH * 0.24)
                        Spacer()
                        Capsule().fill(Color.white.opacity(0.48)).frame(width: claspW * 0.46, height: 2)
                        Spacer()
                        Circle().fill(Color(hex: 0x7A5A22).opacity(0.65)).frame(width: claspH * 0.24, height: claspH * 0.24)
                    }
                    .padding(.horizontal, claspW * 0.08)
                }
                .frame(width: claspW, height: claspH)
                .shadow(color: Color(hex: 0x3D2C16).opacity(0.32), radius: 6, y: 4)
        }
        .position(x: w * 0.5, y: h * 0.068)
    }

    private func silkRibbonBookmark(w: CGFloat, h: CGFloat) -> some View {
        let ribW = max(w * (isDualBay ? 0.022 : 0.048), 15)
        let ribH = h * (isDualBay ? 0.175 : 0.140)
        let posX = isDualBay ? w * 0.902 : w * 0.858
        let topY = isDualBay ? h * 0.025 : h * 0.068

        return JournalRibbonShape()
            .fill(
                LinearGradient(
                    colors: [Color(hex: 0x778E75), Color(hex: 0x5A7058), Color(hex: 0x6B8269)],
                    startPoint: .topLeading, endPoint: .bottomTrailing
                )
            )
            .overlay {
                // Fine woven center silk sheen
                Rectangle()
                    .fill(
                        LinearGradient(
                            colors: [.clear, .white.opacity(0.22), .clear],
                            startPoint: .leading, endPoint: .trailing
                        )
                    )
                    .clipShape(JournalRibbonShape())
            }
            .frame(width: ribW, height: ribH)
            .shadow(color: Color(hex: 0x2F3D2E).opacity(0.34), radius: 4, x: 1.5, y: 3)
            .position(x: posX, y: ribH * 0.5 + topY)
    }
}

private struct JournalRibbonShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.midX, y: rect.maxY - rect.width * 0.55))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

private struct PaperclipWireShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var p = Path()
        p.move(to: CGPoint(x: w * 0.22, y: h * 0.72))
        p.addLine(to: CGPoint(x: w * 0.22, y: h * 0.22))
        p.addArc(
            center: CGPoint(x: w * 0.50, y: h * 0.22), radius: w * 0.28,
            startAngle: .degrees(180), endAngle: .degrees(0), clockwise: false
        )
        p.addLine(to: CGPoint(x: w * 0.78, y: h * 0.80))
        p.addArc(
            center: CGPoint(x: w * 0.56, y: h * 0.80), radius: w * 0.22,
            startAngle: .degrees(0), endAngle: .degrees(180), clockwise: false
        )
        p.addLine(to: CGPoint(x: w * 0.34, y: h * 0.34))
        p.addArc(
            center: CGPoint(x: w * 0.49, y: h * 0.34), radius: w * 0.15,
            startAngle: .degrees(180), endAngle: .degrees(0), clockwise: false
        )
        p.addLine(to: CGPoint(x: w * 0.64, y: h * 0.68))
        return p
    }
}

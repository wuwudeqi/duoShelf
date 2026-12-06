import SwiftUI
import ThemeCanvasCore

/// Simulated iOS Lock Screen chrome (Dynamic Island, translucent glass clock,
/// frosted bottom quick actions) overlaid on the cover canvas so users can keep
/// photos and notes unobstructed.
struct LockScreenOcclusionOverlay: View {
    var referenceDate: Date = .now

    var body: some View {
        GeometryReader { proxy in
            let w = proxy.size.width
            let h = proxy.size.height
            let isCompactCover = (w / max(h, 1)) > 0.56
            let lockGlyphSize = max(min(w * 0.032, h * 0.016), 9)
            let dateFontSize = max(min(w * 0.046, h * 0.023), 12)
            let clockFontSize = max(min(w * 0.235, h * (isCompactCover ? 0.112 : 0.12)), 44)
            let controlSize = min(w * 0.125, h * 0.062)

            VStack(spacing: 0) {
                SimulatedStatusBar(width: w, height: h)
                    .padding(.top, h * 0.017)

                // Lock glyph, live localized date & translucent glass Lock Screen clock
                VStack(spacing: max(h * 0.003, 1.5)) {
                    Image(systemName: "lock.fill")
                        .font(.system(size: lockGlyphSize, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.82))
                        .padding(.bottom, 1)

                    Text(referenceDate, format: .dateTime.weekday(.wide).month(.abbreviated).day())
                        .font(.system(size: dateFontSize, weight: .semibold, design: .rounded))
                        .foregroundStyle(.white.opacity(0.88))

                    Text(verbatim: "09:41")
                        .font(.system(size: clockFontSize, weight: .bold, design: .rounded))
                        .monospacedDigit()
                        .tracking(-2.0)
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.white.opacity(0.96), .white.opacity(0.76)],
                                startPoint: .top, endPoint: .bottom
                            )
                        )
                }
                .shadow(color: .black.opacity(0.32), radius: 10, y: 3)
                .shadow(color: .black.opacity(0.18), radius: 2, y: 1)
                .padding(.top, h * (isCompactCover ? 0.022 : 0.028))

                Spacer()

                // Bottom frosted glass Lock Screen quick actions
                HStack {
                    lockControlButton("flashlight.off.fill", size: controlSize)
                    Spacer()
                    lockControlButton("camera.fill", size: controlSize)
                }
                .padding(.horizontal, w * 0.11)
                .padding(.bottom, h * 0.038)

                Capsule()
                    .fill(.white.opacity(0.86))
                    .frame(width: min(w * 0.35, h * 0.22), height: max(h * 0.006, 3))
                    .shadow(color: .black.opacity(0.25), radius: 2, y: 1)
                    .padding(.bottom, h * 0.014)
            }
        }
        .allowsHitTesting(false)
    }

    private func lockControlButton(_ symbol: String, size: CGFloat) -> some View {
        Circle()
            .fill(.ultraThinMaterial)
            .overlay(Circle().fill(Color.black.opacity(0.28)))
            .overlay(
                Circle().strokeBorder(
                    LinearGradient(
                        colors: [.white.opacity(0.45), .white.opacity(0.12)],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    ),
                    lineWidth: 0.9
                )
            )
            .overlay {
                Image(systemName: symbol)
                    .font(.system(size: size * 0.41, weight: .medium))
                    .foregroundStyle(.white.opacity(0.94))
            }
            .frame(width: size, height: size)
            .shadow(color: .black.opacity(0.26), radius: 6, y: 3)
    }
}

/// Shared status bar & Dynamic Island pill with subtle optical camera lens glint.
private struct SimulatedStatusBar: View {
    let width: CGFloat
    let height: CGFloat

    var body: some View {
        let islandW = min(width * 0.285, height * 0.145)
        let islandH = max(min(height * 0.031, 30), 15)
        let statusFont = max(min(width * 0.034, height * 0.018), 10)
        let iconFont = max(min(width * 0.028, height * 0.015), 9)
        ZStack {
            Capsule()
                .fill(.black)
                .overlay(
                    Capsule().strokeBorder(.white.opacity(0.14), lineWidth: 0.6)
                )
                .overlay(alignment: .trailing) {
                    Circle()
                        .fill(RadialGradient(
                            colors: [Color(hex: 0x3D5A99).opacity(0.8), Color(hex: 0x0B0F1A)],
                            center: .topLeading, startRadius: 0.5, endRadius: islandH * 0.35
                        ))
                        .frame(width: islandH * 0.44, height: islandH * 0.44)
                        .padding(.trailing, islandH * 0.3)
                }
                .frame(width: islandW, height: islandH)

            HStack {
                Text(verbatim: "9:41")
                    .font(.system(size: statusFont, weight: .semibold))
                Spacer()
                HStack(spacing: 4) {
                    Image(systemName: "cellularbars")
                    Image(systemName: "wifi")
                    Image(systemName: "battery.100")
                }
                .font(.system(size: iconFont, weight: .medium))
            }
            .foregroundStyle(.white.opacity(0.94))
            .shadow(color: .black.opacity(0.32), radius: 2, y: 0.5)
            .padding(.horizontal, width * 0.068)
        }
    }
}

/// Simulated iOS Home Screen app icons & frosted glass Dock aligned to
/// `HomeGridMetrics` so users can visually verify that every icon stands cleanly on a shelf.
struct HomeScreenOcclusionOverlay: View {
    let grid: HomeGridMetrics
    let iconMode: IconGridMode

    private struct SampleApp: Sendable {
        let name: String
        let symbol: String
        let topHex: UInt32
        let bottomHex: UInt32
    }

    private static let sampleApps: [SampleApp] = [
        SampleApp(name: "Messages", symbol: "message.fill", topHex: 0x5CE67A, bottomHex: 0x24B34B),
        SampleApp(name: "Safari", symbol: "safari.fill", topHex: 0x52B8FF, bottomHex: 0x0A74F0),
        SampleApp(name: "Weather", symbol: "sun.max.fill", topHex: 0x45B3FF, bottomHex: 0x1A6ED8),
        SampleApp(name: "Calendar", symbol: "calendar", topHex: 0xFF6B63, bottomHex: 0xD92D26),
        SampleApp(name: "Photos", symbol: "photo.fill", topHex: 0xFFB84D, bottomHex: 0xF05E3E),
        SampleApp(name: "Camera", symbol: "camera.fill", topHex: 0x8E929B, bottomHex: 0x4A4D54),
        SampleApp(name: "Music", symbol: "music.note", topHex: 0xFF5E7E, bottomHex: 0xE61F4D),
        SampleApp(name: "Maps", symbol: "map.fill", topHex: 0x52D99B, bottomHex: 0x1E9E6E),
        SampleApp(name: "Notes", symbol: "note.text", topHex: 0xFFD84D, bottomHex: 0xE6A117),
        SampleApp(name: "Clock", symbol: "clock.fill", topHex: 0x3D4047, bottomHex: 0x181A1E),
        SampleApp(name: "Settings", symbol: "gearshape.fill", topHex: 0xA1A6B0, bottomHex: 0x5B5F69),
        SampleApp(name: "Mail", symbol: "envelope.fill", topHex: 0x4CA2FF, bottomHex: 0x1B6AE0),
    ]

    private static let dockApps: [SampleApp] = [
        SampleApp(name: "Phone", symbol: "phone.fill", topHex: 0x5CE67A, bottomHex: 0x24B34B),
        SampleApp(name: "Safari", symbol: "safari.fill", topHex: 0x52B8FF, bottomHex: 0x0A74F0),
        SampleApp(name: "Messages", symbol: "message.fill", topHex: 0x5CE67A, bottomHex: 0x24B34B),
        SampleApp(name: "Music", symbol: "music.note", topHex: 0xFF5E7E, bottomHex: 0xE61F4D),
    ]

    var body: some View {
        GeometryReader { proxy in
            let w = proxy.size.width
            let h = proxy.size.height
            let iconH = h * grid.iconHeight * (iconMode == .large ? ShelfLayout.largeIconScale : 1)
            let sidePad = w * 0.075
            let usableW = w - sidePad * 2
            let colPitch = usableW / CGFloat(grid.columns)
            let dockY = h * grid.dockTop
            let dockH = iconH * 1.24

            ZStack(alignment: .topLeading) {
                SimulatedStatusBar(width: w, height: h)
                    .padding(.top, h * 0.017)

                // Simulated rows of translucent gradient iOS app icons
                ForEach(0..<grid.rows, id: \.self) { row in
                    let topY = h * (grid.firstRowTop + Double(row) * grid.rowPitch)
                    ForEach(0..<grid.columns, id: \.self) { col in
                        let app = Self.sampleApps[(row * grid.columns + col) % Self.sampleApps.count]
                        let cx = sidePad + colPitch * (CGFloat(col) + 0.5)
                        VStack(spacing: max(h * 0.004, 2)) {
                            appIconView(app: app, size: iconH)
                            if iconMode == .standard {
                                Text(verbatim: app.name)
                                    .font(.system(size: max(h * 0.0105, 7), weight: .medium))
                                    .foregroundStyle(.white.opacity(0.9))
                                    .lineLimit(1)
                                    .shadow(color: .black.opacity(0.48), radius: 2, y: 1)
                            }
                        }
                        .position(x: cx, y: topY + iconH / 2 + (iconMode == .standard ? h * 0.008 : 0))
                    }
                }

                // Subtle iOS Home Screen page indicator pill above Dock
                HStack(spacing: 4) {
                    Circle().fill(.white.opacity(0.92)).frame(width: 4.5, height: 4.5)
                    Circle().fill(.white.opacity(0.42)).frame(width: 4, height: 4)
                    Circle().fill(.white.opacity(0.42)).frame(width: 4, height: 4)
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Capsule().fill(.ultraThinMaterial).opacity(0.85))
                .position(x: w / 2, y: dockY - max(h * 0.02, 12))

                // Frosted glass iOS Dock
                frostedDock(w: w, dockH: dockH, iconH: iconH, colPitch: colPitch)
                    .position(x: w / 2, y: dockY + dockH * 0.38)
            }
        }
        .allowsHitTesting(false)
    }

    private func appIconView(app: SampleApp, size: CGFloat) -> some View {
        let radius = size * 0.23
        return RoundedRectangle(cornerRadius: radius, style: .continuous)
            .fill(LinearGradient(
                colors: [Color(hex: app.topHex).opacity(0.88), Color(hex: app.bottomHex).opacity(0.86)],
                startPoint: .top, endPoint: .bottom
            ))
            .overlay {
                // Top glass specular sheen
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .fill(LinearGradient(
                        colors: [.white.opacity(0.32), .white.opacity(0.04), .clear],
                        startPoint: .top, endPoint: .center
                    ))
            }
            .overlay(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .strokeBorder(
                        LinearGradient(
                            colors: [.white.opacity(0.48), .white.opacity(0.14)],
                            startPoint: .top, endPoint: .bottom
                        ),
                        lineWidth: 0.75
                    )
            )
            .overlay {
                Image(systemName: app.symbol)
                    .font(.system(size: size * 0.43, weight: .medium))
                    .foregroundStyle(.white.opacity(0.96))
                    .shadow(color: .black.opacity(0.22), radius: 2, y: 1)
            }
            .frame(width: size, height: size)
            .shadow(color: .black.opacity(0.32), radius: 4, y: 2.5)
    }

    private func frostedDock(w: CGFloat, dockH: CGFloat, iconH: CGFloat, colPitch: CGFloat) -> some View {
        let radius = dockH * 0.34
        return RoundedRectangle(cornerRadius: radius, style: .continuous)
            .fill(.ultraThinMaterial)
            .overlay(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .fill(Color.white.opacity(0.12))
            )
            .overlay(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .strokeBorder(
                        LinearGradient(
                            colors: [.white.opacity(0.45), .white.opacity(0.12)],
                            startPoint: .top, endPoint: .bottom
                        ),
                        lineWidth: 1
                    )
            )
            .overlay {
                HStack(spacing: colPitch * 0.22) {
                    ForEach(Array(Self.dockApps.enumerated()), id: \.offset) { _, app in
                        appIconView(app: app, size: iconH * 0.92)
                    }
                }
            }
            .frame(width: w - w * 0.08, height: dockH)
            .shadow(color: .black.opacity(0.26), radius: 8, y: 4)
    }
}

/// Optional 10% pixel-percentage calibration grid overlay with safe-zone bands and
/// shelf Y-surface readouts for Apple Store offline device verification (PRD §6.2.2).
struct CalibrationGridOverlayView: View {
    let device: DeviceProfile
    let layer: CanvasLayer
    var iconMode: IconGridMode = .standard
    var shelfYOffset: Double = 0

    var body: some View {
        let screen = device.screen(for: layer)
        let surfaces = ShelfLayout.shelfSurfaces(for: screen.homeGrid, mode: iconMode, offset: shelfYOffset)
        let dockY = ShelfLayout.dockSurface(for: screen.homeGrid, offset: shelfYOffset)

        GeometryReader { proxy in
            let w = proxy.size.width
            let h = proxy.size.height

            ZStack(alignment: .topLeading) {
                percentageGridCanvas(w: w, h: h)
                percentageLabels(w: w, h: h, screen: screen)

                if layer == .cover {
                    coverSafeZones(w: w, h: h, isCompactCover: screen.aspectRatio > 0.56)
                } else {
                    insideShelfGuides(w: w, h: h, surfaces: surfaces, dockY: dockY)
                }

                // Device & pixel spec badge
                HStack(spacing: 6) {
                    Text(verbatim: device.displayName)
                        .fontWeight(.bold)
                    Text(verbatim: "\(screen.pixelWidth)×\(screen.pixelHeight)px")
                    Text(verbatim: layer == .cover ? "COVER" : "INSIDE")
                }
                .font(.system(size: 10, weight: .medium, design: .monospaced))
                .foregroundStyle(Color(hex: 0x0B0C10))
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Capsule().fill(Color(hex: 0x5CE6FF).opacity(0.92)))
                .position(x: w * 0.5, y: h * 0.965)
            }
        }
        .allowsHitTesting(false)
    }

    private func percentageGridCanvas(w: CGFloat, h: CGFloat) -> some View {
        Canvas { ctx, size in
            // 5% minor gridlines
            for step in stride(from: 5, through: 95, by: 5) where !step.isMultiple(of: 10) {
                let frac = CGFloat(step) / 100.0
                var vPath = Path()
                vPath.move(to: CGPoint(x: size.width * frac, y: 0))
                vPath.addLine(to: CGPoint(x: size.width * frac, y: size.height))
                ctx.stroke(vPath, with: .color(.cyan.opacity(0.16)), lineWidth: 0.5)

                var hPath = Path()
                hPath.move(to: CGPoint(x: 0, y: size.height * frac))
                hPath.addLine(to: CGPoint(x: size.width, y: size.height * frac))
                ctx.stroke(hPath, with: .color(.cyan.opacity(0.16)), lineWidth: 0.5)
            }

            // 10% major gridlines
            for step in stride(from: 10, through: 90, by: 10) {
                let frac = CGFloat(step) / 100.0
                let isMid = step == 50
                let color = isMid ? Color(hex: 0xFF3CAC).opacity(0.7) : Color(hex: 0x5CE6FF).opacity(0.45)
                let lineW: CGFloat = isMid ? 1.2 : 0.8

                var vPath = Path()
                vPath.move(to: CGPoint(x: size.width * frac, y: 0))
                vPath.addLine(to: CGPoint(x: size.width * frac, y: size.height))
                ctx.stroke(vPath, with: .color(color), lineWidth: lineW)

                var hPath = Path()
                hPath.move(to: CGPoint(x: 0, y: size.height * frac))
                hPath.addLine(to: CGPoint(x: size.width, y: size.height * frac))
                ctx.stroke(hPath, with: .color(color), lineWidth: lineW)
            }
        }
        .frame(width: w, height: h)
    }

    @ViewBuilder
    private func percentageLabels(w: CGFloat, h: CGFloat, screen: ScreenSpec) -> some View {
        ForEach(Array(stride(from: 10, through: 90, by: 10)), id: \.self) { pct in
            let frac = CGFloat(pct) / 100.0
            let py = Int(round(Double(screen.pixelHeight) * Double(frac)))
            Text(verbatim: "\(pct)% (\(py))")
                .font(.system(size: 8.5, weight: .semibold, design: .monospaced))
                .foregroundStyle(Color(hex: 0x5CE6FF))
                .padding(.horizontal, 4)
                .padding(.vertical, 1)
                .background(Color.black.opacity(0.65), in: RoundedRectangle(cornerRadius: 3))
                .position(x: 36, y: h * frac)
        }
    }

    @ViewBuilder
    private func coverSafeZones(w: CGFloat, h: CGFloat, isCompactCover: Bool) -> some View {
        let clockTop = h * 0.068
        let clockH = h * (isCompactCover ? 0.21 : 0.195)
        safeZoneBand(
            label: "CLOCK SAFE ZONE",
            rect: CGRect(x: w * 0.08, y: clockTop, width: w * 0.84, height: clockH),
            tint: Color(hex: 0xF3D27A)
        )

        let bottomTop = h * 0.855
        safeZoneBand(
            label: "LOCK CONTROLS SAFE ZONE",
            rect: CGRect(x: w * 0.08, y: bottomTop, width: w * 0.84, height: h * 0.095),
            tint: Color(hex: 0xFF8A80)
        )
    }

    @ViewBuilder
    private func insideShelfGuides(w: CGFloat, h: CGFloat, surfaces: [Double], dockY: Double) -> some View {
        ForEach(Array(surfaces.enumerated()), id: \.offset) { idx, yFrac in
            let pctString = String(format: "%.1f%%", yFrac * 100)
            HStack(spacing: 4) {
                Rectangle().fill(Color(hex: 0xF3D27A)).frame(height: 1.4)
                Text(verbatim: "S\(idx + 1) \(pctString)")
                    .font(.system(size: 8.5, weight: .bold, design: .monospaced))
                    .foregroundStyle(.black)
                    .padding(.horizontal, 4)
                    .padding(.vertical, 1)
                    .background(Color(hex: 0xF3D27A), in: RoundedRectangle(cornerRadius: 3))
            }
            .frame(width: w * 0.88)
            .position(x: w * 0.5, y: h * yFrac)
        }

        let dockPct = String(format: "%.1f%%", dockY * 100)
        HStack(spacing: 4) {
            Rectangle().fill(Color(hex: 0xFF3CAC)).frame(height: 1.6)
            Text(verbatim: "DOCK \(dockPct)")
                .font(.system(size: 8.5, weight: .bold, design: .monospaced))
                .foregroundStyle(.white)
                .padding(.horizontal, 4)
                .padding(.vertical, 1)
                .background(Color(hex: 0xFF3CAC), in: RoundedRectangle(cornerRadius: 3))
        }
        .frame(width: w * 0.88)
        .position(x: w * 0.5, y: h * dockY)
    }

    private func safeZoneBand(label: String, rect: CGRect, tint: Color) -> some View {
        ZStack(alignment: .topTrailing) {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(tint.opacity(0.14))
                .overlay(
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .strokeBorder(tint.opacity(0.85), style: StrokeStyle(lineWidth: 1.2, dash: [5, 4]))
                )
            Text(verbatim: label)
                .font(.system(size: 8.5, weight: .bold, design: .monospaced))
                .foregroundStyle(.black)
                .padding(.horizontal, 5)
                .padding(.vertical, 2)
                .background(tint, in: RoundedRectangle(cornerRadius: 3))
                .padding(5)
        }
        .frame(width: rect.width, height: rect.height)
        .position(x: rect.midX, y: rect.midY)
    }
}

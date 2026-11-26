import SwiftUI
import ThemeCanvasCore

/// Simulated iOS Lock Screen chrome (Dynamic Island, translucent glass clock,
/// frosted bottom quick actions) overlaid on the cover canvas so users can keep
/// photos and notes unobstructed.
struct LockScreenOcclusionOverlay: View {
    var body: some View {
        GeometryReader { proxy in
            let w = proxy.size.width
            let h = proxy.size.height
            VStack(spacing: 0) {
                SimulatedStatusBar(width: w, height: h)
                    .padding(.top, h * 0.017)

                // Lock glyph, date & translucent glass Lock Screen clock
                VStack(spacing: max(h * 0.003, 1.5)) {
                    Image(systemName: "lock.fill")
                        .font(.system(size: max(w * 0.032, 9), weight: .semibold))
                        .foregroundStyle(.white.opacity(0.82))
                        .padding(.bottom, 1)

                    Text(verbatim: "Friday, Nov 27")
                        .font(.system(size: max(w * 0.046, 12), weight: .semibold, design: .rounded))
                        .foregroundStyle(.white.opacity(0.88))

                    Text(verbatim: "09:41")
                        .font(.system(size: max(w * 0.235, 48), weight: .bold, design: .rounded))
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
                .padding(.top, h * 0.028)

                Spacer()

                // Bottom frosted glass Lock Screen quick actions
                HStack {
                    lockControlButton("flashlight.off.fill", size: w * 0.125)
                    Spacer()
                    lockControlButton("camera.fill", size: w * 0.125)
                }
                .padding(.horizontal, w * 0.11)
                .padding(.bottom, h * 0.038)

                Capsule()
                    .fill(.white.opacity(0.86))
                    .frame(width: w * 0.35, height: max(h * 0.006, 3))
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
        let islandW = width * 0.285
        let islandH = max(height * 0.031, 15)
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
                    .font(.system(size: max(width * 0.034, 10), weight: .semibold))
                Spacer()
                HStack(spacing: 4) {
                    Image(systemName: "cellularbars")
                    Image(systemName: "wifi")
                    Image(systemName: "battery.100")
                }
                .font(.system(size: max(width * 0.028, 9), weight: .medium))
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

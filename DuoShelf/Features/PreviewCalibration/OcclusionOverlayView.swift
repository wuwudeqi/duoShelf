import SwiftUI
import ThemeCanvasCore

/// Simulated iOS Lock Screen chrome (Dynamic Island, clock, bottom buttons)
/// overlaid on the cover canvas so users can keep photos and notes unobstructed.
struct LockScreenOcclusionOverlay: View {
    var body: some View {
        GeometryReader { proxy in
            let w = proxy.size.width
            let h = proxy.size.height
            ZStack {
                // Status bar & Dynamic Island
                VStack(spacing: 0) {
                    ZStack {
                        Capsule()
                            .fill(.black)
                            .frame(width: w * 0.28, height: max(h * 0.032, 16))
                        HStack {
                            Text(verbatim: "9:41")
                                .font(.system(size: max(w * 0.034, 10), weight: .semibold))
                            Spacer()
                            HStack(spacing: 4) {
                                Image(systemName: "cellularbars")
                                Image(systemName: "wifi")
                                Image(systemName: "battery.100")
                            }
                            .font(.system(size: max(w * 0.028, 9)))
                        }
                        .foregroundStyle(.white.opacity(0.92))
                        .padding(.horizontal, w * 0.07)
                    }
                    .padding(.top, h * 0.018)

                    // Date & large Lock Screen clock
                    VStack(spacing: 2) {
                        Text(verbatim: "Friday, Nov 27")
                            .font(.system(size: max(w * 0.048, 12), weight: .semibold, design: .rounded))
                        Text(verbatim: "09:41")
                            .font(.system(size: max(w * 0.23, 46), weight: .bold, design: .rounded))
                            .monospacedDigit()
                            .tracking(-1.5)
                    }
                    .foregroundStyle(.white.opacity(0.92))
                    .shadow(color: .black.opacity(0.35), radius: 8, y: 2)
                    .padding(.top, h * 0.036)

                    Spacer()

                    // Bottom Lock Screen quick actions & Home indicator
                    HStack {
                        lockControlButton("flashlight.off.fill", size: w * 0.12)
                        Spacer()
                        lockControlButton("camera.fill", size: w * 0.12)
                    }
                    .padding(.horizontal, w * 0.11)
                    .padding(.bottom, h * 0.04)

                    Capsule()
                        .fill(.white.opacity(0.85))
                        .frame(width: w * 0.35, height: max(h * 0.006, 3))
                        .padding(.bottom, h * 0.014)
                }
            }
        }
        .allowsHitTesting(false)
    }

    private func lockControlButton(_ symbol: String, size: CGFloat) -> some View {
        Circle()
            .fill(.black.opacity(0.38))
            .overlay(Circle().strokeBorder(.white.opacity(0.25), lineWidth: 1))
            .overlay {
                Image(systemName: symbol)
                    .font(.system(size: size * 0.42, weight: .medium))
                    .foregroundStyle(.white.opacity(0.92))
            }
            .frame(width: size, height: size)
    }
}

/// Simulated iOS Home Screen app icons & Dock aligned to `HomeGridMetrics` so
/// users can visually verify that every icon stands cleanly on a shelf.
struct HomeScreenOcclusionOverlay: View {
    let grid: HomeGridMetrics
    let iconMode: IconGridMode

    private let sampleColors: [UInt32] = [
        0x34C759, 0x007AFF, 0xFF9500, 0xFF3B30,
        0x5856D6, 0xAF52DE, 0xFF2D55, 0x5AC8FA,
        0xFFCC00, 0x30B0C7, 0xA2845E, 0x8E8E93,
    ]

    private let sampleSymbols: [String] = [
        "message.fill", "safari.fill", "sun.max.fill", "calendar",
        "photo.fill", "camera.fill", "music.note", "map.fill",
        "note.text", "clock.fill", "gearshape.fill", "cloud.fill",
    ]

    var body: some View {
        GeometryReader { proxy in
            let w = proxy.size.width
            let h = proxy.size.height
            let iconH = h * grid.iconHeight * (iconMode == .large ? ShelfLayout.largeIconScale : 1)
            let sidePad = w * 0.075
            let usableW = w - sidePad * 2
            let colPitch = usableW / CGFloat(grid.columns)

            ZStack(alignment: .topLeading) {
                // Status bar
                HStack {
                    Text(verbatim: "9:41")
                        .font(.system(size: max(w * 0.034, 10), weight: .semibold))
                    Spacer()
                    Image(systemName: "wifi").font(.system(size: max(w * 0.028, 9)))
                    Image(systemName: "battery.100").font(.system(size: max(w * 0.028, 9)))
                }
                .foregroundStyle(.white.opacity(0.85))
                .padding(.horizontal, w * 0.07)
                .padding(.top, h * 0.016)

                // Simulated rows of app icons
                ForEach(0..<grid.rows, id: \.self) { row in
                    let topY = h * (grid.firstRowTop + Double(row) * grid.rowPitch)
                    ForEach(0..<grid.columns, id: \.self) { col in
                        let idx = (row * grid.columns + col) % sampleColors.count
                        let cx = sidePad + colPitch * (CGFloat(col) + 0.5)
                        VStack(spacing: max(h * 0.004, 2)) {
                            RoundedRectangle(cornerRadius: iconH * 0.23, style: .continuous)
                                .fill(Color(hex: sampleColors[idx]).opacity(0.82))
                                .overlay(
                                    RoundedRectangle(cornerRadius: iconH * 0.23, style: .continuous)
                                        .strokeBorder(.white.opacity(0.3), lineWidth: 0.75)
                                )
                                .overlay {
                                    Image(systemName: sampleSymbols[idx])
                                        .font(.system(size: iconH * 0.44, weight: .medium))
                                        .foregroundStyle(.white)
                                }
                                .frame(width: iconH, height: iconH)
                                .shadow(color: .black.opacity(0.28), radius: 3, y: 2)

                            if iconMode == .standard {
                                Capsule()
                                    .fill(.white.opacity(0.72))
                                    .frame(width: iconH * 0.65, height: max(h * 0.008, 3))
                            }
                        }
                        .position(x: cx, y: topY + iconH / 2 + (iconMode == .standard ? h * 0.007 : 0))
                    }
                }

                // Simulated translucent Dock
                let dockY = h * grid.dockTop
                let dockH = iconH * 1.24
                RoundedRectangle(cornerRadius: dockH * 0.34, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: dockH * 0.34, style: .continuous)
                            .strokeBorder(.white.opacity(0.28), lineWidth: 1)
                    )
                    .overlay {
                        HStack(spacing: colPitch * 0.25) {
                            ForEach(0..<4, id: \.self) { i in
                                RoundedRectangle(cornerRadius: iconH * 0.23, style: .continuous)
                                    .fill(Color(hex: sampleColors[i]).opacity(0.85))
                                    .frame(width: iconH * 0.92, height: iconH * 0.92)
                            }
                        }
                    }
                    .frame(width: w - w * 0.08, height: dockH)
                    .position(x: w / 2, y: dockY + dockH * 0.38)
            }
        }
        .allowsHitTesting(false)
    }
}

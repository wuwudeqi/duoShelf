import SwiftUI
import ThemeCanvasCore

// MARK: - Glass Chrome & Door Container

struct GlassHairlineDivider: View {
    var body: some View {
        Rectangle().fill(.white.opacity(0.14)).frame(width: 0.75, height: 18)
    }
}

extension View {
    func studioGlassCapsule(highlighted: Bool = false) -> some View {
        background {
            Capsule()
                .fill(.ultraThinMaterial)
                .overlay(Capsule().fill(highlighted ? Color.white.opacity(0.14) : Color.black.opacity(0.22)))
                .overlay {
                    Capsule().strokeBorder(
                        LinearGradient(
                            colors: [.white.opacity(highlighted ? 0.34 : 0.22), .white.opacity(0.06)],
                            startPoint: .top, endPoint: .bottom
                        ),
                        lineWidth: 0.75
                    )
                }
                .shadow(color: .black.opacity(0.24), radius: 10, x: 0, y: 4)
        }
    }

    func canvasRimHighlight() -> some View {
        overlay {
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .strokeBorder(
                    LinearGradient(
                        colors: [.white.opacity(0.24), .white.opacity(0.05)],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    ),
                    lineWidth: 0.75
                )
                .allowsHitTesting(false)
        }
    }
}

/// Opens the cover like a cabinet door, hinged on its leading edge, revealing the inside.
struct DoorFlipContainer<Cover: View, Inside: View>: View {
    let isOpen: Bool
    @ViewBuilder let cover: Cover
    @ViewBuilder let inside: Inside

    var body: some View {
        ZStack {
            inside
                .scaleEffect(isOpen ? 1 : 0.94)
                .opacity(isOpen ? 1 : 0.35)
                .allowsHitTesting(isOpen)
                .accessibilityElement(children: isOpen ? .contain : .ignore)
                .accessibilityHidden(!isOpen)
            cover
                .rotation3DEffect(.degrees(isOpen ? -105 : 0), axis: (x: 0, y: 1, z: 0), anchor: .leading, perspective: 0.45)
                .opacity(isOpen ? 0 : 1)
                .allowsHitTesting(!isOpen)
                .accessibilityElement(children: !isOpen ? .contain : .ignore)
                .accessibilityHidden(isOpen)
        }
    }
}

// MARK: - Fly-In Arc & Feedback Toast Overlays

/// Spring arc visual shown while a sticker flies from the Inside Prop Shelf onto Cover.
struct FlyInStickerOverlay: View {
    let effect: FlyingStickerEffect
    let canvasSize: CGSize

    @State private var launched = false

    var body: some View {
        let start = CGPoint(x: effect.startPoint.x * canvasSize.width, y: effect.startPoint.y * canvasSize.height)
        let end = CGPoint(x: effect.endPoint.x * canvasSize.width, y: effect.endPoint.y * canvasSize.height)
        let currentPos = launched ? end : start
        let size = max(min(canvasSize.width, canvasSize.height) * 0.18, 52)

        StickerElementView(sticker: StickerContent(stickerID: effect.stickerID), width: size)
            .scaleEffect(launched ? 1.0 : 0.72)
            .rotationEffect(.degrees(launched ? 0 : -14))
            .shadow(color: Color(hex: 0xF3D27A).opacity(launched ? 0.55 : 0.25), radius: 14)
            .position(x: currentPos.x, y: currentPos.y + (launched ? 0 : -18))
            .opacity(launched ? 0.0 : 0.96)
            .allowsHitTesting(false)
            .onAppear {
                withAnimation(.spring(duration: 0.48, bounce: 0.28)) {
                    launched = true
                }
            }
    }
}

/// Subtle frosted-glass toast displayed for fly-back deletions, presets, and photo swaps.
struct WorkspaceToastBanner: View {
    let toast: WorkspaceToast

    var body: some View {
        HStack(spacing: 7) {
            Image(systemName: symbolName)
                .font(.caption.weight(.bold))
                .foregroundStyle(Color(hex: 0xF3D27A))
            toastText
                .font(.caption.weight(.semibold))
                .foregroundStyle(.white)
                .lineLimit(1)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .studioGlassCapsule(highlighted: true)
        .allowsHitTesting(false)
    }

    private var symbolName: String {
        switch toast.kind {
        case .returnedToPropLibrary: "arrow.uturn.left.circle.fill"
        case .stickerSentToCover: "sparkles"
        case .presetApplied: "wand.and.stars"
        case .photoReplaced: "photo.badge.checkmark"
        }
    }

    @ViewBuilder
    private var toastText: some View {
        switch toast.kind {
        case .returnedToPropLibrary:
            Text("Returned to Prop Library")
        case .stickerSentToCover:
            Text("Sent to Cover Door")
        case let .presetApplied(name):
            Text("Applied \(name)")
        case .photoReplaced:
            Text("Photo updated")
        }
    }
}

// MARK: - Alignment Panel

/// Shelf alignment: density (dynamic row count), icon mode, vertical correction,
/// home screen dimming, and 10% pixel-percentage calibration grid toggle.
struct AlignmentPanel: View {
    @Bindable var editor: EditorModel
    @Binding var showCalibrationGrid: Bool

    private var hasCustomOffsets: Bool {
        abs(editor.project.inside.shelfYOffset) > 0.0005 || editor.project.inside.homeDimming > 0.005
    }

    private var appGridRowCount: Int {
        ShelfLayout.shelfSurfaces(
            for: editor.device.insideScreen.homeGrid,
            mode: editor.project.inside.iconGridMode,
            density: .appGrid
        ).count
    }

    private var showcaseRowCount: Int {
        ShelfLayout.shelfSurfaces(
            for: editor.device.insideScreen.homeGrid,
            mode: editor.project.inside.iconGridMode,
            density: .showcase
        ).count
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("Shelf Alignment", systemImage: "slider.horizontal.3")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.85))
                Spacer()
                Button {
                    withAnimation(.snappy(duration: 0.22)) {
                        showCalibrationGrid.toggle()
                    }
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "grid")
                            .font(.caption2.weight(.semibold))
                        Text("Grid")
                            .font(.caption2.weight(.semibold))
                    }
                    .foregroundStyle(showCalibrationGrid ? Color(hex: 0x0B0C10) : .white.opacity(0.85))
                    .padding(.horizontal, 9)
                    .padding(.vertical, 4)
                    .background(Capsule().fill(showCalibrationGrid ? Color(hex: 0x5CE6FF) : .white.opacity(0.12)))
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("alignment.calibrationGridToggle")

                if hasCustomOffsets {
                    Button {
                        editor.beginContinuousChange()
                        withAnimation(.snappy(duration: 0.25)) {
                            editor.setShelfOffset(0)
                            editor.setHomeDimming(0)
                        }
                    } label: {
                        Text("Reset")
                            .font(.caption2.weight(.semibold))
                            .foregroundStyle(.white.opacity(0.85))
                            .padding(.horizontal, 9)
                            .padding(.vertical, 4)
                            .background(Capsule().fill(.white.opacity(0.12)))
                    }
                    .buttonStyle(.plain)
                }
            }

            HStack(spacing: 4) {
                densityButton("Showcase (\(showcaseRowCount))", mode: .showcase)
                densityButton("App Grid (\(appGridRowCount))", mode: .appGrid)
            }
            .padding(3)
            .background(Capsule().fill(.black.opacity(0.28)))

            HStack(spacing: 4) {
                iconModeButton("Standard Icons", mode: .standard)
                iconModeButton("Large Icons", mode: .large)
            }
            .padding(3)
            .background(Capsule().fill(.black.opacity(0.28)))

            LabeledSlider(
                title: "Shelf Position",
                icon: "arrow.up.and.down",
                valueText: formattedOffset(editor.project.inside.shelfYOffset),
                value: Binding(get: { editor.project.inside.shelfYOffset }, set: { editor.setShelfOffset($0) }),
                range: InsideState.shelfOffsetRange,
                onBegin: editor.beginContinuousChange
            )
            LabeledSlider(
                title: "Dim Home Screen",
                icon: "sun.min.fill",
                valueText: "\(Int((editor.project.inside.homeDimming * 100).rounded()))%",
                value: Binding(get: { editor.project.inside.homeDimming }, set: { editor.setHomeDimming($0) }),
                range: InsideState.dimmingRange,
                onBegin: editor.beginContinuousChange
            )
        }
        .padding(14)
        .background {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(.ultraThinMaterial)
                .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(Color.black.opacity(0.28)))
                .overlay {
                    RoundedRectangle(cornerRadius: 20, style: .continuous).strokeBorder(
                        LinearGradient(colors: [.white.opacity(0.24), .white.opacity(0.06)], startPoint: .top, endPoint: .bottom),
                        lineWidth: 0.75
                    )
                }
                .shadow(color: .black.opacity(0.32), radius: 16, x: 0, y: 8)
        }
        .tint(.white)
    }

    private func densityButton(_ title: LocalizedStringKey, mode: ShelfDensity) -> some View {
        let isSelected = editor.project.inside.shelfDensity == mode
        return Button {
            withAnimation(.snappy(duration: 0.22)) { editor.setShelfDensity(mode) }
        } label: {
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(isSelected ? Color(hex: 0x141416) : .white.opacity(0.75))
                .frame(maxWidth: .infinity)
                .frame(height: 28)
                .background { if isSelected { Capsule().fill(.white) } }
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
    }

    private func iconModeButton(_ title: LocalizedStringKey, mode: IconGridMode) -> some View {
        let isSelected = editor.project.inside.iconGridMode == mode
        return Button {
            withAnimation(.snappy(duration: 0.22)) { editor.setIconGridMode(mode) }
        } label: {
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(isSelected ? Color(hex: 0x141416) : .white.opacity(0.75))
                .frame(maxWidth: .infinity)
                .frame(height: 28)
                .background { if isSelected { Capsule().fill(.white) } }
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
    }

    private func formattedOffset(_ offset: Double) -> String {
        let pct = offset * 100
        return abs(pct) < 0.05 ? "0.0%" : String(format: "%+.1f%%", pct)
    }
}

private struct LabeledSlider: View {
    let title: LocalizedStringKey
    let icon: String
    let valueText: String
    @Binding var value: Double
    let range: ClosedRange<Double>
    let onBegin: () -> Void

    var body: some View {
        VStack(spacing: 4) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.65))
                    .frame(width: 14)
                Text(title).font(.caption.weight(.medium)).foregroundStyle(.white.opacity(0.85))
                Spacer()
                Text(verbatim: valueText)
                    .font(.caption2.weight(.semibold).monospacedDigit())
                    .foregroundStyle(.white.opacity(0.92))
                    .padding(.horizontal, 7)
                    .padding(.vertical, 2)
                    .background(Capsule().fill(.white.opacity(0.12)))
            }
            Slider(value: $value, in: range) { editing in
                if editing { onBegin() }
            }
        }
    }
}

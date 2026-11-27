import SwiftUI
import ThemeCanvasCore

/// The home screen / inner display: a lit shelf cabinet whose boards line up
/// with the app icon rows.
struct InsideCanvasView: View {
    let editor: EditorModel
    var onEditNote: (UUID) -> Void = { _ in }
    var onBackgroundTap: () -> Void = {}

    var body: some View {
        let project = editor.project
        let screen = editor.device.insideScreen
        GeometryReader { proxy in
            ZStack {
                Cabinet3DCavityView(
                    skin: project.skin,
                    grid: screen.homeGrid,
                    iconMode: project.inside.iconGridMode,
                    offset: project.inside.shelfYOffset,
                    density: editor.insideMode == .propShelf ? .appGrid : project.inside.shelfDensity,
                    showCenterDivider: editor.device.isFoldable
                )
                Color.black.opacity(project.inside.homeDimming)
                    .allowsHitTesting(false)

                switch editor.insideMode {
                case .homeScene:
                    Color.clear
                        .contentShape(Rectangle())
                        .onTapGesture {
                            if editor.selectedElementID != nil {
                                editor.selectedElementID = nil
                            } else {
                                onBackgroundTap()
                            }
                        }
                    ForEach(editor.elements(in: .inside)) { element in
                        CanvasElementView(
                            element: element,
                            canvasSize: proxy.size,
                            isSelected: editor.selectedElementID == element.id,
                            editor: editor,
                            onEditNote: onEditNote
                        )
                    }
                case .propShelf:
                    PropShelfView(
                        grid: screen.homeGrid,
                        iconMode: project.inside.iconGridMode,
                        offset: project.inside.shelfYOffset,
                        size: proxy.size,
                        onPick: editor.sendStickerToCover
                    )
                }
            }
        }
    }
}

/// Layered cabinet: back panel, side frame, top light strip and one board per icon row.
struct ShelfCabinetView: View {
    let skin: SkinID
    let grid: HomeGridMetrics
    let iconMode: IconGridMode
    let offset: Double

    var body: some View {
        let palette = skin.palette
        GeometryReader { proxy in
            let size = proxy.size
            let frameWidth = size.width * 0.035
            let boardHeight = max(size.height * 0.011, 4)
            ZStack(alignment: .topLeading) {
                MaterialSurface(spec: skin.interiorMaterial)

                // Light strip glow under the top frame.
                LinearGradient(
                    colors: [palette.lightStrip.opacity(0.75), palette.lightStrip.opacity(0)],
                    startPoint: .top, endPoint: .bottom
                )
                .frame(height: size.height * 0.18)

                let surfaces = ShelfLayout.shelfSurfaces(for: grid, mode: iconMode, offset: offset)
                ForEach(Array(surfaces.enumerated()), id: \.offset) { _, surface in
                    ShelfBoard(skin: skin, height: boardHeight)
                        .frame(width: size.width - frameWidth * 2)
                        .offset(x: frameWidth, y: surface * size.height)
                }

                ShelfBoard(skin: skin, height: boardHeight * 1.6)
                    .frame(width: size.width - frameWidth * 2)
                    .offset(x: frameWidth, y: ShelfLayout.dockSurface(for: grid, offset: offset) * size.height)

                HStack {
                    MaterialSurface(spec: skin.frameMaterial).frame(width: frameWidth)
                    Spacer()
                    MaterialSurface(spec: skin.frameMaterial).frame(width: frameWidth)
                }
                MaterialSurface(spec: skin.frameMaterial).frame(height: frameWidth * 1.4)
            }
        }
        .allowsHitTesting(false)
    }
}

private struct ShelfBoard: View {
    let skin: SkinID
    let height: CGFloat

    var body: some View {
        VStack(spacing: 0) {
            MaterialSurface(spec: skin.boardMaterial).frame(height: height)
            Rectangle().fill(skin.palette.boardEdge).frame(height: max(height * 0.35, 1.5))
        }
        .shadow(color: .black.opacity(0.22), radius: height * 0.9, x: 0, y: height * 0.8)
    }
}

/// Prop shelf mode: stickers sit on the boards; tapping one sends it to the cover.
private struct PropShelfView: View {
    let grid: HomeGridMetrics
    let iconMode: IconGridMode
    let offset: Double
    let size: CGSize
    let onPick: (String) -> Void

    var body: some View {
        let surfaces = ShelfLayout.shelfSurfaces(for: grid, mode: iconMode, offset: offset)
        let perRow = 6
        let itemSize = min(size.width * 0.135, size.height * grid.rowPitch * 0.8)
        ForEach(Array(StickerCatalog.all.enumerated()), id: \.element.id) { index, sticker in
            let row = index / perRow
            if row < surfaces.count {
                let column = index % perRow
                let x = size.width * (0.115 + Double(column) * 0.154)
                let y = surfaces[row] * size.height - itemSize / 2
                Button {
                    onPick(sticker.id)
                } label: {
                    StickerElementView(sticker: StickerContent(stickerID: sticker.id), width: itemSize)
                        .overlay(alignment: .topTrailing) {
                            if sticker.isPro { ProBadge().offset(x: 6, y: -6) }
                        }
                }
                .buttonStyle(.plain)
                .position(x: x, y: y)
                .accessibilityLabel(Text("Add sticker to door"))
                .accessibilityIdentifier("prop.\(sticker.id)")
            }
        }
    }
}

struct ProBadge: View {
    var body: some View {
        Text(verbatim: "PRO")
            .font(.system(size: 8, weight: .heavy, design: .rounded))
            .padding(.horizontal, 4)
            .padding(.vertical, 2)
            .background(Capsule().fill(Color(hex: 0x1C1C1E)))
            .foregroundStyle(Color(hex: 0xF3D27A))
    }
}

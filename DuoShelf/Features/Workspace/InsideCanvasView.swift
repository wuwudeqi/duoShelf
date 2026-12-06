import SwiftUI
import ThemeCanvasCore

/// The home screen / inner display: a lit shelf cabinet whose boards line up
/// with the app icon rows.
struct InsideCanvasView: View {
    let editor: EditorModel
    var onEditNote: (UUID) -> Void = { _ in }
    var onReplacePhoto: (UUID) -> Void = { _ in }
    var onEditCDLabel: (UUID) -> Void = { _ in }
    var onBackgroundTap: () -> Void = {}
    var onBackgroundLongPress: () -> Void = {}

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
                        .onLongPressGesture(minimumDuration: 0.45) {
                            onBackgroundLongPress()
                        }
                    ForEach(editor.elements(in: .inside)) { element in
                        CanvasElementView(
                            element: element,
                            canvasSize: proxy.size,
                            isSelected: editor.selectedElementID == element.id,
                            isLayerVisible: editor.activeLayer == .inside,
                            editor: editor,
                            onEditNote: onEditNote,
                            onReplacePhoto: onReplacePhoto,
                            onEditCDLabel: onEditCDLabel
                        )
                    }
                case .propShelf:
                    Color.clear
                        .contentShape(Rectangle())
                        .onLongPressGesture(minimumDuration: 0.45) {
                            onBackgroundLongPress()
                        }
                    PropShelfView(
                        grid: screen.homeGrid,
                        iconMode: project.inside.iconGridMode,
                        offset: project.inside.shelfYOffset,
                        size: proxy.size
                    ) { stickerID, origin in
                        withAnimation(.spring(duration: 0.62, bounce: 0.18)) {
                            editor.sendStickerToCover(stickerID, from: origin)
                        }
                    }
                }
            }
        }
    }
}

/// Prop shelf mode: stickers sit on the shelf boards distributed dynamically
/// across all available rows with smooth horizontal scrolling per shelf so all
/// 36 stickers remain accessible on every `DeviceProfile` (4-, 5-, and 6-row grids).
private struct PropShelfView: View {
    let grid: HomeGridMetrics
    let iconMode: IconGridMode
    let offset: Double
    let size: CGSize
    let onPick: (String, NormPoint) -> Void

    var body: some View {
        let surfaces = ShelfLayout.shelfSurfaces(for: grid, mode: iconMode, offset: offset)
        let rowCount = max(surfaces.count, 1)
        let stickers = StickerCatalog.all
        let perRow = (stickers.count + rowCount - 1) / rowCount
        let sideInset = size.width * 0.06
        let innerWidth = max(size.width - sideInset * 2, 120)
        let itemSize = min(
            max(innerWidth / CGFloat(min(perRow, 6)) * 0.78, 42),
            size.height * grid.rowPitch * 0.78
        )
        let rowHeight = itemSize + 14
        let itemSpacing = max((innerWidth - CGFloat(min(perRow, 6)) * itemSize) / CGFloat(max(min(perRow, 6), 1)), 10)

        ZStack(alignment: .topLeading) {
            ForEach(0..<surfaces.count, id: \.self) { row in
                let start = row * perRow
                let end = min(start + perRow, stickers.count)
                if start < end {
                    let rowStickers = Array(stickers[start..<end])
                    let surfaceY = surfaces[row] * size.height

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: itemSpacing) {
                            ForEach(Array(rowStickers.enumerated()), id: \.element.id) { colIndex, sticker in
                                let normX = (Double(colIndex) + 0.5) / Double(max(rowStickers.count, 1))
                                Button {
                                    onPick(
                                        sticker.id,
                                        NormPoint(x: min(max(normX, 0.1), 0.9), y: surfaces[row])
                                    )
                                } label: {
                                    StickerElementView(
                                        sticker: StickerContent(stickerID: sticker.id),
                                        width: itemSize
                                    )
                                    .overlay(alignment: .topTrailing) {
                                        if sticker.isPro { ProBadge().offset(x: 4, y: -4) }
                                    }
                                    .padding(.vertical, 6)
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel(Text("Add sticker to door"))
                                .accessibilityIdentifier("prop.\(sticker.id)")
                            }
                        }
                        .padding(.horizontal, sideInset)
                        .frame(minWidth: size.width, alignment: .center)
                    }
                    .frame(width: size.width, height: rowHeight)
                    .position(x: size.width * 0.5, y: surfaceY - itemSize * 0.52)
                }
            }
        }
        .frame(width: size.width, height: size.height)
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

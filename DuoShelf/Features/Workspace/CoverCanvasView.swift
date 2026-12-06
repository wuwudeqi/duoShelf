import SwiftUI
import ThemeCanvasCore

/// The lock screen / outer display: a 3D cabinet door covered in photos, notes and stickers.
struct CoverCanvasView: View {
    let editor: EditorModel
    var sweep: Double = 0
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
                CoverArchitectureView(
                    skin: project.skin,
                    grid: screen.homeGrid,
                    iconMode: project.inside.iconGridMode,
                    offset: project.inside.shelfYOffset,
                    sweep: sweep
                )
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
                ForEach(editor.elements(in: .cover)) { element in
                    CanvasElementView(
                        element: element,
                        canvasSize: proxy.size,
                        isSelected: editor.selectedElementID == element.id,
                        isLayerVisible: editor.activeLayer == .cover,
                        editor: editor,
                        onEditNote: onEditNote,
                        onReplacePhoto: onReplacePhoto,
                        onEditCDLabel: onEditCDLabel
                    )
                }
            }
        }
    }
}

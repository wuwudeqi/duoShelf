import SwiftUI
import ThemeCanvasCore

/// The lock screen / outer display: a 3D cabinet door covered in photos, notes and stickers.
struct CoverCanvasView: View {
    let editor: EditorModel
    var onEditNote: (UUID) -> Void = { _ in }
    var onBackgroundTap: () -> Void = {}

    var body: some View {
        let project = editor.project
        let screen = editor.device.insideScreen
        GeometryReader { proxy in
            ZStack {
                CoverArchitectureView(
                    skin: project.skin,
                    grid: screen.homeGrid,
                    iconMode: project.inside.iconGridMode,
                    offset: project.inside.shelfYOffset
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
                ForEach(editor.elements(in: .cover)) { element in
                    CanvasElementView(
                        element: element,
                        canvasSize: proxy.size,
                        isSelected: editor.selectedElementID == element.id,
                        editor: editor,
                        onEditNote: onEditNote
                    )
                }
            }
        }
    }
}

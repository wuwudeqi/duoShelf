import SwiftUI
import ThemeCanvasCore

/// The lock screen / outer display: a 3D cabinet door covered in photos, notes and stickers.
struct CoverCanvasView: View {
    let editor: EditorModel
    var onEditNote: (UUID) -> Void = { _ in }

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
                    .onTapGesture { editor.selectedElementID = nil }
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
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
    }
}

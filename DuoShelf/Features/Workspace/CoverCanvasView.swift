import SwiftUI
import ThemeCanvasCore

/// The lock screen / outer display: a cabinet door covered in photos, notes and stickers.
struct CoverCanvasView: View {
    let editor: EditorModel
    var onEditNote: (UUID) -> Void = { _ in }

    var body: some View {
        let palette = editor.project.skin.palette
        GeometryReader { proxy in
            ZStack {
                LinearGradient(colors: [palette.doorTop, palette.doorBottom], startPoint: .top, endPoint: .bottom)
                DoorDetails(palette: palette)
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

/// Panel inset and handle that make the cover read as a cabinet door.
private struct DoorDetails: View {
    let palette: SkinPalette

    var body: some View {
        GeometryReader { proxy in
            let inset = proxy.size.width * 0.05
            ZStack {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .strokeBorder(palette.frame.opacity(0.55), lineWidth: 2)
                    .padding(inset)
                Capsule()
                    .fill(palette.frame.gradient)
                    .frame(width: proxy.size.width * 0.018, height: proxy.size.height * 0.1)
                    .unifiedShadow(depth: 0.6)
                    .position(x: proxy.size.width - inset * 1.8, y: proxy.size.height * 0.5)
            }
        }
        .allowsHitTesting(false)
    }
}

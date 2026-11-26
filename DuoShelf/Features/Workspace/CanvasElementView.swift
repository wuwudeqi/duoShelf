import SwiftUI
import ThemeCanvasCore

/// An interactive canvas element: drag to move, pinch to scale, twist to rotate.
struct CanvasElementView: View {
    let element: CanvasElement
    let canvasSize: CGSize
    let isSelected: Bool
    let editor: EditorModel
    var onEditNote: (UUID) -> Void = { _ in }

    @GestureState private var dragOffset: CGSize = .zero
    @GestureState private var pinchScale: CGFloat = 1
    @GestureState private var twist: Angle = .zero

    private var liveTransform: ElementTransform {
        element.transform
            .translated(dx: dragOffset.width / canvasSize.width, dy: dragOffset.height / canvasSize.height)
            .scaled(by: pinchScale)
            .rotated(by: twist.radians)
    }

    var body: some View {
        let transform = liveTransform
        let width = element.baseWidth * canvasSize.width
        ElementContentView(content: element.content, width: width, assetURL: editor.assetURL(named:))
            .overlay {
                if isSelected {
                    RoundedRectangle(cornerRadius: 4)
                        .strokeBorder(Color.accentColor, style: StrokeStyle(lineWidth: 1.5 / transform.scale, dash: [5, 3]))
                        .padding(-6)
                }
            }
            .scaleEffect(transform.scale)
            .rotationEffect(.radians(transform.rotation))
            .contentShape(Rectangle())
            .gesture(moveGesture.simultaneously(with: pinchGesture).simultaneously(with: twistGesture))
            .onTapGesture(count: 2) {
                if case .note = element.content { onEditNote(element.id) }
            }
            .onTapGesture { editor.selectedElementID = element.id }
            .contextMenu {
                if case .note = element.content {
                    Button("Edit Note", systemImage: "pencil") { onEditNote(element.id) }
                }
                if case let .photo(photo) = element.content {
                    Menu("Frame", systemImage: "photo.artframe") {
                        ForEach(PhotoFrameStyle.allCases, id: \.self) { style in
                            Button {
                                var updated = photo
                                updated.frame = style
                                editor.updateContent(of: element.id, to: .photo(updated))
                            } label: {
                                if style == photo.frame {
                                    Label(style.displayName, systemImage: "checkmark")
                                } else {
                                    Text(style.displayName)
                                }
                            }
                        }
                    }
                }
                Button("Bring to Front", systemImage: "square.3.layers.3d.top.filled") {
                    editor.bringToFront(element.id)
                }
                Button("Delete", systemImage: "trash", role: .destructive) {
                    editor.delete(element.id)
                }
            }
            .position(x: transform.center.x * canvasSize.width, y: transform.center.y * canvasSize.height)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(element.accessibilityLabel)
            .accessibilityIdentifier(element.accessibilityID)
            .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private var moveGesture: some Gesture {
        DragGesture(minimumDistance: 2)
            .updating($dragOffset) { value, state, _ in state = value.translation }
            .onChanged { _ in
                if editor.selectedElementID != element.id { editor.selectedElementID = element.id }
            }
            .onEnded { value in
                editor.updateTransform(
                    of: element.id,
                    to: element.transform.translated(
                        dx: value.translation.width / canvasSize.width,
                        dy: value.translation.height / canvasSize.height
                    )
                )
            }
    }

    private var pinchGesture: some Gesture {
        MagnifyGesture()
            .updating($pinchScale) { value, state, _ in state = value.magnification }
            .onEnded { value in
                editor.updateTransform(of: element.id, to: element.transform.scaled(by: value.magnification))
            }
    }

    private var twistGesture: some Gesture {
        RotateGesture()
            .updating($twist) { value, state, _ in state = value.rotation }
            .onEnded { value in
                editor.updateTransform(of: element.id, to: element.transform.rotated(by: value.rotation.radians))
            }
    }
}

extension CanvasElement {
    var accessibilityID: String {
        switch content {
        case .photo: "element.photo"
        case .note: "element.note"
        case let .sticker(sticker): "element.sticker.\(sticker.stickerID)"
        }
    }
    var accessibilityLabel: Text {
        switch content {
        case .photo: Text("Photo")
        case let .note(note): Text("Note: \(note.text)")
        case .sticker: Text("Sticker")
        }
    }
}

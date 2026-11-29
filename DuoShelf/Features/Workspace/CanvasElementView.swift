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

    private var isInteracting: Bool {
        dragOffset != .zero || pinchScale != 1 || twist != .zero
    }

    private var liveTransform: ElementTransform {
        element.transform
            .translated(dx: dragOffset.width / canvasSize.width, dy: dragOffset.height / canvasSize.height)
            .scaled(by: pinchScale)
            .rotated(by: twist.radians)
    }

    var body: some View {
        let transform = liveTransform
        let width = element.baseWidth * min(canvasSize.width, canvasSize.height)
        ElementContentView(content: element.content, width: width, assetURL: editor.assetURL(named:))
            .overlay {
                if isSelected {
                    SelectionFrameOverlay(inverseScale: 1 / max(transform.scale, 0.2))
                        .padding(-7 / max(transform.scale, 0.2))
                }
            }
            .scaleEffect(transform.scale * (isInteracting ? 1.025 : 1))
            .rotationEffect(.radians(transform.rotation))
            .animation(.spring(duration: 0.22, bounce: 0.2), value: isInteracting)
            .contentShape(Rectangle())
            .gesture(
                TapGesture(count: 2).onEnded {
                    if case .note = element.content { onEditNote(element.id) }
                }
                .exclusively(before: TapGesture(count: 1).onEnded {
                    withAnimation(.snappy(duration: 0.2)) {
                        editor.selectedElementID = element.id
                    }
                })
            )
            .simultaneousGesture(moveGesture.simultaneously(with: pinchGesture).simultaneously(with: twistGesture))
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
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(element.accessibilityLabel)
            .accessibilityIdentifier(element.accessibilityID)
            .accessibilityAddTraits(isSelected ? .isSelected : [])
            .position(x: transform.center.x * canvasSize.width, y: transform.center.y * canvasSize.height)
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

/// Luminous studio selection frame with scale-compensated hairline & corner pins.
private struct SelectionFrameOverlay: View {
    let inverseScale: CGFloat

    var body: some View {
        let radius = 6 * inverseScale
        let lineWidth = 1.4 * inverseScale
        let dotSize = 6.5 * inverseScale
        ZStack {
            RoundedRectangle(cornerRadius: radius, style: .continuous)
                .strokeBorder(Color.white.opacity(0.92), lineWidth: lineWidth)
                .shadow(color: .black.opacity(0.45), radius: 2.5 * inverseScale, x: 0, y: 1 * inverseScale)

            VStack {
                HStack {
                    cornerDot(size: dotSize)
                    Spacer()
                    cornerDot(size: dotSize)
                }
                Spacer()
                HStack {
                    cornerDot(size: dotSize)
                    Spacer()
                    cornerDot(size: dotSize)
                }
            }
            .padding(-dotSize * 0.35)
        }
        .allowsHitTesting(false)
    }

    private func cornerDot(size: CGFloat) -> some View {
        Circle()
            .fill(.white)
            .overlay(Circle().strokeBorder(Color.accentColor.opacity(0.9), lineWidth: size * 0.22))
            .frame(width: size, height: size)
            .shadow(color: .black.opacity(0.35), radius: size * 0.28, x: 0, y: size * 0.14)
    }
}

/// Floating frosted-glass contextual action bar for the currently selected canvas element.
struct SelectionToolbar: View {
    let element: CanvasElement
    let onEditNote: () -> Void
    let onSelectFrame: (PhotoFrameStyle) -> Void
    let onBringToFront: () -> Void
    let onDelete: () -> Void
    let onDismiss: () -> Void

    var body: some View {
        HStack(spacing: 4) {
            if case .note = element.content {
                toolbarButton(title: "Edit", icon: "pencil", action: onEditNote)
                GlassHairlineDivider()
            }
            if case let .photo(photo) = element.content {
                Menu {
                    ForEach(PhotoFrameStyle.allCases, id: \.self) { style in
                        Button { onSelectFrame(style) } label: {
                            if style == photo.frame {
                                Label(style.displayName, systemImage: "checkmark")
                            } else {
                                Text(style.displayName)
                            }
                        }
                    }
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: "photo.artframe").font(.system(size: 13, weight: .semibold))
                        Text(photo.frame.displayName).font(.caption.weight(.semibold))
                    }
                    .foregroundStyle(.white)
                    .padding(.horizontal, 11)
                    .frame(height: 32)
                    .contentShape(Capsule())
                }
                GlassHairlineDivider()
            }

            toolbarButton(title: "Front", icon: "square.3.layers.3d.top.filled", action: onBringToFront)
            GlassHairlineDivider()

            Button(role: .destructive, action: onDelete) {
                HStack(spacing: 4) {
                    Image(systemName: "trash").font(.system(size: 13, weight: .semibold))
                    Text("Delete").font(.caption.weight(.semibold))
                }
                .foregroundStyle(Color(hex: 0xFF6E6E))
                .padding(.horizontal, 10)
                .frame(height: 32)
                .contentShape(Capsule())
            }
            .buttonStyle(.plain)

            GlassHairlineDivider()

            Button(action: onDismiss) {
                Image(systemName: "xmark")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(.white.opacity(0.65))
                    .frame(width: 28, height: 32)
                    .contentShape(Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(Text("Deselect"))
        }
        .padding(.horizontal, 6)
        .padding(.vertical, 4)
        .studioGlassCapsule(highlighted: true)
    }

    private func toolbarButton(title: LocalizedStringKey, icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 5) {
                Image(systemName: icon).font(.system(size: 13, weight: .semibold))
                Text(title).font(.caption.weight(.semibold))
            }
            .foregroundStyle(.white)
            .padding(.horizontal, 11)
            .frame(height: 32)
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

extension CanvasElement {
    var accessibilityID: String {
        switch content {
        case .photo: "element.photo"
        case .note: "element.note"
        case let .sticker(sticker): "element.sticker.\(sticker.stickerID)"
        case .calendar: "element.calendar"
        case .cdDisc: "element.cd"
        }
    }
    var accessibilityLabel: Text {
        switch content {
        case .photo: Text("Photo")
        case let .note(note): Text("Note: \(note.text)")
        case .sticker: Text("Sticker")
        case .calendar: Text("Calendar")
        case .cdDisc: Text("CD Disc")
        }
    }
}

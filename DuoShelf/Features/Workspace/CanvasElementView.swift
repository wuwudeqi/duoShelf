import SwiftUI
import ThemeCanvasCore

/// An interactive canvas element: drag to move, pinch to scale, twist to rotate.
struct CanvasElementView: View {
    let element: CanvasElement
    let canvasSize: CGSize
    let isSelected: Bool
    var isLayerVisible: Bool = true
    let editor: EditorModel
    var onEditNote: (UUID) -> Void = { _ in }
    var onReplacePhoto: (UUID) -> Void = { _ in }
    var onEditCDLabel: (UUID) -> Void = { _ in }

    @GestureState private var dragOffset: CGSize = .zero
    @GestureState private var pinchScale: CGFloat = 1
    @GestureState private var twist: Angle = .zero

    private var isInteracting: Bool {
        dragOffset != .zero || pinchScale != 1 || twist != .zero
    }

    private var isJustLanded: Bool {
        editor.recentlyLandedElementID == element.id
    }

    private var isDismissing: Bool {
        editor.dismissingElementIDs.contains(element.id)
    }

    private var liveTransform: ElementTransform {
        element.transform
            .translated(dx: dragOffset.width / max(canvasSize.width, 1), dy: dragOffset.height / max(canvasSize.height, 1))
            .scaled(by: pinchScale)
            .rotated(by: twist.radians)
    }

    var body: some View {
        let transform = liveTransform
        let width = element.baseWidth * min(canvasSize.width, canvasSize.height)
        let activeScale = transform.scale
            * (isInteracting ? 1.025 : 1)
            * (isJustLanded ? 1.08 : 1)
            * (isDismissing ? 0.22 : 1)
        let activeRotation = Angle.radians(transform.rotation) + (isDismissing ? .degrees(-18) : .zero)

        ElementContentView(content: element.content, width: width, assetURL: editor.assetURL(named:))
            .overlay {
                if isSelected && !isDismissing {
                    SelectionFrameOverlay(inverseScale: 1 / max(transform.scale, 0.2))
                        .padding(-7 / max(transform.scale, 0.2))
                }
            }
            .overlay {
                if isJustLanded {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .strokeBorder(Color(hex: 0xF3D27A).opacity(0.92), lineWidth: 2.2)
                        .shadow(color: Color(hex: 0xF3D27A).opacity(0.65), radius: 10)
                        .padding(-8)
                        .allowsHitTesting(false)
                        .transition(.opacity.combined(with: .scale(scale: 1.12)))
                }
            }
            .scaleEffect(activeScale)
            .rotationEffect(activeRotation)
            .offset(x: isDismissing ? -canvasSize.width * 0.14 : 0, y: isDismissing ? -46 : 0)
            .opacity(isDismissing ? 0 : 1)
            .animation(.spring(duration: 0.22, bounce: 0.2), value: isInteracting)
            .animation(.spring(duration: 0.42, bounce: 0.42), value: isJustLanded)
            .animation(.easeIn(duration: 0.26), value: isDismissing)
            .contentShape(Rectangle())
            .gesture(
                TapGesture(count: 2).onEnded {
                    switch element.content {
                    case .note:
                        onEditNote(element.id)
                    case .cdDisc:
                        onEditCDLabel(element.id)
                    default:
                        break
                    }
                }
                .exclusively(before: TapGesture(count: 1).onEnded {
                    withAnimation(.snappy(duration: 0.2)) {
                        editor.selectedElementID = element.id
                    }
                })
            )
            .simultaneousGesture(moveGesture.simultaneously(with: pinchGesture).simultaneously(with: twistGesture))
            .contextMenu { elementContextMenu }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(element.accessibilityLabel)
            .accessibilityIdentifier(isLayerVisible ? element.accessibilityID : "")
            .accessibilityHidden(!isLayerVisible)
            .accessibilityAddTraits(isSelected ? .isSelected : [])
            .position(x: transform.center.x * canvasSize.width, y: transform.center.y * canvasSize.height)
    }

    @ViewBuilder
    private var elementContextMenu: some View {
        switch element.content {
        case .note:
            Button("Edit Note", systemImage: "pencil") { onEditNote(element.id) }
        case let .photo(photo):
            Button("Replace Photo", systemImage: "photo.badge.arrow.down") {
                onReplacePhoto(element.id)
            }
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
        case let .calendar(calendar):
            Menu("Style", systemImage: "calendar") {
                ForEach(CalendarStyle.allCases, id: \.self) { style in
                    Button {
                        editor.updateContent(of: element.id, to: .calendar(CalendarContent(style: style)))
                    } label: {
                        if style == calendar.style {
                            Label(style.displayName, systemImage: "checkmark")
                        } else {
                            Text(style.displayName)
                        }
                    }
                }
            }
        case let .cdDisc(disc):
            Button("Edit Label", systemImage: "character.cursor.ibeam") {
                onEditCDLabel(element.id)
            }
            Menu("Style", systemImage: "opticaldisc") {
                ForEach(CDStyle.allCases, id: \.self) { style in
                    Button {
                        var updated = disc
                        updated.style = style
                        editor.updateContent(of: element.id, to: .cdDisc(updated))
                    } label: {
                        if style == disc.style {
                            Label(style.displayName, systemImage: "checkmark")
                        } else {
                            Text(style.displayName)
                        }
                    }
                }
            }
        case .sticker:
            EmptyView()
        }

        Divider()

        Button("Bring to Front", systemImage: "square.3.layers.3d.top.filled") {
            editor.bringToFront(element.id)
        }
        Button("Send to Back", systemImage: "square.3.layers.3d.bottom.filled") {
            editor.sendToBack(element.id)
        }
        Button("Delete", systemImage: "trash", role: .destructive) {
            editor.deleteWithFeedback(element.id)
        }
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
                        dx: value.translation.width / max(canvasSize.width, 1),
                        dy: value.translation.height / max(canvasSize.height, 1)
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
    let onReplacePhoto: () -> Void
    let onSelectCalendarStyle: (CalendarStyle) -> Void
    let onSelectCDStyle: (CDStyle) -> Void
    let onEditCDLabel: () -> Void
    let onBringToFront: () -> Void
    let onSendToBack: () -> Void
    let onDelete: () -> Void
    let onDismiss: () -> Void

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 4) {
                contentSpecificControls

                toolbarButton(title: "Front", icon: "square.3.layers.3d.top.filled", action: onBringToFront)
                GlassHairlineDivider()
                toolbarButton(title: "Back", icon: "square.3.layers.3d.bottom.filled", action: onSendToBack)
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
        }
        .fixedSize(horizontal: false, vertical: true)
        .studioGlassCapsule(highlighted: true)
    }

    @ViewBuilder
    private var contentSpecificControls: some View {
        switch element.content {
        case .note:
            toolbarButton(title: "Edit", icon: "pencil", action: onEditNote)
            GlassHairlineDivider()
        case let .photo(photo):
            toolbarButton(title: "Replace", icon: "photo.badge.arrow.down", action: onReplacePhoto)
            GlassHairlineDivider()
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
                menuLabel(title: photo.frame.displayName, icon: "photo.artframe")
            }
            GlassHairlineDivider()
        case let .calendar(calendar):
            Menu {
                ForEach(CalendarStyle.allCases, id: \.self) { style in
                    Button { onSelectCalendarStyle(style) } label: {
                        if style == calendar.style {
                            Label(style.displayName, systemImage: "checkmark")
                        } else {
                            Text(style.displayName)
                        }
                    }
                }
            } label: {
                menuLabel(title: calendar.style.displayName, icon: "calendar")
            }
            GlassHairlineDivider()
        case let .cdDisc(disc):
            Menu {
                ForEach(CDStyle.allCases, id: \.self) { style in
                    Button { onSelectCDStyle(style) } label: {
                        if style == disc.style {
                            Label(style.displayName, systemImage: "checkmark")
                        } else {
                            Text(style.displayName)
                        }
                    }
                }
            } label: {
                menuLabel(title: disc.style.displayName, icon: "opticaldisc")
            }
            GlassHairlineDivider()
            toolbarButton(title: "Label", icon: "character.cursor.ibeam", action: onEditCDLabel)
            GlassHairlineDivider()
        case .sticker:
            EmptyView()
        }
    }

    private func menuLabel(title: LocalizedStringKey, icon: String) -> some View {
        HStack(spacing: 5) {
            Image(systemName: icon).font(.system(size: 13, weight: .semibold))
            Text(title).font(.caption.weight(.semibold))
        }
        .foregroundStyle(.white)
        .padding(.horizontal, 11)
        .frame(height: 32)
        .contentShape(Capsule())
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

import SwiftUI
import ThemeCanvasCore

private struct NoteEditTarget: Identifiable {
    let id: UUID
}

/// Main editing screen with the cover door and the inside shelf.
struct WorkspaceView: View {
    @Bindable var editor: EditorModel
    let onOpenProject: (DuoProject) -> Void

    @Environment(\.horizontalSizeClass) private var sizeClass
    @State private var showDrawer = false
    @State private var showProjects = false
    @State private var showAlignment = false
    @State private var showExport = false
    @State private var showOcclusionPreview = ProcessInfo.processInfo.arguments.contains("-DuoShelfPreviewOverlay")
    @State private var noteTarget: NoteEditTarget?

    var body: some View {
        VStack(spacing: 12) {
            topBar
            canvasArea
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            if editor.activeLayer == .inside || sizeClass == .regular {
                insideControls
            }
            bottomBar
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(Color(hex: 0x1E1E20).ignoresSafeArea())
        .preferredColorScheme(.dark)
        .sheet(isPresented: $showDrawer) {
            PropDrawerView(editor: editor)
                .presentationDetents([.fraction(0.42), .large])
                .presentationDragIndicator(.visible)
        }
        .sheet(isPresented: $showProjects) {
            ProjectsSheet(currentID: editor.project.id, onOpen: { project in
                showProjects = false
                onOpenProject(project)
            })
        }
        .sheet(item: $noteTarget) { target in
            NoteEditorView(editor: editor, elementID: target.id)
                .presentationDetents([.large])
        }
        .sheet(isPresented: $showExport) {
            ExportFlowView(editor: editor)
                .presentationDetents([.large])
        }
        .sensoryFeedback(.selection, trigger: editor.selectedElementID)
        .sensoryFeedback(.impact(flexibility: .soft, intensity: 0.6), trigger: editor.changeCount)
        .sensoryFeedback(.impact(weight: .medium), trigger: editor.activeLayer)
    }

    // MARK: - Top bar

    private var topBar: some View {
        HStack(spacing: 14) {
            Button { showProjects = true } label: {
                Image(systemName: "square.grid.2x2")
            }
            .accessibilityLabel(Text("My Works"))
            .accessibilityIdentifier("projectsButton")

            Menu {
                Picker("Device", selection: $editor.device) {
                    ForEach(DeviceProfile.all) { profile in
                        Text(verbatim: profile.displayName).tag(profile)
                    }
                }
            } label: {
                Label {
                    Text(verbatim: editor.device.displayName)
                } icon: {
                    Image(systemName: editor.device.isFoldable ? "rectangle.split.2x1" : "iphone")
                }
                .font(.footnote.weight(.medium))
            }
            .accessibilityIdentifier("deviceMenu")

            Spacer()

            Button(action: editor.undo) { Image(systemName: "arrow.uturn.backward") }
                .disabled(!editor.canUndo)
                .accessibilityLabel(Text("Undo"))
                .accessibilityIdentifier("undoButton")
            Button(action: editor.redo) { Image(systemName: "arrow.uturn.forward") }
                .disabled(!editor.canRedo)
                .accessibilityLabel(Text("Redo"))
                .accessibilityIdentifier("redoButton")
            Button {
                withAnimation(.snappy) { showOcclusionPreview.toggle() }
            } label: {
                Image(systemName: showOcclusionPreview ? "eye.fill" : "eye")
            }
            .accessibilityLabel(Text("Preview Clock & Icons"))
            .accessibilityIdentifier("previewOverlayButton")
            Button { showExport = true } label: { Image(systemName: "square.and.arrow.down") }
                .accessibilityLabel(Text("Save Wallpaper"))
                .accessibilityIdentifier("saveButton")
        }
        .font(.title3)
        .tint(.white)
    }

    // MARK: - Canvas

    @ViewBuilder
    private var canvasArea: some View {
        if sizeClass == .regular {
            // Unfolded foldable / wide window: show both spaces side by side.
            HStack(spacing: 16) {
                cover.aspectRatio(editor.device.coverScreen.aspectRatio, contentMode: .fit)
                inside.aspectRatio(editor.device.insideScreen.aspectRatio, contentMode: .fit)
            }
        } else {
            DoorFlipContainer(isOpen: editor.activeLayer == .inside) {
                cover.aspectRatio(editor.device.coverScreen.aspectRatio, contentMode: .fit)
            } inside: {
                inside.aspectRatio(editor.device.insideScreen.aspectRatio, contentMode: .fit)
            }
        }
    }

    private var cover: some View {
        CoverCanvasView(editor: editor, onEditNote: { noteTarget = NoteEditTarget(id: $0) })
            .overlay {
                if showOcclusionPreview {
                    LockScreenOcclusionOverlay()
                        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
                }
            }
    }

    private var inside: some View {
        InsideCanvasView(editor: editor, onEditNote: { noteTarget = NoteEditTarget(id: $0) })
            .overlay {
                if showOcclusionPreview && editor.insideMode == .homeScene {
                    HomeScreenOcclusionOverlay(
                        grid: editor.device.insideScreen.homeGrid,
                        iconMode: editor.project.inside.iconGridMode
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
                }
            }
    }

    // MARK: - Inside controls

    private var insideControls: some View {
        VStack(spacing: 10) {
            HStack {
                Picker("Inside Mode", selection: $editor.insideMode) {
                    Text("Home Scene").tag(InsideMode.homeScene)
                    Text("Prop Shelf").tag(InsideMode.propShelf)
                }
                .pickerStyle(.segmented)

                Button {
                    withAnimation(.snappy) { showAlignment.toggle() }
                } label: {
                    Image(systemName: "slider.horizontal.3")
                        .symbolVariant(showAlignment ? .fill : .none)
                }
                .accessibilityLabel(Text("Shelf Alignment"))
                .accessibilityIdentifier("alignmentToggle")
            }

            if showAlignment {
                AlignmentPanel(editor: editor)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .tint(.white)
    }

    // MARK: - Bottom bar

    private var bottomBar: some View {
        HStack {
            if sizeClass != .regular {
                Button {
                    withAnimation(.spring(duration: 0.7, bounce: 0.15)) { editor.toggleLayer() }
                } label: {
                    Label(
                        editor.activeLayer == .cover ? "Open Cabinet" : "Close Door",
                        systemImage: editor.activeLayer == .cover ? "door.left.hand.open" : "door.left.hand.closed"
                    )
                }
                .buttonStyle(.bordered)
                .foregroundStyle(.white)
                .accessibilityIdentifier("doorToggle")
            }

            Spacer()

            Button { showDrawer = true } label: {
                Label("Add", systemImage: "plus")
                    .font(.headline)
                    .padding(.horizontal, 8)
            }
            .buttonStyle(.borderedProminent)
            .accessibilityIdentifier("addButton")
        }
        .tint(.white)
        .foregroundStyle(.black)
    }
}

/// Shelf alignment: icon mode, vertical correction and home screen dimming.
private struct AlignmentPanel: View {
    @Bindable var editor: EditorModel

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Picker("Icon Size", selection: Binding(
                get: { editor.project.inside.iconGridMode },
                set: { editor.setIconGridMode($0) }
            )) {
                Text("Standard Icons").tag(IconGridMode.standard)
                Text("Large Icons").tag(IconGridMode.large)
            }
            .pickerStyle(.segmented)

            LabeledSlider(
                title: "Shelf Position",
                value: Binding(get: { editor.project.inside.shelfYOffset }, set: { editor.setShelfOffset($0) }),
                range: InsideState.shelfOffsetRange,
                onBegin: editor.beginContinuousChange
            )
            LabeledSlider(
                title: "Dim Home Screen",
                value: Binding(get: { editor.project.inside.homeDimming }, set: { editor.setHomeDimming($0) }),
                range: InsideState.dimmingRange,
                onBegin: editor.beginContinuousChange
            )
        }
        .padding(12)
        .background(RoundedRectangle(cornerRadius: 14).fill(.white.opacity(0.08)))
    }
}

private struct LabeledSlider: View {
    let title: LocalizedStringKey
    @Binding var value: Double
    let range: ClosedRange<Double>
    let onBegin: () -> Void

    var body: some View {
        HStack {
            Text(title).font(.footnote).frame(width: 120, alignment: .leading)
            Slider(value: $value, in: range) { editing in
                if editing { onBegin() }
            }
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
            cover
                .rotation3DEffect(
                    .degrees(isOpen ? -105 : 0),
                    axis: (x: 0, y: 1, z: 0),
                    anchor: .leading,
                    perspective: 0.45
                )
                .opacity(isOpen ? 0 : 1)
                .allowsHitTesting(!isOpen)
        }
    }
}

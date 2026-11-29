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
    @State private var hideHUD = ProcessInfo.processInfo.arguments.contains("-DuoShelfZenMode")
    @State private var noteTarget: NoteEditTarget?
    @Namespace private var modeNamespace

    private var selectedElement: CanvasElement? {
        guard let id = editor.selectedElementID else { return nil }
        return editor.element(withID: id)
    }

    var body: some View {
        // 100% Edge-to-Edge Full-Screen Wallpaper Canvas (folded or unfolded)
        canvasArea
            .ignoresSafeArea()
            .overlay(alignment: .top) {
                if !hideHUD {
                    topBar
                        .padding(.horizontal, 14)
                        .padding(.top, 4)
                        .transition(.opacity)
                }
            }
            .overlay(alignment: .bottom) {
                if !hideHUD {
                    VStack(spacing: 10) {
                        if let element = selectedElement, !(editor.activeLayer == .inside && editor.insideMode == .propShelf) {
                            SelectionToolbar(
                                element: element,
                                onEditNote: { noteTarget = NoteEditTarget(id: element.id) },
                                onSelectFrame: { style in
                                    guard case var .photo(photo) = element.content else { return }
                                    photo.frame = style
                                    editor.updateContent(of: element.id, to: .photo(photo))
                                },
                                onBringToFront: { editor.bringToFront(element.id) },
                                onDelete: { withAnimation(.snappy(duration: 0.28)) { editor.delete(element.id) } },
                                onDismiss: { withAnimation(.snappy(duration: 0.22)) { editor.selectedElementID = nil } }
                            )
                            .transition(.asymmetric(
                                insertion: .move(edge: .bottom).combined(with: .opacity).combined(with: .scale(scale: 0.94)),
                                removal: .opacity.combined(with: .scale(scale: 0.96))
                            ))
                        }
                        if editor.activeLayer == .inside {
                            insideControls
                                .transition(.move(edge: .bottom).combined(with: .opacity))
                        }
                        bottomBar
                    }
                    .padding(.horizontal, 14)
                    .padding(.bottom, 6)
                    .transition(.opacity)
                }
            }
        .animation(.snappy(duration: 0.28), value: editor.selectedElementID)
        .animation(.snappy(duration: 0.32), value: editor.activeLayer)
        .animation(.easeInOut(duration: 0.22), value: hideHUD)
        .statusBarHidden(showOcclusionPreview || hideHUD)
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
        HStack(spacing: 10) {
            HStack(spacing: 0) {
                Button { showProjects = true } label: {
                    Image(systemName: "square.grid.2x2")
                        .font(.system(size: 16, weight: .semibold))
                        .frame(width: 38, height: 36)
                        .contentShape(Rectangle())
                }
                .accessibilityLabel(Text("My Works"))
                .accessibilityIdentifier("projectsButton")

                GlassHairlineDivider()

                Menu {
                    Picker("Device", selection: $editor.device) {
                        ForEach(DeviceProfile.all) { profile in
                            Text(verbatim: profile.displayName).tag(profile)
                        }
                    }
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: editor.device.isFoldable ? "rectangle.split.2x1" : "iphone")
                            .font(.system(size: 13, weight: .semibold))
                        Text(verbatim: editor.device.displayName)
                            .font(.footnote.weight(.semibold))
                            .lineLimit(1)
                        Image(systemName: "chevron.up.chevron.down")
                            .font(.system(size: 9, weight: .bold))
                            .foregroundStyle(.white.opacity(0.6))
                    }
                    .padding(.horizontal, 11)
                    .frame(height: 36)
                    .contentShape(Rectangle())
                }
                .accessibilityIdentifier("deviceMenu")
            }
            .studioGlassCapsule()

            Spacer(minLength: 6)

            HStack(spacing: 2) {
                Button(action: editor.undo) {
                    Image(systemName: "arrow.uturn.backward")
                        .font(.system(size: 15, weight: .semibold))
                        .frame(width: 34, height: 36)
                        .contentShape(Rectangle())
                        .opacity(editor.canUndo ? 1 : 0.32)
                }
                .disabled(!editor.canUndo)
                .accessibilityLabel(Text("Undo"))
                .accessibilityIdentifier("undoButton")

                Button(action: editor.redo) {
                    Image(systemName: "arrow.uturn.forward")
                        .font(.system(size: 15, weight: .semibold))
                        .frame(width: 34, height: 36)
                        .contentShape(Rectangle())
                        .opacity(editor.canRedo ? 1 : 0.32)
                }
                .disabled(!editor.canRedo)
                .accessibilityLabel(Text("Redo"))
                .accessibilityIdentifier("redoButton")

                GlassHairlineDivider()

                Button {
                    withAnimation(.snappy(duration: 0.25)) { showOcclusionPreview.toggle() }
                } label: {
                    Image(systemName: showOcclusionPreview ? "eye.fill" : "eye")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(showOcclusionPreview ? Color(hex: 0x141416) : .white)
                        .frame(width: 32, height: 28)
                        .background { if showOcclusionPreview { Capsule().fill(.white) } }
                        .padding(.horizontal, 3)
                        .frame(height: 36)
                        .contentShape(Rectangle())
                }
                .accessibilityLabel(Text("Preview Clock & Icons"))
                .accessibilityIdentifier("previewOverlayButton")
            }
            .studioGlassCapsule()

            Button { showExport = true } label: {
                Image(systemName: "square.and.arrow.down")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 38, height: 36)
                    .contentShape(Circle())
            }
            .studioGlassCapsule(highlighted: true)
            .accessibilityLabel(Text("Save Wallpaper"))
            .accessibilityIdentifier("saveButton")
        }
        .foregroundStyle(.white)
    }

    // MARK: - Canvas (100% Edge-to-Edge Full-Screen Folded / Unfolded)

    private var canvasArea: some View {
        DoorFlipContainer(isOpen: editor.activeLayer == .inside) {
            cover
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .accessibilityHidden(editor.activeLayer != .cover)
        } inside: {
            inside
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .accessibilityHidden(editor.activeLayer != .inside)
        }
    }

    private var cover: some View {
        CoverCanvasView(
            editor: editor,
            onEditNote: { noteTarget = NoteEditTarget(id: $0) },
            onBackgroundTap: { withAnimation(.easeInOut(duration: 0.22)) { hideHUD.toggle() } }
        )
        .overlay {
            if showOcclusionPreview {
                LockScreenOcclusionOverlay()
            }
        }
    }

    private var inside: some View {
        InsideCanvasView(
            editor: editor,
            onEditNote: { noteTarget = NoteEditTarget(id: $0) },
            onBackgroundTap: { withAnimation(.easeInOut(duration: 0.22)) { hideHUD.toggle() } }
        )
        .overlay {
            if showOcclusionPreview && editor.insideMode == .homeScene {
                HomeScreenOcclusionOverlay(
                    grid: editor.device.insideScreen.homeGrid,
                    iconMode: editor.project.inside.iconGridMode
                )
            }
        }
    }

    // MARK: - Inside controls

    private var insideControls: some View {
        VStack(spacing: 10) {
            if showAlignment {
                AlignmentPanel(editor: editor)
                    .transition(.asymmetric(
                        insertion: .move(edge: .bottom).combined(with: .opacity).combined(with: .scale(scale: 0.96)),
                        removal: .opacity.combined(with: .scale(scale: 0.97))
                    ))
            }

            HStack(spacing: 10) {
                HStack(spacing: 2) {
                    insideModeButton(title: "Home Scene", icon: "square.grid.3x3", mode: .homeScene)
                    insideModeButton(title: "Prop Shelf", icon: "sparkles", mode: .propShelf)
                }
                .padding(3)
                .studioGlassCapsule()

                Button {
                    withAnimation(.snappy(duration: 0.28)) { showAlignment.toggle() }
                } label: {
                    Image(systemName: "slider.horizontal.3")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(showAlignment ? Color(hex: 0x141416) : .white)
                        .frame(width: 38, height: 38)
                        .background { if showAlignment { Circle().fill(.white) } }
                        .contentShape(Circle())
                }
                .studioGlassCapsule(highlighted: showAlignment)
                .accessibilityLabel(Text("Shelf Alignment"))
                .accessibilityIdentifier("alignmentToggle")
            }
        }
    }

    private func insideModeButton(title: LocalizedStringKey, icon: String, mode: InsideMode) -> some View {
        let isActive = editor.insideMode == mode
        return Button {
            withAnimation(.snappy(duration: 0.26)) {
                editor.insideMode = mode
                if mode == .propShelf { editor.selectedElementID = nil }
            }
        } label: {
            HStack(spacing: 5) {
                Image(systemName: icon).font(.system(size: 12, weight: .semibold))
                Text(title).font(.footnote.weight(.semibold))
            }
            .foregroundStyle(isActive ? Color(hex: 0x141416) : .white.opacity(0.78))
            .frame(maxWidth: .infinity)
            .frame(height: 32)
            .background {
                if isActive {
                    Capsule().fill(.white).matchedGeometryEffect(id: "insideModeIndicator", in: modeNamespace)
                }
            }
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
    }

    // MARK: - Bottom bar

    private var bottomBar: some View {
        HStack(spacing: 12) {
            let isCover = editor.activeLayer == .cover
            Button {
                withAnimation(.spring(duration: 0.68, bounce: 0.16)) { editor.toggleLayer() }
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: isCover ? "door.left.hand.open" : "door.left.hand.closed")
                        .font(.system(size: 16, weight: .semibold))
                        .contentTransition(.symbolEffect(.replace))
                    Text(isCover ? "Open Cabinet" : "Close Door")
                        .font(.subheadline.weight(.semibold))
                }
                .foregroundStyle(.white)
                .padding(.horizontal, 18)
                .frame(height: 46)
                .contentShape(Capsule())
            }
            .buttonStyle(.plain)
            .studioGlassCapsule(highlighted: !isCover)
            .accessibilityIdentifier("doorToggle")

            Spacer(minLength: 8)

            Button { showDrawer = true } label: {
                HStack(spacing: 6) {
                    Image(systemName: "plus").font(.system(size: 15, weight: .bold))
                    Text("Add").font(.subheadline.weight(.bold))
                }
                .foregroundStyle(Color(hex: 0x121215))
                .padding(.horizontal, 22)
                .frame(height: 46)
                .background {
                    Capsule()
                        .fill(LinearGradient(colors: [.white, Color(hex: 0xEAEAEF)], startPoint: .top, endPoint: .bottom))
                        .overlay(Capsule().strokeBorder(.white.opacity(0.85), lineWidth: 0.75))
                        .shadow(color: .black.opacity(0.32), radius: 12, x: 0, y: 6)
                }
                .contentShape(Capsule())
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("addButton")
        }
    }
}

// MARK: - Studio Backdrop & Glass Chrome

private struct StudioBackdrop: View {
    let skin: SkinID
    let isInside: Bool

    var body: some View {
        let palette = skin.palette
        ZStack {
            LinearGradient(
                colors: [Color(hex: 0x0C0C0F), Color(hex: 0x151519), Color(hex: 0x0D0D10)],
                startPoint: .top, endPoint: .bottom
            )
            RadialGradient(
                colors: [palette.doorTop.opacity(isInside ? 0.16 : 0.26), .clear],
                center: UnitPoint(x: 0.25, y: 0.18), startRadius: 20, endRadius: 340
            )
            .blur(radius: 56)
            RadialGradient(
                colors: [palette.lightStrip.opacity(isInside ? 0.22 : 0.14), .clear],
                center: UnitPoint(x: 0.78, y: 0.76), startRadius: 10, endRadius: 320
            )
            .blur(radius: 64)
            RadialGradient(colors: [.clear, .black.opacity(0.45)], center: .center, startRadius: 160, endRadius: 520)
        }
        .animation(.easeInOut(duration: 0.6), value: skin)
        .animation(.easeInOut(duration: 0.45), value: isInside)
    }
}

struct GlassHairlineDivider: View {
    var body: some View {
        Rectangle().fill(.white.opacity(0.14)).frame(width: 0.75, height: 18)
    }
}

extension View {
    func studioGlassCapsule(highlighted: Bool = false) -> some View {
        background {
            Capsule()
                .fill(.ultraThinMaterial)
                .overlay(Capsule().fill(highlighted ? Color.white.opacity(0.14) : Color.black.opacity(0.22)))
                .overlay {
                    Capsule().strokeBorder(
                        LinearGradient(
                            colors: [.white.opacity(highlighted ? 0.34 : 0.22), .white.opacity(0.06)],
                            startPoint: .top, endPoint: .bottom
                        ),
                        lineWidth: 0.75
                    )
                }
                .shadow(color: .black.opacity(0.24), radius: 10, x: 0, y: 4)
        }
    }

    func canvasRimHighlight() -> some View {
        overlay {
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .strokeBorder(
                    LinearGradient(
                        colors: [.white.opacity(0.24), .white.opacity(0.05)],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    ),
                    lineWidth: 0.75
                )
                .allowsHitTesting(false)
        }
    }
}

// MARK: - Alignment Panel

/// Shelf alignment: icon mode, vertical correction and home screen dimming.
private struct AlignmentPanel: View {
    @Bindable var editor: EditorModel

    private var hasCustomOffsets: Bool {
        abs(editor.project.inside.shelfYOffset) > 0.0005 || editor.project.inside.homeDimming > 0.005
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("Shelf Alignment", systemImage: "slider.horizontal.3")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.85))
                Spacer()
                if hasCustomOffsets {
                    Button {
                        editor.beginContinuousChange()
                        withAnimation(.snappy(duration: 0.25)) {
                            editor.setShelfOffset(0)
                            editor.setHomeDimming(0)
                        }
                    } label: {
                        Text("Reset")
                            .font(.caption2.weight(.semibold))
                            .foregroundStyle(.white.opacity(0.85))
                            .padding(.horizontal, 9)
                            .padding(.vertical, 4)
                            .background(Capsule().fill(.white.opacity(0.12)))
                    }
                    .buttonStyle(.plain)
                }
            }

            HStack(spacing: 4) {
                densityButton("Showcase (3)", mode: .showcase)
                densityButton("App Grid (6)", mode: .appGrid)
            }
            .padding(3)
            .background(Capsule().fill(.black.opacity(0.28)))

            HStack(spacing: 4) {
                iconModeButton("Standard Icons", mode: .standard)
                iconModeButton("Large Icons", mode: .large)
            }
            .padding(3)
            .background(Capsule().fill(.black.opacity(0.28)))

            LabeledSlider(
                title: "Shelf Position",
                icon: "arrow.up.and.down",
                valueText: formattedOffset(editor.project.inside.shelfYOffset),
                value: Binding(get: { editor.project.inside.shelfYOffset }, set: { editor.setShelfOffset($0) }),
                range: InsideState.shelfOffsetRange,
                onBegin: editor.beginContinuousChange
            )
            LabeledSlider(
                title: "Dim Home Screen",
                icon: "sun.min.fill",
                valueText: "\(Int((editor.project.inside.homeDimming * 100).rounded()))%",
                value: Binding(get: { editor.project.inside.homeDimming }, set: { editor.setHomeDimming($0) }),
                range: InsideState.dimmingRange,
                onBegin: editor.beginContinuousChange
            )
        }
        .padding(14)
        .background {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(.ultraThinMaterial)
                .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(Color.black.opacity(0.28)))
                .overlay {
                    RoundedRectangle(cornerRadius: 20, style: .continuous).strokeBorder(
                        LinearGradient(colors: [.white.opacity(0.24), .white.opacity(0.06)], startPoint: .top, endPoint: .bottom),
                        lineWidth: 0.75
                    )
                }
                .shadow(color: .black.opacity(0.32), radius: 16, x: 0, y: 8)
        }
        .tint(.white)
    }

    private func densityButton(_ title: LocalizedStringKey, mode: ShelfDensity) -> some View {
        let isSelected = editor.project.inside.shelfDensity == mode
        return Button {
            withAnimation(.snappy(duration: 0.22)) { editor.setShelfDensity(mode) }
        } label: {
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(isSelected ? Color(hex: 0x141416) : .white.opacity(0.75))
                .frame(maxWidth: .infinity)
                .frame(height: 28)
                .background { if isSelected { Capsule().fill(.white) } }
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
    }

    private func iconModeButton(_ title: LocalizedStringKey, mode: IconGridMode) -> some View {
        let isSelected = editor.project.inside.iconGridMode == mode
        return Button {
            withAnimation(.snappy(duration: 0.22)) { editor.setIconGridMode(mode) }
        } label: {
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(isSelected ? Color(hex: 0x141416) : .white.opacity(0.75))
                .frame(maxWidth: .infinity)
                .frame(height: 28)
                .background { if isSelected { Capsule().fill(.white) } }
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
    }

    private func formattedOffset(_ offset: Double) -> String {
        let pct = offset * 100
        return abs(pct) < 0.05 ? "0.0%" : String(format: "%+.1f%%", pct)
    }
}

private struct LabeledSlider: View {
    let title: LocalizedStringKey
    let icon: String
    let valueText: String
    @Binding var value: Double
    let range: ClosedRange<Double>
    let onBegin: () -> Void

    var body: some View {
        VStack(spacing: 4) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.65))
                    .frame(width: 14)
                Text(title).font(.caption.weight(.medium)).foregroundStyle(.white.opacity(0.85))
                Spacer()
                Text(verbatim: valueText)
                    .font(.caption2.weight(.semibold).monospacedDigit())
                    .foregroundStyle(.white.opacity(0.92))
                    .padding(.horizontal, 7)
                    .padding(.vertical, 2)
                    .background(Capsule().fill(.white.opacity(0.12)))
            }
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
                .rotation3DEffect(.degrees(isOpen ? -105 : 0), axis: (x: 0, y: 1, z: 0), anchor: .leading, perspective: 0.45)
                .opacity(isOpen ? 0 : 1)
                .allowsHitTesting(!isOpen)
        }
    }
}

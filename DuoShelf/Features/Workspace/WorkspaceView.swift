import PhotosUI
import SwiftUI
import ThemeCanvasCore

private struct NoteEditTarget: Identifiable {
    let id: UUID
}

/// Main editing screen with the cover door and the inside shelf.
struct WorkspaceView: View {
    @Bindable var editor: EditorModel
    let onOpenProject: (DuoProject) -> Void

    @Environment(DeepLinkRouter.self) private var deepLinkRouter
    @Environment(\.horizontalSizeClass) private var sizeClass
    @Environment(\.displayScale) private var displayScale

    @State private var showDrawer = false
    @State private var drawerInitialTab: DrawerTab = .stickers
    @State private var showProjects = false
    @State private var showAlignment = false
    @State private var showExport = false
    @State private var showStandBy = false
    @State private var showOcclusionPreview = ProcessInfo.processInfo.arguments.contains("-DuoShelfPreviewOverlay")
    @State private var showCalibrationGrid = ProcessInfo.processInfo.arguments.contains("-DuoShelfCalibrationGrid")
    @State private var hideHUD = ProcessInfo.processInfo.arguments.contains("-DuoShelfZenMode")
    @State private var noteTarget: NoteEditTarget?
    @State private var replacingPhotoElementID: UUID?
    @State private var showReplacePhotoPicker = false
    @State private var replacePhotoItem: PhotosPickerItem?
    @State private var editingCDElementID: UUID?
    @State private var cdLabelDraft = ""
    @State private var showCDLabelAlert = false
    @State private var liveSweepStartDate: Date?
    @State private var liveSweepResetTask: Task<Void, Never>?
    @State private var wasUnfoldedDuo: Bool?
    @State private var longPressHapticCount = 0

    private var selectedElement: CanvasElement? {
        guard let id = editor.selectedElementID else { return nil }
        return editor.element(withID: id)
    }

    var body: some View {
        GeometryReader { proxy in
            let layout = resolveLayout(windowSize: proxy.size)

            ZStack {
                Color(hex: 0x0B0B0E).ignoresSafeArea()
                fittedCanvas(windowSize: proxy.size, layout: layout)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .overlay(alignment: .top) {
                if !hideHUD {
                    WorkspaceTopOverlay(
                        editor: editor,
                        isSplitDeskStand: layout.isSplitViewDeskStand,
                        needsAspectFit: layout.needsAspectFit,
                        showOcclusionPreview: $showOcclusionPreview,
                        showCalibrationGrid: $showCalibrationGrid,
                        onOpenProjects: { showProjects = true },
                        onOpenStandBy: { showStandBy = true },
                        onOpenPresets: {
                            drawerInitialTab = .presets
                            showDrawer = true
                        },
                        onOpenExport: { showExport = true }
                    )
                    .transition(.opacity)
                }
            }
            .overlay(alignment: .bottom) {
                if !hideHUD {
                    WorkspaceBottomChrome(
                        editor: editor,
                        selectedElement: selectedElement,
                        isSplitDeskStand: layout.isSplitViewDeskStand,
                        isSweeping: liveSweepStartDate != nil,
                        showAlignment: $showAlignment,
                        showCalibrationGrid: $showCalibrationGrid,
                        onEditNote: { noteTarget = NoteEditTarget(id: $0) },
                        onReplacePhoto: startPhotoReplace,
                        onEditCDLabel: startCDLabelEdit,
                        onPreviewLiveSweep: triggerLiveSweepPreview,
                        onOpenDrawer: {
                            drawerInitialTab = .stickers
                            showDrawer = true
                        }
                    )
                    .padding(.horizontal, 14)
                    .padding(.bottom, 6)
                    .transition(.opacity)
                }
            }
            .onAppear {
                handlePostureChange(windowSize: proxy.size)
                processPendingDeepLink()
            }
            .onChange(of: proxy.size) { _, newSize in
                handlePostureChange(windowSize: newSize)
            }
            .onChange(of: sizeClass) { _, _ in
                handlePostureChange(windowSize: proxy.size)
            }
        }
        .animation(.snappy(duration: 0.28), value: editor.selectedElementID)
        .animation(.spring(duration: 0.62, bounce: 0.16), value: editor.activeLayer)
        .animation(.easeInOut(duration: 0.22), value: hideHUD)
        .animation(.snappy(duration: 0.24), value: editor.toast)
        .statusBarHidden(showOcclusionPreview || hideHUD)
        .preferredColorScheme(.dark)
        .sheet(isPresented: $showDrawer) {
            PropDrawerView(editor: editor, initialTab: drawerInitialTab)
                .presentationDetents([.fraction(0.46), .large])
                .presentationDragIndicator(.visible)
        }
        .sheet(isPresented: $showProjects) {
            ProjectsSheet(
                currentID: editor.project.id,
                onOpen: { project in
                    showProjects = false
                    onOpenProject(project)
                },
                onRenameCurrent: { newName in
                    editor.rename(to: newName)
                }
            )
        }
        .sheet(item: $noteTarget) { target in
            NoteEditorView(editor: editor, elementID: target.id)
                .presentationDetents([.large])
        }
        .sheet(
            isPresented: $showExport,
            onDismiss: { editor.syncWidgetAfterExport() },
            content: {
                ExportFlowView(editor: editor)
                    .presentationDetents([.large])
            }
        )
        .fullScreenCover(isPresented: $showStandBy) {
            StandByDeskView(
                editor: editor,
                onEditNote: { noteID in
                    showStandBy = false
                    noteTarget = NoteEditTarget(id: noteID)
                },
                onClose: { showStandBy = false }
            )
        }
        .photosPicker(isPresented: $showReplacePhotoPicker, selection: $replacePhotoItem, matching: .images)
        .onChange(of: replacePhotoItem) { _, item in
            guard let item, let targetID = replacingPhotoElementID else { return }
            Task {
                if let data = try? await item.loadTransferable(type: Data.self) {
                    await editor.replacePhoto(of: targetID, data: data)
                }
                replacePhotoItem = nil
                replacingPhotoElementID = nil
            }
        }
        .alert("Edit CD Label", isPresented: $showCDLabelAlert) {
            TextField("Mix title", text: $cdLabelDraft)
            Button("Cancel", role: .cancel) {
                editingCDElementID = nil
            }
            Button("Save") {
                commitCDLabelEdit()
            }
        } message: {
            Text("Printed on the acrylic jewel case.")
        }
        .onChange(of: deepLinkRouter.pendingRequest) { _, _ in
            processPendingDeepLink()
        }
        .onChange(of: editor.activeLayer) { _, newLayer in
            if newLayer != .cover {
                stopLiveSweepPreview()
            }
        }
        .sensoryFeedback(.selection, trigger: editor.selectedElementID)
        .sensoryFeedback(.impact(flexibility: .soft, intensity: 0.6), trigger: editor.changeCount)
        .sensoryFeedback(.impact(weight: .medium), trigger: editor.activeLayer)
        .sensoryFeedback(.impact(flexibility: .rigid, intensity: 0.55), trigger: editor.flyBackTrigger)
        .sensoryFeedback(.impact(weight: .light), trigger: longPressHapticCount)
    }

    // MARK: - Adaptive Layout & Posture

    private struct WorkspaceLayoutState {
        let isSplitViewDeskStand: Bool
        let needsAspectFit: Bool
        let targetAspect: CGFloat
    }

    private func resolveLayout(windowSize: CGSize) -> WorkspaceLayoutState {
        let screen = editor.device.screen(for: editor.activeLayer)
        let targetAspect = CGFloat(screen.aspectRatio)
        let windowAspect = windowSize.width / max(windowSize.height, 1)
        let aspectDelta = abs(targetAspect - windowAspect) / max(targetAspect, windowAspect)

        let physicalBounds = DeviceProfileDetector.currentScreenBounds()
        let isNarrowSideBySide: Bool = if let physicalBounds, physicalBounds.width > 0 {
            windowSize.width < physicalBounds.width * 0.78
                || (sizeClass == .compact && physicalBounds.width > physicalBounds.height && windowSize.width < physicalBounds.width * 0.85)
        } else {
            false
        }

        return WorkspaceLayoutState(
            isSplitViewDeskStand: isNarrowSideBySide,
            needsAspectFit: aspectDelta > 0.14 || isNarrowSideBySide,
            targetAspect: targetAspect
        )
    }

    private func handlePostureChange(windowSize: CGSize) {
        guard windowSize.width > 0, windowSize.height > 0 else { return }
        let windowPixels = CGSize(width: windowSize.width * displayScale, height: windowSize.height * displayScale)
        let screenPixels = DeviceProfileDetector.currentScreenPixelSize() ?? windowPixels
        let detected = DeviceProfile.detect(screenSizeInPixels: screenPixels)

        if !editor.hasManualDeviceOverride, detected != editor.device {
            editor.device = detected
        }

        let isUnfoldedNow = detectUnfoldedDuoPosture(windowSize: windowSize, windowPixels: windowPixels)
        defer { wasUnfoldedDuo = isUnfoldedNow }

        guard detected.isFoldable || editor.device.isFoldable else { return }
        guard let previous = wasUnfoldedDuo, previous != isUnfoldedNow else { return }

        withAnimation(.spring(duration: 0.62, bounce: 0.16)) {
            editor.activeLayer = isUnfoldedNow ? .inside : .cover
            editor.selectedElementID = nil
        }
    }

    private func detectUnfoldedDuoPosture(windowSize: CGSize, windowPixels: CGSize) -> Bool {
        if #available(iOS 27.0, *) {
            if sizeClass == .regular && windowSize.width > windowSize.height {
                return DeviceProfile.isUnfoldedDuo(screenSizeInPixels: windowPixels)
            }
        }
        return DeviceProfile.isUnfoldedDuo(screenSizeInPixels: windowPixels)
    }

    // MARK: - Canvas (Full-Bleed or Aspect-Fitted Device Stage)

    @ViewBuilder
    private func fittedCanvas(windowSize: CGSize, layout: WorkspaceLayoutState) -> some View {
        if layout.needsAspectFit {
            canvasArea
                .aspectRatio(layout.targetAspect, contentMode: .fit)
                .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
                .canvasRimHighlight()
                .shadow(color: .black.opacity(0.55), radius: 22, y: 12)
                .padding(.top, hideHUD ? 14 : 78)
                .padding(.bottom, hideHUD ? 14 : (editor.activeLayer == .inside ? 124 : 84))
                .padding(.horizontal, 12)
                .frame(width: windowSize.width, height: windowSize.height)
        } else {
            canvasArea
                .ignoresSafeArea()
        }
    }

    private var canvasArea: some View {
        GeometryReader { canvasProxy in
            DoorFlipContainer(isOpen: editor.activeLayer == .inside) {
                cover
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .accessibilityHidden(editor.activeLayer != .cover)
            } inside: {
                inside
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .accessibilityHidden(editor.activeLayer != .inside)
            }
            .overlay {
                if let flyIn = editor.activeFlyIn {
                    FlyInStickerOverlay(effect: flyIn, canvasSize: canvasProxy.size)
                        .id(flyIn.id)
                }
            }
        }
    }

    private var cover: some View {
        TimelineView(.animation(paused: liveSweepStartDate == nil)) { context in
            let sweep = currentLiveSweepProgress(at: context.date)
            CoverCanvasView(
                editor: editor,
                sweep: sweep,
                onEditNote: { noteTarget = NoteEditTarget(id: $0) },
                onReplacePhoto: startPhotoReplace,
                onEditCDLabel: startCDLabelEdit,
                onBackgroundTap: { withAnimation(.easeInOut(duration: 0.22)) { hideHUD.toggle() } },
                onBackgroundLongPress: openSkinsDrawer
            )
        }
        .overlay {
            if showOcclusionPreview {
                LockScreenOcclusionOverlay()
            }
        }
        .overlay {
            if showCalibrationGrid {
                CalibrationGridOverlayView(
                    device: editor.device,
                    layer: .cover,
                    iconMode: editor.project.inside.iconGridMode,
                    shelfYOffset: editor.project.inside.shelfYOffset
                )
            }
        }
    }

    private var inside: some View {
        InsideCanvasView(
            editor: editor,
            onEditNote: { noteTarget = NoteEditTarget(id: $0) },
            onReplacePhoto: startPhotoReplace,
            onEditCDLabel: startCDLabelEdit,
            onBackgroundTap: { withAnimation(.easeInOut(duration: 0.22)) { hideHUD.toggle() } },
            onBackgroundLongPress: openSkinsDrawer
        )
        .overlay {
            if showOcclusionPreview && editor.insideMode == .homeScene {
                HomeScreenOcclusionOverlay(
                    grid: editor.device.insideScreen.homeGrid,
                    iconMode: editor.project.inside.iconGridMode
                )
            }
        }
        .overlay {
            if showCalibrationGrid {
                CalibrationGridOverlayView(
                    device: editor.device,
                    layer: .inside,
                    iconMode: editor.project.inside.iconGridMode,
                    shelfYOffset: editor.project.inside.shelfYOffset
                )
            }
        }
    }

    // MARK: - Actions & Deep Links

    private func openSkinsDrawer() {
        longPressHapticCount += 1
        drawerInitialTab = .skins
        showDrawer = true
    }

    private func startPhotoReplace(_ id: UUID) {
        replacingPhotoElementID = id
        showReplacePhotoPicker = true
    }

    private func startCDLabelEdit(_ id: UUID) {
        guard let element = editor.element(withID: id), case let .cdDisc(disc) = element.content else { return }
        editingCDElementID = id
        cdLabelDraft = disc.label
        showCDLabelAlert = true
    }

    private func commitCDLabelEdit() {
        defer { editingCDElementID = nil }
        guard let id = editingCDElementID,
              let element = editor.element(withID: id),
              case var .cdDisc(disc) = element.content
        else { return }
        disc.label = cdLabelDraft.trimmingCharacters(in: .whitespacesAndNewlines)
        editor.updateContent(of: id, to: .cdDisc(disc))
    }

    private func triggerLiveSweepPreview() {
        let start = Date()
        liveSweepStartDate = start
        liveSweepResetTask?.cancel()
        let durationMs = Int((LivePhotoMetadataSpec.durationSeconds * 1000).rounded())
        liveSweepResetTask = Task {
            try? await Task.sleep(for: .milliseconds(durationMs))
            guard !Task.isCancelled else { return }
            if liveSweepStartDate == start {
                liveSweepStartDate = nil
            }
        }
    }

    private func stopLiveSweepPreview() {
        liveSweepResetTask?.cancel()
        liveSweepResetTask = nil
        liveSweepStartDate = nil
    }

    private func currentLiveSweepProgress(at date: Date) -> Double {
        guard let start = liveSweepStartDate else { return 0 }
        let elapsed = max(0, date.timeIntervalSince(start))
        let progress = elapsed / LivePhotoMetadataSpec.durationSeconds
        return (progress > 0 && progress < 1) ? progress : 0
    }

    private func processPendingDeepLink() {
        guard let request = deepLinkRouter.pendingRequest else { return }
        deepLinkRouter.consume(request)

        switch request.link {
        case .newNote:
            showStandBy = false
            showDrawer = false
            showProjects = false
            showExport = false
            editor.activeLayer = .cover
            let newID = editor.add(.note(NoteContent(paper: .stickyNote, fastener: .tape, text: "")), to: .cover)
            noteTarget = NoteEditTarget(id: newID)
        case .openInside:
            showStandBy = false
            showDrawer = false
            showProjects = false
            withAnimation(.spring(duration: 0.62, bounce: 0.16)) {
                editor.activeLayer = .inside
                editor.insideMode = .homeScene
                editor.selectedElementID = nil
            }
        case .standBy:
            showDrawer = false
            showProjects = false
            showExport = false
            showStandBy = true
        }
    }
}

import SwiftUI
import ThemeCanvasCore

/// Top navigation chrome for `WorkspaceView`: projects, device picker, undo/redo,
/// preview overlays, workspace tools menu (Calibration Grid / StandBy / Presets), and export.
struct WorkspaceTopBar: View {
    @Bindable var editor: EditorModel
    let isSplitDeskStand: Bool
    @Binding var showOcclusionPreview: Bool
    @Binding var showCalibrationGrid: Bool
    let onOpenProjects: () -> Void
    let onOpenStandBy: () -> Void
    let onOpenPresets: () -> Void
    let onOpenExport: () -> Void

    var body: some View {
        HStack(spacing: isSplitDeskStand ? 6 : 10) {
            leftCluster
            Spacer(minLength: 4)
            rightCluster
            saveButton
        }
        .foregroundStyle(.white)
    }

    private var leftCluster: some View {
        HStack(spacing: 0) {
            Button(action: onOpenProjects) {
                Image(systemName: "square.grid.2x2")
                    .font(.system(size: 16, weight: .semibold))
                    .frame(width: 38, height: 36)
                    .contentShape(Rectangle())
            }
            .accessibilityLabel(Text("My Works"))
            .accessibilityIdentifier("projectsButton")

            GlassHairlineDivider()

            Menu {
                Picker("Device", selection: Binding(
                    get: { editor.device },
                    set: { editor.selectDevice($0) }
                )) {
                    ForEach(DeviceProfile.all) { profile in
                        Text(verbatim: profile.displayName).tag(profile)
                    }
                }
            } label: {
                HStack(spacing: 5) {
                    Image(systemName: editor.device.isFoldable ? "rectangle.split.2x1" : "iphone")
                        .font(.system(size: 13, weight: .semibold))
                    if !isSplitDeskStand {
                        Text(verbatim: editor.device.displayName)
                            .font(.footnote.weight(.semibold))
                            .lineLimit(1)
                    }
                    Image(systemName: "chevron.up.chevron.down")
                        .font(.system(size: 9, weight: .bold))
                        .foregroundStyle(.white.opacity(0.6))
                }
                .padding(.horizontal, isSplitDeskStand ? 9 : 11)
                .frame(height: 36)
                .contentShape(Rectangle())
            }
            .accessibilityIdentifier("deviceMenu")
        }
        .studioGlassCapsule()
    }

    private var rightCluster: some View {
        HStack(spacing: 2) {
            Button(action: editor.undo) {
                Image(systemName: "arrow.uturn.backward")
                    .font(.system(size: 15, weight: .semibold))
                    .frame(width: 32, height: 36)
                    .contentShape(Rectangle())
                    .opacity(editor.canUndo ? 1 : 0.32)
            }
            .disabled(!editor.canUndo)
            .accessibilityLabel(Text("Undo"))
            .accessibilityIdentifier("undoButton")

            Button(action: editor.redo) {
                Image(systemName: "arrow.uturn.forward")
                    .font(.system(size: 15, weight: .semibold))
                    .frame(width: 32, height: 36)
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
                    .frame(width: 30, height: 28)
                    .background { if showOcclusionPreview { Capsule().fill(.white) } }
                    .padding(.horizontal, 2)
                    .frame(height: 36)
                    .contentShape(Rectangle())
            }
            .accessibilityLabel(Text("Preview Clock & Icons"))
            .accessibilityIdentifier("previewOverlayButton")

            toolsMenu
        }
        .studioGlassCapsule()
    }

    private var toolsMenu: some View {
        Menu {
            Button {
                withAnimation(.snappy(duration: 0.22)) { showCalibrationGrid.toggle() }
            } label: {
                Label(
                    showCalibrationGrid ? "Hide Calibration Grid" : "Calibration Grid (10%)",
                    systemImage: showCalibrationGrid ? "checkmark.square.fill" : "grid"
                )
            }

            Button(action: onOpenStandBy) {
                Label("StandBy Desk Frame", systemImage: "clock.badge.checkmark")
            }

            Button(action: onOpenPresets) {
                Label("ThemePacks & Presets", systemImage: "sparkles.rectangle.stack")
            }
        } label: {
            Image(systemName: showCalibrationGrid ? "grid" : "ellipsis.circle")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(showCalibrationGrid ? Color(hex: 0x5CE6FF) : .white)
                .frame(width: 32, height: 36)
                .contentShape(Rectangle())
        }
        .accessibilityLabel(Text("More Workspace Tools"))
        .accessibilityIdentifier("workspaceToolsMenu")
    }

    private var saveButton: some View {
        Button(action: onOpenExport) {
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
}

/// Bottom navigation chrome for `WorkspaceView`: door toggle, Cover Live Sweep
/// preview trigger, and Add drawer CTA.
struct WorkspaceBottomBar: View {
    let isCover: Bool
    let isSweeping: Bool
    let isSplitDeskStand: Bool
    let onToggleLayer: () -> Void
    let onPreviewLiveSweep: () -> Void
    let onOpenDrawer: () -> Void

    var body: some View {
        HStack(spacing: isSplitDeskStand ? 8 : 10) {
            Button(action: onToggleLayer) {
                HStack(spacing: 7) {
                    Image(systemName: isCover ? "door.left.hand.open" : "door.left.hand.closed")
                        .font(.system(size: 16, weight: .semibold))
                        .contentTransition(.symbolEffect(.replace))
                    Text(isCover ? "Open Cabinet" : "Close Door")
                        .font(.subheadline.weight(.semibold))
                        .lineLimit(1)
                }
                .foregroundStyle(.white)
                .padding(.horizontal, isSplitDeskStand ? 14 : 18)
                .frame(height: 46)
                .contentShape(Capsule())
            }
            .buttonStyle(.plain)
            .studioGlassCapsule(highlighted: !isCover)
            .accessibilityIdentifier("doorToggle")

            Spacer(minLength: 4)

            if isCover {
                Button(action: onPreviewLiveSweep) {
                    HStack(spacing: 5) {
                        Image(systemName: "livephoto")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(isSweeping ? Color(hex: 0xF3D27A) : .white)
                        if !isSplitDeskStand {
                            Text("Live")
                                .font(.footnote.weight(.semibold))
                                .foregroundStyle(.white)
                        }
                    }
                    .padding(.horizontal, isSplitDeskStand ? 12 : 14)
                    .frame(height: 46)
                    .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .studioGlassCapsule(highlighted: isSweeping)
                .accessibilityLabel(Text("Preview Live Light Sweep"))
                .accessibilityIdentifier("liveSweepPreviewButton")
            }

            Button(action: onOpenDrawer) {
                HStack(spacing: 6) {
                    Image(systemName: "plus").font(.system(size: 15, weight: .bold))
                    Text("Add").font(.subheadline.weight(.bold))
                }
                .foregroundStyle(Color(hex: 0x121215))
                .padding(.horizontal, isSplitDeskStand ? 16 : 22)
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

/// Inside-layer mode selector (`Home Scene` vs `Prop Shelf`) + alignment panel toggle.
struct WorkspaceInsideControls: View {
    @Bindable var editor: EditorModel
    @Binding var showAlignment: Bool
    @Binding var showCalibrationGrid: Bool
    @Namespace private var modeNamespace

    var body: some View {
        VStack(spacing: 10) {
            if showAlignment {
                AlignmentPanel(editor: editor, showCalibrationGrid: $showCalibrationGrid)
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
}

/// Top overlay stack for `WorkspaceView`: toolbar, Split View / aspect-fit spec pill, and transient toast.
struct WorkspaceTopOverlay: View {
    @Bindable var editor: EditorModel
    let isSplitDeskStand: Bool
    let needsAspectFit: Bool
    @Binding var showOcclusionPreview: Bool
    @Binding var showCalibrationGrid: Bool
    let onOpenProjects: () -> Void
    let onOpenStandBy: () -> Void
    let onOpenPresets: () -> Void
    let onOpenExport: () -> Void

    var body: some View {
        VStack(spacing: 8) {
            WorkspaceTopBar(
                editor: editor,
                isSplitDeskStand: isSplitDeskStand,
                showOcclusionPreview: $showOcclusionPreview,
                showCalibrationGrid: $showCalibrationGrid,
                onOpenProjects: onOpenProjects,
                onOpenStandBy: onOpenStandBy,
                onOpenPresets: onOpenPresets,
                onOpenExport: onOpenExport
            )
            .padding(.horizontal, 14)
            .padding(.top, 4)

            if isSplitDeskStand {
                splitDeskStandBanner
            } else if needsAspectFit {
                aspectFitSpecPill
            }

            if let toast = editor.toast {
                WorkspaceToastBanner(toast: toast)
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
    }

    private var splitDeskStandBanner: some View {
        HStack(spacing: 8) {
            Label("Desk Stand", systemImage: "rectangle.split.2x1.fill")
                .font(.caption2.weight(.semibold))
                .foregroundStyle(.white.opacity(0.88))
            Button(action: onOpenStandBy) {
                Text("StandBy")
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(Color(hex: 0x141416))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(Capsule().fill(Color(hex: 0xF3D27A)))
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 5)
        .studioGlassCapsule()
    }

    private var aspectFitSpecPill: some View {
        let screen = editor.device.screen(for: editor.activeLayer)
        return Text(verbatim: "\(editor.device.displayName) · \(screen.pixelWidth)×\(screen.pixelHeight)")
            .font(.system(size: 10, weight: .semibold, design: .monospaced))
            .foregroundStyle(.white.opacity(0.72))
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(Capsule().fill(.black.opacity(0.45)))
            .overlay(Capsule().strokeBorder(.white.opacity(0.14), lineWidth: 0.6))
    }
}

/// Bottom chrome stack: contextual `SelectionToolbar`, Inside controls, and `WorkspaceBottomBar`.
struct WorkspaceBottomChrome: View {
    @Bindable var editor: EditorModel
    let selectedElement: CanvasElement?
    let isSplitDeskStand: Bool
    let isSweeping: Bool
    @Binding var showAlignment: Bool
    @Binding var showCalibrationGrid: Bool
    let onEditNote: (UUID) -> Void
    let onReplacePhoto: (UUID) -> Void
    let onEditCDLabel: (UUID) -> Void
    let onPreviewLiveSweep: () -> Void
    let onOpenDrawer: () -> Void

    var body: some View {
        VStack(spacing: 10) {
            if let element = selectedElement, !(editor.activeLayer == .inside && editor.insideMode == .propShelf) {
                SelectionToolbar(
                    element: element,
                    onEditNote: { onEditNote(element.id) },
                    onSelectFrame: { style in
                        guard case var .photo(photo) = element.content else { return }
                        photo.frame = style
                        editor.updateContent(of: element.id, to: .photo(photo))
                    },
                    onReplacePhoto: { onReplacePhoto(element.id) },
                    onSelectCalendarStyle: { style in
                        editor.updateContent(of: element.id, to: .calendar(CalendarContent(style: style)))
                    },
                    onSelectCDStyle: { style in
                        guard case var .cdDisc(disc) = element.content else { return }
                        disc.style = style
                        editor.updateContent(of: element.id, to: .cdDisc(disc))
                    },
                    onEditCDLabel: { onEditCDLabel(element.id) },
                    onBringToFront: { editor.bringToFront(element.id) },
                    onSendToBack: { editor.sendToBack(element.id) },
                    onDelete: { withAnimation(.snappy(duration: 0.28)) { editor.deleteWithFeedback(element.id) } },
                    onDismiss: { withAnimation(.snappy(duration: 0.22)) { editor.selectedElementID = nil } }
                )
                .transition(.asymmetric(
                    insertion: .move(edge: .bottom).combined(with: .opacity).combined(with: .scale(scale: 0.94)),
                    removal: .opacity.combined(with: .scale(scale: 0.96))
                ))
            }

            if editor.activeLayer == .inside {
                WorkspaceInsideControls(
                    editor: editor,
                    showAlignment: $showAlignment,
                    showCalibrationGrid: $showCalibrationGrid
                )
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }

            WorkspaceBottomBar(
                isCover: editor.activeLayer == .cover,
                isSweeping: isSweeping,
                isSplitDeskStand: isSplitDeskStand,
                onToggleLayer: {
                    withAnimation(.spring(duration: 0.68, bounce: 0.16)) { editor.toggleLayer() }
                },
                onPreviewLiveSweep: onPreviewLiveSweep,
                onOpenDrawer: onOpenDrawer
            )
        }
    }
}

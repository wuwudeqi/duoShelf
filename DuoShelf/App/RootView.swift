import SwiftUI
import ThemeCanvasCore

struct RootView: View {
    @Environment(ProjectLibrary.self) private var library
    @Environment(DeepLinkRouter.self) private var deepLinkRouter
    @Environment(\.scenePhase) private var scenePhase
    @State private var editor: EditorModel?

    var body: some View {
        Group {
            if let editor {
                WorkspaceView(editor: editor, onOpenProject: open)
                    .id(editor.project.id)
            } else {
                ProgressView()
            }
        }
        .task {
            await library.load()
            if editor == nil, let first = library.projects.first {
                open(first)
            }
            deepLinkRouter.consumeSharedRelayIfPresent()
        }
        .onChange(of: scenePhase) { _, newPhase in
            switch newPhase {
            case .inactive, .background:
                editor?.flushSave()
            case .active:
                deepLinkRouter.consumeSharedRelayIfPresent()
                Task { await editor?.syncFromDiskIfNewer() }
            @unknown default:
                break
            }
        }
        .onOpenURL { url in
            deepLinkRouter.handle(url: url)
        }
    }

    private func open(_ project: DuoProject) {
        editor?.flushSave()
        let preservedDevice = editor?.hasManualDeviceOverride == true ? editor?.device : nil
        let model = EditorModel(project: project, library: library, initialDevice: preservedDevice)
        if preservedDevice != nil {
            model.hasManualDeviceOverride = true
        }
        #if DEBUG
        // Launch with `-DuoShelfStartInside` to open straight into the cabinet (UI checks).
        if ProcessInfo.processInfo.arguments.contains("-DuoShelfStartInside") {
            model.activeLayer = .inside
        }
        if ProcessInfo.processInfo.arguments.contains("-DuoShelfPropShelf") {
            model.activeLayer = .inside
            model.insideMode = .propShelf
        }
        // `-DuoShelfSkin gold24k` previews a skin (UI checks).
        let arguments = ProcessInfo.processInfo.arguments
        if let index = arguments.firstIndex(of: "-DuoShelfSkin"), index + 1 < arguments.count,
           let skin = SkinID(rawValue: arguments[index + 1]) {
            model.setSkin(skin)
        }
        if let index = arguments.firstIndex(of: "-DuoShelfDevice"), index + 1 < arguments.count,
           let device = DeviceProfile.all.first(where: { $0.id == arguments[index + 1] }) {
            model.device = device
            model.hasManualDeviceOverride = true
        }
        #endif
        editor = model
        model.syncWidgetAfterExport()
    }
}

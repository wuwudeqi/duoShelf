import SwiftUI
import ThemeCanvasCore

struct RootView: View {
    @Environment(ProjectLibrary.self) private var library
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
        }
    }

    private func open(_ project: DuoProject) {
        editor?.flushSave()
        let model = EditorModel(project: project, library: library)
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
        }
        #endif
        editor = model
    }
}

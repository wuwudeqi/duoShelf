import SwiftUI
import ThemeCanvasCore

@main
struct DuoShelfApp: App {
    @State private var library = ProjectLibrary(store: AppEnvironment.makeProjectStore())

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(library)
        }
    }
}

enum AppEnvironment {
    /// App Group identifier injected through Info.plist from `project.yml`.
    static var appGroupID: String? {
        Bundle.main.object(forInfoDictionaryKey: "DuoShelfAppGroupID") as? String
    }

    static func makeProjectStore() -> any ProjectStore {
        FileProjectStore(rootURL: StorageLocation.projectsDirectory(appGroupID: appGroupID))
    }
}

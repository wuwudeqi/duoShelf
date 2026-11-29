import SwiftUI
import ThemeCanvasCore

@main
struct DuoShelfApp: App {
    @State private var library = ProjectLibrary(store: AppEnvironment.makeProjectStore())
    @State private var entitlements = StoreKitEntitlementManager()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(library)
                .environment(entitlements)
                .task {
                    await entitlements.start()
                }
        }
    }
}

enum AppEnvironment {
    /// App Group identifier injected through Info.plist from `project.yml`.
    static var appGroupID: String? {
        Bundle.main.object(forInfoDictionaryKey: "DuoShelfAppGroupID") as? String
    }

    static func makeProjectStore() -> any ProjectStore {
        #if DEBUG
        // UI tests and demos start from a fresh, throwaway library.
        if ProcessInfo.processInfo.arguments.contains("-DuoShelfUseTemporaryStore") {
            let root = FileManager.default.temporaryDirectory.appending(path: "DuoShelfDemo-\(UUID().uuidString)")
            return FileProjectStore(rootURL: root)
        }
        #endif
        return FileProjectStore(rootURL: StorageLocation.projectsDirectory(appGroupID: appGroupID))
    }
}

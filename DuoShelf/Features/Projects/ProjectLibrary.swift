import Foundation
import Observation
import os
import ThemeCanvasCore

/// All saved works, backed by a `ProjectStore`.
@MainActor
@Observable
final class ProjectLibrary {
    let store: any ProjectStore
    private(set) var projects: [DuoProject] = []
    private(set) var isLoaded = false

    private let logger = Logger(subsystem: "app.duoshelf", category: "ProjectLibrary")

    init(store: any ProjectStore) {
        self.store = store
    }

    func load() async {
        guard !isLoaded else { return }
        do {
            projects = try await store.listProjects()
        } catch {
            logger.error("Failed to list projects: \(error.localizedDescription)")
        }
        if projects.isEmpty {
            let starter = ProjectPresets.starter()
            projects = [starter]
            await persist(starter)
        }
        isLoaded = true
    }

    func save(_ project: DuoProject) async {
        if let index = projects.firstIndex(where: { $0.id == project.id }) {
            projects[index] = project
        } else {
            projects.insert(project, at: 0)
        }
        projects.sort { $0.updatedAt > $1.updatedAt }
        await persist(project)
    }

    func createProject(skin: SkinID = .creamWhite) async -> DuoProject {
        let project = ProjectPresets.starter(name: "Shelf \(projects.count + 1)", skin: skin)
        await save(project)
        return project
    }

    func delete(_ project: DuoProject) async {
        projects.removeAll { $0.id == project.id }
        do {
            try await store.delete(projectID: project.id)
        } catch {
            logger.error("Failed to delete project: \(error.localizedDescription)")
        }
    }

    private func persist(_ project: DuoProject) async {
        do {
            try await store.save(project)
        } catch {
            logger.error("Failed to save project: \(error.localizedDescription)")
        }
    }
}

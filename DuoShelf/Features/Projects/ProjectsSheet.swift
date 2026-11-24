import SwiftUI
import ThemeCanvasCore

/// Local archive of saved works.
struct ProjectsSheet: View {
    let currentID: UUID
    let onOpen: (DuoProject) -> Void

    @Environment(ProjectLibrary.self) private var library
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                ForEach(library.projects) { project in
                    Button {
                        onOpen(project)
                    } label: {
                        HStack(spacing: 12) {
                            RoundedRectangle(cornerRadius: 6)
                                .fill(LinearGradient(
                                    colors: [project.skin.palette.doorTop, project.skin.palette.doorBottom],
                                    startPoint: .top, endPoint: .bottom
                                ))
                                .frame(width: 36, height: 54)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(verbatim: project.name).font(.headline)
                                Text(project.updatedAt, format: .relative(presentation: .named))
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            if project.id == currentID {
                                Image(systemName: "checkmark").foregroundStyle(.tint)
                            }
                        }
                    }
                    .buttonStyle(.plain)
                    .swipeActions {
                        if project.id != currentID {
                            Button("Delete", role: .destructive) {
                                Task { await library.delete(project) }
                            }
                        }
                    }
                }
            }
            .navigationTitle("My Works")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        Task { onOpen(await library.createProject()) }
                    } label: {
                        Image(systemName: "plus")
                    }
                    .accessibilityLabel(Text("New Work"))
                }
            }
        }
    }
}

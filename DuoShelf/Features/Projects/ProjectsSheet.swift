import SwiftUI
import ThemeCanvasCore

/// Local archive of saved works displayed as a 2-column gallery.
struct ProjectsSheet: View {
    let currentID: UUID
    let onOpen: (DuoProject) -> Void

    @Environment(ProjectLibrary.self) private var library
    @Environment(\.dismiss) private var dismiss

    private let columns = [
        GridItem(.flexible(), spacing: 14),
        GridItem(.flexible(), spacing: 14),
    ]

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                LazyVGrid(columns: columns, spacing: 16) {
                    ForEach(library.projects) { project in
                        ProjectGalleryCard(
                            project: project,
                            isCurrent: project.id == currentID,
                            onOpen: { onOpen(project) },
                            onDelete: project.id == currentID ? nil : {
                                Task { await library.delete(project) }
                            }
                        )
                    }

                    newWorkCard
                }
                .padding(16)
            }
            .background(Color(hex: 0x141417).ignoresSafeArea())
            .navigationTitle("My Works")
            .navigationBarTitleDisplayMode(.inline)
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
        .preferredColorScheme(.dark)
    }

    private var newWorkCard: some View {
        Button {
            Task { onOpen(await library.createProject()) }
        } label: {
            VStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(.white.opacity(0.1))
                        .frame(width: 48, height: 48)
                    Image(systemName: "plus")
                        .font(.title2.weight(.semibold))
                        .foregroundStyle(.white)
                }

                VStack(spacing: 3) {
                    Text("New Work")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.white)
                    Text("Start a fresh shelf")
                        .font(.caption2)
                        .foregroundStyle(.white.opacity(0.55))
                }
            }
            .frame(maxWidth: .infinity)
            .frame(minHeight: 264)
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(.white.opacity(0.04))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .strokeBorder(.white.opacity(0.16), style: StrokeStyle(lineWidth: 1, dash: [6, 5]))
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Project Gallery Card

private struct ProjectGalleryCard: View {
    let project: DuoProject
    let isCurrent: Bool
    let onOpen: () -> Void
    let onDelete: (() -> Void)?

    private var totalItems: Int {
        project.cover.count + project.inside.decorItems.count
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ZStack(alignment: .top) {
                Color.clear
                    .frame(height: 196)
                    .overlay { coverPreview }
                    .clipped()
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .strokeBorder(.white.opacity(0.15), lineWidth: 0.75)
                    )

                HStack(alignment: .top) {
                    Text(project.skin.displayName)
                        .font(.system(size: 10, weight: .semibold, design: .rounded))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Capsule().fill(.black.opacity(0.52)))

                    Spacer(minLength: 4)

                    if isCurrent {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.subheadline)
                            .foregroundStyle(Color(hex: 0xF3D27A))
                            .background(Circle().fill(.black.opacity(0.55)))
                    } else if let onDelete {
                        Menu {
                            Button("Delete", systemImage: "trash", role: .destructive, action: onDelete)
                        } label: {
                            Image(systemName: "ellipsis")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(.white)
                                .frame(width: 24, height: 24)
                                .background(Circle().fill(.black.opacity(0.52)))
                        }
                    }
                }
                .padding(8)
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(verbatim: project.name)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white)
                    .lineLimit(1)

                HStack(spacing: 6) {
                    Label {
                        Text("\(totalItems) items")
                    } icon: {
                        Image(systemName: "square.on.square")
                    }
                    .font(.caption2)
                    .foregroundStyle(.white.opacity(0.6))

                    Text(verbatim: "·")
                        .font(.caption2)
                        .foregroundStyle(.white.opacity(0.35))

                    Text(project.updatedAt, format: .relative(presentation: .named))
                        .font(.caption2)
                        .foregroundStyle(.white.opacity(0.55))
                        .lineLimit(1)
                }
            }
            .padding(.horizontal, 2)
        }
        .padding(10)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(isCurrent ? .white.opacity(0.1) : .white.opacity(0.05))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .strokeBorder(
                    isCurrent ? Color(hex: 0xF3D27A).opacity(0.85) : .white.opacity(0.1),
                    lineWidth: isCurrent ? 1.5 : 0.75
                )
        )
        .contentShape(Rectangle())
        .onTapGesture(perform: onOpen)
        .contextMenu {
            if let onDelete {
                Button("Delete", systemImage: "trash", role: .destructive, action: onDelete)
            }
        }
    }

    @ViewBuilder
    private var coverPreview: some View {
        if let image = BackdropCatalog.coverImage(for: project.skin) {
            image
                .resizable()
                .scaledToFill()
        } else {
            MaterialSurface(spec: project.skin.doorMaterial)
        }
    }
}

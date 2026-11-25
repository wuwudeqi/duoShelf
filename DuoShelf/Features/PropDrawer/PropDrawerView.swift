import PhotosUI
import SwiftUI
import ThemeCanvasCore

private enum DrawerTab: String, CaseIterable, Identifiable {
    case stickers, notes, photos, skins
    var id: Self { self }

    var title: LocalizedStringKey {
        switch self {
        case .stickers: "Stickers"
        case .notes: "Notes"
        case .photos: "Photos"
        case .skins: "Skins"
        }
    }
}

/// Bottom drawer available on both layers, so users never have to flip back
/// and forth just to add something.
struct PropDrawerView: View {
    let editor: EditorModel
    @Environment(\.dismiss) private var dismiss
    @State private var tab: DrawerTab = .stickers
    @State private var photoItem: PhotosPickerItem?

    var body: some View {
        VStack(spacing: 14) {
            HStack {
                Text("Add to Your Shelf").font(.headline)
                Spacer()
                Button("Done") { dismiss() }
                    .accessibilityIdentifier("drawer.done")
            }

            Picker("Category", selection: $tab) {
                ForEach(DrawerTab.allCases) { Text($0.title).tag($0) }
            }
            .pickerStyle(.segmented)

            Text(destinationHint)
                .font(.caption)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)

            ScrollView {
                switch tab {
                case .stickers: stickerGrid
                case .notes: notePapers
                case .photos: photoPicker
                case .skins: skinList
                }
            }
        }
        .padding(16)
    }

    private var destinationHint: LocalizedStringKey {
        editor.insertionLayer == .cover ? "Adds to the cabinet door (lock screen)" : "Adds to the home screen shelves"
    }

    private var stickerGrid: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 4), spacing: 14) {
            ForEach(StickerCatalog.all) { sticker in
                Button {
                    editor.add(.sticker(StickerContent(stickerID: sticker.id)))
                    dismiss()
                } label: {
                    StickerElementView(sticker: StickerContent(stickerID: sticker.id), width: 60)
                        .overlay(alignment: .topTrailing) { if sticker.isPro { ProBadge() } }
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("drawer.sticker.\(sticker.id)")
            }
        }
    }

    private var notePapers: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 2), spacing: 14) {
            ForEach(PaperStyle.allCases, id: \.self) { paper in
                Button {
                    editor.add(.note(NoteContent(paper: paper, fastener: paper == .grid ? .magnet : .tape, text: "")))
                    dismiss()
                } label: {
                    NoteElementView(note: NoteContent(paper: paper, text: "Aa"), width: 110)
                        .padding(.top, 8)
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("drawer.paper.\(paper.rawValue)")
            }
        }
    }

    private var photoPicker: some View {
        PhotosPicker(selection: $photoItem, matching: .images) {
            Label("Choose from Library", systemImage: "photo.on.rectangle.angled")
                .frame(maxWidth: .infinity)
                .padding()
        }
        .buttonStyle(.bordered)
        .onChange(of: photoItem) { _, item in
            guard let item else { return }
            Task {
                if let data = try? await item.loadTransferable(type: Data.self) {
                    await editor.addPhoto(data: data)
                }
                photoItem = nil
                dismiss()
            }
        }
    }

    private var skinList: some View {
        VStack(spacing: 10) {
            ForEach(SkinID.allCases, id: \.self) { skin in
                Button {
                    editor.setSkin(skin)
                } label: {
                    HStack {
                        RoundedRectangle(cornerRadius: 6)
                            .fill(LinearGradient(
                                colors: [skin.palette.doorTop, skin.palette.doorBottom],
                                startPoint: .top, endPoint: .bottom
                            ))
                            .frame(width: 34, height: 48)
                        Text(skin.displayName)
                        if skin.isPro { ProBadge() }
                        Spacer()
                        if editor.project.skin == skin {
                            Image(systemName: "checkmark.circle.fill").foregroundStyle(.tint)
                        }
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("drawer.skin.\(skin.rawValue)")
            }
            Text("Try any skin for free. Pro skins unlock when you save.")
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
    }
}

import PhotosUI
import SwiftUI
import ThemeCanvasCore

enum DrawerTab: String, CaseIterable, Identifiable {
    case stickers, notes, photos, skins, presets
    var id: Self { self }

    var title: LocalizedStringKey {
        switch self {
        case .stickers: "Stickers"
        case .notes: "Notes"
        case .photos: "Photos"
        case .skins: "Skins"
        case .presets: "Presets"
        }
    }
}

private enum StickerFilter: Hashable, CaseIterable, Identifiable {
    case all
    case collection(StickerCollection)

    static var allCases: [StickerFilter] {
        [.all] + StickerCollection.allCases.map { .collection($0) }
    }

    var id: Self { self }

    var title: LocalizedStringKey {
        switch self {
        case .all: "All"
        case .collection(.couple): "Couple"
        case .collection(.pets): "Pets"
        case .collection(.desk): "Desk"
        case .collection(.retro): "Retro"
        }
    }

    var symbolName: String {
        switch self {
        case .all: "sparkles"
        case .collection(.couple): "heart.fill"
        case .collection(.pets): "pawprint.fill"
        case .collection(.desk): "desktopcomputer"
        case .collection(.retro): "star.fill"
        }
    }

    var stickers: [StickerDefinition] {
        switch self {
        case .all: StickerCatalog.all
        case let .collection(collection): StickerCatalog.stickers(in: collection)
        }
    }
}

/// Bottom drawer available on both layers, so users never have to flip back
/// and forth just to add props, switch skins, or apply ThemePack presets.
struct PropDrawerView: View {
    let editor: EditorModel
    var initialTab: DrawerTab = .stickers

    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale
    @State private var tab: DrawerTab
    @State private var stickerFilter: StickerFilter = .all
    @State private var presetSkinFilter: SkinID?
    @State private var photoItem: PhotosPickerItem?

    init(editor: EditorModel, initialTab: DrawerTab = .stickers) {
        self.editor = editor
        self.initialTab = initialTab
        _tab = State(initialValue: initialTab)
    }

    var body: some View {
        VStack(spacing: 14) {
            header
            tabBar

            ScrollView(showsIndicators: false) {
                Group {
                    switch tab {
                    case .stickers: stickersSection
                    case .notes: notePapers
                    case .photos: photoPicker
                    case .skins: skinGallery
                    case .presets:
                        ThemePackBrowserView(initialSkinFilter: presetSkinFilter) { preset in
                            editor.applyPreset(preset, locale: locale)
                            dismiss()
                        }
                        .id(presetSkinFilter?.rawValue ?? "all")
                    }
                }
                .padding(.bottom, 16)
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 16)
        .background(Color(hex: 0x151518).ignoresSafeArea())
        .preferredColorScheme(.dark)
    }

    // MARK: - Header & Tab Bar

    private var header: some View {
        HStack(alignment: .center, spacing: 10) {
            VStack(alignment: .leading, spacing: 3) {
                Text("Add to Your Shelf")
                    .font(.headline.weight(.semibold))
                    .foregroundStyle(.white)
                HStack(spacing: 5) {
                    Image(systemName: editor.insertionLayer == .cover ? "lock.fill" : "square.grid.2x2.fill")
                        .font(.system(size: 10, weight: .semibold))
                    Text(destinationHint)
                        .font(.caption)
                }
                .foregroundStyle(.white.opacity(0.6))
            }

            Spacer()

            Button("Done") { dismiss() }
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.white)
                .padding(.horizontal, 14)
                .padding(.vertical, 7)
                .background(Capsule().fill(.white.opacity(0.12)))
                .overlay(Capsule().strokeBorder(.white.opacity(0.14), lineWidth: 0.75))
                .accessibilityIdentifier("drawer.done")
        }
    }

    private var tabBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 6) {
                ForEach(DrawerTab.allCases) { item in
                    let isSelected = tab == item
                    Button {
                        withAnimation(.snappy(duration: 0.22)) {
                            if item == .presets && tab != .skins {
                                presetSkinFilter = nil
                            }
                            tab = item
                        }
                    } label: {
                        Text(item.title)
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(isSelected ? Color(hex: 0x141416) : .white.opacity(0.78))
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(Capsule().fill(isSelected ? Color.white : Color.white.opacity(0.08)))
                            .overlay(Capsule().strokeBorder(isSelected ? Color.clear : .white.opacity(0.1), lineWidth: 0.75))
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(isSelected ? .isSelected : [])
                }
            }
            .padding(.vertical, 1)
        }
    }

    private func heroWidgetTile<Preview: View>(
        title: LocalizedStringKey,
        subtitle: LocalizedStringKey,
        @ViewBuilder preview: () -> Preview,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 10) {
                preview()
                    .frame(width: 58, height: 64)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(.caption.weight(.semibold)).foregroundStyle(.white)
                    Text(subtitle).font(.caption2).foregroundStyle(.white.opacity(0.6))
                }
                Spacer(minLength: 0)
            }
            .padding(10)
            .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(.white.opacity(0.07)))
            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(.white.opacity(0.12), lineWidth: 0.75))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private var destinationHint: LocalizedStringKey {
        editor.insertionLayer == .cover ? "Adds to the cabinet door (lock screen)" : "Adds to the home screen shelves"
    }

    // MARK: - Stickers

    private var stickersSection: some View {
        VStack(spacing: 14) {
            HStack(spacing: 10) {
                heroWidgetTile(
                    title: "Flip Calendar",
                    subtitle: "Live date"
                ) {
                    CalendarElementView(calendar: CalendarContent(style: .classicWhite), width: 54)
                } action: {
                    editor.add(.calendar(CalendarContent(style: .classicWhite)))
                    dismiss()
                }
                heroWidgetTile(
                    title: "Holographic CD",
                    subtitle: "Acrylic case"
                ) {
                    CDDiscElementView(disc: CDContent(style: .holographic), width: 54)
                } action: {
                    editor.add(.cdDisc(CDContent(style: .holographic)))
                    dismiss()
                }
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(StickerFilter.allCases) { filter in
                        let isSelected = stickerFilter == filter
                        Button {
                            withAnimation(.snappy(duration: 0.22)) {
                                stickerFilter = filter
                            }
                        } label: {
                            HStack(spacing: 5) {
                                Image(systemName: filter.symbolName)
                                    .font(.system(size: 11, weight: .semibold))
                                Text(filter.title)
                                    .font(.caption.weight(.semibold))
                            }
                            .foregroundStyle(isSelected ? Color.black : Color.white.opacity(0.8))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 7)
                            .background(
                                Capsule().fill(isSelected ? Color.white : Color.white.opacity(0.08))
                            )
                            .overlay(
                                Capsule().strokeBorder(
                                    isSelected ? Color.clear : Color.white.opacity(0.12),
                                    lineWidth: 0.75
                                )
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.vertical, 2)
            }

            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 4), spacing: 10) {
                ForEach(stickerFilter.stickers) { sticker in
                    Button {
                        editor.add(.sticker(StickerContent(stickerID: sticker.id)))
                        dismiss()
                    } label: {
                        ZStack {
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .fill(
                                    LinearGradient(
                                        colors: [.white.opacity(0.09), .white.opacity(0.04)],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                                        .strokeBorder(.white.opacity(0.1), lineWidth: 0.75)
                                )
                            StickerElementView(sticker: StickerContent(stickerID: sticker.id), width: 54)
                                .padding(8)
                        }
                        .aspectRatio(1, contentMode: .fit)
                        .overlay(alignment: .topTrailing) {
                            if sticker.isPro {
                                ProBadge()
                                    .padding(6)
                            }
                        }
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("drawer.sticker.\(sticker.id)")
                }
            }
        }
    }

    // MARK: - Notes

    private var notePapers: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 2), spacing: 12) {
            ForEach(PaperStyle.allCases, id: \.self) { paper in
                let fastener: NoteFastener = paper == .grid ? .magnet : .tape
                Button {
                    editor.add(.note(NoteContent(paper: paper, fastener: fastener, text: "")))
                    dismiss()
                } label: {
                    VStack(spacing: 10) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .fill(.black.opacity(0.28))
                                .frame(height: 128)
                            NoteElementView(
                                note: NoteContent(paper: paper, fastener: fastener, text: "Aa"),
                                width: paper == .receipt ? 78 : 94
                            )
                            .padding(.top, 6)
                        }

                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(paper.drawerTitle)
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(.white)
                                Text(fastener == .magnet ? "Magnet pin" : "Washi tape")
                                    .font(.caption2)
                                    .foregroundStyle(.white.opacity(0.55))
                            }
                            Spacer()
                            Image(systemName: "plus.circle.fill")
                                .font(.body)
                                .foregroundStyle(.white.opacity(0.5))
                        }
                        .padding(.horizontal, 4)
                    }
                    .padding(10)
                    .background(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .fill(.white.opacity(0.06))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .strokeBorder(.white.opacity(0.1), lineWidth: 0.75)
                    )
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("drawer.paper.\(paper.rawValue)")
            }
        }
    }

    // MARK: - Photos

    private var photoPicker: some View {
        VStack(spacing: 12) {
            PhotosPicker(selection: $photoItem, matching: .images) {
                VStack(spacing: 14) {
                    ZStack {
                        Circle()
                            .fill(
                                RadialGradient(
                                    colors: [.white.opacity(0.18), .white.opacity(0.03)],
                                    center: .center,
                                    startRadius: 4,
                                    endRadius: 38
                                )
                            )
                            .frame(width: 68, height: 68)
                        Image(systemName: "photo.on.rectangle.angled")
                            .font(.system(size: 28, weight: .medium))
                            .foregroundStyle(.white)
                    }

                    VStack(spacing: 4) {
                        Text("Choose from Library")
                            .font(.headline)
                            .foregroundStyle(.white)
                        Text("Frame photos as Polaroid, Film Strip, or Torn Paper")
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.6))
                            .multilineTextAlignment(.center)
                    }

                    Text("Browse Photos")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.black)
                        .padding(.horizontal, 18)
                        .padding(.vertical, 8)
                        .background(Capsule().fill(.white))
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 26)
                .padding(.horizontal, 20)
                .background(
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .fill(.white.opacity(0.06))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .strokeBorder(.white.opacity(0.14), style: StrokeStyle(lineWidth: 1, dash: [6, 5]))
                )
            }
            .buttonStyle(.plain)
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
    }

    // MARK: - Skins

    private var skinGallery: some View {
        VStack(spacing: 14) {
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 2), spacing: 12) {
                ForEach(SkinID.allCases, id: \.self) { skin in
                    SkinGalleryCard(
                        skin: skin,
                        isSelected: editor.project.skin == skin,
                        onSelect: { editor.setSkin(skin) }
                    )
                    .accessibilityIdentifier("drawer.skin.\(skin.rawValue)")
                }
            }

            Button {
                withAnimation(.snappy(duration: 0.22)) {
                    presetSkinFilter = editor.project.skin
                    tab = .presets
                }
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "sparkles.rectangle.stack")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Color(hex: 0xF3D27A))
                    Text("Browse ThemePacks & Curated Presets")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.white)
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(.white.opacity(0.5))
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(.white.opacity(0.07)))
                .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(.white.opacity(0.12), lineWidth: 0.75))
            }
            .buttonStyle(.plain)

            HStack(spacing: 6) {
                Image(systemName: "sparkles")
                    .font(.caption2)
                    .foregroundStyle(Color(hex: 0xF3D27A))
                Text("Try any skin for free. Pro skins unlock when you save.")
                    .font(.caption2)
                    .foregroundStyle(.white.opacity(0.6))
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .background(Capsule().fill(.white.opacity(0.05)))
        }
    }
}

// MARK: - Skin Gallery Card

private struct SkinGalleryCard: View {
    let skin: SkinID
    let isSelected: Bool
    let onSelect: () -> Void

    var body: some View {
        Button(action: onSelect) {
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 6) {
                    skinThumbnail(isCover: true)
                    skinThumbnail(isCover: false)
                }

                HStack(spacing: 6) {
                    Text(skin.displayName)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.white)
                        .lineLimit(1)
                    if skin.isPro {
                        ProBadge()
                    }
                    Spacer(minLength: 0)
                    if isSelected {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.body)
                            .foregroundStyle(Color(hex: 0xF3D27A))
                    }
                }
            }
            .padding(10)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(isSelected ? .white.opacity(0.11) : .white.opacity(0.06))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .strokeBorder(
                        isSelected ? Color(hex: 0xF3D27A).opacity(0.85) : .white.opacity(0.1),
                        lineWidth: isSelected ? 1.5 : 0.75
                    )
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func skinThumbnail(isCover: Bool) -> some View {
        Color.clear
            .frame(height: 112)
            .overlay {
                if isCover, let image = BackdropCatalog.coverImage(for: skin) {
                    image.resizable().scaledToFill()
                } else if !isCover, let image = BackdropCatalog.insideImage(for: skin) {
                    image.resizable().scaledToFill()
                } else {
                    MaterialSurface(spec: isCover ? skin.doorMaterial : skin.interiorMaterial)
                }
            }
            .clipped()
            .overlay(alignment: .bottom) {
                Text(isCover ? "Cover" : "Inside")
                    .font(.system(size: 8, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.92))
                    .padding(.horizontal, 5)
                    .padding(.vertical, 2)
                    .background(Capsule().fill(.black.opacity(0.5)))
                    .padding(.bottom, 5)
            }
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .strokeBorder(.white.opacity(0.16), lineWidth: 0.75)
            )
    }
}

private extension PaperStyle {
    var drawerTitle: LocalizedStringKey {
        switch self {
        case .kraft: "Kraft"
        case .grid: "Grid"
        case .stickyNote: "Sticky"
        case .receipt: "Receipt"
        }
    }
}

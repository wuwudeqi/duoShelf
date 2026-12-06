import SwiftUI
import ThemeCanvasCore

/// Curated ThemePack & Preset browser backed by `BundledThemePackProvider.shared`
/// and `ProjectPresets`, surfacing all 3 ThemePacks (`shelf`, `retro-fridge`,
/// `tokyo-desk`) and all 30 localized presets.
struct ThemePackBrowserView: View {
    var initialSkinFilter: SkinID?
    let onSelectPreset: (ThemePackPresetSpec) -> Void

    @Environment(\.locale) private var locale
    @State private var selectedPackID: String?
    @State private var selectedSkinFilter: SkinID?
    @State private var packs: [ThemePackManifest] = []

    init(initialSkinFilter: SkinID? = nil, onSelectPreset: @escaping (ThemePackPresetSpec) -> Void) {
        self.initialSkinFilter = initialSkinFilter
        self.onSelectPreset = onSelectPreset
        _selectedSkinFilter = State(initialValue: initialSkinFilter)
    }

    private var loadedPacks: [ThemePackManifest] {
        if !packs.isEmpty { return packs }
        return (try? BundledThemePackProvider.shared.loadPacksSync()) ?? ProjectPresets.packs
    }

    private var visiblePresets: [ThemePackPresetSpec] {
        let basePresets: [ThemePackPresetSpec] = if let selectedPackID {
            loadedPacks.first(where: { $0.id == selectedPackID })?.presets
                ?? ProjectPresets.presets(inPack: selectedPackID)
        } else {
            loadedPacks.flatMap(\.presets)
        }
        guard let selectedSkinFilter else { return basePresets }
        return basePresets.filter { $0.baseSkin == selectedSkinFilter }
    }

    private var availableSkinsInScope: [SkinID] {
        let source: [ThemePackPresetSpec] = if let selectedPackID {
            loadedPacks.first(where: { $0.id == selectedPackID })?.presets ?? []
        } else {
            loadedPacks.flatMap(\.presets)
        }
        let present = Set(source.map(\.baseSkin))
        return SkinID.allCases.filter { present.contains($0) }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            packSelectorStrip
            if availableSkinsInScope.count > 1 {
                skinFilterStrip
            }

            if visiblePresets.isEmpty {
                emptyState
            } else {
                LazyVGrid(
                    columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 2),
                    spacing: 12
                ) {
                    ForEach(visiblePresets) { preset in
                        PresetGalleryCard(
                            preset: preset,
                            packName: packName(for: preset.packID),
                            locale: locale,
                            onSelect: { onSelectPreset(preset) }
                        )
                        .accessibilityIdentifier("drawer.preset.\(preset.id)")
                    }
                }
            }
        }
        .onAppear {
            if packs.isEmpty {
                packs = (try? BundledThemePackProvider.shared.loadPacksSync()) ?? ProjectPresets.packs
            }
        }
    }

    // MARK: - Pack Selector Strip

    private var packSelectorStrip: some View {
        let allCount = loadedPacks.reduce(0) { $0 + $1.presets.count }
        return ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                packChip(
                    id: nil,
                    title: String(localized: "All Packs"),
                    subtitle: String(localized: "\(allCount) presets"),
                    tier: nil,
                    isPro: false
                )

                ForEach(loadedPacks) { pack in
                    packChip(
                        id: pack.id,
                        title: pack.localizedName(for: locale),
                        subtitle: pack.localizedTagline(for: locale),
                        tier: pack.releaseTier,
                        isPro: pack.isPro
                    )
                }
            }
            .padding(.vertical, 2)
        }
    }

    private func packChip(
        id: String?,
        title: String,
        subtitle: String,
        tier: String?,
        isPro: Bool
    ) -> some View {
        let isSelected = selectedPackID == id
        return Button {
            withAnimation(.snappy(duration: 0.22)) {
                selectedPackID = id
                if let skin = selectedSkinFilter, !availableSkinsInScope.contains(skin) {
                    selectedSkinFilter = nil
                }
            }
        } label: {
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(verbatim: title)
                        .font(.caption.weight(.bold))
                        .foregroundStyle(isSelected ? Color(hex: 0x141416) : .white)
                        .lineLimit(1)
                    if let tier {
                        Text(verbatim: tier)
                            .font(.system(size: 8, weight: .bold, design: .monospaced))
                            .foregroundStyle(isSelected ? Color(hex: 0x141416).opacity(0.7) : .white.opacity(0.6))
                            .padding(.horizontal, 5)
                            .padding(.vertical, 2)
                            .background(Capsule().fill(isSelected ? .black.opacity(0.1) : .white.opacity(0.1)))
                    }
                    if isPro {
                        ProBadge()
                    }
                }
                Text(verbatim: subtitle)
                    .font(.caption2)
                    .foregroundStyle(isSelected ? Color(hex: 0x141416).opacity(0.72) : .white.opacity(0.55))
                    .lineLimit(1)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 9)
            .frame(maxWidth: 210, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(isSelected ? Color.white : Color.white.opacity(0.07))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .strokeBorder(isSelected ? Color.clear : Color.white.opacity(0.12), lineWidth: 0.75)
            )
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("themepack.\(id ?? "all")")
    }

    // MARK: - Skin Filter Strip

    private var skinFilterStrip: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                skinFilterChip(title: "All Skins", skin: nil)
                ForEach(availableSkinsInScope, id: \.self) { skin in
                    skinFilterChip(title: skin.displayName, skin: skin)
                }
            }
            .padding(.vertical, 2)
        }
    }

    private func skinFilterChip(title: LocalizedStringKey, skin: SkinID?) -> some View {
        let isSelected = selectedSkinFilter == skin
        return Button {
            withAnimation(.snappy(duration: 0.2)) {
                selectedSkinFilter = skin
            }
        } label: {
            Text(title)
                .font(.caption2.weight(.semibold))
                .foregroundStyle(isSelected ? Color(hex: 0x141416) : .white.opacity(0.8))
                .padding(.horizontal, 11)
                .padding(.vertical, 6)
                .background(Capsule().fill(isSelected ? Color(hex: 0xF3D27A) : Color.white.opacity(0.08)))
                .overlay(Capsule().strokeBorder(isSelected ? Color.clear : .white.opacity(0.12), lineWidth: 0.75))
        }
        .buttonStyle(.plain)
    }

    private var emptyState: some View {
        VStack(spacing: 8) {
            Image(systemName: "sparkles.rectangle.stack")
                .font(.title2)
                .foregroundStyle(.white.opacity(0.45))
            Text("No presets match this filter")
                .font(.caption)
                .foregroundStyle(.white.opacity(0.6))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 28)
    }

    private func packName(for packID: String) -> String {
        loadedPacks.first(where: { $0.id == packID })?.localizedName(for: locale) ?? packID
    }
}

// MARK: - Preset Gallery Card

private struct PresetGalleryCard: View {
    let preset: ThemePackPresetSpec
    let packName: String
    let locale: Locale
    let onSelect: () -> Void

    var body: some View {
        Button(action: onSelect) {
            VStack(alignment: .leading, spacing: 8) {
                ZStack(alignment: .top) {
                    Color.clear
                        .frame(height: 112)
                        .overlay { coverBackdrop }
                        .clipped()
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .strokeBorder(.white.opacity(0.16), lineWidth: 0.75)
                        )

                    HStack {
                        Text(preset.baseSkin.displayName)
                            .font(.system(size: 9, weight: .semibold, design: .rounded))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 3)
                            .background(Capsule().fill(.black.opacity(0.54)))
                            .lineLimit(1)

                        Spacer(minLength: 4)

                        if preset.baseSkin.isPro {
                            ProBadge()
                        }
                    }
                    .padding(6)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text(verbatim: preset.localizedName(for: locale))
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.white)
                        .lineLimit(1)

                    let subtitle = preset.localizedSubtitle(for: locale)
                    if !subtitle.isEmpty {
                        Text(verbatim: subtitle)
                            .font(.caption2)
                            .foregroundStyle(.white.opacity(0.58))
                            .lineLimit(2)
                    }

                    HStack(spacing: 4) {
                        Text(verbatim: packName)
                            .font(.system(size: 9, weight: .medium))
                            .foregroundStyle(Color(hex: 0xF3D27A).opacity(0.88))
                            .lineLimit(1)
                        Spacer(minLength: 2)
                        Text(verbatim: "\(preset.cover.count + preset.inside.decorItems.count)")
                            .font(.system(size: 9, weight: .semibold).monospacedDigit())
                            .foregroundStyle(.white.opacity(0.55))
                        Image(systemName: "square.on.square")
                            .font(.system(size: 8))
                            .foregroundStyle(.white.opacity(0.5))
                    }
                    .padding(.top, 2)
                }
                .padding(.horizontal, 2)
            }
            .padding(9)
            .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(.white.opacity(0.06)))
            .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).strokeBorder(.white.opacity(0.1), lineWidth: 0.75))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private var coverBackdrop: some View {
        if let image = BackdropCatalog.coverImage(for: preset.baseSkin) {
            image.resizable().scaledToFill()
        } else {
            MaterialSurface(spec: preset.baseSkin.doorMaterial)
        }
    }
}

import SwiftUI
import ThemeCanvasCore
import UIKit

/// Draws an element's content at a given width.
struct ElementContentView: View {
    let content: ElementContent
    let width: CGFloat
    let assetURL: (String) -> URL

    var body: some View {
        switch content {
        case let .photo(photo):
            PhotoElementView(photo: photo, width: width, url: assetURL(photo.assetName))
        case let .note(note):
            NoteElementView(note: note, width: width)
        case let .sticker(sticker):
            StickerElementView(sticker: sticker, width: width)
        case let .calendar(calendar):
            CalendarElementView(calendar: calendar, width: width)
        case let .cdDisc(disc):
            CDDiscElementView(disc: disc, width: width)
        }
    }
}

// MARK: - Sticker

struct StickerElementView: View {
    let sticker: StickerContent
    let width: CGFloat

    var body: some View {
        let definition = StickerCatalog.definition(for: sticker.stickerID)
        Group {
            if let definition, definition.hasArtwork {
                definition.image
                    .resizable()
                    .interpolation(.high)
                    .scaledToFit()
            } else {
                // Placeholder until the artwork is generated.
                Image(systemName: definition?.fallbackSymbol ?? "questionmark.square.dashed")
                    .resizable()
                    .scaledToFit()
                    .foregroundStyle(Color(hex: 0xE8A87C).gradient)
                    .padding(width * 0.14)
                    .background(Circle().fill(.white.opacity(0.9)).padding(width * 0.04))
            }
        }
        .frame(width: width, height: width)
        .unifiedShadow(depth: width / 80)
    }
}

// MARK: - Note

struct NoteElementView: View {
    let note: NoteContent
    let width: CGFloat

    var body: some View {
        let height = width * (note.paper == .receipt ? 1.32 : 1)
        let cornerRadius = note.paper == .receipt ? 0 : width * 0.024
        ZStack(alignment: .topLeading) {
            paper
            noteTextView
            DoodleLayer(strokes: note.strokes)
        }
        .frame(width: width, height: height)
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
        .mask {
            if note.paper == .receipt {
                TornEdgeShape()
            } else {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
            }
        }
        .overlay {
            if note.paper != .receipt {
                paperEdgeHighlight(cornerRadius: cornerRadius)
            }
        }
        .overlay(alignment: .top) { fastener.offset(y: -width * 0.055) }
        .unifiedShadow(depth: width / 115)
    }

    @ViewBuilder
    private var noteTextView: some View {
        let displayText = note.text.isEmpty ? " " : note.text
        if note.paper == .receipt {
            Text(displayText)
                .font(.system(size: width * 0.088, weight: .medium, design: .monospaced))
                .foregroundStyle(Color(hex: 0x262626))
                .lineSpacing(width * 0.024)
                .multilineTextAlignment(.leading)
                .padding(.horizontal, width * 0.1)
                .padding(.top, width * 0.16)
                .padding(.bottom, width * 0.14)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        } else {
            Text(displayText)
                .font(.custom("Bradley Hand", size: width * 0.112))
                .foregroundStyle(Color(hex: 0x262320))
                .lineSpacing(width * 0.02)
                .multilineTextAlignment(.leading)
                .padding(.horizontal, width * 0.1)
                .padding(.top, width * 0.15)
                .padding(.bottom, width * 0.1)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
    }

    @ViewBuilder
    private var paper: some View {
        switch note.paper {
        case .kraft:
            TextureAsset.kraft.image
                .resizable(resizingMode: .tile)
                .overlay(
                    LinearGradient(
                        colors: [.white.opacity(0.08), .clear, Color(hex: 0x4A3219).opacity(0.08)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        case .grid:
            ZStack {
                Color(hex: 0xFAF8F3)
                TextureAsset.grid.image
                    .resizable(resizingMode: .tile)
                    .opacity(0.9)
                LinearGradient(
                    colors: [.white.opacity(0.18), .clear, .black.opacity(0.03)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            }
        case .stickyNote:
            ZStack {
                LinearGradient(
                    colors: [Color(hex: 0xFFF3A1), Color(hex: 0xFCE074), Color(hex: 0xF5CF52)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                // Subtle adhesive-zone sheen along the top & gentle paper lift at bottom.
                LinearGradient(
                    colors: [.white.opacity(0.22), .clear, .black.opacity(0.04)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            }
        case .receipt:
            ZStack {
                Color(hex: 0xFBFBF9)
                TextureAsset.receipt.image
                    .resizable(resizingMode: .tile)
                    .opacity(0.92)
                VStack {
                    Text(verbatim: "• • • • • • • • • •")
                        .font(.system(size: width * 0.045, weight: .regular, design: .monospaced))
                        .foregroundStyle(Color.black.opacity(0.22))
                        .padding(.top, width * 0.075)
                    Spacer()
                    Text(verbatim: "- - - - - - - - - - - -")
                        .font(.system(size: width * 0.055, design: .monospaced))
                        .foregroundStyle(Color.black.opacity(0.32))
                        .padding(.bottom, width * 0.055)
                }
            }
        }
    }

    private func paperEdgeHighlight(cornerRadius: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
            .strokeBorder(
                LinearGradient(
                    colors: [.white.opacity(0.55), .black.opacity(0.09)],
                    startPoint: .top,
                    endPoint: .bottom
                ),
                lineWidth: max(width * 0.006, 0.75)
            )
            .allowsHitTesting(false)
    }

    @ViewBuilder
    private var fastener: some View {
        switch note.fastener {
        case .tape:
            WashiTapeFastener(width: width * 0.42, height: width * 0.115)
                .rotationEffect(.degrees(-2.8))
        case .magnet:
            GlossyMagnetPin(diameter: width * 0.145)
        }
    }
}

/// Translucent washi tape strip with serrated torn ends and subtle fiber sheen.
private struct WashiTapeFastener: View {
    let width: CGFloat
    let height: CGFloat

    var body: some View {
        WashiTapeShape()
            .fill(
                LinearGradient(
                    colors: [
                        Color(hex: 0xF7ECD6).opacity(0.84),
                        Color(hex: 0xEEDDC0).opacity(0.76),
                        Color(hex: 0xF5E7CE).opacity(0.82),
                    ],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .overlay {
                WashiTapeShape()
                    .strokeBorder(Color.white.opacity(0.45), lineWidth: 0.6)
            }
            .frame(width: width, height: height)
            .shadow(color: .black.opacity(0.14), radius: height * 0.18, x: 0, y: height * 0.12)
            .allowsHitTesting(false)
    }
}

private struct WashiTapeShape: InsettableShape {
    var insetAmount: CGFloat = 0

    func inset(by amount: CGFloat) -> WashiTapeShape {
        var copy = self
        copy.insetAmount += amount
        return copy
    }

    func path(in rect: CGRect) -> Path {
        let r = rect.insetBy(dx: insetAmount, dy: insetAmount)
        var path = Path()
        let teeth = 5
        let toothW = r.height * 0.16
        path.move(to: CGPoint(x: r.minX + toothW, y: r.minY))
        path.addLine(to: CGPoint(x: r.maxX - toothW, y: r.minY))
        for i in 1...teeth {
            let y = r.minY + r.height * CGFloat(i) / CGFloat(teeth)
            let x = i.isMultiple(of: 2) ? r.maxX - toothW : r.maxX
            path.addLine(to: CGPoint(x: x, y: y))
        }
        path.addLine(to: CGPoint(x: r.minX + toothW, y: r.maxY))
        for i in (0..<teeth).reversed() {
            let y = r.minY + r.height * CGFloat(i) / CGFloat(teeth)
            let x = i.isMultiple(of: 2) ? r.minX + toothW : r.minX
            path.addLine(to: CGPoint(x: x, y: y))
        }
        path.closeSubpath()
        return path
    }
}

/// Glossy 3D spherical magnet pin with specular highlight and contact shadow.
private struct GlossyMagnetPin: View {
    let diameter: CGFloat

    var body: some View {
        ZStack {
            // Soft contact shadow directly underneath the dome.
            Ellipse()
                .fill(Color.black.opacity(0.32))
                .frame(width: diameter * 0.96, height: diameter * 0.65)
                .blur(radius: diameter * 0.14)
                .offset(x: diameter * 0.06, y: diameter * 0.28)

            // Main 3D shaded sphere.
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            Color(hex: 0xFF6B66),
                            Color(hex: 0xDF2D34),
                            Color(hex: 0x9E141B),
                        ],
                        center: UnitPoint(x: 0.34, y: 0.28),
                        startRadius: diameter * 0.04,
                        endRadius: diameter * 0.64
                    )
                )
                .overlay {
                    // Subtle warm bounce light along the bottom-right rim.
                    Circle()
                        .strokeBorder(
                            LinearGradient(
                                colors: [.white.opacity(0.35), .clear, Color(hex: 0xFF9C98).opacity(0.45)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: max(diameter * 0.06, 0.75)
                        )
                }

            // Primary glossy specular highlight.
            Ellipse()
                .fill(
                    RadialGradient(
                        colors: [.white.opacity(0.92), .white.opacity(0.15), .clear],
                        center: .center,
                        startRadius: 0,
                        endRadius: diameter * 0.22
                    )
                )
                .frame(width: diameter * 0.38, height: diameter * 0.25)
                .rotationEffect(.degrees(-28))
                .offset(x: -diameter * 0.17, y: -diameter * 0.2)
        }
        .frame(width: diameter, height: diameter)
        .allowsHitTesting(false)
    }
}

struct GridPattern: Shape {
    let spacing: CGFloat

    func path(in rect: CGRect) -> Path {
        var path = Path()
        guard spacing > 1 else { return path }
        var x = rect.minX
        while x <= rect.maxX {
            path.move(to: CGPoint(x: x, y: rect.minY))
            path.addLine(to: CGPoint(x: x, y: rect.maxY))
            x += spacing
        }
        var y = rect.minY
        while y <= rect.maxY {
            path.move(to: CGPoint(x: rect.minX, y: y))
            path.addLine(to: CGPoint(x: rect.maxX, y: y))
            y += spacing
        }
        return path
    }
}

/// Renders doodle strokes stored in normalized note coordinates.
struct DoodleLayer: View {
    let strokes: [DoodleStroke]

    var body: some View {
        Canvas { context, size in
            for stroke in strokes where stroke.points.count > 1 {
                var path = Path()
                path.move(to: CGPoint(x: stroke.points[0].x * size.width, y: stroke.points[0].y * size.height))
                for point in stroke.points.dropFirst() {
                    path.addLine(to: CGPoint(x: point.x * size.width, y: point.y * size.height))
                }
                let lineWidth = size.width * (stroke.width == .fine ? 0.012 : 0.028)
                context.stroke(
                    path,
                    with: .color(stroke.ink.color),
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .round, lineJoin: .round)
                )
            }
        }
        .allowsHitTesting(false)
    }
}

extension InkColor {
    var color: Color {
        switch self {
        case .charcoal: Color(hex: 0x2B2B2B)
        case .vintageRed: Color(hex: 0xB23A3A)
        case .markerBlue: Color(hex: 0x2F5DA8)
        }
    }
}

// MARK: - Photo

struct PhotoElementView: View {
    let photo: PhotoContent
    let width: CGFloat
    let url: URL

    var body: some View {
        let inset = width * insetRatio
        let imageWidth = width - inset * 2
        let imageHeight = imageWidth / max(photo.aspectRatio, 0.1)
        let cornerRadius = frameCornerRadius

        LocalImage(url: url)
            .frame(width: imageWidth, height: imageHeight)
            .clipped()
            .overlay {
                // Subtle satin photo-paper sheen.
                LinearGradient(
                    colors: [.white.opacity(0.09), .clear, .black.opacity(0.05)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .allowsHitTesting(false)
            }
            .overlay {
                if photo.frame != .plain {
                    // Inner recessed aperture border so the photo sits physically inside the frame.
                    Rectangle()
                        .strokeBorder(Color.black.opacity(photo.frame == .film ? 0.55 : 0.12), lineWidth: 0.75)
                        .allowsHitTesting(false)
                }
            }
            .padding(.horizontal, inset)
            .padding(.top, photo.frame == .film ? inset * 2.4 : inset)
            .padding(.bottom, bottomInset(inset))
            .background(frameBackground)
            .overlay {
                if photo.frame == .film {
                    FilmSprockets(width: width)
                }
            }
            .overlay {
                if photo.frame != .tornPaper {
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .strokeBorder(
                            LinearGradient(
                                colors: [
                                    .white.opacity(photo.frame == .film ? 0.2 : 0.65),
                                    .black.opacity(photo.frame == .film ? 0.45 : 0.1),
                                ],
                                startPoint: .top,
                                endPoint: .bottom
                            ),
                            lineWidth: 0.75
                        )
                        .allowsHitTesting(false)
                }
            }
            .mask {
                if photo.frame == .tornPaper {
                    TornEdgeShape()
                } else {
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                }
            }
            .unifiedShadow(depth: width / 115)
    }

    private var frameCornerRadius: CGFloat {
        switch photo.frame {
        case .polaroid: width * 0.014
        case .film: width * 0.012
        case .tornPaper: 0
        case .plain: width * 0.018
        }
    }

    private func bottomInset(_ inset: CGFloat) -> CGFloat {
        switch photo.frame {
        case .polaroid: inset * 3.6
        case .film: inset * 2.4
        case .tornPaper: inset * 2.1
        case .plain: 0
        }
    }

    private var insetRatio: CGFloat {
        switch photo.frame {
        case .polaroid: 0.062
        case .film: 0.052
        case .tornPaper: 0.062
        case .plain: 0
        }
    }

    @ViewBuilder
    private var frameBackground: some View {
        switch photo.frame {
        case .polaroid:
            LinearGradient(
                colors: [Color(hex: 0xFDFBF7), Color(hex: 0xF3EFE7)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .plain:
            Color(hex: 0xF7F5F0)
        case .film:
            LinearGradient(
                colors: [Color(hex: 0x202023), Color(hex: 0x121214)],
                startPoint: .top,
                endPoint: .bottom
            )
        case .tornPaper:
            ZStack {
                Color(hex: 0xD3B483)
                TextureAsset.kraft.image
                    .resizable(resizingMode: .tile)
                    .opacity(0.65)
                LinearGradient(
                    colors: [.white.opacity(0.14), .clear, Color(hex: 0x5E421E).opacity(0.12)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            }
        }
    }
}

extension PhotoFrameStyle {
    var displayName: LocalizedStringKey {
        switch self {
        case .polaroid: "Polaroid"
        case .film: "Film Strip"
        case .tornPaper: "Torn Paper"
        case .plain: "No Frame"
        }
    }
}

/// Sprocket holes and subtle 35mm edge markings along the top and bottom of a film frame.
private struct FilmSprockets: View {
    let width: CGFloat

    var body: some View {
        let hole = width * 0.044
        VStack(spacing: 0) {
            row(hole: hole)
                .padding(.top, hole * 0.42)
            HStack {
                Text(verbatim: "35MM")
                Spacer()
                Text(verbatim: "24A")
            }
            .font(.system(size: max(width * 0.028, 5), weight: .bold, design: .monospaced))
            .foregroundStyle(Color(hex: 0xD9A24E).opacity(0.72))
            .padding(.horizontal, width * 0.06)
            .padding(.top, hole * 0.14)

            Spacer()

            row(hole: hole)
                .padding(.bottom, hole * 0.42)
        }
        .allowsHitTesting(false)
    }

    private func row(hole: CGFloat) -> some View {
        HStack(spacing: hole * 0.88) {
            ForEach(0..<9, id: \.self) { _ in
                RoundedRectangle(cornerRadius: hole * 0.22, style: .continuous)
                    .fill(Color(hex: 0xECE5D5))
                    .overlay {
                        RoundedRectangle(cornerRadius: hole * 0.22, style: .continuous)
                            .strokeBorder(Color.black.opacity(0.35), lineWidth: 0.5)
                    }
                    .frame(width: hole, height: hole * 0.78)
            }
        }
    }
}

/// Rectangle with a ragged, hand-torn bottom edge.
struct TornEdgeShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        let teeth = 14
        let depth = rect.width * 0.025
        for index in (0...teeth).reversed() {
            let x = rect.minX + rect.width * CGFloat(index) / CGFloat(teeth)
            let jitter = CGFloat((index * 7919) % 5) / 4
            let y = rect.maxY - (index.isMultiple(of: 2) ? depth * (0.4 + jitter) : 0)
            path.addLine(to: CGPoint(x: x, y: y))
        }
        path.closeSubpath()
        return path
    }
}

/// Loads a small local image file synchronously with an in-memory cache.
struct LocalImage: View {
    let url: URL

    var body: some View {
        if let image = LocalImageCache.shared.image(at: url) {
            Image(uiImage: image).resizable().scaledToFill()
        } else {
            Rectangle().fill(.gray.opacity(0.3))
                .overlay(Image(systemName: "photo").foregroundStyle(.secondary))
        }
    }
}

@MainActor
final class LocalImageCache {
    static let shared = LocalImageCache()
    private let cache = NSCache<NSURL, UIImage>()

    func image(at url: URL) -> UIImage? {
        if let cached = cache.object(forKey: url as NSURL) { return cached }
        guard let image = UIImage(contentsOfFile: url.path(percentEncoded: false)) else { return nil }
        cache.setObject(image, forKey: url as NSURL)
        return image
    }
}

import SwiftUI
import ThemeCanvasCore
import UIKit

/// Draws an element's content at a given width. Shared by the editor and,
/// later, by the exporter so both render identically.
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
        let height = width * (note.paper == .receipt ? 1.3 : 1)
        ZStack(alignment: .topLeading) {
            paper
            Text(note.text.isEmpty ? " " : note.text)
                .font(.custom("Bradley Hand", size: width * 0.11))
                .foregroundStyle(Color(hex: 0x2B2B2B))
                .multilineTextAlignment(.leading)
                .padding(width * 0.1)
                .padding(.top, width * 0.06)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            DoodleLayer(strokes: note.strokes)
        }
        .frame(width: width, height: height)
        .overlay(alignment: .top) { fastener.offset(y: -width * 0.05) }
        .unifiedShadow(depth: width / 120)
    }

    @ViewBuilder
    private var paper: some View {
        switch note.paper {
        case .kraft:
            Rectangle().fill(Color(hex: 0xC9A774))
        case .grid:
            Rectangle().fill(Color(hex: 0xFDFDF8))
                .overlay(GridPattern(spacing: width / 10).stroke(Color(hex: 0xBFD7EA), lineWidth: 0.5))
        case .stickyNote:
            Rectangle().fill(Color(hex: 0xFFE680))
        case .receipt:
            Rectangle().fill(.white)
                .overlay(alignment: .bottom) {
                    Text(verbatim: "- - - - - - - - - - - -")
                        .font(.system(size: width * 0.06, design: .monospaced))
                        .foregroundStyle(.gray)
                        .padding(.bottom, width * 0.05)
                }
        }
    }

    @ViewBuilder
    private var fastener: some View {
        switch note.fastener {
        case .tape:
            Rectangle()
                .fill(Color(hex: 0xF4E3C1).opacity(0.85))
                .frame(width: width * 0.36, height: width * 0.1)
                .rotationEffect(.degrees(-3))
        case .magnet:
            Circle()
                .fill(Color(hex: 0xE5484D).gradient)
                .frame(width: width * 0.12, height: width * 0.12)
                .unifiedShadow(depth: width / 200)
        }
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
        VStack(spacing: 0) {
            LocalImage(url: url)
                .frame(width: imageWidth, height: imageHeight)
                .clipped()
                .padding(.horizontal, inset)
                .padding(.top, inset)
                .padding(.bottom, photo.frame == .polaroid ? inset * 3.5 : inset)
        }
        .background(frameBackground)
        .unifiedShadow(depth: width / 120)
    }

    private var insetRatio: CGFloat {
        switch photo.frame {
        case .polaroid: 0.06
        case .film: 0.08
        case .tornPaper: 0.05
        case .plain: 0
        }
    }

    @ViewBuilder
    private var frameBackground: some View {
        switch photo.frame {
        case .polaroid, .tornPaper, .plain: Color.white
        case .film: Color(hex: 0x1C1C1C)
        }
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

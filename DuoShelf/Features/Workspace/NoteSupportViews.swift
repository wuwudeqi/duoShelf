import CoreText
import SwiftUI
import ThemeCanvasCore
import UIKit

/// Script-aware handwriting typography so Latin uses Bradley Hand while
/// Simplified Chinese, Traditional Chinese, Japanese, and Korean resolve to
/// warm handwritten/calligraphic system fonts instead of plain sans.
enum NoteTypography {
    enum CJKScript {
        case simplifiedChinese
        case traditionalChinese
        case japanese
        case korean
    }

    static func handwritingFont(for text: String, size: CGFloat, locale: Locale = .current) -> Font {
        let script = detectScript(in: text, locale: locale)
        let cjkDescriptor = resolveCJKDescriptor(for: script, size: size)

        let latinBase = UIFont(name: "BradleyHandITCTT-Bold", size: size)
            ?? UIFont(name: "Bradley Hand", size: size)

        guard let latinBase else {
            if let cjkDescriptor {
                return Font(UIFont(descriptor: cjkDescriptor, size: size))
            }
            return .system(size: size, weight: .regular, design: .serif)
        }

        guard let cjkDescriptor else {
            return Font(latinBase)
        }

        // Pure CJK strings render directly with the script face so line height and
        // optical weight feel balanced; mixed Latin + CJK cascades from Bradley Hand.
        if containsCJK(text) && !containsLatin(text) {
            return Font(UIFont(descriptor: cjkDescriptor, size: size))
        }

        let cascadeKey = UIFontDescriptor.AttributeName(rawValue: kCTFontCascadeListAttribute as String)
        let cascaded = latinBase.fontDescriptor.addingAttributes([
            cascadeKey: [cjkDescriptor],
        ])
        return Font(UIFont(descriptor: cascaded, size: size))
    }

    static func detectScript(in text: String, locale: Locale) -> CJKScript {
        var hasKana = false
        var hasHangul = false

        for scalar in text.unicodeScalars {
            let v = scalar.value
            if (0x3040...0x30FF).contains(v) || (0x31F0...0x31FF).contains(v) {
                hasKana = true
            } else if (0xAC00...0xD7AF).contains(v) || (0x1100...0x11FF).contains(v) || (0x3130...0x318F).contains(v) {
                hasHangul = true
            }
        }

        if hasHangul { return .korean }
        if hasKana { return .japanese }

        let id = locale.identifier.replacingOccurrences(of: "_", with: "-").lowercased()
        if id.hasPrefix("ko") { return .korean }
        if id.hasPrefix("ja") { return .japanese }
        if id.hasPrefix("zh") {
            let isTraditional = id.contains("hant")
                || id.contains("-tw")
                || id.contains("-hk")
                || id.contains("-mo")
            return isTraditional ? .traditionalChinese : .simplifiedChinese
        }
        return .simplifiedChinese
    }

    private static func containsCJK(_ text: String) -> Bool {
        text.unicodeScalars.contains { scalar in
            let v = scalar.value
            return (0x4E00...0x9FFF).contains(v)
                || (0x3400...0x4DBF).contains(v)
                || (0x3040...0x30FF).contains(v)
                || (0xAC00...0xD7AF).contains(v)
                || (0x3000...0x303F).contains(v)
        }
    }

    private static func containsLatin(_ text: String) -> Bool {
        text.unicodeScalars.contains { scalar in
            let v = scalar.value
            return (0x0041...0x005A).contains(v) || (0x0061...0x007A).contains(v)
        }
    }

    private static func resolveCJKDescriptor(for script: CJKScript, size: CGFloat) -> UIFontDescriptor? {
        let candidates: [String] = switch script {
        case .simplifiedChinese:
            [
                "HanziPenSC-W3",
                "YuppySC-Regular",
                "STKaitiSC-Regular",
                "KaitiSC-Regular",
                "STFangsong",
                "SongtiSC-Regular",
                "STSongti-SC-Regular",
            ]
        case .traditionalChinese:
            [
                "HanziPenTC-W3",
                "YuppyTC-Regular",
                "STKaitiTC-Regular",
                "KaitiTC-Regular",
                "BiauKaiTC",
                "SongtiTC-Regular",
                "STSongti-TC-Regular",
            ]
        case .japanese:
            [
                "Klee-Medium",
                "Klee-Demibold",
                "YuKyokasho-Medium",
                "YuKyo-Medium",
                "HiraMinProN-W3",
                "HiraginoMinchoProN-W3",
            ]
        case .korean:
            [
                "NanumPen",
                "NanumBrush",
                "AppleMyungjo",
                "PCMyungjo",
            ]
        }

        for name in candidates {
            if let font = UIFont(name: name, size: size) {
                return font.fontDescriptor
            }
        }

        // Fall back to a serif descriptor (never plain system sans) if script fonts are absent.
        let base = UIFont.systemFont(ofSize: size, weight: .regular).fontDescriptor
        return base.withDesign(.serif) ?? base
    }
}

/// Translucent washi tape strip with serrated torn ends and subtle fiber sheen.
struct WashiTapeFastener: View {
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
struct GlossyMagnetPin: View {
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

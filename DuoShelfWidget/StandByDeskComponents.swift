import SwiftUI
import ThemeCanvasCore
import UIKit
import WidgetKit

// MARK: - Live Flip Calendar Card

struct StandByFlipCalendarCard: View {
    let date: Date
    let style: CalendarStyle
    let compact: Bool
    let accentedMode: Bool

    private var monthText: String {
        date.formatted(.dateTime.month(compact ? .abbreviated : .wide)).uppercased()
    }

    private var dayText: String {
        date.formatted(.dateTime.day())
    }

    private var weekdayText: String {
        date.formatted(.dateTime.weekday(compact ? .abbreviated : .wide)).uppercased()
    }

    /// Zero-based index (0...6) aligned to the user's locale `firstWeekday`.
    private var activeWeekdayIndex: Int {
        let calendar = Calendar.current
        let weekday = calendar.component(.weekday, from: date)
        let first = calendar.firstWeekday
        return (weekday - first + 7) % 7
    }

    var body: some View {
        let isDarkCard = style == .obsidianDark
        let paperTop: Color = accentedMode
            ? Color.primary.opacity(0.08)
            : (isDarkCard ? Color(widgetHex: 0x28292E) : (style == .vintageCream ? Color(widgetHex: 0xFAF4E6) : .white))
        let paperBottom: Color = accentedMode
            ? Color.primary.opacity(0.14)
            : (isDarkCard ? Color(widgetHex: 0x1A1B1F) : (style == .vintageCream ? Color(widgetHex: 0xEFE5CF) : Color(widgetHex: 0xF0F1F4)))
        let headerTint: Color = accentedMode
            ? Color.primary.opacity(0.24)
            : (isDarkCard ? Color(widgetHex: 0x35373F) : (style == .vintageCream ? Color(widgetHex: 0xE2CFAF) : Color(widgetHex: 0xE84C3D)))
        let headerInk: Color = accentedMode
            ? .primary
            : (style == .vintageCream ? Color(widgetHex: 0x4A3828) : .white)
        let primaryInk: Color = accentedMode ? .primary : (isDarkCard ? .white : Color(widgetHex: 0x1C1D20))
        let secondaryInk: Color = accentedMode ? .secondary : (isDarkCard ? .white.opacity(0.65) : Color(widgetHex: 0x6E7078))
        let dotAccent: Color = accentedMode
            ? .primary
            : (style == .vintageCream ? Color(widgetHex: 0xB85D3B) : headerTint)
        let borderColor: Color = accentedMode ? Color.primary.opacity(0.35) : Color.white.opacity(0.65)

        VStack(spacing: 0) {
            ZStack {
                Rectangle()
                    .fill(headerTint)
                    .widgetAccentable()
                Text(monthText)
                    .font(.system(size: compact ? 8.5 : 9.5, weight: .bold, design: .rounded))
                    .tracking(0.8)
                    .foregroundStyle(headerInk)
                    .lineLimit(1)
            }
            .frame(height: compact ? 20 : 24)

            VStack(spacing: compact ? 1 : 3) {
                Text(dayText)
                    .font(.system(size: compact ? 28 : 36, weight: .heavy, design: .rounded))
                    .foregroundStyle(primaryInk)
                    .minimumScaleFactor(0.65)
                    .lineLimit(1)

                Text(weekdayText)
                    .font(.system(size: compact ? 8 : 9, weight: .semibold, design: .rounded))
                    .tracking(0.5)
                    .foregroundStyle(secondaryInk)
                    .lineLimit(1)

                HStack(spacing: compact ? 2.5 : 3.5) {
                    ForEach(0..<7, id: \.self) { idx in
                        Circle()
                            .fill(idx == activeWeekdayIndex ? dotAccent : secondaryInk.opacity(0.28))
                            .frame(width: compact ? 3.5 : 4.2, height: compact ? 3.5 : 4.2)
                            .widgetAccentable(idx == activeWeekdayIndex)
                    }
                }
                .padding(.top, 2)
            }
            .padding(.horizontal, 4)
            .padding(.vertical, compact ? 4 : 6)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(
                LinearGradient(colors: [paperTop, paperBottom], startPoint: .top, endPoint: .bottom)
            )
        }
        .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 11, style: .continuous)
                .strokeBorder(borderColor, lineWidth: accentedMode ? 1 : 0.8)
        }
        .overlay(alignment: .top) {
            HStack(spacing: compact ? 22 : 34) {
                bindingRing
                bindingRing
            }
            .offset(y: -4)
        }
        .shadow(color: .black.opacity(accentedMode ? 0 : 0.2), radius: 4, y: 2.5)
    }

    private var bindingRing: some View {
        let colors: [Color] = accentedMode
            ? [Color.primary.opacity(0.8), Color.primary.opacity(0.4)]
            : [Color(widgetHex: 0xFFFFFF), Color(widgetHex: 0xAEB3BE), Color(widgetHex: 0x626772)]
        return Capsule()
            .fill(LinearGradient(colors: colors, startPoint: .leading, endPoint: .trailing))
            .frame(width: 5.5, height: 10)
    }
}

// MARK: - Pinned Polaroid Card

struct StandByPolaroidCard: View {
    let image: UIImage?
    let caption: String?
    let accentedMode: Bool

    var body: some View {
        let frameGradient: LinearGradient = accentedMode
            ? LinearGradient(
                colors: [Color.primary.opacity(0.14), Color.primary.opacity(0.08)],
                startPoint: .top,
                endPoint: .bottom
            )
            : LinearGradient(
                colors: [Color(widgetHex: 0xFDFBF7), Color(widgetHex: 0xF3EFE7)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        let borderColor: Color = accentedMode ? Color.primary.opacity(0.32) : Color.white.opacity(0.7)

        VStack(spacing: 4) {
            Group {
                if let image {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                } else {
                    WidgetSamplePolaroidArtwork()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .clipped()
            .clipShape(RoundedRectangle(cornerRadius: 2, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 2, style: .continuous)
                    .strokeBorder(Color.black.opacity(accentedMode ? 0.25 : 0.12), lineWidth: 0.6)
            }
            .opacity(accentedMode ? 0.82 : 1.0)

            if let caption, !caption.isEmpty {
                Text(caption)
                    .font(WidgetTypography.noteFont(for: caption, paper: .stickyNote, size: 9.5))
                    .foregroundStyle(accentedMode ? .primary : Color(widgetHex: 0x5C4B3B))
                    .lineLimit(1)
                    .padding(.bottom, 1)
            } else {
                Spacer(minLength: 4)
            }
        }
        .padding(.horizontal, 5)
        .padding(.top, 6)
        .padding(.bottom, caption == nil ? 8 : 5)
        .background {
            RoundedRectangle(cornerRadius: 5, style: .continuous)
                .fill(frameGradient)
        }
        .overlay {
            RoundedRectangle(cornerRadius: 5, style: .continuous)
                .strokeBorder(borderColor, lineWidth: 0.75)
        }
        .overlay(alignment: .top) {
            WidgetNoteFastenerView(
                fastener: .tape,
                scale: 0.6,
                isCompactAccentMode: accentedMode
            )
            .offset(y: -5)
        }
        .shadow(color: .black.opacity(accentedMode ? 0 : 0.2), radius: 4, y: 2.5)
    }
}

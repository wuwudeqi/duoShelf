import SwiftUI
import ThemeCanvasCore

// MARK: - 3D Flip Desk Calendar

/// Tactile 3D flip calendar widget showing today's real date with twin
/// metallic binding rings, subtle paper stack thickness and crisp typography.
struct CalendarElementView: View {
    let calendar: CalendarContent
    let width: CGFloat

    private struct DateParts {
        let month: String
        let day: String
        let weekday: String
    }

    private var dateParts: DateParts {
        let now = Date()
        return DateParts(
            month: now.formatted(.dateTime.month(.wide)).uppercased(),
            day: now.formatted(.dateTime.day()),
            weekday: now.formatted(.dateTime.weekday(.wide)).uppercased()
        )
    }

    var body: some View {
        let height = width * 1.12
        let corner = width * 0.14
        let parts = dateParts
        let isDark = calendar.style == .obsidianDark
        let paperTop = isDark ? Color(hex: 0x28292E) : (calendar.style == .vintageCream ? Color(hex: 0xFAF4E6) : Color(hex: 0xFFFFFF))
        let paperBottom = isDark ? Color(hex: 0x1A1B1F) : (calendar.style == .vintageCream ? Color(hex: 0xEFE5CF) : Color(hex: 0xF0F1F4))
        let headerTint = isDark ? Color(hex: 0x35373F) : (calendar.style == .vintageCream ? Color(hex: 0xE6D5B8) : Color(hex: 0xE84C3D))
        let inkPrimary = isDark ? Color.white : Color(hex: 0x1C1D20)
        let inkSecondary = isDark ? Color.white.opacity(0.6) : Color(hex: 0x6E7078)

        ZStack(alignment: .top) {
            // Stacked paper pages depth behind main card
            RoundedRectangle(cornerRadius: corner, style: .continuous)
                .fill(paperBottom.opacity(0.85))
                .frame(width: width * 0.94, height: height * 0.94)
                .offset(y: width * 0.08)
                .shadow(color: .black.opacity(0.28), radius: width * 0.06, y: width * 0.05)

            // Main calendar card
            VStack(spacing: 0) {
                // Top binding band
                Rectangle()
                    .fill(LinearGradient(colors: [headerTint, headerTint.opacity(0.85)], startPoint: .top, endPoint: .bottom))
                    .frame(height: height * 0.24)
                    .overlay(alignment: .bottom) {
                        Text(parts.month)
                            .font(.system(size: width * 0.085, weight: .bold, design: .rounded))
                            .tracking(width * 0.008)
                            .foregroundStyle(calendar.style == .vintageCream ? Color(hex: 0x4A3828) : .white)
                            .padding(.bottom, height * 0.03)
                    }

                // Day number + weekday + subtle mini week dots
                VStack(spacing: width * 0.02) {
                    Text(parts.day)
                        .font(.system(size: width * 0.38, weight: .heavy, design: .rounded))
                        .foregroundStyle(inkPrimary)
                        .minimumScaleFactor(0.7)
                        .lineLimit(1)

                    Text(parts.weekday)
                        .font(.system(size: width * 0.075, weight: .semibold, design: .rounded))
                        .tracking(width * 0.006)
                        .foregroundStyle(inkSecondary)

                    HStack(spacing: width * 0.035) {
                        ForEach(0..<7, id: \.self) { idx in
                            Circle()
                                .fill(idx == 4 ? headerTint : inkSecondary.opacity(0.28))
                                .frame(width: width * 0.042, height: width * 0.042)
                        }
                    }
                    .padding(.top, width * 0.03)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(LinearGradient(colors: [paperTop, paperBottom], startPoint: .top, endPoint: .bottom))
            }
            .frame(width: width, height: height)
            .clipShape(RoundedRectangle(cornerRadius: corner, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: corner, style: .continuous)
                    .strokeBorder(
                        LinearGradient(
                            colors: [.white.opacity(0.75), .black.opacity(0.15)],
                            startPoint: .topLeading, endPoint: .bottomTrailing
                        ),
                        lineWidth: max(width * 0.012, 1)
                    )
            }
            .offset(y: width * 0.04)

            // Twin metallic spiral rings at top
            HStack(spacing: width * 0.34) {
                calendarRing(width: width)
                calendarRing(width: width)
            }
        }
        .frame(width: width, height: height + width * 0.08)
        .unifiedShadow(depth: width / 95)
    }

    private func calendarRing(width: CGFloat) -> some View {
        let ringW = width * 0.085
        let ringH = width * 0.17
        return ZStack {
            Circle()
                .fill(Color.black.opacity(0.45))
                .frame(width: ringW * 1.15, height: ringW * 1.15)
                .offset(y: ringH * 0.42)
            Capsule()
                .fill(LinearGradient(
                    colors: [Color(hex: 0xFFFFFF), Color(hex: 0xB8BCC6), Color(hex: 0x5D616B), Color(hex: 0xE2E5EC)],
                    startPoint: .leading, endPoint: .trailing
                ))
                .overlay(Capsule().strokeBorder(.white.opacity(0.6), lineWidth: 0.6))
                .frame(width: ringW, height: ringH)
                .shadow(color: .black.opacity(0.35), radius: 2, y: 2)
        }
    }
}

// MARK: - Holographic CD in Acrylic Jewel Case

/// Iridescent CD disc housed inside a clear frosted acrylic jewel case with
/// conic holographic reflections and diagonal glass glare.
struct CDDiscElementView: View {
    let disc: CDContent
    let width: CGFloat

    private var rainbowStops: [Color] {
        switch disc.style {
        case .holographic:
            [
                Color(hex: 0xE5F4FF), Color(hex: 0xA8E6FF), Color(hex: 0xD6B4FF),
                Color(hex: 0xFFB8DF), Color(hex: 0xFFF3B0), Color(hex: 0xB8FFE0),
                Color(hex: 0xA8E6FF), Color(hex: 0xE5F4FF),
            ]
        case .sunsetChrome:
            [
                Color(hex: 0xFFF0D4), Color(hex: 0xFFB57A), Color(hex: 0xFF7FA8),
                Color(hex: 0xC692FF), Color(hex: 0xFFE3A8), Color(hex: 0xFFF0D4),
            ]
        case .cyberNeon:
            [
                Color(hex: 0x2BD2FF), Color(hex: 0x7A4BFF), Color(hex: 0xFF3CAC),
                Color(hex: 0x2BD2FF), Color(hex: 0xC4FFFB), Color(hex: 0x2BD2FF),
            ]
        }
    }

    var body: some View {
        let corner = width * 0.14
        let discSize = width * 0.84
        ZStack {
            // Clear frosted acrylic jewel case base
            RoundedRectangle(cornerRadius: corner, style: .continuous)
                .fill(LinearGradient(
                    colors: [.white.opacity(0.42), .white.opacity(0.18), Color(hex: 0xA8CBE0).opacity(0.28)],
                    startPoint: .topLeading, endPoint: .bottomTrailing
                ))
                .overlay {
                    RoundedRectangle(cornerRadius: corner, style: .continuous)
                        .strokeBorder(
                            LinearGradient(
                                colors: [.white.opacity(0.9), .white.opacity(0.25), .black.opacity(0.22)],
                                startPoint: .topLeading, endPoint: .bottomTrailing
                            ),
                            lineWidth: max(width * 0.022, 1.5)
                        )
                }

            // Holographic CD disc inside
            ZStack {
                Circle()
                    .fill(AngularGradient(colors: rainbowStops, center: .center, angle: .degrees(-25)))
                    .overlay {
                        Circle()
                            .fill(AngularGradient(
                                colors: [.white.opacity(0.55), .clear, .white.opacity(0.35), .clear, .white.opacity(0.55)],
                                center: .center, angle: .degrees(35)
                            ))
                            .blendMode(.plusLighter)
                    }
                    .overlay(Circle().strokeBorder(.white.opacity(0.75), lineWidth: max(width * 0.01, 0.8)))
                    .shadow(color: .black.opacity(0.22), radius: width * 0.03, y: width * 0.015)

                // Subtle CD track grooves
                Circle()
                    .strokeBorder(.white.opacity(0.35), lineWidth: 0.6)
                    .frame(width: discSize * 0.68, height: discSize * 0.68)

                // Inner metallic spindle ring
                Circle()
                    .fill(RadialGradient(
                        colors: [.white.opacity(0.9), Color(hex: 0xC8D2DC).opacity(0.85)],
                        center: .topLeading, startRadius: 1, endRadius: discSize * 0.2
                    ))
                    .overlay(Circle().strokeBorder(.black.opacity(0.18), lineWidth: 0.8))
                    .frame(width: discSize * 0.32, height: discSize * 0.32)

                // Center hole
                Circle()
                    .fill(Color.black.opacity(0.28))
                    .overlay(Circle().strokeBorder(.white.opacity(0.65), lineWidth: 0.7))
                    .frame(width: discSize * 0.14, height: discSize * 0.14)
            }
            .frame(width: discSize, height: discSize)

            // Diagonal glass cover glare across the whole acrylic case
            LinearGradient(
                colors: [.white.opacity(0.45), .white.opacity(0.06), .clear, .white.opacity(0.2)],
                startPoint: .topLeading, endPoint: .bottomTrailing
            )
            .clipShape(RoundedRectangle(cornerRadius: corner, style: .continuous))
            .allowsHitTesting(false)
        }
        .frame(width: width, height: width)
        .unifiedShadow(depth: width / 85)
    }
}

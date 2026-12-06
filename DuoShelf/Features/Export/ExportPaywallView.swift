import StoreKit
import SwiftUI
import ThemeCanvasCore

/// Paywall shown only when saving a work that uses Pro skins, Pro stickers,
/// or Live Photo export. Includes StoreKit 2 lifetime purchase, Restore Purchases,
/// official Apple Offer Codes redemption, and a friendly free-skin fallback.
struct ExportPaywallView: View {
    @Environment(StoreKitEntitlementManager.self) private var entitlements
    let onUnlocked: () -> Void
    let onUseFree: () -> Void

    @State private var showOfferCodeSheet = false

    var body: some View {
        VStack(spacing: 16) {
            heroCard

            VStack(spacing: 12) {
                PaywallBenefitRow(
                    symbol: "paintpalette.fill",
                    title: "All 6 cabinet skins",
                    subtitle: "24K Gold, Clear Acrylic, Matte Black & Cyber Gradient"
                )
                PaywallBenefitRow(
                    symbol: "livephoto",
                    title: "Live wallpapers with light sweeps",
                    subtitle: "Smooth 60fps per-skin wake animation with zero jump"
                )
                PaywallBenefitRow(
                    symbol: "sparkles",
                    title: "Pro stickers and every future theme pack",
                    subtitle: "Collectible figurines unlocked across all works"
                )
            }
            .padding(16)
            .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(.white.opacity(0.05)))
            .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).strokeBorder(.white.opacity(0.1), lineWidth: 0.75))

            if let error = entitlements.errorMessage {
                Text(error)
                    .font(.caption)
                    .foregroundStyle(Color(hex: 0xFF8A80))
                    .multilineTextAlignment(.center)
            }

            Spacer()

            VStack(spacing: 10) {
                Button {
                    Task {
                        if await entitlements.purchase() {
                            onUnlocked()
                        }
                    }
                } label: {
                    HStack(spacing: 8) {
                        if entitlements.isBusy {
                            ProgressView().tint(Color(hex: 0x161108))
                        }
                        Text("Unlock Pro · \(entitlements.formattedPrice)")
                            .font(.headline.weight(.semibold))
                            .foregroundStyle(Color(hex: 0x161108))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(
                        RoundedRectangle(cornerRadius: 16, style: .continuous).fill(
                            LinearGradient(
                                colors: [Color(hex: 0xF8E096), Color(hex: 0xD9A43B)],
                                startPoint: .topLeading, endPoint: .bottomTrailing
                            )
                        )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .strokeBorder(Color(hex: 0xFFF2C6).opacity(0.45), lineWidth: 0.75)
                    )
                }
                .buttonStyle(.plain)
                .disabled(entitlements.isBusy)
                .accessibilityIdentifier("paywall.unlock")

                HStack(spacing: 20) {
                    Button("Restore Purchases") {
                        Task {
                            await entitlements.restore()
                            if entitlements.isPro { onUnlocked() }
                        }
                    }
                    .disabled(entitlements.isBusy)

                    Text("·").foregroundStyle(.white.opacity(0.3))

                    Button("Redeem Code") {
                        showOfferCodeSheet = true
                    }
                    .disabled(entitlements.isBusy)
                }
                .font(.caption.weight(.medium))
                .foregroundStyle(.white.opacity(0.68))

                Button("Use free skin and save still images", action: onUseFree)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.white.opacity(0.9))
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(Capsule().fill(.white.opacity(0.08)))
                    .accessibilityIdentifier("paywall.useFree")
            }
        }
        .padding(18)
        .offerCodeRedemption(isPresented: $showOfferCodeSheet) { _ in
            Task {
                await entitlements.refreshEntitlements()
                if entitlements.isPro { onUnlocked() }
            }
        }
        .task {
            if entitlements.product == nil {
                await entitlements.loadProduct()
            }
        }
    }

    private var heroCard: some View {
        VStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(RadialGradient(
                        colors: [Color(hex: 0xF3D27A).opacity(0.38), .clear],
                        center: .center, startRadius: 6, endRadius: 56
                    ))
                    .frame(width: 112, height: 112)
                Circle()
                    .fill(LinearGradient(
                        colors: [Color(hex: 0x3A2F18), Color(hex: 0x1E1910)],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    ))
                    .frame(width: 72, height: 72)
                    .overlay(Circle().strokeBorder(Color(hex: 0xF3D27A).opacity(0.65), lineWidth: 1.5))
                Image(systemName: "crown.fill")
                    .font(.system(size: 32, weight: .semibold))
                    .foregroundStyle(LinearGradient(
                        colors: [Color(hex: 0xFFF2C6), Color(hex: 0xD9A43B)],
                        startPoint: .top, endPoint: .bottom
                    ))
            }

            VStack(spacing: 6) {
                Text("Unlock everything, once and forever")
                    .font(.title3.bold())
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                Text("One-time purchase · No subscription")
                    .font(.caption.weight(.medium))
                    .foregroundStyle(Color(hex: 0xF3D27A))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Capsule().fill(Color(hex: 0xF3D27A).opacity(0.14)))
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .padding(.horizontal, 16)
        .background(RoundedRectangle(cornerRadius: 24, style: .continuous).fill(
            LinearGradient(colors: [Color(hex: 0x262117), Color(hex: 0x1A1815)], startPoint: .top, endPoint: .bottom)
        ))
        .overlay(RoundedRectangle(cornerRadius: 24, style: .continuous).strokeBorder(Color(hex: 0xF3D27A).opacity(0.28), lineWidth: 1))
    }
}

private struct PaywallBenefitRow: View {
    let symbol: String
    let title: LocalizedStringKey
    let subtitle: LocalizedStringKey

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(Color(hex: 0xF3D27A).opacity(0.14))
                    .frame(width: 34, height: 34)
                Image(systemName: symbol)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color(hex: 0xF3D27A))
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.subheadline.weight(.semibold)).foregroundStyle(.white)
                Text(subtitle).font(.caption2).foregroundStyle(.white.opacity(0.55))
            }
            Spacer(minLength: 0)
        }
    }
}

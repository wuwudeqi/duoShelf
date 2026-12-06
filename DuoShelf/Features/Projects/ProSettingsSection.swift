import StoreKit
import SwiftUI
import ThemeCanvasCore

/// Standalone Pro membership, Offer Code redemption, Restore Purchases, and
/// Privacy Policy / Technical Support links inside `ProjectsSheet`.
struct ProSettingsSection: View {
    @Environment(StoreKitEntitlementManager.self) private var entitlements
    @State private var showOfferCodeSheet = false
    @State private var showPaywallSheet = false

    private static let privacyURL = URL(string: "https://duoshelf.app/privacy.html")!
    private static let supportURL = URL(string: "https://duoshelf.app/support.html")!

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Pro & Settings")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.white.opacity(0.55))
                .textCase(.uppercase)
                .padding(.horizontal, 4)

            proStatusCard

            VStack(spacing: 0) {
                Button {
                    showOfferCodeSheet = true
                } label: {
                    settingsRow(
                        icon: "giftcard.fill",
                        tint: Color(hex: 0xF3D27A),
                        title: "Redeem Offer Code"
                    )
                }
                .buttonStyle(.plain)
                .disabled(entitlements.isBusy)
                .accessibilityIdentifier("settings.redeemOfferCode")

                Divider().overlay(.white.opacity(0.08)).padding(.leading, 46)

                Button {
                    Task { await entitlements.restore() }
                } label: {
                    HStack(spacing: 12) {
                        settingsRow(
                            icon: "arrow.clockwise.circle.fill",
                            tint: Color(hex: 0x5CE6FF),
                            title: "Restore Purchases"
                        )
                        if entitlements.isBusy {
                            ProgressView()
                                .scaleEffect(0.8)
                                .tint(.white)
                                .padding(.trailing, 14)
                        }
                    }
                }
                .buttonStyle(.plain)
                .disabled(entitlements.isBusy)
                .accessibilityIdentifier("settings.restorePurchases")

                Divider().overlay(.white.opacity(0.08)).padding(.leading, 46)

                Link(destination: Self.privacyURL) {
                    settingsRow(
                        icon: "hand.raised.fill",
                        tint: Color(hex: 0x8CE99A),
                        title: "Privacy Policy",
                        trailingSymbol: "arrow.up.right"
                    )
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("settings.privacyPolicy")

                Divider().overlay(.white.opacity(0.08)).padding(.leading, 46)

                Link(destination: Self.supportURL) {
                    settingsRow(
                        icon: "questionmark.circle.fill",
                        tint: Color(hex: 0xB197FC),
                        title: "Technical Support",
                        trailingSymbol: "arrow.up.right"
                    )
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("settings.technicalSupport")
            }
            .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(.white.opacity(0.05)))
            .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).strokeBorder(.white.opacity(0.1), lineWidth: 0.75))

            if let error = entitlements.errorMessage {
                Text(error)
                    .font(.caption2)
                    .foregroundStyle(Color(hex: 0xFF8A80))
                    .padding(.horizontal, 4)
            }
        }
        .offerCodeRedemption(isPresented: $showOfferCodeSheet) { _ in
            Task { await entitlements.refreshEntitlements() }
        }
        .sheet(isPresented: $showPaywallSheet) {
            NavigationStack {
                ExportPaywallView(
                    onUnlocked: { showPaywallSheet = false },
                    onUseFree: { showPaywallSheet = false }
                )
                .background(Color(hex: 0x141417).ignoresSafeArea())
                .navigationTitle("DuoShelf Pro")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Close") { showPaywallSheet = false }
                    }
                }
            }
            .preferredColorScheme(.dark)
        }
    }

    private var proStatusCard: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(Color(hex: 0xF3D27A).opacity(0.16))
                    .frame(width: 44, height: 44)
                Image(systemName: "crown.fill")
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(Color(hex: 0xF3D27A))
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(entitlements.isPro ? "DuoShelf Pro Active" : "DuoShelf Pro")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(.white)
                Text(
                    entitlements.isPro
                        ? "All skins, Live Photos & ThemePacks unlocked"
                        : "One-time purchase · No subscription"
                )
                .font(.caption2)
                .foregroundStyle(.white.opacity(0.62))
            }

            Spacer(minLength: 4)

            if entitlements.isPro {
                Image(systemName: "checkmark.seal.fill")
                    .font(.title3)
                    .foregroundStyle(Color(hex: 0x4CD964))
            } else {
                Button {
                    showPaywallSheet = true
                } label: {
                    Text(verbatim: entitlements.formattedPrice)
                        .font(.caption.weight(.bold))
                        .foregroundStyle(Color(hex: 0x161108))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 7)
                        .background(
                            Capsule().fill(
                                LinearGradient(
                                    colors: [Color(hex: 0xF8E096), Color(hex: 0xD9A43B)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                        )
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("settings.upgradePro")
            }
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(LinearGradient(colors: [Color(hex: 0x262117), Color(hex: 0x1A1815)], startPoint: .top, endPoint: .bottom))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .strokeBorder(Color(hex: 0xF3D27A).opacity(0.32), lineWidth: 0.9)
        )
    }

    private func settingsRow(
        icon: String,
        tint: Color,
        title: LocalizedStringKey,
        trailingSymbol: String = "chevron.right"
    ) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(tint)
                .frame(width: 24)
            Text(title)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.white)
            Spacer()
            Image(systemName: trailingSymbol)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.white.opacity(0.38))
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 13)
        .contentShape(Rectangle())
    }
}

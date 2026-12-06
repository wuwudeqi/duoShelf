import Foundation
import Observation
import os
import StoreKit
import ThemeCanvasCore

/// On-device StoreKit 2 manager for DuoShelf Pro (non-consumable lifetime unlock)
/// and official Apple Offer Codes redemption. Zero third-party dependencies or backend.
@MainActor
@Observable
final class StoreKitEntitlementManager: EntitlementService {
    static let lifetimeProductID = "app.duoshelf.pro.lifetime"

    private(set) var isPro = false
    private(set) var product: Product?
    private(set) var isBusy = false
    var errorMessage: String?

    private var updatesTask: Task<Void, Never>?
    private let logger = Logger(subsystem: "app.duoshelf", category: "StoreKit")

    var formattedPrice: String {
        product?.displayPrice ?? Self.fallbackPrice(for: .current)
    }

    /// Locale-aware regional fallback price shown before StoreKit products finish loading.
    static func fallbackPrice(for locale: Locale = .current) -> String {
        if let regionID = locale.region?.identifier.uppercased() {
            switch regionID {
            case "CN": return "¥18"
            case "TW": return "NT$90"
            case "JP": return "¥480"
            case "KR": return "₩4,400"
            default: return "$2.99"
            }
        }
        let langCode = locale.language.languageCode?.identifier.lowercased()
        let scriptCode = locale.language.script?.identifier
        switch langCode {
        case "zh":
            return scriptCode == "Hant" ? "NT$90" : "¥18"
        case "ja":
            return "¥480"
        case "ko":
            return "₩4,400"
        default:
            return "$2.99"
        }
    }

    init() {
        #if DEBUG
        if ProcessInfo.processInfo.arguments.contains("-DuoShelfUnlockPro") {
            isPro = true
        }
        #endif
    }

    func start() async {
        if updatesTask == nil {
            updatesTask = Task { [weak self] in
                for await result in Transaction.updates {
                    guard let self else { return }
                    await self.handle(verification: result)
                }
            }
        }
        await refreshEntitlements()
        await loadProduct()
    }

    nonisolated func isProUnlocked() async -> Bool {
        await MainActor.run { isPro }
    }

    func loadProduct() async {
        do {
            let products = try await Product.products(for: [Self.lifetimeProductID])
            product = products.first
        } catch {
            logger.error("Failed to fetch StoreKit product: \(error.localizedDescription)")
        }
    }

    func refreshEntitlements() async {
        #if DEBUG
        if ProcessInfo.processInfo.arguments.contains("-DuoShelfUnlockPro") {
            isPro = true
            return
        }
        #endif
        var unlocked = false
        for await result in Transaction.currentEntitlements {
            if case let .verified(transaction) = result,
               transaction.productID == Self.lifetimeProductID,
               transaction.revocationDate == nil {
                unlocked = true
            }
        }
        isPro = unlocked
    }

    func purchase() async -> Bool {
        isBusy = true
        errorMessage = nil
        defer { isBusy = false }

        if product == nil {
            await loadProduct()
        }
        guard let product else {
            errorMessage = String(localized: "Unable to connect to the App Store right now. Please try again.")
            return false
        }

        do {
            let result = try await product.purchase()
            switch result {
            case let .success(verification):
                await handle(verification: verification)
                return isPro
            case .userCancelled:
                return false
            case .pending:
                errorMessage = String(localized: "Purchase is pending approval.")
                return false
            @unknown default:
                return false
            }
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    func restore() async {
        isBusy = true
        errorMessage = nil
        defer { isBusy = false }
        do {
            try await AppStore.sync()
            await refreshEntitlements()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func handle(verification: VerificationResult<StoreKit.Transaction>) async {
        guard case let .verified(transaction) = verification else { return }
        if transaction.productID == Self.lifetimeProductID {
            isPro = transaction.revocationDate == nil
        }
        await transaction.finish()
    }
}

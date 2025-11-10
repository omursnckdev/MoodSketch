import Foundation
import RevenueCat
import SwiftUI

enum SubscriptionTier: String, CaseIterable {
    case free = "free"
    case premium = "premium_monthly"
    case premiumYearly = "premium_yearly"

    var displayName: String {
        switch self {
        case .free: return "Free"
        case .premium: return "Premium Monthly"
        case .premiumYearly: return "Premium Yearly"
        }
    }

    var price: String {
        switch self {
        case .free: return "Free"
        case .premium: return "$9.99/month"
        case .premiumYearly: return "$99.99/year"
        }
    }
}

@MainActor
class SubscriptionService: ObservableObject {
    @Published var isPremium = false
    @Published var currentOffering: Offering?
    @Published var availablePackages: [Package] = []
    @Published var errorMessage: String?
    @Published var isLoading = false

    static let shared = SubscriptionService()

    private init() {
        configureRevenueCat()
    }

    private func configureRevenueCat() {
        // Configure RevenueCat with your API key
        // Replace "YOUR_REVENUECAT_API_KEY" with your actual key
        Purchases.logLevel = .debug
        Purchases.configure(withAPIKey: "YOUR_REVENUECAT_API_KEY")

        // Set up customer info listener
        Purchases.shared.getCustomerInfo { [weak self] info, error in
            Task { @MainActor in
                if let error = error {
                    self?.errorMessage = error.localizedDescription
                    return
                }

                self?.isPremium = info?.entitlements.active["premium"] != nil
            }
        }

        // Fetch available offerings
        Task {
            await fetchOfferings()
        }
    }

    // Link user with Firebase Auth
    func setUserId(_ userId: String) {
        Purchases.shared.logIn(userId) { [weak self] info, created, error in
            Task { @MainActor in
                if let error = error {
                    self?.errorMessage = error.localizedDescription
                    return
                }

                self?.isPremium = info?.entitlements.active["premium"] != nil
            }
        }
    }

    // Fetch available offerings
    func fetchOfferings() async {
        isLoading = true

        do {
            let offerings = try await Purchases.shared.offerings()
            self.currentOffering = offerings.current
            self.availablePackages = offerings.current?.availablePackages ?? []
            self.errorMessage = nil
        } catch {
            self.errorMessage = error.localizedDescription
        }

        isLoading = false
    }

    // Purchase a package
    func purchase(_ package: Package) async throws {
        isLoading = true

        do {
            let result = try await Purchases.shared.purchase(package: package)
            self.isPremium = result.customerInfo.entitlements.active["premium"] != nil
            self.errorMessage = nil
        } catch {
            self.errorMessage = error.localizedDescription
            throw error
        }

        isLoading = false
    }

    // Restore purchases
    func restorePurchases() async throws {
        isLoading = true

        do {
            let info = try await Purchases.shared.restorePurchases()
            self.isPremium = info.entitlements.active["premium"] != nil
            self.errorMessage = nil
        } catch {
            self.errorMessage = error.localizedDescription
            throw error
        }

        isLoading = false
    }

    // Check premium features
    var canAccessPremiumFeatures: Bool {
        return isPremium
    }

    var canSaveArtwork: Bool {
        return isPremium
    }

    var canExportHighRes: Bool {
        return isPremium
    }

    var canAccessMultipleStyles: Bool {
        return isPremium
    }

    var canExportNFT: Bool {
        return isPremium
    }

    var canAccessGallery: Bool {
        return true // Gallery available to all, but limited for free users
    }

    // Free tier limitations
    var maxArtworksForFreeTier: Int {
        return 10
    }
}

// Premium Features Model
struct PremiumFeature: Identifiable {
    let id = UUID()
    let icon: String
    let title: String
    let description: String
}

extension SubscriptionService {
    static let premiumFeatures: [PremiumFeature] = [
        PremiumFeature(
            icon: "photo.stack.fill",
            title: "Unlimited Art Gallery",
            description: "Save and access all your artwork anytime"
        ),
        PremiumFeature(
            icon: "paintbrush.pointed.fill",
            title: "Multiple Art Styles",
            description: "Choose from 15+ unique artistic styles"
        ),
        PremiumFeature(
            icon: "arrow.up.forward.square.fill",
            title: "High-Resolution Exports",
            description: "Export artwork in 4K quality (4096x4096)"
        ),
        PremiumFeature(
            icon: "cube.transparent.fill",
            title: "NFT Export",
            description: "Export artwork with NFT-ready metadata"
        ),
        PremiumFeature(
            icon: "square.and.arrow.up.fill",
            title: "Social Media Integration",
            description: "Share directly to Instagram, Twitter & more"
        ),
        PremiumFeature(
            icon: "icloud.fill",
            title: "Cloud Sync",
            description: "Access your artwork across all devices"
        ),
        PremiumFeature(
            icon: "sparkles",
            title: "Priority Generation",
            description: "Faster artwork generation with priority queue"
        ),
        PremiumFeature(
            icon: "heart.fill",
            title: "Support Development",
            description: "Help us build more amazing features"
        )
    ]
}

import SwiftUI
import RevenueCat

struct PaywallView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var subscriptionService = SubscriptionService.shared
    @State private var selectedPackage: Package?
    @State private var isPurchasing = false
    @State private var showSuccess = false

    var body: some View {
        ZStack {
            ScrollView {
                VStack(spacing: 32) {
                    // Header
                    VStack(spacing: 12) {
                        Image(systemName: "crown.fill")
                            .font(.system(size: 60))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [.yellow, .orange],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )

                        Text("Upgrade to Premium")
                            .font(.system(size: 32, weight: .bold))

                        Text("Unlock all features and create unlimited masterpieces")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top, 32)

                    // Features Grid
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 20) {
                        ForEach(SubscriptionService.premiumFeatures) { feature in
                            PremiumFeatureCard(feature: feature)
                        }
                    }
                    .padding(.horizontal)

                    // Subscription Options
                    if !subscriptionService.availablePackages.isEmpty {
                        VStack(spacing: 16) {
                            Text("Choose Your Plan")
                                .font(.title2.bold())

                            ForEach(subscriptionService.availablePackages, id: \.identifier) { package in
                                SubscriptionOptionCard(
                                    package: package,
                                    isSelected: selectedPackage?.identifier == package.identifier
                                ) {
                                    selectedPackage = package
                                }
                            }
                        }
                        .padding(.horizontal)
                    } else if subscriptionService.isLoading {
                        ProgressView()
                            .padding()
                    }

                    // Purchase Button
                    if let selectedPackage = selectedPackage {
                        VStack(spacing: 12) {
                            Button {
                                Task {
                                    isPurchasing = true
                                    try? await subscriptionService.purchase(selectedPackage)
                                    isPurchasing = false
                                    if subscriptionService.isPremium {
                                        showSuccess = true
                                        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                                            dismiss()
                                        }
                                    }
                                }
                            } label: {
                                HStack {
                                    if isPurchasing {
                                        ProgressView()
                                            .tint(.white)
                                    } else {
                                        Text("Start Free Trial")
                                            .fontWeight(.semibold)
                                    }
                                }
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(
                                    LinearGradient(
                                        colors: [.purple, .blue],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .foregroundStyle(.white)
                                .cornerRadius(16)
                            }
                            .disabled(isPurchasing)

                            Button {
                                Task {
                                    try? await subscriptionService.restorePurchases()
                                }
                            } label: {
                                Text("Restore Purchases")
                                    .font(.subheadline)
                                    .foregroundStyle(.purple)
                            }
                        }
                        .padding(.horizontal)
                    }

                    // Terms
                    VStack(spacing: 8) {
                        Text("7-day free trial, then \(selectedPackage?.storeProduct.localizedPriceString ?? "")")
                            .font(.caption)
                            .foregroundStyle(.secondary)

                        Text("Cancel anytime. Terms and Privacy Policy apply.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 32)
                }
            }

            // Close Button
            VStack {
                HStack {
                    Spacer()
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 32))
                            .foregroundStyle(.secondary)
                    }
                    .padding()
                }
                Spacer()
            }

            // Success Overlay
            if showSuccess {
                Color.black.opacity(0.4)
                    .ignoresSafeArea()

                VStack(spacing: 20) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 80))
                        .foregroundStyle(.green)

                    Text("Welcome to Premium!")
                        .font(.title.bold())

                    Text("Enjoy all premium features")
                        .foregroundStyle(.secondary)
                }
                .padding(40)
                .background(.regularMaterial)
                .cornerRadius(20)
            }
        }
    }
}

struct PremiumFeatureCard: View {
    let feature: PremiumFeature

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: feature.icon)
                .font(.system(size: 32))
                .foregroundStyle(.purple)

            Text(feature.title)
                .font(.subheadline.bold())
                .multilineTextAlignment(.center)

            Text(feature.description)
                .font(.caption)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .lineLimit(2)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(16)
    }
}

struct SubscriptionOptionCard: View {
    let package: Package
    let isSelected: Bool
    let onSelect: () -> Void

    var body: some View {
        Button {
            onSelect()
        } label: {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(package.storeProduct.localizedTitle)
                        .font(.headline)
                        .foregroundStyle(.primary)

                    Text(package.storeProduct.localizedDescription)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 4) {
                    Text(package.storeProduct.localizedPriceString)
                        .font(.title3.bold())
                        .foregroundStyle(.primary)

                    if package.packageType == .annual {
                        Text("Best Value")
                            .font(.caption2)
                            .fontWeight(.semibold)
                            .foregroundStyle(.white)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(.green)
                            .cornerRadius(8)
                    }
                }
            }
            .padding()
            .background(
                isSelected ?
                LinearGradient(
                    colors: [.purple.opacity(0.3), .blue.opacity(0.3)],
                    startPoint: .leading,
                    endPoint: .trailing
                ) : LinearGradient(
                    colors: [Color(.secondarySystemBackground), Color(.secondarySystemBackground)],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(isSelected ? Color.purple : Color.clear, lineWidth: 2)
            )
            .cornerRadius(16)
        }
    }
}

// Premium Feature Lock View
struct PremiumLockView: View {
    @State private var showPaywall = false

    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "lock.fill")
                .font(.system(size: 60))
                .foregroundStyle(.purple)

            Text("Premium Feature")
                .font(.title.bold())

            Text("This feature is available for Premium subscribers")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            Button {
                showPaywall = true
            } label: {
                Text("Upgrade to Premium")
                    .fontWeight(.semibold)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(.purple)
                    .foregroundStyle(.white)
                    .cornerRadius(12)
            }
            .padding(.horizontal, 32)
        }
        .padding()
        .sheet(isPresented: $showPaywall) {
            PaywallView()
        }
    }
}

#Preview {
    PaywallView()
}

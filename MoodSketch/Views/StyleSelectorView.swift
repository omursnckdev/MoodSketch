import SwiftUI

struct StyleSelectorView: View {
    @Binding var selectedStyle: ArtStyle
    @Environment(\.dismiss) private var dismiss
    @StateObject private var subscriptionService = SubscriptionService.shared
    @State private var showPaywall = false

    let columns = [
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16)
    ]

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Header
                    VStack(spacing: 8) {
                        Image(systemName: "paintpalette.fill")
                            .font(.system(size: 50))
                            .foregroundStyle(.purple)

                        Text("Choose Your Art Style")
                            .font(.title2.bold())

                        Text("Select how your emotions will be visualized")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding()

                    // Free Styles Section
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Free Styles")
                            .font(.headline)
                            .padding(.horizontal)

                        LazyVGrid(columns: columns, spacing: 16) {
                            ForEach(ArtStyle.allCases.filter { !$0.isPremium }, id: \.self) { style in
                                ArtStyleCard(
                                    style: style,
                                    isSelected: selectedStyle == style,
                                    isLocked: false
                                ) {
                                    selectedStyle = style
                                    dismiss()
                                }
                            }
                        }
                        .padding(.horizontal)
                    }

                    // Premium Styles Section
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("Premium Styles")
                                .font(.headline)

                            Image(systemName: "crown.fill")
                                .foregroundStyle(.yellow)
                        }
                        .padding(.horizontal)

                        LazyVGrid(columns: columns, spacing: 16) {
                            ForEach(ArtStyle.allCases.filter { $0.isPremium }, id: \.self) { style in
                                ArtStyleCard(
                                    style: style,
                                    isSelected: selectedStyle == style,
                                    isLocked: !subscriptionService.isPremium
                                ) {
                                    if subscriptionService.isPremium {
                                        selectedStyle = style
                                        dismiss()
                                    } else {
                                        showPaywall = true
                                    }
                                }
                            }
                        }
                        .padding(.horizontal)

                        if !subscriptionService.isPremium {
                            PremiumUpgradeBanner {
                                showPaywall = true
                            }
                            .padding(.horizontal)
                        }
                    }

                    Spacer(minLength: 32)
                }
                .padding(.top)
            }
            .navigationTitle("Art Styles")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
            .sheet(isPresented: $showPaywall) {
                PaywallView()
            }
        }
    }
}

struct PremiumUpgradeBanner: View {
    let onUpgrade: () -> Void

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Image(systemName: "crown.fill")
                        .foregroundStyle(.yellow)
                    Text("Premium Styles")
                        .font(.subheadline.bold())
                }

                Text("Unlock 12+ additional art styles")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Button("Upgrade") {
                onUpgrade()
            }
            .font(.subheadline.bold())
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(
                LinearGradient(
                    colors: [.purple, .blue],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .foregroundStyle(.white)
            .cornerRadius(8)
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
    }
}

#Preview {
    StyleSelectorView(selectedStyle: .constant(.impressionist))
}

import SwiftUI

struct SocialSharingView: View {
    @Environment(\.dismiss) private var dismiss
    let artwork: Artwork
    let image: UIImage

    @StateObject private var socialService = SocialSharingService.shared
    @StateObject private var subscriptionService = SubscriptionService.shared
    @State private var showPaywall = false
    @State private var isSharing = false
    @State private var shareMessage: String?

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Preview
                    Image(uiImage: image)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .cornerRadius(16)
                        .frame(height: 200)
                        .padding()

                    // Share Platforms
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Share to Social Media")
                            .font(.headline)
                            .padding(.horizontal)

                        LazyVGrid(columns: [
                            GridItem(.flexible()),
                            GridItem(.flexible())
                        ], spacing: 16) {
                            ForEach(SocialPlatform.allCases, id: \.self) { platform in
                                SocialPlatformCard(
                                    platform: platform,
                                    isAvailable: socialService.canOpenPlatform(platform),
                                    isLocked: platform.isPremium && !subscriptionService.isPremium
                                ) {
                                    if platform.isPremium && !subscriptionService.isPremium {
                                        showPaywall = true
                                    } else {
                                        Task {
                                            await shareToPlatform(platform)
                                        }
                                    }
                                }
                            }
                        }
                        .padding(.horizontal)
                    }

                    // Caption Preview
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Instagram Caption Preview")
                            .font(.headline)

                        Text(socialService.generateInstagramCaption(for: artwork))
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .padding()
                            .background(Color(.secondarySystemBackground))
                            .cornerRadius(12)

                        Button {
                            UIPasteboard.general.string = socialService.generateInstagramCaption(for: artwork)
                            shareMessage = "Caption copied to clipboard!"
                        } label: {
                            HStack {
                                Image(systemName: "doc.on.doc")
                                Text("Copy Caption")
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color(.tertiarySystemBackground))
                            .cornerRadius(12)
                        }
                    }
                    .padding(.horizontal)

                    // Story Template
                    if subscriptionService.isPremium {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Instagram Story Template")
                                .font(.headline)

                            if let storyImage = socialService.createStoryImage(artwork: artwork, image: image) {
                                Image(uiImage: storyImage)
                                    .resizable()
                                    .aspectRatio(contentMode: .fit)
                                    .cornerRadius(16)
                                    .frame(height: 300)

                                Button {
                                    UIImageWriteToSavedPhotosAlbum(storyImage, nil, nil, nil)
                                    shareMessage = "Story template saved to Photos!"
                                } label: {
                                    HStack {
                                        Image(systemName: "square.and.arrow.down")
                                        Text("Save Story Template")
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(.purple)
                                    .foregroundStyle(.white)
                                    .cornerRadius(12)
                                }
                            }
                        }
                        .padding(.horizontal)
                    }

                    // Share Message
                    if let message = shareMessage {
                        HStack {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundStyle(.green)
                            Text(message)
                                .font(.subheadline)
                        }
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color(.secondarySystemBackground))
                        .cornerRadius(12)
                        .padding(.horizontal)
                    }

                    // Premium Banner
                    if !subscriptionService.isPremium {
                        VStack(spacing: 12) {
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    HStack {
                                        Image(systemName: "crown.fill")
                                            .foregroundStyle(.yellow)
                                        Text("Unlock All Platforms")
                                            .font(.subheadline.bold())
                                    }

                                    Text("Direct sharing to Instagram, Twitter, and more")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }

                                Spacer()

                                Button("Upgrade") {
                                    showPaywall = true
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
                        }
                        .padding()
                        .background(Color(.secondarySystemBackground))
                        .cornerRadius(12)
                        .padding(.horizontal)
                    }

                    Spacer(minLength: 32)
                }
                .padding(.top)
            }
            .navigationTitle("Share Artwork")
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

    func shareToPlatform(_ platform: SocialPlatform) async {
        isSharing = true
        shareMessage = "Sharing to \(platform.rawValue)..."

        do {
            let text = socialService.generateShareText(for: artwork)

            switch platform {
            case .instagram:
                try await socialService.shareToInstagram(image: image, caption: text)
                shareMessage = "Opening Instagram..."

            case .twitter:
                try await socialService.shareToTwitter(image: image, text: text)
                shareMessage = "Share sheet opened"

            case .messages:
                try await socialService.shareToMessages(image: image, text: text)
                shareMessage = "Share sheet opened"

            case .generic:
                try await socialService.shareGeneric(image: image, text: text)
                shareMessage = "Share sheet opened"

            default:
                // For platforms without direct integration, save to photos and open app
                UIImageWriteToSavedPhotosAlbum(image, nil, nil, nil)
                shareMessage = "Image saved! Opening \(platform.rawValue)..."

                if let scheme = platform.appScheme, let url = URL(string: scheme) {
                    await UIApplication.shared.open(url)
                }
            }
        } catch {
            shareMessage = "Failed to share: \(error.localizedDescription)"
        }

        isSharing = false

        // Clear message after delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
            shareMessage = nil
        }
    }
}

struct SocialPlatformCard: View {
    let platform: SocialPlatform
    let isAvailable: Bool
    let isLocked: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(platform.color.opacity(0.2))
                        .frame(width: 60, height: 60)

                    Image(systemName: platform.icon)
                        .font(.system(size: 28))
                        .foregroundStyle(platform.color)

                    if isLocked {
                        VStack {
                            HStack {
                                Spacer()
                                Image(systemName: "lock.fill")
                                    .font(.caption)
                                    .foregroundStyle(.white)
                                    .padding(4)
                                    .background(.black.opacity(0.6))
                                    .clipShape(Circle())
                            }
                            Spacer()
                        }
                        .frame(width: 60, height: 60)
                    }
                }

                VStack(spacing: 4) {
                    Text(platform.rawValue)
                        .font(.caption.bold())
                        .foregroundStyle(.primary)
                        .multilineTextAlignment(.center)

                    if !isAvailable && platform != .generic {
                        Text("Not Installed")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(Color(.secondarySystemBackground))
            .cornerRadius(12)
            .opacity(isLocked ? 0.7 : 1.0)
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    let sampleArtwork = Artwork(
        emotionInput: "Feeling joyful",
        emotionAnalysis: EmotionAnalysis(
            primaryEmotion: "joyful",
            intensity: 0.9,
            secondaryEmotions: ["happy", "excited"],
            artPrompt: "A vibrant celebration",
            colorPalette: ["#FFD700", "#FF69B4", "#87CEEB"],
            artStyle: "pop art"
        ),
        imageURL: "https://example.com/image.png"
    )

    SocialSharingView(
        artwork: sampleArtwork,
        image: UIImage(systemName: "photo")!
    )
}

import SwiftUI

struct SaveArtworkView: View {
    @Environment(\.dismiss) private var dismiss
    let artwork: Artwork

    @StateObject private var storageService = StorageService.shared
    @StateObject private var subscriptionService = SubscriptionService.shared
    @State private var isSaving = false
    @State private var saveSuccess = false
    @State private var showPaywall = false
    @State private var downloadedImage: UIImage?

    var body: some View {
        NavigationView {
            VStack(spacing: 24) {
                // Preview
                AsyncImage(url: URL(string: artwork.imageURL)) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .cornerRadius(16)
                            .onAppear {
                                // Convert to UIImage for saving
                                if let uiImage = ImageRenderer(content: image).uiImage {
                                    downloadedImage = uiImage
                                }
                            }
                    case .empty:
                        ProgressView()
                    case .failure:
                        Image(systemName: "photo")
                            .foregroundStyle(.secondary)
                    @unknown default:
                        EmptyView()
                    }
                }
                .frame(height: 200)
                .padding()

                if saveSuccess {
                    // Success message
                    VStack(spacing: 12) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 60))
                            .foregroundStyle(.green)

                        Text("Artwork Saved!")
                            .font(.title2.bold())

                        Text("Your artwork has been saved to your gallery")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding()
                } else {
                    VStack(spacing: 16) {
                        // Info
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Save to Gallery")
                                .font(.headline)

                            if !storageService.canSaveArtwork() {
                                HStack {
                                    Image(systemName: "exclamationmark.triangle.fill")
                                        .foregroundStyle(.orange)

                                    VStack(alignment: .leading, spacing: 4) {
                                        Text("Gallery Limit Reached")
                                            .font(.subheadline.bold())

                                        Text("Free users can save up to \(subscriptionService.maxArtworksForFreeTier) artworks. Upgrade to Premium for unlimited storage.")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                }
                                .padding()
                                .background(Color(.secondarySystemBackground))
                                .cornerRadius(12)
                            } else {
                                HStack {
                                    Image(systemName: "info.circle.fill")
                                        .foregroundStyle(.blue)

                                    VStack(alignment: .leading, spacing: 4) {
                                        Text("Your artwork will be saved locally")
                                            .font(.subheadline)

                                        if subscriptionService.isPremium {
                                            Text("Premium: Also synced to cloud")
                                                .font(.caption)
                                                .foregroundStyle(.secondary)
                                        } else {
                                            Text("Free: \(storageService.savedArtworks.count)/\(subscriptionService.maxArtworksForFreeTier) saved")
                                                .font(.caption)
                                                .foregroundStyle(.secondary)
                                        }
                                    }
                                }
                                .padding()
                                .background(Color(.secondarySystemBackground))
                                .cornerRadius(12)
                            }
                        }
                        .padding(.horizontal)

                        // Save Button
                        if storageService.canSaveArtwork() {
                            Button {
                                Task {
                                    await saveArtwork()
                                }
                            } label: {
                                HStack {
                                    if isSaving {
                                        ProgressView()
                                            .tint(.white)
                                    } else {
                                        Image(systemName: "square.and.arrow.down.fill")
                                        Text("Save to Gallery")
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
                                .cornerRadius(12)
                            }
                            .disabled(isSaving)
                            .padding(.horizontal)
                        } else {
                            Button {
                                showPaywall = true
                            } label: {
                                HStack {
                                    Image(systemName: "crown.fill")
                                    Text("Upgrade to Save More")
                                }
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(
                                    LinearGradient(
                                        colors: [.yellow, .orange],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .foregroundStyle(.white)
                                .cornerRadius(12)
                            }
                            .padding(.horizontal)
                        }
                    }
                }

                Spacer()
            }
            .navigationTitle("Save Artwork")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(saveSuccess ? "Done" : "Cancel") {
                        dismiss()
                    }
                }
            }
            .sheet(isPresented: $showPaywall) {
                PaywallView()
            }
        }
    }

    func saveArtwork() async {
        isSaving = true

        do {
            // Download image if not already downloaded
            if downloadedImage == nil {
                let exportService = ExportService.shared
                downloadedImage = try await exportService.downloadImage(from: artwork.imageURL)
            }

            guard let image = downloadedImage else {
                throw StorageError.imageConversionFailed
            }

            // Save locally
            try await storageService.saveArtworkLocally(artwork, image: image)

            saveSuccess = true

            // Auto dismiss after delay
            DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                dismiss()
            }

        } catch {
            print("❌ Error saving artwork: \(error)")
        }

        isSaving = false
    }
}

#Preview {
    let sampleArtwork = Artwork(
        emotionInput: "Feeling happy",
        emotionAnalysis: EmotionAnalysis(
            primaryEmotion: "happy",
            intensity: 0.9,
            secondaryEmotions: ["joyful"],
            artPrompt: "A joyful scene",
            colorPalette: ["#FFD700", "#FF69B4"],
            artStyle: "impressionist"
        ),
        imageURL: "https://example.com/image.png"
    )

    SaveArtworkView(artwork: sampleArtwork)
}

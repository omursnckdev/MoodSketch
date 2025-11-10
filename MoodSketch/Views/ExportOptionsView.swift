import SwiftUI
import UIKit

struct ExportOptionsView: View {
    @Environment(\.dismiss) private var dismiss
    let artwork: Artwork

    @StateObject private var subscriptionService = SubscriptionService.shared
    @StateObject private var exportService = ExportService.shared
    @State private var selectedFormat: ExportFormat = .standard
    @State private var isExporting = false
    @State private var showPaywall = false
    @State private var showShareSheet = false
    @State private var exportedImage: UIImage?
    @State private var exportStatus: String?

    enum ExportFormat: String, CaseIterable {
        case standard = "Standard (1024x1024)"
        case highRes = "High-Res (2048x2048)"
        case ultraHD = "Ultra HD (4096x4096)"
        case nft = "NFT with Metadata"

        var isPremium: Bool {
            switch self {
            case .standard:
                return false
            case .highRes, .ultraHD, .nft:
                return true
            }
        }

        var icon: String {
            switch self {
            case .standard:
                return "photo"
            case .highRes:
                return "photo.fill"
            case .ultraHD:
                return "4k.tv"
            case .nft:
                return "cube.transparent"
            }
        }

        var description: String {
            switch self {
            case .standard:
                return "Perfect for social media"
            case .highRes:
                return "Great for printing and displays"
            case .ultraHD:
                return "Maximum quality for professional use"
            case .nft:
                return "Export with blockchain-ready metadata"
            }
        }
    }

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Preview
                    AsyncImage(url: URL(string: artwork.imageURL)) { phase in
                        switch phase {
                        case .success(let image):
                            image
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .cornerRadius(16)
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

                    // Format Selection
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Export Format")
                            .font(.headline)
                            .padding(.horizontal)

                        ForEach(ExportFormat.allCases, id: \.self) { format in
                            ExportFormatCard(
                                format: format,
                                isSelected: selectedFormat == format,
                                isLocked: format.isPremium && !subscriptionService.isPremium
                            ) {
                                if format.isPremium && !subscriptionService.isPremium {
                                    showPaywall = true
                                } else {
                                    selectedFormat = format
                                }
                            }
                        }
                    }
                    .padding(.horizontal)

                    // Export Status
                    if let status = exportStatus {
                        HStack {
                            if isExporting {
                                ProgressView()
                            } else {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundStyle(.green)
                            }
                            Text(status)
                                .font(.subheadline)
                        }
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color(.secondarySystemBackground))
                        .cornerRadius(12)
                        .padding(.horizontal)
                    }

                    // Export Button
                    Button {
                        Task {
                            await exportArtwork()
                        }
                    } label: {
                        HStack {
                            if isExporting {
                                ProgressView()
                                    .tint(.white)
                            } else {
                                Image(systemName: "arrow.down.circle.fill")
                                Text("Export Artwork")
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
                    .disabled(isExporting)
                    .padding(.horizontal)

                    // Info
                    if selectedFormat == .nft {
                        NFTInfoCard(artwork: artwork)
                            .padding(.horizontal)
                    }

                    Spacer(minLength: 32)
                }
                .padding(.top)
            }
            .navigationTitle("Export Options")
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
            .sheet(isPresented: $showShareSheet) {
                if let image = exportedImage {
                    ShareSheet(items: [image])
                }
            }
        }
    }

    func exportArtwork() async {
        isExporting = true
        exportStatus = "Preparing export..."

        do {
            switch selectedFormat {
            case .standard:
                exportStatus = "Exporting standard resolution..."
                let image = try await exportService.downloadImage(from: artwork.imageURL)
                exportedImage = image
                saveToPhotos(image)

            case .highRes:
                exportStatus = "Generating high-resolution image..."
                let image = try await exportService.generateHighResolution(artwork: artwork, size: 2048)
                exportedImage = image
                saveToPhotos(image)

            case .ultraHD:
                exportStatus = "Generating ultra HD image (this may take a moment)..."
                let image = try await exportService.generateHighResolution(artwork: artwork, size: 4096)
                exportedImage = image
                saveToPhotos(image)

            case .nft:
                exportStatus = "Generating NFT package..."
                try await exportService.exportAsNFT(artwork: artwork)
                exportStatus = "NFT package saved to Files!"
            }

            if selectedFormat != .nft {
                exportStatus = "Saved to Photos!"
            }

            // Show share sheet after a delay
            DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                if exportedImage != nil {
                    showShareSheet = true
                }
            }

        } catch {
            exportStatus = "Export failed: \(error.localizedDescription)"
        }

        isExporting = false
    }

    func saveToPhotos(_ image: UIImage) {
        UIImageWriteToSavedPhotosAlbum(image, nil, nil, nil)
    }
}

struct ExportFormatCard: View {
    let format: ExportOptionsView.ExportFormat
    let isSelected: Bool
    let isLocked: Bool
    let onSelect: () -> Void

    var body: some View {
        Button(action: onSelect) {
            HStack {
                Image(systemName: format.icon)
                    .font(.title2)
                    .foregroundStyle(isSelected ? .purple : .primary)
                    .frame(width: 40)

                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(format.rawValue)
                            .font(.subheadline.bold())

                        if format.isPremium {
                            Image(systemName: "crown.fill")
                                .font(.caption)
                                .foregroundStyle(.yellow)
                        }
                    }

                    Text(format.description)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                if isLocked {
                    Image(systemName: "lock.fill")
                        .foregroundStyle(.secondary)
                } else if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(.purple)
                }
            }
            .padding()
            .background(Color(.secondarySystemBackground))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? Color.purple : Color.clear, lineWidth: 2)
            )
            .cornerRadius(12)
            .opacity(isLocked ? 0.7 : 1.0)
        }
        .buttonStyle(.plain)
    }
}

struct NFTInfoCard: View {
    let artwork: Artwork

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "info.circle.fill")
                    .foregroundStyle(.blue)
                Text("NFT Metadata Preview")
                    .font(.headline)
            }

            VStack(alignment: .leading, spacing: 8) {
                NFTMetadataRow(key: "Name", value: "MoodSketch #\(artwork.id.uuidString.prefix(8))")
                NFTMetadataRow(key: "Emotion", value: artwork.emotionAnalysis.primaryEmotion.capitalized)
                NFTMetadataRow(key: "Intensity", value: String(format: "%.1f", artwork.emotionAnalysis.intensity * 10))
                NFTMetadataRow(key: "Style", value: artwork.emotionAnalysis.artStyle.capitalized)
                NFTMetadataRow(key: "Created", value: artwork.createdAt.formatted(date: .long, time: .omitted))
            }

            Text("Includes: Image file, metadata.json, and attributes for blockchain platforms")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
    }
}

struct NFTMetadataRow: View {
    let key: String
    let value: String

    var body: some View {
        HStack {
            Text(key)
                .font(.caption)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .font(.caption.bold())
        }
    }
}

// Share Sheet
struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(activityItems: items, applicationActivities: nil)
        return controller
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

// Export Service
@MainActor
class ExportService: ObservableObject {
    static let shared = ExportService()

    private init() {}

    func downloadImage(from urlString: String) async throws -> UIImage {
        guard let url = URL(string: urlString) else {
            throw ExportError.invalidURL
        }

        let (data, _) = try await URLSession.shared.data(from: url)

        guard let image = UIImage(data: data) else {
            throw ExportError.imageConversionFailed
        }

        return image
    }

    func generateHighResolution(artwork: Artwork, size: Int) async throws -> UIImage {
        // In a real implementation, you would call DALL-E with higher resolution
        // For now, we'll upscale the existing image
        let originalImage = try await downloadImage(from: artwork.imageURL)

        return try await upscaleImage(originalImage, to: CGSize(width: size, height: size))
    }

    private func upscaleImage(_ image: UIImage, to size: CGSize) async throws -> UIImage {
        let renderer = UIGraphicsImageRenderer(size: size)

        let upscaled = renderer.image { context in
            image.draw(in: CGRect(origin: .zero, size: size))
        }

        return upscaled
    }

    func exportAsNFT(artwork: Artwork) async throws {
        // Download image
        let image = try await downloadImage(from: artwork.imageURL)

        // Generate metadata
        let metadata = generateNFTMetadata(for: artwork)

        // Save to Files
        try saveNFTPackage(image: image, metadata: metadata, artwork: artwork)
    }

    private func generateNFTMetadata(for artwork: Artwork) -> [String: Any] {
        return [
            "name": "MoodSketch #\(artwork.id.uuidString.prefix(8))",
            "description": "An emotional artwork generated from the feeling: \(artwork.emotionInput)",
            "image": "artwork.png",
            "attributes": [
                [
                    "trait_type": "Primary Emotion",
                    "value": artwork.emotionAnalysis.primaryEmotion.capitalized
                ],
                [
                    "trait_type": "Intensity",
                    "value": Int(artwork.emotionAnalysis.intensity * 10)
                ],
                [
                    "trait_type": "Art Style",
                    "value": artwork.emotionAnalysis.artStyle.capitalized
                ],
                [
                    "trait_type": "Color Palette",
                    "value": artwork.emotionAnalysis.colorPalette.joined(separator: ", ")
                ],
                [
                    "trait_type": "Creation Date",
                    "value": artwork.createdAt.formatted(date: .long, time: .omitted)
                ]
            ],
            "external_url": "https://moodsketch.app",
            "background_color": artwork.emotionAnalysis.colorPalette.first?.replacingOccurrences(of: "#", with: "") ?? "000000"
        ]
    }

    private func saveNFTPackage(image: UIImage, metadata: [String: Any], artwork: Artwork) throws {
        let documentsDirectory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let nftDirectory = documentsDirectory.appendingPathComponent("NFT_\(artwork.id.uuidString.prefix(8))")

        // Create directory
        try FileManager.default.createDirectory(at: nftDirectory, withIntermediateDirectories: true)

        // Save image
        if let imageData = image.pngData() {
            let imageURL = nftDirectory.appendingPathComponent("artwork.png")
            try imageData.write(to: imageURL)
        }

        // Save metadata
        let metadataData = try JSONSerialization.data(withJSONObject: metadata, options: .prettyPrinted)
        let metadataURL = nftDirectory.appendingPathComponent("metadata.json")
        try metadataData.write(to: metadataURL)

        // Save README
        let readme = """
        MoodSketch NFT Package
        ======================

        This package contains everything you need to mint this artwork as an NFT:

        1. artwork.png - High-quality image file
        2. metadata.json - NFT metadata following OpenSea standards

        Artwork Details:
        - ID: \(artwork.id.uuidString)
        - Emotion: \(artwork.emotionAnalysis.primaryEmotion.capitalized)
        - Created: \(artwork.createdAt.formatted(date: .long, time: .shortened))

        To mint this NFT:
        1. Upload artwork.png to IPFS
        2. Update the "image" field in metadata.json with the IPFS URL
        3. Upload metadata.json to IPFS
        4. Use the metadata IPFS URL when minting on your chosen platform

        Supported Platforms:
        - OpenSea
        - Rarible
        - Foundation
        - And more!
        """

        let readmeURL = nftDirectory.appendingPathComponent("README.txt")
        try readme.write(to: readmeURL, atomically: true, encoding: .utf8)
    }
}

enum ExportError: Error, LocalizedError {
    case invalidURL
    case imageConversionFailed
    case exportFailed

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid image URL"
        case .imageConversionFailed:
            return "Failed to convert image"
        case .exportFailed:
            return "Failed to export artwork"
        }
    }
}

#Preview {
    let sampleArtwork = Artwork(
        emotionInput: "Feeling peaceful",
        emotionAnalysis: EmotionAnalysis(
            primaryEmotion: "peaceful",
            intensity: 0.8,
            secondaryEmotions: ["calm", "serene"],
            artPrompt: "A serene landscape",
            colorPalette: ["#87CEEB", "#98D8C8", "#FFE4E1"],
            artStyle: "impressionist"
        ),
        imageURL: "https://example.com/image.png"
    )

    ExportOptionsView(artwork: sampleArtwork)
}

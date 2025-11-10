//
//  ArtDisplayView.swift
//  MoodSketch
//
//  Created by Claude AI
//

import SwiftUI

struct ArtDisplayView: View {
    let artwork: Artwork
    @State private var image: UIImage?
    @State private var isLoading = true
    @State private var showShareSheet = false
    let onCreateNew: () -> Void
    var onSave: (() -> Void)? = nil

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Generated Image
                if let image = image {
                    Image(uiImage: image)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .cornerRadius(16)
                        .shadow(radius: 10)
                        .transition(.scale.combined(with: .opacity))
                } else if isLoading {
                    ZStack {
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color(.systemGray6))
                            .aspectRatio(1, contentMode: .fit)

                        ProgressView()
                            .scaleEffect(1.5)
                    }
                }

                // Emotion Analysis Card
                VStack(alignment: .leading, spacing: 16) {
                    Text("Your Emotion")
                        .font(.headline)

                    Text(artwork.emotionInput)
                        .font(.body)
                        .foregroundColor(.secondary)
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color(.systemGray6))
                        .cornerRadius(12)

                    // Analysis Details
                    HStack(spacing: 20) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Primary Emotion")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            Text(artwork.emotionAnalysis.primaryEmotion.capitalized)
                                .font(.subheadline)
                                .fontWeight(.semibold)
                        }

                        Divider()
                            .frame(height: 40)

                        VStack(alignment: .leading, spacing: 4) {
                            Text("Intensity")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            Text("\(Int(artwork.emotionAnalysis.intensity * 100))%")
                                .font(.subheadline)
                                .fontWeight(.semibold)
                        }

                        Divider()
                            .frame(height: 40)

                        VStack(alignment: .leading, spacing: 4) {
                            Text("Style")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            Text(artwork.emotionAnalysis.artStyle.capitalized)
                                .font(.subheadline)
                                .fontWeight(.semibold)
                        }
                    }
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color(.systemGray6))
                    .cornerRadius(12)

                    // Color Palette
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Color Palette")
                            .font(.caption)
                            .foregroundColor(.secondary)

                        HStack(spacing: 8) {
                            ForEach(artwork.emotionAnalysis.colorPalette, id: \.self) { color in
                                Circle()
                                    .fill(Color(hex: color) ?? Color.gray)
                                    .frame(width: 40, height: 40)
                                    .overlay(
                                        Circle()
                                            .stroke(Color.white, lineWidth: 2)
                                    )
                            }
                        }
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                }
                .padding(.horizontal)

                // Action Buttons
                VStack(spacing: 12) {
                    // Save button
                    if let onSave = onSave {
                        Button(action: onSave) {
                            HStack {
                                Image(systemName: "square.and.arrow.down.fill")
                                Text("Save to Gallery")
                                    .fontWeight(.semibold)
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
                            .foregroundColor(.white)
                            .cornerRadius(12)
                        }
                        .disabled(image == nil)
                    }

                    Button(action: {
                        showShareSheet = true
                    }) {
                        HStack {
                            Image(systemName: "square.and.arrow.up")
                            Text("Share Your Art")
                                .fontWeight(.semibold)
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.accentColor)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                    }
                    .disabled(image == nil)

                    Button(action: onCreateNew) {
                        HStack {
                            Image(systemName: "plus.circle.fill")
                            Text("Create New Artwork")
                                .fontWeight(.semibold)
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color(.systemGray6))
                        .foregroundColor(.primary)
                        .cornerRadius(12)
                    }
                }
                .padding(.horizontal)
                .padding(.bottom, 32)
            }
            .padding(.top)
        }
        .navigationTitle("Your Emotion Art")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await loadImage()
        }
        .sheet(isPresented: $showShareSheet) {
            if let image = image {
                ShareSheet(items: [image, artwork.emotionInput])
            }
        }
    }

    private func loadImage() async {
        do {
            let service = ImageGenerationService(apiKey: "") // Will be injected
            let downloadedImage = try await service.downloadImage(from: artwork.imageURL)
            await MainActor.run {
                withAnimation {
                    self.image = downloadedImage
                    self.isLoading = false
                }
            }
        } catch {
            print("❌ Failed to load image: \(error)")
            await MainActor.run {
                self.isLoading = false
            }
        }
    }
}

// MARK: - Share Sheet

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(
            activityItems: items,
            applicationActivities: nil
        )
        return controller
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

// MARK: - Color Extension

extension Color {
    init?(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)

        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            return nil
        }

        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

#Preview {
    NavigationView {
        ArtDisplayView(
            artwork: Artwork(
                emotionInput: "I'm feeling peaceful today",
                emotionAnalysis: EmotionAnalysis(
                    primaryEmotion: "peace",
                    intensity: 0.7,
                    secondaryEmotions: ["calm", "content"],
                    artPrompt: "A serene landscape",
                    colorPalette: ["#87CEEB", "#98FB98", "#FFE4B5"],
                    artStyle: "impressionist"
                ),
                imageURL: "https://example.com/image.jpg"
            ),
            onCreateNew: {}
        )
    }
}

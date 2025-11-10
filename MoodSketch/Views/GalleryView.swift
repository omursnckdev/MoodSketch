import SwiftUI

struct GalleryView: View {
    @StateObject private var storageService = StorageService.shared
    @StateObject private var subscriptionService = SubscriptionService.shared
    @State private var searchText = ""
    @State private var selectedFilter: FilterOption = .all
    @State private var selectedArtwork: Artwork?
    @State private var showPaywall = false

    enum FilterOption: String, CaseIterable {
        case all = "All"
        case recent = "Recent"
        case joyful = "Joyful"
        case melancholy = "Melancholy"
        case anxious = "Anxious"
        case peaceful = "Peaceful"
    }

    var filteredArtworks: [Artwork] {
        var artworks = storageService.savedArtworks

        // Apply search filter
        if !searchText.isEmpty {
            artworks = storageService.searchArtworks(searchText)
        }

        // Apply emotion filter
        switch selectedFilter {
        case .all:
            break
        case .recent:
            artworks = Array(artworks.prefix(20))
        case .joyful, .melancholy, .anxious, .peaceful:
            artworks = artworks.filter {
                $0.emotionAnalysis.primaryEmotion.lowercased().contains(selectedFilter.rawValue.lowercased())
            }
        }

        return artworks
    }

    var body: some View {
        NavigationView {
            ZStack {
                if storageService.savedArtworks.isEmpty {
                    EmptyGalleryView()
                } else {
                    VStack(spacing: 0) {
                        // Search Bar
                        SearchBar(text: $searchText)
                            .padding()

                        // Filter Pills
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                ForEach(FilterOption.allCases, id: \.self) { filter in
                                    FilterPill(
                                        title: filter.rawValue,
                                        isSelected: selectedFilter == filter
                                    ) {
                                        selectedFilter = filter
                                    }
                                }
                            }
                            .padding(.horizontal)
                        }
                        .padding(.bottom, 8)

                        // Gallery Grid
                        ScrollView {
                            LazyVGrid(columns: [
                                GridItem(.flexible(), spacing: 12),
                                GridItem(.flexible(), spacing: 12)
                            ], spacing: 12) {
                                ForEach(filteredArtworks) { artwork in
                                    GalleryThumbnail(artwork: artwork) {
                                        if !subscriptionService.isPremium && storageService.savedArtworks.firstIndex(where: { $0.id == artwork.id })! >= subscriptionService.maxArtworksForFreeTier {
                                            showPaywall = true
                                        } else {
                                            selectedArtwork = artwork
                                        }
                                    }
                                }
                            }
                            .padding()
                        }

                        // Free Tier Limitation Banner
                        if !subscriptionService.isPremium {
                            FreeTierBanner(
                                currentCount: storageService.savedArtworks.count,
                                maxCount: subscriptionService.maxArtworksForFreeTier
                            ) {
                                showPaywall = true
                            }
                        }
                    }
                }
            }
            .navigationTitle("Gallery")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                if !storageService.savedArtworks.isEmpty {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Menu {
                            Button {
                                // Sort by date
                            } label: {
                                Label("Sort by Date", systemImage: "calendar")
                            }

                            Button {
                                // Sort by emotion
                            } label: {
                                Label("Sort by Emotion", systemImage: "face.smiling")
                            }

                            Divider()

                            Button(role: .destructive) {
                                // Delete all
                            } label: {
                                Label("Delete All", systemImage: "trash")
                            }
                        } label: {
                            Image(systemName: "ellipsis.circle")
                        }
                    }
                }
            }
            .sheet(item: $selectedArtwork) { artwork in
                ArtworkDetailView(artwork: artwork)
            }
            .sheet(isPresented: $showPaywall) {
                PaywallView()
            }
        }
    }
}

struct GalleryThumbnail: View {
    let artwork: Artwork
    let onTap: () -> Void

    @StateObject private var storageService = StorageService.shared

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 0) {
                // Image
                Group {
                    if let localPath = artwork.localImagePath,
                       let image = storageService.loadImageFromPath(localPath) {
                        Image(uiImage: image)
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                    } else {
                        AsyncImage(url: URL(string: artwork.imageURL)) { phase in
                            switch phase {
                            case .empty:
                                ProgressView()
                            case .success(let image):
                                image
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                            case .failure:
                                Image(systemName: "photo")
                                    .foregroundStyle(.secondary)
                            @unknown default:
                                EmptyView()
                            }
                        }
                    }
                }
                .frame(height: 180)
                .clipped()

                // Info
                VStack(alignment: .leading, spacing: 4) {
                    Text(artwork.emotionAnalysis.primaryEmotion.capitalized)
                        .font(.subheadline.bold())
                        .foregroundStyle(.primary)

                    Text(artwork.createdAt.formatted(date: .abbreviated, time: .omitted))
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    // Color palette preview
                    HStack(spacing: 2) {
                        ForEach(artwork.emotionAnalysis.colorPalette.prefix(4), id: \.self) { hex in
                            Circle()
                                .fill(Color(hex: hex))
                                .frame(width: 12, height: 12)
                        }
                    }
                }
                .padding(8)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(.secondarySystemBackground))
            }
            .cornerRadius(12)
            .shadow(color: .black.opacity(0.1), radius: 4, y: 2)
        }
        .buttonStyle(.plain)
    }
}

struct ArtworkDetailView: View {
    @Environment(\.dismiss) private var dismiss
    let artwork: Artwork

    @StateObject private var storageService = StorageService.shared
    @StateObject private var subscriptionService = SubscriptionService.shared
    @State private var showShareSheet = false
    @State private var showDeleteConfirmation = false
    @State private var showExportOptions = false

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Image
                    Group {
                        if let localPath = artwork.localImagePath,
                           let image = storageService.loadImageFromPath(localPath) {
                            Image(uiImage: image)
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                        } else {
                            AsyncImage(url: URL(string: artwork.imageURL)) { phase in
                                switch phase {
                                case .empty:
                                    ProgressView()
                                case .success(let image):
                                    image
                                        .resizable()
                                        .aspectRatio(contentMode: .fit)
                                case .failure:
                                    Image(systemName: "photo")
                                        .foregroundStyle(.secondary)
                                @unknown default:
                                    EmptyView()
                                }
                            }
                        }
                    }
                    .cornerRadius(16)
                    .padding()

                    // Emotion Analysis
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Emotion Analysis")
                            .font(.title2.bold())

                        HStack {
                            Text(artwork.emotionAnalysis.primaryEmotion.capitalized)
                                .font(.title3.bold())
                            Spacer()
                            IntensityMeter(intensity: artwork.emotionAnalysis.intensity)
                        }

                        if !artwork.emotionAnalysis.secondaryEmotions.isEmpty {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Secondary Emotions")
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)

                                FlowLayout(spacing: 8) {
                                    ForEach(artwork.emotionAnalysis.secondaryEmotions, id: \.self) { emotion in
                                        Text(emotion.capitalized)
                                            .font(.caption)
                                            .padding(.horizontal, 12)
                                            .padding(.vertical, 6)
                                            .background(Color.purple.opacity(0.2))
                                            .cornerRadius(12)
                                    }
                                }
                            }
                        }

                        Text("Created: \(artwork.createdAt.formatted(date: .long, time: .shortened))")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    .background(Color(.secondarySystemBackground))
                    .cornerRadius(16)
                    .padding(.horizontal)

                    // Art Prompt
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Art Prompt")
                            .font(.headline)
                        Text(artwork.emotionAnalysis.artPrompt)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    .background(Color(.secondarySystemBackground))
                    .cornerRadius(16)
                    .padding(.horizontal)

                    // Color Palette
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Color Palette")
                            .font(.headline)

                        HStack(spacing: 12) {
                            ForEach(artwork.emotionAnalysis.colorPalette, id: \.self) { hex in
                                VStack {
                                    Circle()
                                        .fill(Color(hex: hex))
                                        .frame(width: 40, height: 40)
                                    Text(hex)
                                        .font(.caption2)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    .background(Color(.secondarySystemBackground))
                    .cornerRadius(16)
                    .padding(.horizontal)

                    // Action Buttons
                    VStack(spacing: 12) {
                        Button {
                            showShareSheet = true
                        } label: {
                            Label("Share Artwork", systemImage: "square.and.arrow.up")
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(.blue)
                                .foregroundStyle(.white)
                                .cornerRadius(12)
                        }

                        Button {
                            showExportOptions = true
                        } label: {
                            Label("Export Options", systemImage: "arrow.down.circle")
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(.purple)
                                .foregroundStyle(.white)
                                .cornerRadius(12)
                        }

                        Button(role: .destructive) {
                            showDeleteConfirmation = true
                        } label: {
                            Label("Delete Artwork", systemImage: "trash")
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color(.secondarySystemBackground))
                                .foregroundStyle(.red)
                                .cornerRadius(12)
                        }
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 32)
                }
            }
            .navigationTitle("Artwork Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
            .alert("Delete Artwork", isPresented: $showDeleteConfirmation) {
                Button("Cancel", role: .cancel) { }
                Button("Delete", role: .destructive) {
                    try? storageService.deleteArtwork(artwork)
                    dismiss()
                }
            } message: {
                Text("Are you sure you want to delete this artwork? This action cannot be undone.")
            }
            .sheet(isPresented: $showExportOptions) {
                ExportOptionsView(artwork: artwork)
            }
        }
    }
}

struct EmptyGalleryView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "photo.on.rectangle.angled")
                .font(.system(size: 80))
                .foregroundStyle(.secondary)

            Text("No Artwork Yet")
                .font(.title.bold())

            Text("Create your first emotion artwork to see it here")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
    }
}

struct SearchBar: View {
    @Binding var text: String

    var body: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.secondary)

            TextField("Search artworks...", text: $text)

            if !text.isEmpty {
                Button {
                    text = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(12)
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
    }
}

struct FilterPill: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline.bold())
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(isSelected ? Color.purple : Color(.secondarySystemBackground))
                .foregroundStyle(isSelected ? .white : .primary)
                .cornerRadius(20)
        }
    }
}

struct FreeTierBanner: View {
    let currentCount: Int
    let maxCount: Int
    let onUpgrade: () -> Void

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Free Plan: \(currentCount)/\(maxCount) artworks")
                    .font(.subheadline.bold())

                if currentCount >= maxCount {
                    Text("Upgrade to save unlimited artworks")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            Spacer()

            Button("Upgrade") {
                onUpgrade()
            }
            .font(.subheadline.bold())
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(.purple)
            .foregroundStyle(.white)
            .cornerRadius(8)
        }
        .padding()
        .background(Color(.secondarySystemBackground))
    }
}

struct IntensityMeter: View {
    let intensity: Double

    var body: some View {
        HStack(spacing: 4) {
            ForEach(0..<5) { index in
                RoundedRectangle(cornerRadius: 2)
                    .fill(index < Int(intensity * 5) ? Color.purple : Color.gray.opacity(0.3))
                    .frame(width: 6, height: 20)
            }
        }
    }
}

// Flow Layout for wrapping tags
struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = FlowResult(in: proposal.replacingUnspecifiedDimensions().width, subviews: subviews, spacing: spacing)
        return result.size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = FlowResult(in: bounds.width, subviews: subviews, spacing: spacing)
        for (index, subview) in subviews.enumerated() {
            subview.place(at: CGPoint(x: bounds.minX + result.positions[index].x, y: bounds.minY + result.positions[index].y), proposal: .unspecified)
        }
    }

    struct FlowResult {
        var size: CGSize = .zero
        var positions: [CGPoint] = []

        init(in maxWidth: CGFloat, subviews: Subviews, spacing: CGFloat) {
            var x: CGFloat = 0
            var y: CGFloat = 0
            var lineHeight: CGFloat = 0

            for subview in subviews {
                let size = subview.sizeThatFits(.unspecified)

                if x + size.width > maxWidth && x > 0 {
                    x = 0
                    y += lineHeight + spacing
                    lineHeight = 0
                }

                positions.append(CGPoint(x: x, y: y))
                lineHeight = max(lineHeight, size.height)
                x += size.width + spacing
            }

            self.size = CGSize(width: maxWidth, height: y + lineHeight)
        }
    }
}

// Color extension for hex
extension Color {
    init(hex: String) {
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
            (a, r, g, b) = (255, 0, 0, 0)
        }

        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

#Preview {
    GalleryView()
}

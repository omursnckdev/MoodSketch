import Foundation
import SwiftUI
import FirebaseFirestore
import FirebaseStorage

@MainActor
class StorageService: ObservableObject {
    @Published var savedArtworks: [Artwork] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    static let shared = StorageService()

    private let db = Firestore.firestore()
    private let storage = Storage.storage()
    private let userDefaults = UserDefaults.standard
    private let localStorageKey = "savedArtworks"

    private init() {
        loadLocalArtworks()
    }

    // MARK: - Local Storage

    func saveArtworkLocally(_ artwork: Artwork, image: UIImage) async throws {
        // Save image to local storage
        let imagePath = try saveImageToDocuments(image, artworkId: artwork.id.uuidString)

        // Create updated artwork with local path
        var localArtwork = artwork
        localArtwork.localImagePath = imagePath

        // Add to saved artworks
        savedArtworks.insert(localArtwork, at: 0)

        // Persist to UserDefaults
        saveToUserDefaults()

        // Sync to Firebase if user is premium
        if SubscriptionService.shared.isPremium,
           let userId = FirebaseAuthService.shared.userId {
            try await syncToFirebase(localArtwork, image: image, userId: userId)
        }
    }

    func deleteArtwork(_ artwork: Artwork) throws {
        // Remove from array
        savedArtworks.removeAll { $0.id == artwork.id }

        // Delete local image
        if let localPath = artwork.localImagePath {
            try? FileManager.default.removeItem(at: URL(fileURLWithPath: localPath))
        }

        // Save updated array
        saveToUserDefaults()

        // Delete from Firebase if premium
        if SubscriptionService.shared.isPremium,
           let userId = FirebaseAuthService.shared.userId {
            Task {
                try? await deleteFromFirebase(artwork.id.uuidString, userId: userId)
            }
        }
    }

    private func saveImageToDocuments(_ image: UIImage, artworkId: String) throws -> String {
        guard let imageData = image.jpegData(compressionQuality: 0.8) else {
            throw StorageError.imageConversionFailed
        }

        let documentsDirectory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let imageURL = documentsDirectory.appendingPathComponent("\(artworkId).jpg")

        try imageData.write(to: imageURL)
        return imageURL.path
    }

    func loadImageFromPath(_ path: String) -> UIImage? {
        let url = URL(fileURLWithPath: path)
        guard let imageData = try? Data(contentsOf: url) else { return nil }
        return UIImage(data: imageData)
    }

    private func loadLocalArtworks() {
        guard let data = userDefaults.data(forKey: localStorageKey),
              let artworks = try? JSONDecoder().decode([Artwork].self, from: data) else {
            return
        }

        savedArtworks = artworks
    }

    private func saveToUserDefaults() {
        guard let data = try? JSONEncoder().encode(savedArtworks) else { return }
        userDefaults.set(data, forKey: localStorageKey)
    }

    // MARK: - Firebase Sync

    func syncToFirebase(_ artwork: Artwork, image: UIImage, userId: String) async throws {
        // Upload image to Firebase Storage
        let imageURL = try await uploadImageToStorage(image, artworkId: artwork.id.uuidString, userId: userId)

        // Save artwork metadata to Firestore
        var cloudArtwork = artwork
        cloudArtwork.cloudImageURL = imageURL

        let artworkData: [String: Any] = [
            "id": artwork.id.uuidString,
            "emotionInput": artwork.emotionInput,
            "imageURL": artwork.imageURL,
            "cloudImageURL": imageURL,
            "createdAt": Timestamp(date: artwork.createdAt),
            "emotionAnalysis": [
                "primaryEmotion": artwork.emotionAnalysis.primaryEmotion,
                "intensity": artwork.emotionAnalysis.intensity,
                "secondaryEmotions": artwork.emotionAnalysis.secondaryEmotions,
                "artPrompt": artwork.emotionAnalysis.artPrompt,
                "colorPalette": artwork.emotionAnalysis.colorPalette,
                "artStyle": artwork.emotionAnalysis.artStyle
            ]
        ]

        try await db.collection("users").document(userId).collection("artworks").document(artwork.id.uuidString).setData(artworkData)
    }

    private func uploadImageToStorage(_ image: UIImage, artworkId: String, userId: String) async throws -> String {
        guard let imageData = image.jpegData(compressionQuality: 0.9) else {
            throw StorageError.imageConversionFailed
        }

        let storageRef = storage.reference().child("users/\(userId)/artworks/\(artworkId).jpg")

        _ = try await storageRef.putDataAsync(imageData)

        let downloadURL = try await storageRef.downloadURL()
        return downloadURL.absoluteString
    }

    func fetchFromFirebase(userId: String) async throws {
        isLoading = true

        let snapshot = try await db.collection("users").document(userId).collection("artworks")
            .order(by: "createdAt", descending: true)
            .getDocuments()

        var cloudArtworks: [Artwork] = []

        for document in snapshot.documents {
            let data = document.data()

            guard let idString = data["id"] as? String,
                  let id = UUID(uuidString: idString),
                  let emotionInput = data["emotionInput"] as? String,
                  let imageURL = data["imageURL"] as? String,
                  let timestamp = data["createdAt"] as? Timestamp,
                  let analysisData = data["emotionAnalysis"] as? [String: Any],
                  let primaryEmotion = analysisData["primaryEmotion"] as? String,
                  let intensity = analysisData["intensity"] as? Double,
                  let secondaryEmotions = analysisData["secondaryEmotions"] as? [String],
                  let artPrompt = analysisData["artPrompt"] as? String,
                  let colorPalette = analysisData["colorPalette"] as? [String],
                  let artStyle = analysisData["artStyle"] as? String else {
                continue
            }

            let emotionAnalysis = EmotionAnalysis(
                primaryEmotion: primaryEmotion,
                intensity: intensity,
                secondaryEmotions: secondaryEmotions,
                artPrompt: artPrompt,
                colorPalette: colorPalette,
                artStyle: artStyle
            )

            var artwork = Artwork(
                id: id,
                emotionInput: emotionInput,
                emotionAnalysis: emotionAnalysis,
                imageURL: imageURL,
                createdAt: timestamp.dateValue()
            )

            artwork.cloudImageURL = data["cloudImageURL"] as? String

            cloudArtworks.append(artwork)
        }

        // Merge with local artworks (prefer cloud versions)
        let localIds = Set(savedArtworks.map { $0.id })
        let cloudIds = Set(cloudArtworks.map { $0.id })

        // Keep local artworks not in cloud
        let localOnly = savedArtworks.filter { !cloudIds.contains($0.id) }

        // Combine and sort
        savedArtworks = (cloudArtworks + localOnly).sorted { $0.createdAt > $1.createdAt }

        saveToUserDefaults()
        isLoading = false
    }

    private func deleteFromFirebase(_ artworkId: String, userId: String) async throws {
        // Delete from Firestore
        try await db.collection("users").document(userId).collection("artworks").document(artworkId).delete()

        // Delete from Storage
        let storageRef = storage.reference().child("users/\(userId)/artworks/\(artworkId).jpg")
        try await storageRef.delete()
    }

    // MARK: - Gallery Management

    var recentArtworks: [Artwork] {
        return Array(savedArtworks.prefix(20))
    }

    func filterByEmotion(_ emotion: String) -> [Artwork] {
        return savedArtworks.filter { $0.emotionAnalysis.primaryEmotion.lowercased() == emotion.lowercased() }
    }

    func filterByDateRange(from: Date, to: Date) -> [Artwork] {
        return savedArtworks.filter { $0.createdAt >= from && $0.createdAt <= to }
    }

    func searchArtworks(_ query: String) -> [Artwork] {
        let lowercasedQuery = query.lowercased()
        return savedArtworks.filter {
            $0.emotionInput.lowercased().contains(lowercasedQuery) ||
            $0.emotionAnalysis.primaryEmotion.lowercased().contains(lowercasedQuery) ||
            $0.emotionAnalysis.artStyle.lowercased().contains(lowercasedQuery)
        }
    }

    // Check if user can save more artworks (free tier limit)
    func canSaveArtwork() -> Bool {
        if SubscriptionService.shared.isPremium {
            return true
        }

        return savedArtworks.count < SubscriptionService.shared.maxArtworksForFreeTier
    }
}

enum StorageError: Error, LocalizedError {
    case imageConversionFailed
    case localStorageFailed
    case cloudSyncFailed

    var errorDescription: String? {
        switch self {
        case .imageConversionFailed:
            return "Failed to convert image data"
        case .localStorageFailed:
            return "Failed to save artwork locally"
        case .cloudSyncFailed:
            return "Failed to sync with cloud"
        }
    }
}

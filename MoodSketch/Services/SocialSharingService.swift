import Foundation
import SwiftUI
import UIKit

enum SocialPlatform: String, CaseIterable {
    case instagram = "Instagram"
    case twitter = "Twitter/X"
    case facebook = "Facebook"
    case pinterest = "Pinterest"
    case tiktok = "TikTok"
    case messages = "Messages"
    case generic = "More..."

    var icon: String {
        switch self {
        case .instagram:
            return "camera.circle.fill"
        case .twitter:
            return "bubble.left.and.bubble.right.fill"
        case .facebook:
            return "person.2.circle.fill"
        case .pinterest:
            return "pin.circle.fill"
        case .tiktok:
            return "music.note.circle.fill"
        case .messages:
            return "message.circle.fill"
        case .generic:
            return "square.and.arrow.up.circle.fill"
        }
    }

    var color: Color {
        switch self {
        case .instagram:
            return .purple
        case .twitter:
            return .blue
        case .facebook:
            return .blue
        case .pinterest:
            return .red
        case .tiktok:
            return .black
        case .messages:
            return .green
        case .generic:
            return .gray
        }
    }

    var appScheme: String? {
        switch self {
        case .instagram:
            return "instagram://app"
        case .twitter:
            return "twitter://post"
        case .facebook:
            return "fb://publish/profile"
        case .pinterest:
            return "pinterest://"
        case .tiktok:
            return "snssdk1233://openCamera"
        case .messages:
            return "sms://"
        case .generic:
            return nil
        }
    }

    var isPremium: Bool {
        switch self {
        case .messages, .generic:
            return false
        default:
            return true
        }
    }
}

@MainActor
class SocialSharingService: ObservableObject {
    static let shared = SocialSharingService()

    private init() {}

    func canOpenPlatform(_ platform: SocialPlatform) -> Bool {
        guard let scheme = platform.appScheme else { return true }
        guard let url = URL(string: scheme) else { return false }
        return UIApplication.shared.canOpenURL(url)
    }

    func shareToInstagram(image: UIImage, caption: String) async throws {
        // Save to photos first (required for Instagram)
        UIImageWriteToSavedPhotosAlbum(image, nil, nil, nil)

        // Open Instagram if available
        if let instagramURL = URL(string: "instagram://app") {
            if UIApplication.shared.canOpenURL(instagramURL) {
                await UIApplication.shared.open(instagramURL)
            }
        }
    }

    func shareToTwitter(image: UIImage, text: String) async throws {
        // Twitter/X requires using the share sheet with image and text
        let items: [Any] = [text, image]
        await showShareSheet(items: items)
    }

    func shareToMessages(image: UIImage, text: String) async throws {
        // Use MFMessageComposeViewController or share sheet
        let items: [Any] = [text, image]
        await showShareSheet(items: items)
    }

    func shareGeneric(image: UIImage, text: String) async throws {
        let items: [Any] = [text, image]
        await showShareSheet(items: items)
    }

    private func showShareSheet(items: [Any]) async {
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let rootViewController = windowScene.windows.first?.rootViewController else {
            return
        }

        let activityVC = UIActivityViewController(activityItems: items, applicationActivities: nil)

        // For iPad
        if let popoverController = activityVC.popoverPresentationController {
            popoverController.sourceView = rootViewController.view
            popoverController.sourceRect = CGRect(x: rootViewController.view.bounds.midX,
                                                   y: rootViewController.view.bounds.midY,
                                                   width: 0, height: 0)
            popoverController.permittedArrowDirections = []
        }

        await rootViewController.present(activityVC, animated: true)
    }

    func generateShareText(for artwork: Artwork) -> String {
        let emotion = artwork.emotionAnalysis.primaryEmotion.capitalized
        let style = artwork.emotionAnalysis.artStyle.capitalized

        return """
        🎨 I transformed my emotions into art with MoodSketch!

        Emotion: \(emotion)
        Style: \(style)

        #MoodSketch #EmotionalArt #AIArt #GenerativeArt
        """
    }

    func generateInstagramCaption(for artwork: Artwork) -> String {
        let emotion = artwork.emotionAnalysis.primaryEmotion.capitalized
        let style = artwork.emotionAnalysis.artStyle.capitalized
        let emojis = getEmojisForEmotion(artwork.emotionAnalysis.primaryEmotion)

        return """
        \(emojis) Emotional Art by MoodSketch

        Feeling: \(emotion)
        Art Style: \(style)
        Created: \(artwork.createdAt.formatted(date: .abbreviated, time: .omitted))

        Every emotion tells a story. What's yours?

        #MoodSketch #EmotionalArt #AIArt #GenerativeArt #DigitalArt #\(emotion)Art #\(style) #ArtTherapy #MentalHealthMatters
        """
    }

    private func getEmojisForEmotion(_ emotion: String) -> String {
        switch emotion.lowercased() {
        case "joyful", "happy", "joy":
            return "😊✨🌟"
        case "peaceful", "calm", "serene":
            return "🧘‍♀️🌸🕊️"
        case "melancholy", "sad", "blue":
            return "🌧️💙🌊"
        case "anxious", "worried", "nervous":
            return "😰💭🌀"
        case "loved", "love", "affection":
            return "❤️💖🌹"
        case "angry", "frustrated":
            return "😤🔥💢"
        case "excited", "energetic":
            return "🎉⚡🌈"
        default:
            return "🎨✨💫"
        }
    }

    func createStoryImage(artwork: Artwork, image: UIImage) -> UIImage? {
        // Create Instagram Story sized image (1080x1920)
        let size = CGSize(width: 1080, height: 1920)
        let renderer = UIGraphicsImageRenderer(size: size)

        return renderer.image { context in
            // Background gradient
            let gradient = CGGradient(
                colorsSpace: CGColorSpaceCreateDeviceRGB(),
                colors: [
                    UIColor(Color(hex: artwork.emotionAnalysis.colorPalette.first ?? "#000000")).cgColor,
                    UIColor.black.cgColor
                ] as CFArray,
                locations: [0, 1]
            )!

            context.cgContext.drawLinearGradient(
                gradient,
                start: .zero,
                end: CGPoint(x: 0, y: size.height),
                options: []
            )

            // Draw artwork image
            let imageSize = CGSize(width: 1080, height: 1080)
            let imageY = (size.height - imageSize.height) / 2 - 100
            image.draw(in: CGRect(origin: CGPoint(x: 0, y: imageY), size: imageSize))

            // Add text overlay
            let emotion = artwork.emotionAnalysis.primaryEmotion.capitalized
            let attributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.boldSystemFont(ofSize: 48),
                .foregroundColor: UIColor.white
            ]

            let text = "Feeling: \(emotion)"
            let textSize = text.size(withAttributes: attributes)
            let textX = (size.width - textSize.width) / 2
            let textY = imageY + imageSize.height + 40

            text.draw(at: CGPoint(x: textX, y: textY), withAttributes: attributes)

            // Add branding
            let brandAttributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 24),
                .foregroundColor: UIColor.white.withAlphaComponent(0.8)
            ]

            let brand = "Created with MoodSketch"
            let brandSize = brand.size(withAttributes: brandAttributes)
            let brandX = (size.width - brandSize.width) / 2
            let brandY = size.height - 100

            brand.draw(at: CGPoint(x: brandX, y: brandY), withAttributes: brandAttributes)
        }
    }
}

extension UIViewController {
    func present(_ viewControllerToPresent: UIViewController, animated: Bool) async {
        await withCheckedContinuation { continuation in
            present(viewControllerToPresent, animated: animated) {
                continuation.resume()
            }
        }
    }
}

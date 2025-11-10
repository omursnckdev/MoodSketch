import Foundation
import SwiftUI

enum ArtStyle: String, CaseIterable, Codable {
    case impressionist = "Impressionist"
    case abstract = "Abstract"
    case surrealist = "Surrealist"
    case expressionist = "Expressionist"
    case minimalist = "Minimalist"
    case watercolor = "Watercolor"
    case oilPainting = "Oil Painting"
    case digitalArt = "Digital Art"
    case anime = "Anime"
    case pixelArt = "Pixel Art"
    case steampunk = "Steampunk"
    case cyberpunk = "Cyberpunk"
    case artNouveau = "Art Nouveau"
    case artDeco = "Art Deco"
    case renaissance = "Renaissance"
    case baroque = "Baroque"
    case gothic = "Gothic"
    case popart = "Pop Art"

    var description: String {
        switch self {
        case .impressionist:
            return "Soft brushstrokes capturing light and movement"
        case .abstract:
            return "Non-representational shapes and colors"
        case .surrealist:
            return "Dreamlike imagery and unexpected juxtapositions"
        case .expressionist:
            return "Bold colors expressing emotional experience"
        case .minimalist:
            return "Simple, clean lines with essential elements"
        case .watercolor:
            return "Fluid, translucent washes of color"
        case .oilPainting:
            return "Rich, textured traditional painting style"
        case .digitalArt:
            return "Modern digital illustration techniques"
        case .anime:
            return "Japanese animation-inspired style"
        case .pixelArt:
            return "Retro 8-bit pixel graphics"
        case .steampunk:
            return "Victorian-era industrial aesthetic"
        case .cyberpunk:
            return "Neon-lit futuristic dystopia"
        case .artNouveau:
            return "Organic flowing lines and natural forms"
        case .artDeco:
            return "Geometric patterns and luxurious details"
        case .renaissance:
            return "Classical realism and perspective"
        case .baroque:
            return "Dramatic lighting and rich detail"
        case .gothic:
            return "Dark, mysterious medieval aesthetic"
        case .popart:
            return "Bold colors and popular culture imagery"
        }
    }

    var icon: String {
        switch self {
        case .impressionist:
            return "paintpalette"
        case .abstract:
            return "scribble.variable"
        case .surrealist:
            return "moon.stars"
        case .expressionist:
            return "paintbrush.pointed"
        case .minimalist:
            return "square"
        case .watercolor:
            return "drop"
        case .oilPainting:
            return "paintbrush"
        case .digitalArt:
            return "ipad.and.iphone"
        case .anime:
            return "sparkles"
        case .pixelArt:
            return "grid"
        case .steampunk:
            return "gearshape.2"
        case .cyberpunk:
            return "cpu"
        case .artNouveau:
            return "leaf"
        case .artDeco:
            return "diamond"
        case .renaissance:
            return "building.columns"
        case .baroque:
            return "crown"
        case .gothic:
            return "moon"
        case .popart:
            return "star"
        }
    }

    var gradientColors: [Color] {
        switch self {
        case .impressionist:
            return [.blue, .purple, .pink]
        case .abstract:
            return [.red, .orange, .yellow]
        case .surrealist:
            return [.purple, .blue, .cyan]
        case .expressionist:
            return [.red, .pink, .orange]
        case .minimalist:
            return [.gray, .white]
        case .watercolor:
            return [.blue, .cyan, .mint]
        case .oilPainting:
            return [.brown, .orange, .yellow]
        case .digitalArt:
            return [.purple, .blue, .cyan]
        case .anime:
            return [.pink, .purple, .blue]
        case .pixelArt:
            return [.green, .blue, .purple]
        case .steampunk:
            return [.brown, .orange, .gray]
        case .cyberpunk:
            return [.purple, .pink, .cyan]
        case .artNouveau:
            return [.green, .teal, .mint]
        case .artDeco:
            return [.yellow, .orange, .brown]
        case .renaissance:
            return [.brown, .orange, .yellow]
        case .baroque:
            return [.purple, .red, .orange]
        case .gothic:
            return [.black, .purple, .red]
        case .popart:
            return [.red, .yellow, .blue]
        }
    }

    var isPremium: Bool {
        // First 6 styles are free, rest are premium
        switch self {
        case .impressionist, .abstract, .watercolor, .minimalist, .digitalArt, .expressionist:
            return false
        default:
            return true
        }
    }

    // Get prompt modifier for DALL-E
    var promptModifier: String {
        switch self {
        case .impressionist:
            return "in the style of impressionist painting with visible brushstrokes, soft edges, and emphasis on light"
        case .abstract:
            return "in abstract art style with geometric shapes, bold colors, and non-representational forms"
        case .surrealist:
            return "in surrealist style with dreamlike imagery, unexpected combinations, and symbolic elements"
        case .expressionist:
            return "in expressionist style with bold colors, distorted forms, and emotional intensity"
        case .minimalist:
            return "in minimalist style with clean lines, simple forms, and limited color palette"
        case .watercolor:
            return "in watercolor painting style with soft washes, flowing colors, and translucent layers"
        case .oilPainting:
            return "in traditional oil painting style with rich textures, visible brushwork, and luminous colors"
        case .digitalArt:
            return "in modern digital art style with clean edges, vibrant colors, and contemporary techniques"
        case .anime:
            return "in anime art style with expressive characters, dynamic composition, and Japanese animation aesthetics"
        case .pixelArt:
            return "in pixel art style with retro 8-bit graphics, limited color palette, and blocky forms"
        case .steampunk:
            return "in steampunk style with Victorian-era industrial elements, brass gears, and mechanical details"
        case .cyberpunk:
            return "in cyberpunk style with neon lights, futuristic technology, and dystopian urban atmosphere"
        case .artNouveau:
            return "in Art Nouveau style with flowing organic lines, natural motifs, and decorative elements"
        case .artDeco:
            return "in Art Deco style with geometric patterns, luxurious materials, and streamlined forms"
        case .renaissance:
            return "in Renaissance style with classical realism, perfect perspective, and balanced composition"
        case .baroque:
            return "in Baroque style with dramatic lighting, rich details, and emotional intensity"
        case .gothic:
            return "in Gothic style with dark atmosphere, medieval elements, and mysterious ambiance"
        case .popart:
            return "in Pop Art style with bold colors, graphic elements, and popular culture references"
        }
    }
}

struct ArtStyleCard: View {
    let style: ArtStyle
    let isSelected: Bool
    let isLocked: Bool
    let onSelect: () -> Void

    var body: some View {
        Button(action: onSelect) {
            VStack(spacing: 12) {
                ZStack {
                    // Gradient background
                    LinearGradient(
                        colors: style.gradientColors,
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    .frame(height: 80)

                    // Icon
                    Image(systemName: style.icon)
                        .font(.system(size: 32))
                        .foregroundStyle(.white)

                    // Lock badge
                    if isLocked {
                        VStack {
                            HStack {
                                Spacer()
                                Image(systemName: "lock.fill")
                                    .font(.caption)
                                    .foregroundStyle(.white)
                                    .padding(6)
                                    .background(.black.opacity(0.5))
                                    .cornerRadius(8)
                                    .padding(8)
                            }
                            Spacer()
                        }
                    }
                }
                .cornerRadius(12)

                VStack(spacing: 4) {
                    Text(style.rawValue)
                        .font(.subheadline.bold())
                        .foregroundStyle(.primary)

                    Text(style.description)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                }
            }
            .padding(12)
            .background(Color(.secondarySystemBackground))
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(isSelected ? Color.purple : Color.clear, lineWidth: 3)
            )
            .cornerRadius(16)
            .opacity(isLocked ? 0.7 : 1.0)
        }
        .buttonStyle(.plain)
    }
}

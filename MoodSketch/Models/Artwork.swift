//
//  Artwork.swift
//  MoodSketch
//
//  Created by Claude AI
//

import Foundation
import SwiftUI

struct Artwork: Identifiable, Codable {
    let id: UUID
    let emotionInput: String
    let emotionAnalysis: EmotionAnalysis
    let imageURL: String
    let createdAt: Date
    var localImagePath: String?
    var cloudImageURL: String?

    init(id: UUID = UUID(), emotionInput: String, emotionAnalysis: EmotionAnalysis, imageURL: String, createdAt: Date = Date(), localImagePath: String? = nil, cloudImageURL: String? = nil) {
        self.id = id
        self.emotionInput = emotionInput
        self.emotionAnalysis = emotionAnalysis
        self.imageURL = imageURL
        self.createdAt = createdAt
        self.localImagePath = localImagePath
        self.cloudImageURL = cloudImageURL
    }
}

enum GenerationState {
    case idle
    case analyzingEmotion
    case generatingPrompt
    case creatingArt
    case completed(Artwork)
    case error(String)

    var isLoading: Bool {
        switch self {
        case .analyzingEmotion, .generatingPrompt, .creatingArt:
            return true
        default:
            return false
        }
    }

    var statusMessage: String {
        switch self {
        case .idle:
            return "Ready to create"
        case .analyzingEmotion:
            return "Analyzing your emotions..."
        case .generatingPrompt:
            return "Crafting artistic prompt..."
        case .creatingArt:
            return "Painting your feelings..."
        case .completed:
            return "Your emotion art is ready!"
        case .error(let message):
            return "Error: \(message)"
        }
    }
}

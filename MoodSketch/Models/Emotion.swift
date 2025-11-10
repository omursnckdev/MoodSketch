//
//  Emotion.swift
//  MoodSketch
//
//  Created by Claude AI
//

import Foundation

struct EmotionAnalysis: Codable {
    let primaryEmotion: String
    let intensity: Double // 0.0 - 1.0
    let secondaryEmotions: [String]
    let artPrompt: String
    let colorPalette: [String]
    var artStyle: String

    var description: String {
        """
        Primary Emotion: \(primaryEmotion)
        Intensity: \(Int(intensity * 100))%
        Style: \(artStyle)
        """
    }
}

struct EmotionInput {
    let text: String
    let timestamp: Date

    init(text: String) {
        self.text = text
        self.timestamp = Date()
    }
}

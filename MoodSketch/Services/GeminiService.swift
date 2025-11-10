//
//  GeminiService.swift
//  MoodSketch
//
//  Created by Claude AI
//

import Foundation
import GoogleGenerativeAI

class GeminiService: ObservableObject {
    private var model: GenerativeModel

    init(apiKey: String) {
        self.model = GenerativeModel(name: "gemini-pro", apiKey: apiKey)
    }

    /// Analyzes user's emotion text and generates structured data for art creation
    func analyzeEmotion(_ emotionText: String) async throws -> EmotionAnalysis {
        let prompt = """
        You are an expert emotion analyst and art director. Analyze the following emotion description and provide a detailed analysis for creating meaningful artwork.

        User's emotion: "\(emotionText)"

        Respond ONLY with valid JSON in this exact format:
        {
            "primaryEmotion": "main emotion (e.g., melancholy, joy, anxiety, peace)",
            "intensity": 0.7,
            "secondaryEmotions": ["emotion1", "emotion2"],
            "artPrompt": "detailed artistic prompt that captures the essence of this emotion, including visual elements, composition, and atmosphere",
            "colorPalette": ["color1", "color2", "color3"],
            "artStyle": "artistic style (e.g., impressionist, abstract, surreal, minimalist)"
        }

        Make the artPrompt vivid, emotional, and specific. Include details about mood, lighting, composition, and symbolic elements.
        """

        let response = try await model.generateContent(prompt)

        guard let text = response.text else {
            throw GeminiError.noResponse
        }

        // Extract JSON from response (remove markdown code blocks if present)
        let jsonText = text
            .replacingOccurrences(of: "```json", with: "")
            .replacingOccurrences(of: "```", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)

        guard let data = jsonText.data(using: .utf8) else {
            throw GeminiError.invalidResponse
        }

        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase

        do {
            let analysis = try decoder.decode(EmotionAnalysis.self, from: data)
            return analysis
        } catch {
            print("❌ Decoding error: \(error)")
            print("📝 Response text: \(jsonText)")
            throw GeminiError.decodingFailed(error)
        }
    }

    /// Enhances the art prompt with additional details for better image generation
    func enhancePromptForDallE(_ analysis: EmotionAnalysis) async throws -> String {
        let prompt = """
        Transform this art concept into an optimized DALL-E 3 prompt. Make it more specific, visual, and emotionally evocative.

        Original concept: \(analysis.artPrompt)
        Emotion: \(analysis.primaryEmotion)
        Style: \(analysis.artStyle)
        Colors: \(analysis.colorPalette.joined(separator: ", "))

        Create a single paragraph (max 400 characters) that is highly descriptive and visually detailed. Focus on:
        - Specific visual elements and composition
        - Lighting and atmosphere
        - Emotional tone and mood
        - Artistic style and technique

        Return ONLY the enhanced prompt, no explanations.
        """

        let response = try await model.generateContent(prompt)

        guard let enhancedPrompt = response.text?.trimmingCharacters(in: .whitespacesAndNewlines) else {
            throw GeminiError.noResponse
        }

        return enhancedPrompt
    }
}

enum GeminiError: LocalizedError {
    case noResponse
    case invalidResponse
    case decodingFailed(Error)

    var errorDescription: String? {
        switch self {
        case .noResponse:
            return "No response from Gemini API"
        case .invalidResponse:
            return "Invalid response format from Gemini API"
        case .decodingFailed(let error):
            return "Failed to decode response: \(error.localizedDescription)"
        }
    }
}

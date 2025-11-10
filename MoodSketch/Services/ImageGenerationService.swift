//
//  ImageGenerationService.swift
//  MoodSketch
//
//  Created by Claude AI
//

import Foundation
import UIKit

class ImageGenerationService: ObservableObject {
    private let apiKey: String
    private let endpoint = "https://api.openai.com/v1/images/generations"

    init(apiKey: String) {
        self.apiKey = apiKey
    }

    /// Generates an image using DALL-E 3 based on the enhanced prompt
    func generateImage(prompt: String, size: ImageSize = .square) async throws -> String {
        let requestBody: [String: Any] = [
            "model": "dall-e-3",
            "prompt": prompt,
            "n": 1,
            "size": size.rawValue,
            "quality": "standard",
            "style": "vivid"
        ]

        guard let url = URL(string: endpoint) else {
            throw ImageGenerationError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw ImageGenerationError.invalidResponse
        }

        guard httpResponse.statusCode == 200 else {
            let errorMessage = String(data: data, encoding: .utf8) ?? "Unknown error"
            print("❌ API Error: \(errorMessage)")
            throw ImageGenerationError.apiError(statusCode: httpResponse.statusCode, message: errorMessage)
        }

        let result = try JSONDecoder().decode(DallEResponse.self, from: data)

        guard let imageURL = result.data.first?.url else {
            throw ImageGenerationError.noImageGenerated
        }

        return imageURL
    }

    /// Downloads and caches the generated image
    func downloadImage(from urlString: String) async throws -> UIImage {
        guard let url = URL(string: urlString) else {
            throw ImageGenerationError.invalidURL
        }

        let (data, _) = try await URLSession.shared.data(from: url)

        guard let image = UIImage(data: data) else {
            throw ImageGenerationError.invalidImageData
        }

        return image
    }
}

// MARK: - Models

struct DallEResponse: Codable {
    let created: Int
    let data: [DallEImageData]
}

struct DallEImageData: Codable {
    let url: String
    let revisedPrompt: String?

    enum CodingKeys: String, CodingKey {
        case url
        case revisedPrompt = "revised_prompt"
    }
}

enum ImageSize: String {
    case square = "1024x1024"
    case portrait = "1024x1792"
    case landscape = "1792x1024"
}

enum ImageGenerationError: LocalizedError {
    case invalidURL
    case invalidResponse
    case apiError(statusCode: Int, message: String)
    case noImageGenerated
    case invalidImageData

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL"
        case .invalidResponse:
            return "Invalid response from server"
        case .apiError(let statusCode, let message):
            return "API Error (\(statusCode)): \(message)"
        case .noImageGenerated:
            return "No image was generated"
        case .invalidImageData:
            return "Invalid image data"
        }
    }
}

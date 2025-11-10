//
//  ContentView.swift
//  MoodSketch
//
//  Created by Claude AI
//

import SwiftUI

@MainActor
class MoodSketchViewModel: ObservableObject {
    @Published var emotionText = ""
    @Published var generationState: GenerationState = .idle
    @Published var currentArtwork: Artwork?

    private var geminiService: GeminiService
    private var imageService: ImageGenerationService

    init(geminiAPIKey: String, openAIAPIKey: String) {
        self.geminiService = GeminiService(apiKey: geminiAPIKey)
        self.imageService = ImageGenerationService(apiKey: openAIAPIKey)
    }

    func generateArtwork() async {
        guard !emotionText.isEmpty else { return }

        do {
            // Step 1: Analyze emotion
            generationState = .analyzingEmotion
            let analysis = try await geminiService.analyzeEmotion(emotionText)

            // Step 2: Enhance prompt
            generationState = .generatingPrompt
            let enhancedPrompt = try await geminiService.enhancePromptForDallE(analysis)

            print("🎨 Enhanced Prompt: \(enhancedPrompt)")

            // Step 3: Generate image
            generationState = .creatingArt
            let imageURL = try await imageService.generateImage(prompt: enhancedPrompt)

            // Step 4: Create artwork
            let artwork = Artwork(
                emotionInput: emotionText,
                emotionAnalysis: analysis,
                imageURL: imageURL
            )

            currentArtwork = artwork
            generationState = .completed(artwork)

        } catch {
            print("❌ Error generating artwork: \(error)")
            generationState = .error(error.localizedDescription)
        }
    }

    func reset() {
        emotionText = ""
        currentArtwork = nil
        generationState = .idle
    }
}

struct ContentView: View {
    @StateObject private var viewModel: MoodSketchViewModel
    @State private var showingSettings = false

    init() {
        // Read API keys from environment or UserDefaults
        let geminiKey = UserDefaults.standard.string(forKey: "GEMINI_API_KEY") ?? ""
        let openAIKey = UserDefaults.standard.string(forKey: "OPENAI_API_KEY") ?? ""

        _viewModel = StateObject(wrappedValue: MoodSketchViewModel(
            geminiAPIKey: geminiKey,
            openAIAPIKey: openAIKey
        ))
    }

    var body: some View {
        NavigationStack {
            ZStack {
                switch viewModel.generationState {
                case .idle, .error:
                    EmotionInputView(
                        emotionText: $viewModel.emotionText,
                        onSubmit: {
                            Task {
                                await viewModel.generateArtwork()
                            }
                        },
                        isLoading: viewModel.generationState.isLoading
                    )

                case .analyzingEmotion, .generatingPrompt, .creatingArt:
                    LoadingView(state: viewModel.generationState)

                case .completed(let artwork):
                    ArtDisplayView(
                        artwork: artwork,
                        onCreateNew: {
                            withAnimation {
                                viewModel.reset()
                            }
                        }
                    )
                }
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingSettings = true }) {
                        Image(systemName: "gear")
                    }
                }
            }
            .sheet(isPresented: $showingSettings) {
                SettingsView()
            }
        }
    }
}

struct LoadingView: View {
    let state: GenerationState

    var body: some View {
        VStack(spacing: 32) {
            Spacer()

            // Animated Art Icon
            ZStack {
                Circle()
                    .fill(Color.accentColor.opacity(0.1))
                    .frame(width: 120, height: 120)

                Image(systemName: iconName)
                    .font(.system(size: 50))
                    .foregroundColor(.accentColor)
            }
            .scaleEffect(scale)
            .animation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true), value: scale)

            VStack(spacing: 12) {
                Text(state.statusMessage)
                    .font(.title3)
                    .fontWeight(.semibold)

                ProgressView()
                    .scaleEffect(1.2)
            }

            Spacer()
        }
        .padding()
    }

    private var iconName: String {
        switch state {
        case .analyzingEmotion:
            return "brain.head.profile"
        case .generatingPrompt:
            return "wand.and.stars"
        case .creatingArt:
            return "paintbrush.pointed.fill"
        default:
            return "paintbrush.fill"
        }
    }

    @State private var scale: CGFloat = 1.0
}

struct SettingsView: View {
    @Environment(\.dismiss) var dismiss
    @AppStorage("GEMINI_API_KEY") private var geminiAPIKey = ""
    @AppStorage("OPENAI_API_KEY") private var openAIAPIKey = ""

    var body: some View {
        NavigationView {
            Form {
                Section {
                    SecureField("Gemini API Key", text: $geminiAPIKey)
                        .textContentType(.password)
                        .autocapitalization(.none)
                } header: {
                    Text("Google Gemini")
                } footer: {
                    Text("Get your API key from Google AI Studio")
                }

                Section {
                    SecureField("OpenAI API Key", text: $openAIAPIKey)
                        .textContentType(.password)
                        .autocapitalization(.none)
                } header: {
                    Text("OpenAI DALL-E")
                } footer: {
                    Text("Get your API key from platform.openai.com")
                }

                Section {
                    Link("Get Gemini API Key", destination: URL(string: "https://makersuite.google.com/app/apikey")!)
                    Link("Get OpenAI API Key", destination: URL(string: "https://platform.openai.com/api-keys")!)
                }
            }
            .navigationTitle("API Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    ContentView()
}

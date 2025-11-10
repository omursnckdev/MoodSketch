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
    @Published var selectedStyle: ArtStyle = .impressionist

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
            var analysis = try await geminiService.analyzeEmotion(emotionText)

            // Override art style with user selection
            analysis.artStyle = selectedStyle.rawValue

            // Step 2: Enhance prompt with selected style
            generationState = .generatingPrompt
            var enhancedPrompt = try await geminiService.enhancePromptForDallE(analysis)

            // Add style modifier
            enhancedPrompt = "\(enhancedPrompt), \(selectedStyle.promptModifier)"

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
    @StateObject private var storageService = StorageService.shared
    @State private var showingSettings = false
    @State private var showingStyleSelector = false
    @State private var showingSaveOptions = false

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
                    VStack(spacing: 20) {
                        // Style selector button
                        Button {
                            showingStyleSelector = true
                        } label: {
                            HStack {
                                Image(systemName: viewModel.selectedStyle.icon)
                                    .foregroundStyle(.white)

                                VStack(alignment: .leading, spacing: 2) {
                                    Text("Art Style")
                                        .font(.caption)
                                        .foregroundStyle(.white.opacity(0.8))

                                    Text(viewModel.selectedStyle.rawValue)
                                        .font(.subheadline.bold())
                                        .foregroundStyle(.white)
                                }

                                Spacer()

                                Image(systemName: "chevron.right")
                                    .foregroundStyle(.white.opacity(0.6))
                            }
                            .padding()
                            .background(
                                LinearGradient(
                                    colors: viewModel.selectedStyle.gradientColors,
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .cornerRadius(12)
                            .padding(.horizontal)
                        }
                        .padding(.top, 20)

                        // Emotion input
                        EmotionInputView(
                            emotionText: $viewModel.emotionText,
                            onSubmit: {
                                Task {
                                    await viewModel.generateArtwork()
                                }
                            },
                            isLoading: viewModel.generationState.isLoading
                        )
                    }

                case .analyzingEmotion, .generatingPrompt, .creatingArt:
                    LoadingView(state: viewModel.generationState)

                case .completed(let artwork):
                    ArtDisplayView(
                        artwork: artwork,
                        onCreateNew: {
                            withAnimation {
                                viewModel.reset()
                            }
                        },
                        onSave: {
                            showingSaveOptions = true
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
            .sheet(isPresented: $showingStyleSelector) {
                StyleSelectorView(selectedStyle: $viewModel.selectedStyle)
            }
            .sheet(isPresented: $showingSaveOptions) {
                if let artwork = viewModel.currentArtwork {
                    SaveArtworkView(artwork: artwork)
                }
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

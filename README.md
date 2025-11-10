# 🎨 MoodSketch - Emotion to Art Transformation

Transform your emotions into beautiful AI-generated artwork. Express how you feel through text, and MoodSketch creates a unique piece of art that captures your emotional state.

## ✨ Features

- **Emotion Analysis**: Google Gemini analyzes your emotional text to understand the nuances of your feelings
- **AI Art Generation**: DALL-E 3 creates unique artwork based on your emotions
- **Beautiful UI**: Clean, intuitive SwiftUI interface designed for iOS
- **Quick Moods**: Tap quick emotion buttons for instant inspiration
- **Share Your Art**: Export and share your emotional artwork on social media

## 🛠 Tech Stack

- **iOS**: SwiftUI (iOS 17+)
- **AI Services**:
  - Google Gemini (emotion detection & prompt enhancement)
  - OpenAI DALL-E 3 (image generation)
- **Architecture**: MVVM pattern with async/await

## 📋 Prerequisites

- Xcode 15.0+
- iOS 17.0+
- API Keys:
  - [Google Gemini API Key](https://makersuite.google.com/app/apikey)
  - [OpenAI API Key](https://platform.openai.com/api-keys)

## 🚀 Getting Started

### 1. Clone the Repository

```bash
git clone https://github.com/yourusername/MoodSketch.git
cd MoodSketch
```

### 2. Install Dependencies

The project uses Swift Package Manager. Dependencies will be automatically resolved when you open the project in Xcode.

### 3. Get API Keys

#### Google Gemini API
1. Go to [Google AI Studio](https://makersuite.google.com/app/apikey)
2. Create a new API key
3. Copy the key

#### OpenAI API
1. Go to [OpenAI Platform](https://platform.openai.com/api-keys)
2. Create a new API key
3. Copy the key

### 4. Configure API Keys

1. Open the app in Xcode
2. Run the app on simulator or device
3. Tap the gear icon (⚙️) in the top right
4. Enter your Gemini API key
5. Enter your OpenAI API key
6. Tap "Done"

The keys are securely stored in UserDefaults (for production, consider using Keychain).

### 5. Build and Run

```bash
# Open in Xcode
open MoodSketch.xcodeproj

# Or use xcodebuild
xcodebuild -scheme MoodSketch -destination 'platform=iOS Simulator,name=iPhone 15 Pro'
```

## 📱 Usage

1. **Enter Your Emotion**: Type how you're feeling in the text field, or tap a quick mood button
2. **Generate Art**: Tap "Create My Art" to start the transformation
3. **View Your Artwork**: See your emotion transformed into a unique piece of art
4. **Share**: Share your artwork with friends or on social media

## 🏗 Project Structure

```
MoodSketch/
├── MoodSketch/
│   ├── MoodSketchApp.swift          # App entry point
│   ├── Models/
│   │   ├── Emotion.swift             # Emotion data models
│   │   └── Artwork.swift             # Artwork data models
│   ├── Services/
│   │   ├── GeminiService.swift       # Google Gemini integration
│   │   └── ImageGenerationService.swift # DALL-E 3 integration
│   └── Views/
│       ├── ContentView.swift         # Main view & coordinator
│       ├── EmotionInputView.swift    # Emotion input interface
│       └── ArtDisplayView.swift      # Artwork display
├── Package.swift                     # Swift Package Manager config
└── README.md
```

## 🔐 API Key Security

**IMPORTANT**: Never commit API keys to version control!

- API keys are stored in UserDefaults (development)
- The `.gitignore` file excludes sensitive files
- For production, use:
  - iOS Keychain for secure storage
  - Environment variables
  - Firebase Remote Config

## 🎯 Roadmap

- [ ] Firebase Authentication
- [ ] RevenueCat Premium subscriptions
- [ ] Art gallery & history
- [ ] Save artwork locally
- [ ] Multiple art styles
- [ ] High-resolution exports
- [ ] NFT export feature
- [ ] Social media integration
- [ ] Therapy & mindfulness features

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 🙏 Acknowledgments

- Google Gemini for emotion analysis
- OpenAI DALL-E 3 for image generation
- SwiftUI community for inspiration

## 📧 Contact

For questions or feedback, please open an issue on GitHub.

---

Made with ❤️ and AI

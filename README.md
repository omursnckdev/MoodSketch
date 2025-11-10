# 🎨 MoodSketch - Emotion to Art Transformation

Transform your emotions into beautiful AI-generated artwork. Express how you feel through text, and MoodSketch creates a unique piece of art that captures your emotional state.

## ✨ Features

### Core Features
- **Emotion Analysis**: Google Gemini analyzes your emotional text to understand the nuances of your feelings
- **AI Art Generation**: DALL-E 3 creates unique artwork based on your emotions
- **Beautiful UI**: Clean, intuitive SwiftUI interface designed for iOS
- **Quick Moods**: Tap quick emotion buttons for instant inspiration

### 🔥 NEW Premium Features
- **Firebase Authentication**: Secure user accounts with email/password authentication
- **RevenueCat Subscriptions**: Premium subscription tiers with monthly and yearly options
- **Art Gallery & History**: Save and browse all your emotional artwork with search and filters
- **Local & Cloud Storage**: Artwork saved locally with cloud sync for Premium users
- **Multiple Art Styles**: Choose from 18+ unique artistic styles (Impressionist, Abstract, Surrealist, Anime, Cyberpunk, and more!)
- **High-Resolution Exports**: Export artwork in multiple resolutions up to 4K (4096x4096)
- **NFT Export**: Export artwork with blockchain-ready metadata for NFT platforms
- **Social Media Integration**: Direct sharing to Instagram, Twitter, Facebook, Pinterest, and more
- **Instagram Story Templates**: Automatically formatted templates for Instagram Stories

## 🎨 Available Art Styles

### Free Styles
- **Impressionist**: Soft brushstrokes capturing light and movement
- **Abstract**: Non-representational shapes and colors
- **Expressionist**: Bold colors expressing emotional experience
- **Minimalist**: Simple, clean lines with essential elements
- **Watercolor**: Fluid, translucent washes of color
- **Digital Art**: Modern digital illustration techniques

### Premium Styles 👑
- **Surrealist**: Dreamlike imagery and unexpected juxtapositions
- **Oil Painting**: Rich, textured traditional painting style
- **Anime**: Japanese animation-inspired style
- **Pixel Art**: Retro 8-bit pixel graphics
- **Steampunk**: Victorian-era industrial aesthetic
- **Cyberpunk**: Neon-lit futuristic dystopia
- **Art Nouveau**: Organic flowing lines and natural forms
- **Art Deco**: Geometric patterns and luxurious details
- **Renaissance**: Classical realism and perspective
- **Baroque**: Dramatic lighting and rich detail
- **Gothic**: Dark, mysterious medieval aesthetic
- **Pop Art**: Bold colors and popular culture imagery

## 💎 Premium Subscription

### Benefits
- ✅ Unlimited artwork storage
- ✅ Access to all 18+ art styles
- ✅ High-resolution exports (up to 4K)
- ✅ NFT export with metadata
- ✅ Cloud sync across devices
- ✅ Direct social media integration
- ✅ Priority artwork generation
- ✅ Instagram Story templates

### Pricing
- **Monthly**: $9.99/month
- **Yearly**: $99.99/year (save 17%)
- **Free Trial**: 7 days free

## 🛠 Tech Stack

- **iOS**: SwiftUI (iOS 17+)
- **AI Services**:
  - Google Gemini (emotion detection & prompt enhancement)
  - OpenAI DALL-E 3 (image generation)
- **Backend Services**:
  - Firebase Authentication
  - Firebase Firestore (cloud storage)
  - Firebase Storage (image hosting)
  - RevenueCat (subscription management)
- **Architecture**: MVVM pattern with async/await

## 📋 Prerequisites

- Xcode 15.0+
- iOS 17.0+
- Swift 5.9+
- API Keys & Services:
  - [Google Gemini API Key](https://makersuite.google.com/app/apikey)
  - [OpenAI API Key](https://platform.openai.com/api-keys)
  - [Firebase Project](https://console.firebase.google.com/)
  - [RevenueCat Account](https://www.revenuecat.com/)

## 🚀 Getting Started

### 1. Clone the Repository

```bash
git clone https://github.com/yourusername/MoodSketch.git
cd MoodSketch
```

### 2. Install Dependencies

The project uses Swift Package Manager. Dependencies will be automatically resolved when you open the project in Xcode.

**Dependencies:**
- GoogleGenerativeAI (v0.5.0+)
- Firebase iOS SDK (v10.20.0+)
  - FirebaseAuth
  - FirebaseFirestore
  - FirebaseStorage
- RevenueCat (v4.37.0+)

### 3. Firebase Setup

#### Create Firebase Project
1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Create a new project or use existing one
3. Add an iOS app with bundle ID `com.moodsketch.app`
4. Download `GoogleService-Info.plist`
5. Add the file to your Xcode project

#### Enable Firebase Services
1. **Authentication**:
   - Go to Authentication > Sign-in method
   - Enable Email/Password authentication

2. **Firestore Database**:
   - Go to Firestore Database
   - Create database in production mode
   - Set up security rules (see below)

3. **Storage**:
   - Go to Storage
   - Get started with default settings
   - Set up security rules (see below)

#### Firestore Security Rules
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId}/artworks/{artworkId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
  }
}
```

#### Storage Security Rules
```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    match /users/{userId}/artworks/{artworkId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
  }
}
```

### 4. RevenueCat Setup

1. Go to [RevenueCat Dashboard](https://app.revenuecat.com/)
2. Create a new project
3. Add your iOS app with bundle ID
4. Configure products:
   - Product ID: `premium_monthly`
   - Product ID: `premium_yearly`
5. Create an entitlement called `premium`
6. Link both products to the `premium` entitlement
7. Copy your API key
8. Update `SubscriptionService.swift` with your API key

### 5. Get API Keys

#### Google Gemini API
1. Go to [Google AI Studio](https://makersuite.google.com/app/apikey)
2. Create a new API key
3. Copy the key

#### OpenAI API
1. Go to [OpenAI Platform](https://platform.openai.com/api-keys)
2. Create a new API key
3. Copy the key

### 6. Configure API Keys in App

1. Open the app in Xcode
2. Run the app on simulator or device
3. Sign up for a new account
4. Tap the gear icon (⚙️) in the Profile tab
5. Go to API Settings
6. Enter your Gemini API key
7. Enter your OpenAI API key
8. Tap "Done"

### 7. Build and Run

```bash
# Open in Xcode
open MoodSketch.xcodeproj

# Or use xcodebuild
xcodebuild -scheme MoodSketch -destination 'platform=iOS Simulator,name=iPhone 15 Pro'
```

## 📱 Usage

### Creating Artwork
1. **Sign In/Sign Up**: Create an account or sign in
2. **Select Art Style**: Choose from 18+ artistic styles
3. **Enter Your Emotion**: Type how you're feeling or tap a quick mood button
4. **Generate Art**: Tap "Create My Art" to start the transformation
5. **View Your Artwork**: See your emotion transformed into unique art

### Managing Your Gallery
1. Go to **Gallery** tab
2. Browse all your saved artworks
3. Search by emotion, style, or keywords
4. Filter by emotion type or date
5. Tap any artwork to view details

### Exporting & Sharing
1. Open an artwork from your gallery or after creating new art
2. Tap **Export Options** for:
   - Standard resolution (1024x1024)
   - High-Res (2048x2048) - Premium
   - Ultra HD (4096x4096) - Premium
   - NFT with metadata - Premium
3. Tap **Share** for social media integration

### Upgrading to Premium
1. Go to **Profile** tab
2. Tap **Upgrade to Premium**
3. Choose Monthly or Yearly plan
4. Complete purchase
5. Enjoy all premium features immediately!

## 🏗 Project Structure

```
MoodSketch/
├── MoodSketch/
│   ├── MoodSketchApp.swift              # App entry point with Firebase config
│   ├── Models/
│   │   ├── Emotion.swift                # Emotion data models
│   │   ├── Artwork.swift                # Artwork data models
│   │   └── ArtStyle.swift               # Art style definitions
│   ├── Services/
│   │   ├── GeminiService.swift          # Google Gemini integration
│   │   ├── ImageGenerationService.swift # DALL-E 3 integration
│   │   ├── FirebaseAuthService.swift    # Firebase Authentication
│   │   ├── SubscriptionService.swift    # RevenueCat integration
│   │   ├── StorageService.swift         # Local & cloud storage
│   │   ├── ExportService.swift          # High-res & NFT export
│   │   └── SocialSharingService.swift   # Social media integration
│   └── Views/
│       ├── MainTabView.swift            # Main tab navigation
│       ├── ContentView.swift            # Artwork creation view
│       ├── EmotionInputView.swift       # Emotion input interface
│       ├── ArtDisplayView.swift         # Artwork display
│       ├── AuthenticationView.swift     # Sign in/up views
│       ├── GalleryView.swift            # Artwork gallery
│       ├── StyleSelectorView.swift      # Art style selection
│       ├── PaywallView.swift            # Premium subscription
│       ├── ExportOptionsView.swift      # Export & NFT features
│       ├── SocialSharingView.swift      # Social media sharing
│       └── SaveArtworkView.swift        # Save to gallery
├── GoogleService-Info.plist             # Firebase configuration
├── Package.swift                        # Swift Package Manager config
└── README.md
```

## 🔐 Security Best Practices

### API Keys
- Never commit API keys to version control
- Use environment variables for production
- Store keys securely in iOS Keychain

### Firebase
- Enable App Check for production
- Set up proper security rules
- Use Firebase Authentication for user verification

### User Data
- All user data is encrypted in transit
- Local storage uses iOS secure storage
- Premium users get automatic cloud backup

## 🎯 Features Checklist

- ✅ Firebase Authentication
- ✅ RevenueCat Premium subscriptions
- ✅ Art gallery & history with search/filters
- ✅ Save artwork locally with cloud sync
- ✅ Multiple art styles (18+ styles)
- ✅ High-resolution exports (up to 4K)
- ✅ NFT export with metadata
- ✅ Social media integration
- ✅ Instagram Story templates
- ✅ User profile management
- ✅ Premium paywall
- ✅ Subscription management

## 🐛 Troubleshooting

### Firebase Connection Issues
- Verify `GoogleService-Info.plist` is added to project
- Check bundle ID matches Firebase project
- Ensure Firebase services are enabled in console

### RevenueCat Issues
- Verify API key is correct
- Check product IDs match App Store Connect
- Ensure entitlements are properly configured

### Image Generation Fails
- Verify OpenAI API key is valid
- Check API rate limits and quota
- Ensure network connection is stable

### Artwork Not Saving
- For free users: Check if limit (10 artworks) is reached
- For premium users: Verify Firebase connection
- Check device storage space

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 🙏 Acknowledgments

- Google Gemini for emotion analysis
- OpenAI DALL-E 3 for image generation
- Firebase for backend services
- RevenueCat for subscription management
- SwiftUI community for inspiration

## 📧 Support

For questions, issues, or feedback:
- Open an issue on GitHub
- Email: support@moodsketch.app
- Website: https://moodsketch.app

## 🗺️ Future Roadmap

- [ ] Apple Health integration for mood tracking
- [ ] Therapy & mindfulness features
- [ ] AI-powered mood insights and trends
- [ ] Collaborative art creation
- [ ] Print-on-demand merchandise
- [ ] AR artwork visualization
- [ ] Voice emotion input
- [ ] Music mood pairing

---

Made with ❤️ and AI

**Version**: 2.0.0 - Premium Features Release
**Last Updated**: 2025-11-10

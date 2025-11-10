# 🚀 MoodSketch Setup Guide

Complete guide to get MoodSketch running on your iOS device.

## 📱 Requirements

- **macOS** with Xcode 15.0 or later
- **iOS Device or Simulator** running iOS 17.0+
- **API Keys** from Google and OpenAI

## 🔑 Step 1: Get Your API Keys

### Google Gemini API Key (FREE)

1. Visit [Google AI Studio](https://makersuite.google.com/app/apikey)
2. Sign in with your Google account
3. Click **"Get API Key"** or **"Create API Key"**
4. Copy the generated key (it looks like: `AIzaSy...`)
5. Keep this key safe!

**Pricing**: Google Gemini Pro has a generous free tier:
- 60 requests per minute
- Perfect for personal use

### OpenAI API Key (PAID)

1. Visit [OpenAI Platform](https://platform.openai.com/api-keys)
2. Sign in or create an account
3. Click **"Create new secret key"**
4. Copy the key (starts with `sk-...`)
5. **Important**: You need to add credit to your OpenAI account

**Pricing**: DALL-E 3 costs approximately:
- **$0.040** per image (1024x1024, standard quality)
- **$0.080** per image (1024x1024, HD quality)

💡 **Tip**: Start with $5-10 credit for testing (~125-250 images)

## 💻 Step 2: Setup Project

### Clone and Open

```bash
# Clone the repository
git clone https://github.com/yourusername/MoodSketch.git
cd MoodSketch

# Open in Xcode
open MoodSketch.xcodeproj
```

### Install Dependencies

1. Xcode will automatically detect Swift Package Manager dependencies
2. Wait for **"Resolving Package Dependencies"** to complete
3. The `GoogleGenerativeAI` package will be downloaded automatically

If you see package errors:
- Go to **File** → **Packages** → **Reset Package Caches**
- Then **File** → **Packages** → **Update to Latest Package Versions**

## ▶️ Step 3: Run the App

### On Simulator

1. Select a simulator (e.g., **iPhone 15 Pro**)
2. Press **⌘ + R** or click the **Play** button
3. Wait for the app to build and launch

### On Physical Device

1. Connect your iPhone/iPad via USB
2. Select your device from the device list
3. You may need to:
   - Enable **Developer Mode** on your device
   - Trust your Mac on the device
   - Sign the app with your Apple ID:
     - Select the project in Xcode
     - Go to **Signing & Capabilities**
     - Choose your Apple ID team

## ⚙️ Step 4: Configure API Keys

### In the App

1. Launch MoodSketch
2. Tap the **gear icon (⚙️)** in top-right corner
3. Enter your **Gemini API Key**
4. Enter your **OpenAI API Key**
5. Tap **"Done"**

Your keys are saved securely on the device.

### Testing Your Setup

1. Tap on the emotion text field
2. Type: *"I feel peaceful and calm, like a quiet morning"*
3. Tap **"Create My Art"**
4. Watch the magic happen!

The app will:
- Analyze your emotion (via Gemini)
- Generate an artistic prompt
- Create unique artwork (via DALL-E 3)

## 🐛 Troubleshooting

### "No response from Gemini API"
- ✅ Check your Gemini API key is correct
- ✅ Ensure you have internet connection
- ✅ Verify your Google Cloud project has Gemini API enabled

### "API Error 401" (OpenAI)
- ✅ Check your OpenAI API key is correct
- ✅ Ensure you have credits in your OpenAI account
- ✅ Verify the key hasn't expired

### "API Error 429" (Rate Limit)
- ✅ You've hit the rate limit
- ✅ Wait a few minutes and try again
- ✅ For OpenAI: consider upgrading your tier

### Build Errors
- ✅ Make sure you're using Xcode 15+
- ✅ Reset package caches: **File** → **Packages** → **Reset Package Caches**
- ✅ Clean build folder: **Product** → **Clean Build Folder** (⌘ + Shift + K)

### Image Not Loading
- ✅ Check your internet connection
- ✅ DALL-E image URLs expire after 1 hour
- ✅ Try regenerating the artwork

## 💰 Cost Estimation

### Typical Usage
- **1 artwork** = 1 Gemini request (free) + 1 DALL-E image ($0.04)
- **10 artworks/day** = ~$0.40/day
- **300 artworks/month** = ~$12/month

### Reducing Costs
1. Use standard quality instead of HD
2. Use 1024x1024 instead of larger sizes
3. Test with Gemini analysis only first
4. Set spending limits in OpenAI dashboard

## 🔐 Security Best Practices

1. **Never share your API keys**
2. **Don't commit keys to version control**
3. **Use environment variables in production**
4. **Monitor your API usage regularly**:
   - [OpenAI Usage Dashboard](https://platform.openai.com/usage)
   - [Google Cloud Console](https://console.cloud.google.com/)

## 📚 Next Steps

Once you have the app running:

1. **Customize the UI** - Modify colors in `AccentColor.colorset`
2. **Add Features** - See [README.md](README.md) roadmap
3. **Deploy to TestFlight** - Share with friends
4. **Add Firebase** - For authentication and storage
5. **Integrate RevenueCat** - For premium subscriptions

## 🆘 Need Help?

- **Issues**: Open an issue on GitHub
- **Discussions**: Join our GitHub Discussions
- **Documentation**: Check the inline code comments

---

Happy creating! 🎨✨

import SwiftUI

struct MainTabView: View {
    @StateObject private var authService = FirebaseAuthService.shared
    @StateObject private var subscriptionService = SubscriptionService.shared
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            // Create Tab
            ContentView()
                .tabItem {
                    Label("Create", systemImage: "paintbrush.fill")
                }
                .tag(0)

            // Gallery Tab
            GalleryView()
                .tabItem {
                    Label("Gallery", systemImage: "photo.stack.fill")
                }
                .tag(1)

            // Profile Tab
            ProfileTabView()
                .tabItem {
                    Label("Profile", systemImage: "person.fill")
                }
                .tag(2)
        }
        .accentColor(.purple)
    }
}

struct ProfileTabView: View {
    @StateObject private var authService = FirebaseAuthService.shared
    @StateObject private var subscriptionService = SubscriptionService.shared
    @State private var showPaywall = false

    var body: some View {
        NavigationView {
            List {
                // User Section
                Section {
                    HStack {
                        Image(systemName: "person.circle.fill")
                            .font(.system(size: 50))
                            .foregroundStyle(.purple)

                        VStack(alignment: .leading, spacing: 4) {
                            Text(authService.user?.email ?? "Guest")
                                .font(.headline)

                            if subscriptionService.isPremium {
                                HStack {
                                    Image(systemName: "crown.fill")
                                        .foregroundStyle(.yellow)
                                    Text("Premium Member")
                                        .font(.subheadline)
                                        .foregroundStyle(.secondary)
                                }
                            } else {
                                Text("Free Plan")
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .padding(.leading, 8)
                    }
                    .padding(.vertical, 8)
                }

                // Subscription Section
                if !subscriptionService.isPremium {
                    Section {
                        Button {
                            showPaywall = true
                        } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    HStack {
                                        Image(systemName: "crown.fill")
                                            .foregroundStyle(.yellow)
                                        Text("Upgrade to Premium")
                                            .font(.headline)
                                    }

                                    Text("Unlock all features and unlimited artworks")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }

                                Spacer()

                                Image(systemName: "chevron.right")
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                }

                // Settings Section
                Section {
                    NavigationLink {
                        SettingsView()
                    } label: {
                        Label("API Settings", systemImage: "key.fill")
                    }

                    NavigationLink {
                        AboutView()
                    } label: {
                        Label("About MoodSketch", systemImage: "info.circle")
                    }

                    NavigationLink {
                        HelpView()
                    } label: {
                        Label("Help & Support", systemImage: "questionmark.circle")
                    }
                }

                // Account Actions
                Section {
                    if authService.isAuthenticated {
                        Button(role: .destructive) {
                            try? authService.signOut()
                        } label: {
                            HStack {
                                Spacer()
                                Text("Sign Out")
                                Spacer()
                            }
                        }
                    }
                }

                // App Info
                Section {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text("1.0.0")
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle("Profile")
            .sheet(isPresented: $showPaywall) {
                PaywallView()
            }
        }
    }
}

struct AboutView: View {
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                Image(systemName: "paintpalette.fill")
                    .font(.system(size: 80))
                    .foregroundStyle(.purple)
                    .padding(.top, 32)

                Text("MoodSketch")
                    .font(.system(size: 36, weight: .bold))

                Text("Transform your emotions into beautiful art")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)

                Divider()
                    .padding(.horizontal)

                VStack(alignment: .leading, spacing: 16) {
                    Text("How It Works")
                        .font(.title2.bold())

                    FeatureDescriptionRow(
                        icon: "brain.head.profile",
                        title: "Analyze Emotions",
                        description: "AI analyzes your emotional state using Google Gemini"
                    )

                    FeatureDescriptionRow(
                        icon: "wand.and.stars",
                        title: "Generate Prompt",
                        description: "Creates a detailed artistic prompt tailored to your emotions"
                    )

                    FeatureDescriptionRow(
                        icon: "paintbrush.pointed.fill",
                        title: "Create Art",
                        description: "DALL-E 3 generates unique artwork representing your feelings"
                    )

                    FeatureDescriptionRow(
                        icon: "photo.stack.fill",
                        title: "Save & Share",
                        description: "Keep your emotional journey and share with the world"
                    )
                }
                .padding(.horizontal)

                Spacer(minLength: 32)
            }
        }
        .navigationTitle("About")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct FeatureDescriptionRow: View {
    let icon: String
    let title: String
    let description: String

    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(.purple)
                .frame(width: 40)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)

                Text(description)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
    }
}

struct HelpView: View {
    var body: some View {
        List {
            Section("Getting Started") {
                HelpItem(
                    question: "How do I create my first artwork?",
                    answer: "Simply describe how you're feeling in the text box and tap 'Create Art'. The AI will analyze your emotions and generate unique artwork."
                )

                HelpItem(
                    question: "What kind of emotions can I express?",
                    answer: "Any emotion! Joy, sadness, anxiety, peace, love, anger - all emotions are valid and will create unique art."
                )
            }

            Section("Premium Features") {
                HelpItem(
                    question: "What does Premium include?",
                    answer: "Premium unlocks unlimited artwork storage, 15+ art styles, high-resolution exports, NFT export, and social media integration."
                )

                HelpItem(
                    question: "How do I upgrade to Premium?",
                    answer: "Tap the 'Upgrade to Premium' button in your Profile tab to see subscription options."
                )
            }

            Section("Technical Support") {
                HelpItem(
                    question: "Why do I need API keys?",
                    answer: "MoodSketch uses Google Gemini for emotion analysis and OpenAI DALL-E for art generation. You'll need your own API keys from these services."
                )

                HelpItem(
                    question: "How do I get API keys?",
                    answer: "Visit Settings > API Settings to find links to get your free API keys from Google and OpenAI."
                )
            }

            Section("Contact") {
                Link(destination: URL(string: "mailto:support@moodsketch.app")!) {
                    Label("Email Support", systemImage: "envelope.fill")
                }

                Link(destination: URL(string: "https://moodsketch.app")!) {
                    Label("Visit Website", systemImage: "globe")
                }
            }
        }
        .navigationTitle("Help & Support")
    }
}

struct HelpItem: View {
    let question: String
    let answer: String
    @State private var isExpanded = false

    var body: some View {
        DisclosureGroup(
            isExpanded: $isExpanded,
            content: {
                Text(answer)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .padding(.top, 8)
            },
            label: {
                Text(question)
                    .font(.subheadline.bold())
            }
        )
    }
}

#Preview {
    MainTabView()
}

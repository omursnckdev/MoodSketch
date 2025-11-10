//
//  EmotionInputView.swift
//  MoodSketch
//
//  Created by Claude AI
//

import SwiftUI

struct EmotionInputView: View {
    @Binding var emotionText: String
    let onSubmit: () -> Void
    let isLoading: Bool

    @FocusState private var isTextFieldFocused: Bool

    var body: some View {
        VStack(spacing: 24) {
            // Header
            VStack(spacing: 8) {
                Text("🎨 MoodSketch")
                    .font(.largeTitle)
                    .fontWeight(.bold)

                Text("Transform your emotions into art")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            .padding(.top, 40)

            Spacer()

            // Emotion Input
            VStack(alignment: .leading, spacing: 12) {
                Text("How are you feeling?")
                    .font(.headline)
                    .foregroundColor(.primary)

                ZStack(alignment: .topLeading) {
                    if emotionText.isEmpty {
                        Text("I'm feeling melancholic today, like autumn leaves falling slowly...")
                            .foregroundColor(.secondary.opacity(0.6))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 16)
                            .allowsHitTesting(false)
                    }

                    TextEditor(text: $emotionText)
                        .focused($isTextFieldFocused)
                        .frame(minHeight: 150)
                        .padding(8)
                        .scrollContentBackground(.hidden)
                        .background(Color(.systemGray6))
                        .cornerRadius(12)
                }

                Text("\(emotionText.count) characters")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding(.horizontal)

            // Quick Emotion Buttons
            VStack(alignment: .leading, spacing: 12) {
                Text("Or choose a mood:")
                    .font(.subheadline)
                    .foregroundColor(.secondary)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        QuickEmotionButton(emoji: "😌", text: "Peaceful", action: {
                            emotionText = "I feel peaceful and calm, like a quiet morning by the lake"
                        })
                        QuickEmotionButton(emoji: "😔", text: "Melancholy", action: {
                            emotionText = "I'm feeling melancholic today, with a gentle sadness like autumn rain"
                        })
                        QuickEmotionButton(emoji: "😊", text: "Joyful", action: {
                            emotionText = "I feel joyful and light, like sunshine breaking through clouds"
                        })
                        QuickEmotionButton(emoji: "😰", text: "Anxious", action: {
                            emotionText = "I'm feeling anxious, like my thoughts are racing in circles"
                        })
                        QuickEmotionButton(emoji: "🥰", text: "Loved", action: {
                            emotionText = "I feel warm and loved, surrounded by comfort and care"
                        })
                    }
                    .padding(.horizontal)
                }
            }

            Spacer()

            // Generate Button
            Button(action: {
                isTextFieldFocused = false
                onSubmit()
            }) {
                HStack {
                    if isLoading {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    } else {
                        Image(systemName: "paintbrush.fill")
                        Text("Create My Art")
                            .fontWeight(.semibold)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(emotionText.isEmpty || isLoading ? Color.gray : Color.accentColor)
                .foregroundColor(.white)
                .cornerRadius(12)
            }
            .disabled(emotionText.isEmpty || isLoading)
            .padding(.horizontal)
            .padding(.bottom, 32)
        }
        .onAppear {
            isTextFieldFocused = true
        }
    }
}

struct QuickEmotionButton: View {
    let emoji: String
    let text: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Text(emoji)
                    .font(.title3)
                Text(text)
                    .font(.subheadline)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(Color(.systemGray6))
            .cornerRadius(20)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

#Preview {
    EmotionInputView(
        emotionText: .constant(""),
        onSubmit: {},
        isLoading: false
    )
}

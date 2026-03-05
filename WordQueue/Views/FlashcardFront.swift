//
//  FlashcardFront.swift
//  WordQueue
//
//  Created by Will Dougherty on 1/14/26.
//

import SwiftUI

struct FlashcardFront: View {
    @EnvironmentObject private var sessionStrategy: SessionStrategy
    @Environment(\.dismiss) private var dismiss

    @State private var userAnswer = ""
    @State private var showingBack = false
    @State private var submittedWord: Word? = nil

    var body: some View {
        Group {
            if sessionStrategy.isSessionComplete {
                VStack(spacing: 20) {
                    Text("Session Complete!")
                        .font(.largeTitle)
                        .bold()
                    Text("Great work! Come back for your next session.")
                        .multilineTextAlignment(.center)
                        .foregroundColor(.secondary)
                    Button("Back to Home") {
                        sessionStrategy.endSession()
                        dismiss()
                    }
                    .buttonStyle(.borderedProminent)
                }
                .padding()
            } else if let word = sessionStrategy.currentWord {
                ZStack {
                    if showingBack, let submitted = submittedWord {
                        FlashcardBack(word: submitted, userAnswer: userAnswer) {
                            withAnimation(.easeInOut(duration: 0.25)) {
                                showingBack = false
                            }
                        }
                        .transition(.opacity)
                    } else {
                        frontContent(word: word)
                            .transition(.opacity)
                    }
                }
                .animation(.easeInOut(duration: 0.25), value: showingBack)
            }
        }
        .navigationTitle("Study")
        .navigationBarBackButtonHidden(showingBack)
        .onChange(of: sessionStrategy.currentIndex) {
            userAnswer = ""
            submittedWord = nil
        }
    }

    @ViewBuilder
    private func frontContent(word: Word) -> some View {
        VStack(spacing: 20) {
            Text(word.word ?? "")
                .font(.largeTitle)
                .bold()

            Text(word.partOfSpeech ?? "")
                .font(.subheadline)
                .foregroundColor(.secondary)

            Text("What is the definition?")
                .font(.headline)

            TextEditor(text: $userAnswer)
                .frame(height: 120)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color.secondary.opacity(0.5))
                )
                .padding(.horizontal)

            Button("Submit") {
                submittedWord = word
                withAnimation(.easeInOut(duration: 0.25)) {
                    showingBack = true
                }
            }
            .buttonStyle(.borderedProminent)
            .disabled(userAnswer.trimmingCharacters(in: .whitespaces).isEmpty)
        }
        .padding()
    }
}

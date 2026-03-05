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
    @State private var navigateToBack = false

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
                        navigateToBack = true
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(userAnswer.trimmingCharacters(in: .whitespaces).isEmpty)
                }
                .padding()
                .navigationBarBackButtonHidden(false)
                .onAppear { userAnswer = "" }
                .onChange(of: sessionStrategy.currentIndex) {
                    userAnswer = ""
                    navigateToBack = false
                }
                .navigationDestination(isPresented: $navigateToBack) {
                    FlashcardBack(word: word, userAnswer: userAnswer)
                }
            }
        }
        .navigationTitle("Study")
    }
}

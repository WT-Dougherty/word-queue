//
//  FlashcardBack.swift
//  WordQueue
//
//  Created by Will Dougherty on 1/14/26.
//

import SwiftUI

struct FlashcardBack: View {
    @EnvironmentObject private var sessionStrategy: SessionStrategy
    @Environment(\.dismiss) private var dismiss

    let word: Word
    let userAnswer: String

    var body: some View {
        VStack(spacing: 20) {
            Text(word.word ?? "")
                .font(.largeTitle)
                .bold()

            Text(word.partOfSpeech ?? "")
                .font(.subheadline)
                .foregroundColor(.secondary)

            Divider()

            VStack(alignment: .leading, spacing: 8) {
                Text("Your answer:")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text(userAnswer)
                    .font(.body)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
            .background(Color(.secondarySystemBackground))
            .cornerRadius(8)
            .padding(.horizontal)

            VStack(alignment: .leading, spacing: 8) {
                Text("Correct definition:")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text(word.definition ?? "")
                    .font(.body)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
            .background(Color(.secondarySystemBackground))
            .cornerRadius(8)
            .padding(.horizontal)

            HStack(spacing: 20) {
                Button("Incorrect") {
                    sessionStrategy.moveBack(word)
                    sessionStrategy.advanceToNextCard()
                    dismiss()
                }
                .buttonStyle(.bordered)
                .tint(.red)

                Button("Correct") {
                    sessionStrategy.moveUp(word)
                    sessionStrategy.advanceToNextCard()
                    dismiss()
                }
                .buttonStyle(.borderedProminent)
                .tint(.green)
            }
        }
        .padding()
        .navigationBarBackButtonHidden(true)
        .navigationTitle("Result")
    }
}

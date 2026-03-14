//
//  LearnedWordsScreen.swift
//  WordQueue
//
//  Created by Will Dougherty on 1/14/26.
//

import SwiftUI
import CoreData

struct LearnedWordsScreen: View {
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \Word.lastReviewDate, ascending: false)],
        predicate: NSPredicate(format: "bucket == 7"),
        animation: .default
    )
    private var learnedWords: FetchedResults<Word>

    var body: some View {
        Group {
            if learnedWords.isEmpty {
                VStack(spacing: 16) {
                    Text("No mastered words yet")
                        .font(.headline)
                        .foregroundColor(.secondary)
                    Text("Words reach this list after sufficent consecutive correct answers.")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }
            } else {
                List(learnedWords) { word in
                    VStack(alignment: .leading) {
                        Text(word.word ?? "")
                            .font(.headline)
                        Text(word.partOfSpeech ?? "")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text(word.definition ?? "")
                            .font(.body)
                    }
                }
            }
        }
        .navigationTitle("Learned Words")
    }
}

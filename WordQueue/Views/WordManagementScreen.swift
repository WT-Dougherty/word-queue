//
//  WordManagementScreen.swift
//  WordQueue
//
//  Created by Will Dougherty on 1/14/26.
//

import SwiftUI
import CoreData

struct WordManagementScreen: View {
    @Environment(\.managedObjectContext) private var viewContext
    @EnvironmentObject private var dictionaryService: DictionaryService

    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \Word.createdDate, ascending: true)],
        predicate: NSPredicate(format: "bucket < 11"),
        animation: .default
    )
    private var activeWords: FetchedResults<Word>

    @State private var searchText = ""
    @State private var searchResult: DictionaryResult? = nil

    var body: some View {
        VStack(spacing: 12) {
            HStack {
                TextField("Search a word...", text: $searchText)
                    .textFieldStyle(.roundedBorder)
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)
                Button("Search") {
                    Task {
                        searchResult = await dictionaryService.searchWord(
                            searchText.trimmingCharacters(in: .whitespaces)
                        )
                    }
                }
                .disabled(
                    searchText.trimmingCharacters(in: .whitespaces).isEmpty ||
                    dictionaryService.isLoading
                )
            }
            .padding(.horizontal)

            if dictionaryService.isLoading {
                ProgressView()
            }

            if let error = dictionaryService.errorMessage {
                Text(error)
                    .foregroundColor(.red)
                    .font(.caption)
            }

            if let result = searchResult {
                VStack(alignment: .leading, spacing: 8) {
                    Text(result.word)
                        .font(.headline)
                    Text(result.partOfSpeech)
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(result.definition)
                        .font(.body)
                    Button("Add Word") {
                        PersistenceController.shared.addWord(
                            word: result.word,
                            partOfSpeech: result.partOfSpeech,
                            definition: result.definition,
                            context: viewContext
                        )
                        searchResult = nil
                        searchText = ""
                    }
                    .buttonStyle(.borderedProminent)
                }
                .padding()
                .background(Color(.secondarySystemBackground))
                .cornerRadius(8)
                .padding(.horizontal)
            }

            List {
                ForEach(activeWords) { word in
                    VStack(alignment: .leading) {
                        Text(word.word ?? "")
                            .font(.headline)
                        Text("Bucket \(word.bucket) · \(word.partOfSpeech ?? "")")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text(word.definition ?? "")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                }
                .onDelete(perform: deleteWords)
            }
        }
        .navigationTitle("Manage Words")
    }

    private func deleteWords(at offsets: IndexSet) {
        for index in offsets {
            PersistenceController.shared.deleteWord(activeWords[index])
        }
    }
}

//
//  ContentView.swift
//  WordQueue
//
//  Created by Will Dougherty on 1/14/26.
//

import SwiftUI
import CoreData

struct ContentView: View {
    @FetchRequest(
        sortDescriptors: [],
        animation: .none
    )
    private var allWords: FetchedResults<Word>

    var body: some View {
        if allWords.count < 7 {
            InitScreen()
        } else {
            HomeScreen()
        }
    }
}

#Preview {
    ContentView()
        .environment(\.managedObjectContext, PersistenceController.preview.viewContext)
        .environmentObject(SessionStrategy(persistenceController: .preview))
        .environmentObject(DictionaryService())
}

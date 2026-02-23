//
//  ContentView.swift
//  WordQueue
//
//  Created by Will Dougherty on 1/14/26.
//

import SwiftUI

struct Word: Identifiable {
    let word: String
    let definition: String
    let id = UUID()
}

struct WordRow: View {
    let word: String
    let definition: String
    
    var body: some View {
        HStack {
            Text(word)
            Text(definition)
            Spacer()
        }
    }
    
}

struct ContentView: View {
    @State private var addedWords: [Word] = [
        Word(word: "Word1", definition: "Def1"),
        Word(word: "Word2", definition: "Def2"),
        Word(word: "Word3", definition: "Def3"),
        Word(word: "Word4", definition: "Def4"),
        Word(word: "Word5", definition: "Def5")
    ]
    
    func addWord() {
        addedWords.append(Word(word: "New Word", definition: "New Definition"))
    }
    func goHome() {
        return
    }
    
    var body: some View {
        VStack {
            Text("WordQueue")
                .font(.title)
                .foregroundStyle(.blue)
                .padding()
            Text("Please Add 10 Words to Start Studying")
                .padding()
            
            VStack {
                if (addedWords.count < 7) {
                    Button(action: addWord) {
                        Text("Add Word")
                    }
                } else {
                    Button(action: goHome) {
                        Text("Start").foregroundStyle(.green)
                    }
                }
                List(addedWords) {
                    WordRow(word: $0.word, definition: $0.definition)

                    
                }
                
            }
            
            
        }
        .padding()
    }
}

#Preview {
    ContentView()
}

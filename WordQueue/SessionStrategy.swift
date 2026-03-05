//
//  SessionStrategy.swift
//  WordQueue
//
//  Created by Will Dougherty on 1/14/26.
//

import Foundation

class SessionStrategy: ObservableObject {
    @Published var sessionWords: [Word] = []
    @Published var currentIndex: Int = 0

    private let persistenceController: PersistenceController

    init(persistenceController: PersistenceController) {
        self.persistenceController = persistenceController
    }

    var currentWord: Word? {
        guard currentIndex < sessionWords.count else { return nil }
        return sessionWords[currentIndex]
    }

    var isSessionComplete: Bool {
        currentIndex >= sessionWords.count
    }

    func loadSession() {
        let session = persistenceController.getOrCreateSession()
        sessionWords = persistenceController.loadWords(forSession: session.sessionNumber)
        currentIndex = 0
    }

    func advanceToNextCard() {
        currentIndex += 1
    }

    func moveUp(_ word: Word) {
        let newBucket = min(word.bucket + 1, 11)
        persistenceController.updateWordBucket(word, newBucket: newBucket)
    }

    func moveBack(_ word: Word) {
        persistenceController.updateWordBucket(word, newBucket: 0)
    }

    func endSession() {
        persistenceController.incrementSession()
        sessionWords = []
        currentIndex = 0
    }
}

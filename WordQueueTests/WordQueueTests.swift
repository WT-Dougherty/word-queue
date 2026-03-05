//
//  WordQueueTests.swift
//  WordQueueTests
//
//  Created by Will Dougherty on 1/14/26.
//

import Testing
import CoreData
@testable import WordQueue

// MARK: - Leitner Algorithm Tests

@Suite("LeitnerAlgorithmTests")
@MainActor
struct LeitnerAlgorithmTests {

    @Test("Bucket 0 is always included in every session")
    func bucket0AlwaysIncluded() {
        let pc = PersistenceController(inMemory: true)
        pc.addWord(word: "test", partOfSpeech: "noun", definition: "a test word")
        for session in Int32(0)...Int32(20) {
            let words = pc.loadWords(forSession: session)
            #expect(!words.isEmpty, "Session \(session): bucket 0 should always be included")
        }
    }

    @Test("Bucket N is included every (N+1)th session")
    func bucketNIncludedEveryNPlusOneSessions() {
        let pc = PersistenceController(inMemory: true)
        let ctx = pc.viewContext
        // Create one word and manually place it in bucket 2 (should appear every 3rd session: 0, 3, 6, 9...)
        let word = pc.addWord(word: "periodic", partOfSpeech: "adjective", definition: "recurring", context: ctx)
        word.bucket = 2
        pc.save(context: ctx)

        // Session 0: 0 % 3 == 0 → included
        #expect(!pc.loadWords(forSession: 0).isEmpty)
        // Session 1: 1 % 3 != 0 → not included
        #expect(pc.loadWords(forSession: 1).isEmpty)
        // Session 2: 2 % 3 != 0 → not included
        #expect(pc.loadWords(forSession: 2).isEmpty)
        // Session 3: 3 % 3 == 0 → included
        #expect(!pc.loadWords(forSession: 3).isEmpty)
        // Session 6: 6 % 3 == 0 → included
        #expect(!pc.loadWords(forSession: 6).isEmpty)
    }

    @Test("Bucket 11 (mastered) is never included in sessions")
    func bucket11NeverIncluded() {
        let pc = PersistenceController(inMemory: true)
        let ctx = pc.viewContext
        let word = pc.addWord(word: "mastered", partOfSpeech: "noun", definition: "fully learned", context: ctx)
        word.bucket = 11
        pc.save(context: ctx)

        for session in Int32(0)...Int32(20) {
            #expect(pc.loadWords(forSession: session).isEmpty, "Session \(session): bucket 11 should never appear")
        }
    }
}

// MARK: - Persistence Tests

@Suite("PersistenceTests")
@MainActor
struct PersistenceTests {

    @Test("Add and fetch word")
    func addAndFetchWord() {
        let pc = PersistenceController(inMemory: true)
        let word = pc.addWord(word: "apple", partOfSpeech: "noun", definition: "a fruit")
        #expect(word.word == "apple")
        #expect(word.partOfSpeech == "noun")
        #expect(word.definition == "a fruit")
        #expect(word.bucket == 0)
        #expect(word.createdDate != nil)
    }

    @Test("Update word bucket")
    func updateWordBucket() {
        let pc = PersistenceController(inMemory: true)
        let word = pc.addWord(word: "banana", partOfSpeech: "noun", definition: "a yellow fruit")
        pc.updateWordBucket(word, newBucket: 5)
        #expect(word.bucket == 5)
        #expect(word.lastReviewDate != nil)
    }

    @Test("Delete word")
    func deleteWord() {
        let pc = PersistenceController(inMemory: true)
        let word = pc.addWord(word: "cherry", partOfSpeech: "noun", definition: "a red fruit")
        let objectID = word.objectID
        pc.deleteWord(word)
        let fetched = try? pc.viewContext.existingObject(with: objectID)
        #expect(fetched == nil || fetched?.isDeleted == true)
    }

    @Test("Session singleton — only one Session record created")
    func sessionSingleton() {
        let pc = PersistenceController(inMemory: true)
        let session1 = pc.getOrCreateSession()
        let session2 = pc.getOrCreateSession()
        #expect(session1.objectID == session2.objectID)
    }

    @Test("incrementSession increments sessionNumber")
    func incrementSession() {
        let pc = PersistenceController(inMemory: true)
        let session = pc.getOrCreateSession()
        let initial = session.sessionNumber
        pc.incrementSession()
        #expect(session.sessionNumber == initial + 1)
    }

    @Test("loadWords filters by session using Leitner formula")
    func loadWordsSessionFiltering() {
        let pc = PersistenceController(inMemory: true)
        let ctx = pc.viewContext

        // bucket 0: always in session 1 (1 % 1 == 0)
        let w0 = pc.addWord(word: "zero", partOfSpeech: "noun", definition: "zero bucket", context: ctx)
        w0.bucket = 0

        // bucket 1: in session 2 (2 % 2 == 0), not session 1 (1 % 2 != 0)
        let w1 = pc.addWord(word: "one", partOfSpeech: "noun", definition: "one bucket", context: ctx)
        w1.bucket = 1

        pc.save(context: ctx)

        let session1Words = pc.loadWords(forSession: 1)
        #expect(session1Words.contains { $0.objectID == w0.objectID })
        #expect(!session1Words.contains { $0.objectID == w1.objectID })

        let session2Words = pc.loadWords(forSession: 2)
        #expect(session2Words.contains { $0.objectID == w0.objectID })
        #expect(session2Words.contains { $0.objectID == w1.objectID })
    }
}

// MARK: - SessionStrategy Tests

@Suite("SessionStrategyTests")
@MainActor
struct SessionStrategyTests {

    @Test("moveUp increments bucket by 1")
    func moveUpIncrementsBucket() {
        let pc = PersistenceController(inMemory: true)
        let word = pc.addWord(word: "rise", partOfSpeech: "verb", definition: "to move upward")
        let strategy = SessionStrategy(persistenceController: pc)
        strategy.moveUp(word)
        #expect(word.bucket == 1)
    }

    @Test("moveUp caps bucket at 11")
    func moveUpCapsAt11() {
        let pc = PersistenceController(inMemory: true)
        let ctx = pc.viewContext
        let word = pc.addWord(word: "peak", partOfSpeech: "noun", definition: "the top", context: ctx)
        word.bucket = 11
        pc.save(context: ctx)
        let strategy = SessionStrategy(persistenceController: pc)
        strategy.moveUp(word)
        #expect(word.bucket == 11)
    }

    @Test("moveBack resets bucket to 0")
    func moveBackResetsTo0() {
        let pc = PersistenceController(inMemory: true)
        let ctx = pc.viewContext
        let word = pc.addWord(word: "fall", partOfSpeech: "verb", definition: "to drop", context: ctx)
        word.bucket = 7
        pc.save(context: ctx)
        let strategy = SessionStrategy(persistenceController: pc)
        strategy.moveBack(word)
        #expect(word.bucket == 0)
    }
}

// MARK: - DictionaryService Tests

@Suite("DictionaryServiceTests")
struct DictionaryServiceTests {

    @Test("parseResponse returns result from valid JSON")
    func parseResponseValidJSON() {
        let service = DictionaryService()
        let json = """
        [
          {
            "hwi": { "hw": "apple" },
            "fl": "noun",
            "shortdef": ["the usually round fruit of a tree of the rose family"]
          }
        ]
        """.data(using: .utf8)!

        let result = service.parseResponse(data: json)
        #expect(result != nil)
        #expect(result?.word == "apple")
        #expect(result?.partOfSpeech == "noun")
        #expect(result?.definition == "the usually round fruit of a tree of the rose family")
    }

    @Test("parseResponse returns nil for empty array")
    func parseResponseEmptyArray() {
        let service = DictionaryService()
        let json = "[]".data(using: .utf8)!
        let result = service.parseResponse(data: json)
        #expect(result == nil)
    }

    @Test("parseResponse returns nil for malformed JSON")
    func parseResponseMalformedJSON() {
        let service = DictionaryService()
        let json = "not json at all".data(using: .utf8)!
        let result = service.parseResponse(data: json)
        #expect(result == nil)
    }

    @Test("hasAPIKey is false when no key is set in environment")
    func hasAPIKeyFalseWhenMissing() {
        // In test environment, DICTIONARY_API_KEY is typically not set
        // DictionaryService reads from ProcessInfo.processInfo.environment
        // Since we can't set env vars at runtime, verify the logic works for empty key
        let service = DictionaryService()
        // The test environment likely has no key, so hasAPIKey == false
        // If the key IS set in the test environment, this test is a no-op
        if ProcessInfo.processInfo.environment["DICTIONARY_API_KEY"] == nil {
            #expect(service.hasAPIKey == false)
        } else {
            #expect(service.hasAPIKey == true)
        }
    }
}

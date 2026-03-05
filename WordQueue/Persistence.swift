//
//  Persistence.swift
//  WordQueue
//
//  Created by Will Dougherty on 1/14/26.
//

import CoreData

struct PersistenceController {
    static let shared = PersistenceController()

    var viewContext: NSManagedObjectContext {
        container.viewContext
    }

    @MainActor
    static let preview: PersistenceController = {
        let result = PersistenceController(inMemory: true)
        let context = result.container.viewContext
        let samples = [
            ("ephemeral", "adjective", "lasting for a very short time"),
            ("melancholy", "noun", "a feeling of pensive sadness"),
            ("ubiquitous", "adjective", "present everywhere at the same time"),
            ("eloquent", "adjective", "fluent or persuasive in speaking"),
            ("tenacious", "adjective", "holding firm to a course of action"),
            ("serendipity", "noun", "the occurrence of events by chance in a happy way"),
            ("resilient", "adjective", "able to recover quickly from difficulties"),
        ]
        for (w, pos, def) in samples {
            result.addWord(word: w, partOfSpeech: pos, definition: def, context: context)
        }
        result.save(context: context)
        return result
    }()

    let container: NSPersistentContainer

    init(inMemory: Bool = false) {
        container = NSPersistentContainer(name: "WordQueue")
        if inMemory {
            container.persistentStoreDescriptions.first!.url = URL(fileURLWithPath: "/dev/null")
        }
        container.loadPersistentStores { _, error in
            if let error = error as NSError? {
                print("Core Data store error: \(error), \(error.userInfo)")
            }
        }
        container.viewContext.automaticallyMergesChangesFromParent = true
    }

    @discardableResult
    func addWord(word: String, partOfSpeech: String, definition: String, context: NSManagedObjectContext? = nil) -> Word {
        let ctx = context ?? viewContext
        let newWord = Word(context: ctx)
        newWord.word = word
        newWord.partOfSpeech = partOfSpeech
        newWord.definition = definition
        newWord.bucket = 0
        newWord.createdDate = Date()
        save(context: ctx)
        return newWord
    }

    func loadWords(forSession sessionNumber: Int32) -> [Word] {
        let ctx = viewContext
        let request = NSFetchRequest<Word>(entityName: "Word")
        var bucketPredicates: [NSPredicate] = []
        for i in 0...10 {
            if sessionNumber % Int32(i + 1) == 0 {
                bucketPredicates.append(NSPredicate(format: "bucket == %d", i))
            }
        }
        guard !bucketPredicates.isEmpty else { return [] }
        request.predicate = NSCompoundPredicate(orPredicateWithSubpredicates: bucketPredicates)
        do {
            return try ctx.fetch(request)
        } catch {
            print("loadWords error: \(error)")
            return []
        }
    }

    func updateWordBucket(_ word: Word, newBucket: Int16) {
        word.bucket = newBucket
        word.lastReviewDate = Date()
        save(context: word.managedObjectContext ?? viewContext)
    }

    func deleteWord(_ word: Word) {
        let ctx = word.managedObjectContext ?? viewContext
        ctx.delete(word)
        save(context: ctx)
    }

    @discardableResult
    func getOrCreateSession(context: NSManagedObjectContext? = nil) -> Session {
        let ctx = context ?? viewContext
        let request = NSFetchRequest<Session>(entityName: "Session")
        request.fetchLimit = 1
        if let existing = try? ctx.fetch(request).first {
            return existing
        }
        let session = Session(context: ctx)
        session.sessionNumber = 0
        save(context: ctx)
        return session
    }

    func incrementSession() {
        let session = getOrCreateSession()
        session.sessionNumber += 1
        save()
    }

    func save(context: NSManagedObjectContext? = nil) {
        let ctx = context ?? viewContext
        guard ctx.hasChanges else { return }
        do {
            try ctx.save()
        } catch {
            print("Save error: \(error)")
        }
    }

    func wordCount() -> Int {
        let request = NSFetchRequest<Word>(entityName: "Word")
        return (try? viewContext.count(for: request)) ?? 0
    }
}

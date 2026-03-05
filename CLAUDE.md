# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

**WordQueue** is an iOS vocabulary learning app built in Swift/SwiftUI. It uses the **Leitner System** (12-bucket spaced repetition), the **Merriam-Webster Dictionary API** for definitions, and **Core Data** for local persistence. No backend or authentication required.

See `AGENTS.md` for the full implementation roadmap and `DictAPI.md` for the API reference.

## Commands

```bash
# Build for simulator
xcodebuild -project WordQueue.xcodeproj -scheme WordQueue -sdk iphonesimulator build

# Run all tests
xcodebuild test -project WordQueue.xcodeproj -scheme WordQueue -sdk iphonesimulator -destination 'platform=iOS Simulator,name=iPhone 16'

# Run a specific test
xcodebuild test -project WordQueue.xcodeproj -scheme WordQueue -sdk iphonesimulator -destination 'platform=iOS Simulator,name=iPhone 16' -only-testing:WordQueueTests/WordQueueTests/testWordBucketMovement
```

Unit tests use Swift's **`Testing` framework** (`@Test` macros and `#expect()` assertions, NOT XCTest). UI tests use XCTest.

**Core Data test suites must be annotated `@MainActor`** — Swift Testing runs `@Test` functions on background threads by default, and `NSManagedObjectContext` (`viewContext`) is `mainQueueConcurrencyType`. Accessing it off the main thread causes silent failures. Apply `@MainActor` to the entire `@Suite` struct, not individual tests.

## Architecture

The app is fully implemented. Key files and their roles:

### Data Layer — `Persistence.swift`
Singleton `PersistenceController` wrapping `NSPersistentContainer`. Needs CRUD methods: `addWord`, `loadWords(bucket:)`, `updateWordBucket`, `deleteWord`. Use `NSFetchRequest<Word>` with predicates for bucket filtering. Call `.save()` after all mutations.

### Core Data Model — `WordQueue.xcdatamodeld`
Replace the placeholder `Item` entity with:
- **`Word`** entity: `word` (String), `partOfSpeech` (String — "NOUN"/"VERB"/"ADJECTIVE"/"ADVERB"), `definition` (String), `bucket` (Int16, 0–11), `createdDate` (Date), `lastReviewDate` (Date, optional)
- **`Session`** entity: `sessionNumber` (Int32, default 0) — treated as a singleton record

### Business Logic — new files to create
- **`SessionStrategy.swift`**: Leitner algorithm. Session N includes bucket `i` if `sessionNumber % (i + 1) == 0` (for buckets 0–10; bucket 11 = mastered, never shown). Correct answer → `min(bucket + 1, 11)`. Incorrect → bucket 0.
- **`DictionaryService.swift`**: Reads API key from `ProcessInfo.processInfo.environment["DICTIONARY_API_KEY"]`. Parses `entries[0].hwi.hw` (word), `entries[0].fl` (part of speech), `entries[0].shortdef[0]` (definition). Cache results in Core Data — never look up the same word twice.

### UI Layer — `ContentView.swift` (to be split into separate view files)
Screen flow: `InitScreen` (7-word setup, first launch only) → `HomeScreen` → `FlashcardFront` → `FlashcardBack` → back to next card. Supporting screens: `WordManagementScreen`, `LearnedWordsScreen`. Reusable components: `SearchBar`, `WordCard`.

SwiftUI state patterns: `@FetchRequest` for reactive Core Data in views, `@StateObject` for lifecycle, `@Environment(\.managedObjectContext)` for Core Data access, `@State`/`@Binding` for local UI state.

## Configuration

The Merriam-Webster API key is stored in `.env` (gitignored) as `DICTIONARY_API_KEY`. The `.claude/hooks/block_env_read.sh` hook prevents accidental reads of this file.

API endpoint: `GET https://www.merriam-webster.com/api/v1/entries/en_US/{word}?key={API_KEY}`

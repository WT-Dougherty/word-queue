# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

**WordQueue** is an iOS vocabulary learning app built in Swift/SwiftUI. It uses the **Leitner System** (12-bucket spaced repetition), the **Merriam-Webster Dictionary API** for definitions, and **Core Data** for local persistence. No backend or authentication required.

See `AGENTS.md` for the full implementation roadmap.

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

### Data Layer — `Persistence.swift`
Singleton `PersistenceController` wrapping `NSPersistentContainer`. CRUD methods: `addWord`, `loadWords(forSession:)`, `updateWordBucket`, `deleteWord`, `getOrCreateSession`, `incrementSession`. `loadWords(forSession:)` builds OR-predicate from all buckets `i` (0–10) where `sessionNumber % (i + 1) == 0`.

### Core Data Model — `WordQueue.xcdatamodeld`
- **`Word`** entity: `word` (String), `partOfSpeech` (String), `definition` (String), `bucket` (Int16, 0–11), `createdDate` (Date), `lastReviewDate` (Date, optional)
- **`Session`** entity: `sessionNumber` (Int32) — singleton record created at app launch via `getOrCreateSession()`
- `codeGenerationType="class"` — Xcode auto-generates NSManagedObject subclasses; String attributes are `String?` even if marked required in the model editor

### Business Logic
- **`SessionStrategy.swift`**: `ObservableObject`. Holds `sessionWords: [Word]`, `currentIndex: Int`. `loadSession()` fetches words for current session number. `moveUp(_:)` → `min(bucket+1, 11)`. `moveBack(_:)` → bucket 0. `endSession()` calls `incrementSession()`.
- **`DictionaryService.swift`**: `ObservableObject`. POSTs `{ "word": term }` to `https://word-queue-agent.vercel.app/word`. No API key required. `searchWord(_:)` is `async`. `parseResponse(data:)` is synchronous and testable. Response shape: `{ "word", "partOfSpeech", "definition" }`.

### UI Layer
- **`ContentView.swift`**: Router only. `@FetchRequest` on all `Word` entities; routes to `InitScreen` if `< 7 words`, else `HomeScreen`.
- **`Views/`**: `InitScreen` (7-word onboarding), `HomeScreen` (session entry + nav), `FlashcardFront`, `FlashcardBack`, `WordManagementScreen`, `LearnedWordsScreen`
- **`WordQueueApp.swift`**: App entry. Injects `managedObjectContext`, `SessionStrategy`, and `DictionaryService` as environment objects.

SwiftUI state patterns: `@FetchRequest` for reactive Core Data in views, `@StateObject` for lifecycle, `@Environment(\.managedObjectContext)` for Core Data access, `@State`/`@Binding` for local UI state.

## Configuration

Word lookup uses the WordQueue Agent API — no API key required.

API endpoint: `POST https://word-queue-agent.vercel.app/word` — body `{ "word": "..." }`, response `{ "word", "partOfSpeech", "definition" }`

## Project File Management

Uses **PBXFileSystemSynchronizedRootGroup** (Xcode 16) — new `.swift` files added under `WordQueue/` or `WordQueueTests/` are automatically included in the build without editing `project.pbxproj`.

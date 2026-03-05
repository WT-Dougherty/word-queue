# AGENTS.md

This file provides comprehensive instructions for agents building the WordQueue iOS app.

## Project Overview

WordQueue is an iOS vocabulary learning app built entirely in **Swift/SwiftUI**. It uses the **Leitner System** for spaced repetition flashcard scheduling, fetches word definitions from the **Merriam-Webster Dictionary API**, and stores all data locally with **Core Data**.

### Key Design Principles

- **Minimal user input**: Maximize learning effectiveness with minimal friction
- **Local-only**: No authentication or backend required; Core Data for persistence
- **Leitner System**: 12 word buckets with progressive review intervals for optimal retention

---

## Current State & Implementation Roadmap

### What Exists

- **Project structure**: Xcode project with SwiftUI app scaffold
- **Entry point**: `WordQueueApp.swift` initializes `PersistenceController.shared`
- **Data layer**: `Persistence.swift` contains singleton `PersistenceController` wrapping `NSPersistentContainer`
- **Core Data model**: `WordQueue.xcdatamodeld` (placeholder `Item` entity)
- **UI scaffold**: `ContentView.swift` with mock `Word` struct and `WordRow` view
- **Test infrastructure**: `WordQueueTests/` with Swift `Testing` framework

### What Needs Implementation

1. **Core Data Model** — Replace placeholder `Item` entity with proper `Word` entity
2. **Word Entity** — Map to Core Data with attributes: word (String), partOfSpeech (String), definition (String), bucket (Int)
3. **Session Management** — Track current session number and which bucket is active
4. **Leitner Algorithm** — Implement `SessionStrategy` to determine which words appear in each session
5. **API Integration** — Wire up Merriam-Webster API calls in word search/addition flow
6. **UI Flow** — Implement all screens: INIT, HOME, FLASH_FRONT, FLASH_BACK
7. **Data Access Layer** — Create persistence layer to load/save words and session state

---

## Architecture

### Directory Structure

```
WordQueue/
├── WordQueueApp.swift              # App entry point
├── Persistence.swift               # Core Data singleton
├── ContentView.swift               # Main UI (to be refactored)
├── WordQueue.xcdatamodeld/         # Core Data model
└── Assets.xcassets/
WordQueueTests/
├── WordQueueTests.swift            # Unit tests
```

### Key Components

#### 1. Data Layer

**File**: `Persistence.swift`

- Singleton `PersistenceController` wraps `NSPersistentContainer("WordQueue")`
- Provides `managedObjectContext` to SwiftUI views via environment
- Add methods:
  - `addWord(_ word: Word) -> Bool` — Create and save Word entity
  - `loadWords(bucket: Int) -> [Word]` — Fetch words from specific bucket
  - `updateWordBucket(_ word: Word, newBucket: Int)` — Move word between buckets
  - `deleteWord(_ word: Word)` — Remove word and save

**Implementation note**: Core Data uses managed objects, not Swift structs. Query using `NSFetchRequest<Word>` with predicates for bucket filtering.

#### 2. Core Data Model

**File**: `WordQueue.xcdatamodeld/WordQueue.xcdatamodel/contents`

Replace the placeholder `Item` entity with:

```
Entity: Word
Attributes:
  - word: String (required)
  - partOfSpeech: String (required, values: "NOUN", "VERB", "ADJECTIVE", "ADVERB")
  - definition: String (required)
  - bucket: Int16 (required, default: 0, range: 0-11)
  - createdDate: Date (required)
  - lastReviewDate: Date (optional)

Entity: Session (singleton-like)
Attributes:
  - sessionNumber: Int32 (required, default: 0)
```

#### 3. Business Logic Layer

Create new files as needed:

**`SessionStrategy.swift`** — Implements Leitner System algorithm

```swift
class SessionStrategy {
    private let persistenceController: PersistenceController
    private var sessionNumber: Int = 0

    // Returns words that should appear in the current session
    func getSessionWords() -> [Word] {
        // Algorithm: for bucket i (0-10), include if sessionNumber % (i+1) == 0
        // Bucket 11 (mastered) never appears
    }

    // Move word up one bucket (correct answer)
    func moveUp(_ word: Word) {
        // Move to min(bucket + 1, 11)
    }

    // Move word back to bucket 0 (incorrect answer)
    func moveBack(_ word: Word) {
        // Move to bucket 0
    }

    // Save session state and reset for next session
    func endSession() {
        // Increment sessionNumber in Core Data
    }
}
```

**`DictionaryService.swift`** — Merriam-Webster API integration

```swift
class DictionaryService {
    private let apiKey: String

    init(apiKey: String = ProcessInfo.processInfo.environment["DICTIONARY_API_KEY"] ?? "") {
        self.apiKey = apiKey
    }

    func searchWord(_ term: String) async -> Word? {
        // Fetch from https://www.merriam-webster.com/api/...
        // Parse JSON response
        // Return Word object or nil if not found
    }
}
```

See `DictAPI.md` for API response structure.

#### 4. UI Layer

**`ContentView.swift`** — Main app scaffold (to be refactored into multiple views)

The UI follows this flow:

```
INIT (first launch only)
  ├─ Prompt user to add 7 words
  └─ Transition to HOME

HOME
  ├─ [Start Session] → FLASH_FRONT
  ├─ [Add/Remove Words] → WORD_MANAGEMENT
  └─ [View Learned Words] → LEARNED_WORDS

FLASH_FRONT (word study session)
  ├─ Display: word, part of speech, user input box, submit button
  └─ Submit → FLASH_BACK

FLASH_BACK
  ├─ Display: word, part of speech, user answer, correct definition
  ├─ [✓ Correct] → Move word up, next card
  └─ [✗ Incorrect] → Move word back, next card

LEARNED_WORDS
  └─ Scrollable list of mastered words (bucket 11)
```

Break `ContentView.swift` into separate view files:

- `InitScreen.swift`
- `HomeScreen.swift`
- `FlashcardFront.swift`
- `FlashcardBack.swift`
- `WordManagementScreen.swift`
- `LearnedWordsScreen.swift`
- `SearchBar.swift` (reusable component)
- `WordCard.swift` (reusable component)

---

## Implementation Steps

### Phase 1: Data Model & Persistence

1. Update `WordQueue.xcdatamodeld` with `Word` and `Session` entities
2. Enhance `Persistence.swift` with CRUD methods
3. Add migration/initialization logic to create `Session` record on first launch

**Testing**: Write unit tests for persistence layer (add, fetch, update, delete)

### Phase 2: Business Logic

1. Implement `SessionStrategy` with Leitner algorithm
2. Implement `DictionaryService` with API integration (test with mock API responses first)
3. Create helper service for session/word state management

**Testing**: Unit test Leitner algorithm with various scenarios (words moving up/down, session filtering)

### Phase 3: UI Development

1. Implement INIT screen (7-word setup)
2. Implement HOME screen with navigation
3. Implement flashcard screens (FLASH_FRONT, FLASH_BACK)
4. Implement supporting screens (WORD_MANAGEMENT, LEARNED_WORDS)

**Testing**: UI tests for navigation flow and user interactions

### Phase 4: Integration

1. Connect UI to persistence layer
2. Wire up API search in word management
3. End-to-end testing through full session flow

---

## Building & Testing

### Build

```bash
# Build for simulator
xcodebuild -project WordQueue.xcodeproj -scheme WordQueue -sdk iphonesimulator build

# Build for release (device)
xcodebuild -project WordQueue.xcodeproj -scheme WordQueue -configuration Release build
```

### Run

```bash
# From Xcode: Product → Run (Cmd+R)
# Or via terminal:
xcodebuild -project WordQueue.xcodeproj -scheme WordQueue -sdk iphonesimulator -destination 'platform=iOS Simulator,name=iPhone 16' run
```

### Test

```bash
# Run all tests
xcodebuild test -project WordQueue.xcodeproj -scheme WordQueue -sdk iphonesimulator -destination 'platform=iOS Simulator,name=iPhone 16'

# Run specific test class
xcodebuild test -project WordQueue.xcodeproj -scheme WordQueue -sdk iphonesimulator -destination 'platform=iOS Simulator,name=iPhone 16' -only-testing:WordQueueTests/WordQueueTests

# Run specific test
xcodebuild test -project WordQueue.xcodeproj -scheme WordQueue -sdk iphonesimulator -destination 'platform=iOS Simulator,name=iPhone 16' -only-testing:WordQueueTests/WordQueueTests/testWordBucketMovement
```

### Test Framework

Uses Swift's `Testing` framework (not XCTest):

- Import: `@testable import WordQueue`
- Syntax: `@Test` macros and `#expect()` assertions
- Example:
  ```swift
  @Test
  func testWordMovesUpBucket() {
      let word = Word(word: "apple", partOfSpeech: "NOUN", definition: "a fruit", bucket: 0)
      strategy.moveUp(word)
      #expect(word.bucket == 1)
  }
  ```

---

## Configuration

### Merriam-Webster API Key

1. Get API key from [Merriam-Webster Developer](https://www.dictionaryapi.com/)
2. Store in `.env` (gitignored):
   ```
   DICTIONARY_API_KEY=your_key_here
   ```
3. In Xcode build settings or at runtime:
   ```swift
   let apiKey = ProcessInfo.processInfo.environment["DICTIONARY_API_KEY"] ?? ""
   ```

### App Initialization

`WordQueueApp.swift` sets up:

- `PersistenceController.shared` singleton
- `managedObjectContext` injected into SwiftUI environment
- First-launch detection to show INIT screen

---

## Key Implementation Notes

### Leitner System Algorithm

- **12 buckets** (indices 0–11)
- **Bucket 11** = mastered words (never appear in sessions)
- **Session N**: For each bucket `i` (0–10), include words if `sessionNumber % (i + 1) == 0`
  - Session 1: buckets 0 (1%1=0)
  - Session 2: buckets 0, 1 (2%1=0, 2%2=0)
  - Session 3: buckets 0, 2 (3%1=0, 3%3=0)
  - Session 6: buckets 0, 1, 2, 5 (coverage increases)
- **Correct answer**: Move word to next bucket (or stay at 11 if already mastered)
- **Incorrect answer**: Reset word to bucket 0

### Core Data Best Practices

- Use `@FetchRequest` in SwiftUI views for reactive updates
- Batch operations in transaction blocks for performance
- Use predicates for filtering (e.g., `bucket == 3`)
- Call `.save()` on context after mutations
- Handle threading: Core Data context operations on main thread by default

### SwiftUI State Management

- Use `@StateObject` for view lifecycle (persistence controller)
- Use `@Environment(\.managedObjectContext)` to access Core Data
- Use `@State` for local UI state (form input, sheet visibility)
- Use `@Binding` to pass state modifications to child views

---

## Testing Strategy

### Unit Tests

- Persistence layer: Add, fetch, update, delete operations
- Leitner algorithm: Word bucket transitions, session filtering logic
- Dictionary service: API parsing (mock responses)

### UI Tests

- Navigation between screens
- Word addition flow (search → select → save)
- Session flow (start → answer cards → end)
- Data persistence across app restarts

### Coverage Goals

- Target 80%+ coverage for business logic
- Focus on Leitner algorithm correctness (critical path)
- Mock external API calls in tests

---

## Debugging & Common Issues

### Core Data Not Persisting

- Check that `PersistenceController.shared.save()` is called after mutations
- Verify `NSPersistentStoreDescription` location is writable
- In tests, use in-memory store: `.inMemory`

### API Integration Issues

- Verify `DICTIONARY_API_KEY` environment variable is set
- Check API quota limits (Merriam-Webster has rate limits)
- Log response status codes and JSON parsing errors
- Test with hardcoded mock responses first

### SwiftUI Refreshing Issues

- Ensure views use `@FetchRequest` for reactive Core Data updates
- Avoid holding mutable references to managed objects across view updates
- Use `objectWillChange` publisher for custom state management

---

## References

- [Apple Core Data Documentation](https://developer.apple.com/documentation/coredata)
- [SwiftUI Documentation](https://developer.apple.com/xcode/swiftui/)
- [Swift Testing Framework](https://developer.apple.com/documentation/testing)
- [Merriam-Webster API](https://www.dictionaryapi.com/)
- [Leitner System](https://en.wikipedia.org/wiki/Leitner_system)
- See `CLAUDE.md` for Claude-specific guidance
- See `DictAPI.md` for Merriam-Webster API response structure

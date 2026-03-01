# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

WordQueue is an iOS app for learning and retaining vocabulary, built entirely in Swift/SwiftUI. The app is designed around minimal user input and uses the **Leitner System** for spaced repetition flashcard scheduling. Word definitions are fetched via the **Merriam-Webster Dictionary API**. All data is stored locally using **Core Data** — no authentication or backend required.

## Building and Testing

This is an Xcode project. All build, run, and test operations should be performed through Xcode or `xcodebuild`.

```bash
# Build from command line
xcodebuild -project WordQueue.xcodeproj -scheme WordQueue -sdk iphonesimulator build

# Run all tests
xcodebuild test -project WordQueue.xcodeproj -scheme WordQueue -sdk iphonesimulator -destination 'platform=iOS Simulator,name=iPhone 16'

# Run a single test (Swift Testing framework uses `@Test` annotations)
xcodebuild test -project WordQueue.xcodeproj -scheme WordQueue -sdk iphonesimulator -destination 'platform=iOS Simulator,name=iPhone 16' -only-testing:WordQueueTests/WordQueueTests/example
```

Tests use Swift's `Testing` framework (`@testable import WordQueue`, `@Test`, `#expect(...)`).

## Architecture

**Entry point:** `WordQueueApp.swift` — initializes `PersistenceController.shared` and injects the Core Data `managedObjectContext` into the SwiftUI environment.

**Data layer:** `Persistence.swift` — singleton `PersistenceController` wrapping an `NSPersistentContainer` named `"WordQueue"`. The Core Data model (`WordQueue.xcdatamodeld`) currently has a placeholder `Item` entity with a `timestamp` attribute; this needs to be replaced with a proper `Word` entity.

**UI layer:** `ContentView.swift` — currently contains in-progress scaffold with a local `Word` struct (not yet wired to Core Data) and `WordRow` view.

## Planned UI Flow (from WordQueue.md)

1. **INIT screen** — prompt user to add 7 initial words before first use
2. **HOME screen** — options to add words, start a session, edit words, view mastered words
3. **FLASH_FRONT** — flashcard showing the word; user selects part of speech and writes definition, then submits
4. **FLASH_BACK** — reveals correct definition; user self-evaluates, advancing to next card
5. Session ends when all due cards are shown; returns to HOME

The Leitner System logic determines which words appear in each session based on the user's self-evaluation history.

## GitHub Automation

- **`claude.yml`** — triggers Claude Code on issues/PRs when `@claude` is mentioned in comments or issue bodies
- **`claude-code-review.yml`** — runs automated Claude code review on every pull request
- Both workflows require `ANTHROPIC_API_KEY` to be set as a repository secret

## Environment

- `.env` is gitignored — use it locally for the Merriam-Webster API key
- The Merriam-Webster API integration is planned but not yet implemented

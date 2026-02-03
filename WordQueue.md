# WordQueue
This document will detail WordQueue, which is to be a mobile app in the iOS ecosystem. The app will be written entirely using Swift, with potential for API expansion for additional functionality in the future.

----------------------------------------------------------------------------------------------------
## Introduction
The purpose of WordQueue is to help users learn and *retain* new vocabulary. The design of WordQueue is modeled after the paradigm of minimal user input. I aim to make the app maximally effective while requiring very little from the user beyond bare intuition.

----------------------------------------------------------------------------------------------------
## Architecture
The app will be entirely hosted locally, and as such doesn't require authentication. Words will be stored in local core data. Documentation for using core data is [here](http://developer.apple.com/documentation/coredata/creating-a-core-data-model). In the future, I may wire an AI agent to check user responses for correctness. I would create a simple proxy server to ensure that this addition would be independent of the MVP.

To add new words, I will use the Merriam Webster Dictionary API.

----------------------------------------------------------------------------------------------------
## Design
The app is simple. Upon the initial launch, you are prompted to add 10 initial words (UI element INIT). Once these are added, You are directed to the homescreen (UI element HOME). There will be options to add new words, start a new session, edit existing words, and view your mastered words.
The algorithm that dictates the frequency at which the user sees a word is the *Lietner System*. When users start a new session, they will be presented with a flashcard (UI element FLASH_FRONT). The flashcard will include the word, a dropdown for part of speech, and a text input box where you are prompted to give the definition. There will be a submit button for the user to press once they have selected a part of speech and written the definition. This button will cause the card to flip, revealing the backside of the card (UI element FLASH_BACK). Once the user evaluates their response, the next card will be presented. Once all words for a given session are presented, we are brought back to the homescreen.

**DESCRIPTION FOR THE LIETNER SYSTEM**


## UI Elements
### INIT
This screen 

### HOME
At the top right of the screen, there will be a button to add new words (see functionality 1). In the middle of the screen there are buttons to *start session* to start a new session (see pages 1), *edit words* to manage which words are being studied (see pages 2), and *mastered words* to view the words that you have mastered (see pages 3).


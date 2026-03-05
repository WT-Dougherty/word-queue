# WordQueue

This document will detail WordQueue, which is to be a mobile app in the iOS ecosystem. The app will be written entirely using Swift, with potential for API expansion for additional functionality in the future.

This file is intended to provide Claude Code with information on how I want it to implement my app.

---

## Introduction

The purpose of WordQueue is to help users learn and _retain_ new vocabulary. The design of WordQueue is modeled after the paradigm of minimal user input. I aim to make the app maximally effective while requiring very little from the user beyond bare intuition. The class descriptions throughout this document are language-agnostic.

SwiftUI follows the MVC pattern, and I'm mainly going to describe the implementation of the model (from the perspective of SwiftUI). I will have seperate controllers, but these will only be accessible by the SwiftUI model, or the application logic.

---

## Architecture

### Database

Words will be stored in local core data. Documentation for using core data is [here](http://developer.apple.com/documentation/coredata/creating-a-core-data-model). The usage of core data and impartiality towards persistence beyond the lifetime of the device means that no user information needs to be stored. A single table `WORDS` will be used to store words. The table will have the following columns:
`WORD`: VARCHAR,
`PART_OF_SPEECH`: VARCHAR,
`DEFINITION`: VARCHAR,
`CURRENT_BUCKET`: INT

Another table `SESSION` will be used to store the current session. It has a single column, and a single row:
`CURRENT_SESSION`: int

### Archaic Types

There will be an enum called PartOfSpeech, defined as follows:
enum PartOfSpeech { NOUN, VERB, ADJECTIVE, ADVERB }

The 'Word' class will be integral to the app's functionality. The Word class will have three private attributes: word (of type string), partOfSpeech (of type PartOfSpeech), and definition (of type string). There will be public getters and setters for each of these attributes.

### Controllers/ Services

#### DBController

The DBController class will be used to process requests for words from elsewhere in the application. In actuality, this class is more of a service (DBController will perform SQL queries), but I'm calling it a controller because the interface more closely resembles that of a controller. There will be a few methods associated with the interface:

- AddWord(word: Word) -> boolean
- RemoveWord(word: Word) -> boolean
- ChangeBucket(word: Word, new_bucket: int) -> boolean
- GetBucket(bucket: int) -> Word[]

#### DictionaryController

The DictionaryController class will be used to fetch words from the Merriam Webster Dictionary API. My Merriam Webster API key is stored as the environment variable DICTIONARY_API_KEY. The interface will look as follows:

- GetWord(word: string) -> Word

Note that the controllers always feed Word objects to the method caller. Words as strings (ex. "apple") should not be propegated through the application. The DictionaryController object will be a composite object held by the class responsible for user input of new words. Throughout the application model, Word objects will be the common data format.

### Data Objects

The algorithm that determines the ordering of words in a given study session will be implemented using the SessionStrategy class.

#### WordBucket

The WordBucket class will be used to store words in independent buckets. There is a single attribute- contents: Word[]. The interface looks as follows:

- GetWords() -> Word[]
- AddWord(word: Word) -> void
- RemoveWord(word: Word) -> Word

#### WordContainer

This class holds all of the words that are in the DB. This class is a singleton. The class has one attribute- buckets: Bucket[], and the interface has the following methods:

- AddWord(word: Word, bucket: int) -> void
- RemoveWord(word: Word, bucket: int) -> Word
- GetBucket(bucket: int) -> WordBucket

### API Interface

#### ModelFacade

The ModelFacade class will be used to provide a standard API interface for SwiftUI. This object should be a singleton. I want it to have the following attributes, assigned in the constructor:

- dictionaryController: DictionaryController
- dbController: DBController
- _private_ wordContainer: WordContainer

The interface has the following methods:

- FetchWord(word: Word) -> Optional(Word)
- AddWord(word: Word) -> void
- - Adds a word to the database (and to bucket 0 in word container)
- RemoveWord(word: Word) -> Word
- - Removes a word from the database (and word container)
- Load() -> void
- - Loads words from storage to wordContainer
- Store() -> void
- - Updates the bucket number associated with each word in storage after each session

Load() is called once when the application opens (in the constructor of ModelFacade). Store() is called after each session so that the database stays up to date.

## User Interface

### SessionStrategy

This class is used to run a session. The only attribute is the populated instance of WordContainer (private). The interface has the following methods:

- _private_ MoveUp(word: Word, bucket: int) -> void
- - This function moves a word to the next bucket in the bucket array
- _private_ MoveBack(word: Word, bucket: int) -> void
- - This function moves a word to the bucket at index 0
- RunSession(session: int) -> void

#### Description of the RunSession Function

I'm going to be feeding words to the user according to the _Lietner System_. There will be 12 buckets in the container. The algorithm is a simple for loop: for i in range(11), if session%(i+1) == 0, then feed the words in bucket i to the user. Note that the 12th bucket (the bucket at index 11) is never added to sessions. This is because words in the 12th bucket are considered mastered.

Note that the return type is void. This function will be used by SwiftUI to generate cards onscreen. As the user answers correctly/ incorrectly, SessionStrategy will move words accordingly as the session runs.

### Common Components

#### Search

The search bar should be used to search new words. When the user submits their word, a request is sent to the ModelFacade, which delegates the search to the DictionaryController. If the word is found, then the Word object is sent back up and displayed underneath the search bar as a pressable option. If the user presses the option, then the word is addded. If the word is not found, then the search bar informs the user, and the user is unable to add the word.

#### Card

Words are always displayed to the user on cards. The frontside of the card shows the word and the part of speech. There is also a text input box, into which the user can enter what they believe the definition to be. Under this, there is a submit button.

On submit, the card flips. On the backside, the word is shown, along with the part of speech, the user's submitted definition, and the _actual_ definition. Under this, there are two buttons, side by side: a green check and a red x. If the user believes their definition is close enough to the actual definition, they press the green check, and if not, they press the red x.

Of course, as this happens, the SessionStrategy object is updated accordingly. If the user got the word right, it moves to the next bucket, and if the user got it wrong, it moves back to the base bucket.

#### Word List

This component is just a scrollable list of words. They are arranged stacked vertically.

### First Launch

When the user first launches the application, they should be prompted to enter seven words. They can use the search component to search for words. As the user adds words, they are added to a word list component.

### Home

The homepage has three buttons: run session, add/remove words, view learned words. These buttons bring you to those pages.

### Run Session

Use the SessionStrategy class to run sessions. When the session is complete, return to the home page.

### Add/ Remove Words

This is where the user adds/removes words. All words are stored on a word list, and the user can add new words (using the search component) and remove words by sliding on the

### View Learned Words

This page provides a word list of the words in the learned bucket (index 11)

# Merriam-Webster Dictionary API Reference

This document describes the Merriam-Webster Dictionary API used by WordQueue to fetch word definitions.

## Overview

- **API Endpoint**: `https://www.dictionaryapi.com/api/v3/references/collegiate/json/{word}?key={key}`
- **Authentication**: API key passed as query parameter `key`
- **Format**: JSON
- **Rate Limiting**: Varies by tier (free tier: ~1000 requests/day)
- **Documentation**: [Official JSON Reference](https://dictionaryapi.com/products/json)

## Setup

1. Key is stored as environment variable `DICTIONARY_API_KEY`
2. Pass to Swift as:
   ```swift
   let apiKey = ProcessInfo.processInfo.environment["DICTIONARY_API_KEY"] ?? ""
   ```

## API Endpoint

### Search Words

```
GET https://www.merriam-webster.com/api/v1/entries/en_US/{word}?key={API_KEY}
```

**Parameters:**

- `word`: The word to look up (URL-encoded)
- `key`: Your API key

**Response:** Array of entry objects (can have multiple homographs/meanings)

## Response Structure

The API returns an **array** of entry objects. Each entry represents a different word form or homograph.

### Key Fields for WordQueue

| Field      | Type   | Description                                                                    |
| ---------- | ------ | ------------------------------------------------------------------------------ |
| `hwi.hw`   | string | Headword (the word itself)                                                     |
| `fl`       | string | Functional label (part of speech): `noun`, `verb`, `adjective`, `adverb`, etc. |
| `shortdef` | array  | Array of short definitions (first 3 senses)                                    |
| `def`      | array  | Complete definition section (complex structure; use `shortdef` for simplicity) |

## Example Response: "test"

```json
[
  {
    "meta": {
      "id": "test:1",
      "uuid": "abc123...",
      "stems": ["test", "tests", "tested", "testing"],
      "offensive": false
    },
    "hom": 1,
    "hwi": {
      "hw": "test"
    },
    "fl": "noun",
    "shortdef": [
      "the procedure of submitting a statement to such conditions or operations as will lead to its proof or disproof",
      "a set of questions or exercises evaluating skill or knowledge",
      "ordeal"
    ]
  },
  {
    "meta": {
      "id": "test:2",
      "uuid": "def456...",
      "stems": ["test"]
    },
    "hom": 2,
    "hwi": {
      "hw": "test"
    },
    "fl": "verb",
    "shortdef": [
      "to undergo a test",
      "to be assigned a standing or evaluation on the basis of tests",
      "to examine for the presence of disease or bodily abnormality"
    ]
  }
]
```

## Parsing for WordQueue

### Recommended Approach

For WordQueue, use **the first entry** with a valid definition, and extract:

1. **Word**: `entries[0].hwi.hw`
2. **Part of Speech**: `entries[0].fl` (already in correct format: `noun`, `verb`, etc.)
3. **Definition**: First element of `entries[0].shortdef` array

### Example Parsing (Swift-like pseudocode)

```swift
guard let entries = response as? [[String: Any]],
      let firstEntry = entries.first else { return nil }

let word = (firstEntry["hwi"] as? [String: Any])?["hw"] as? String ?? ""
let partOfSpeech = firstEntry["fl"] as? String ?? "UNKNOWN"
let definitions = firstEntry["shortdef"] as? [String] ?? []
let definition = definitions.first ?? "No definition found"

return Word(
    word: word,
    partOfSpeech: partOfSpeech,
    definition: definition,
    bucket: 0
)
```

## Error Handling

### No Results (404)

If a word is not found, the API returns an empty array `[]`.

**Handle in code:**

```swift
if response.isEmpty {
    return nil  // Word not found
}
```

### Invalid API Key (401)

The API will return an error if the key is missing or invalid.

**Handle in code:**

- Verify `DICTIONARY_API_KEY` environment variable is set
- Check API quota hasn't been exceeded
- Log response status code for debugging

### Network Errors

Standard HTTP error codes apply:

- `429`: Rate limited (too many requests)
- `500`: Server error

## Testing

### Mock Response for Testing

For unit tests, mock this response for the word "apple":

```json
[
  {
    "hwi": { "hw": "apple" },
    "fl": "noun",
    "shortdef": ["the usually round fruit of a tree of the rose family"]
  }
]
```

### Test URLs (No Key Required)

For quick manual testing:

- Replace `{word}` and `{key}` in the endpoint URL above
- Example: `https://www.merriam-webster.com/api/v1/entries/en_US/apple?key=YOUR_KEY`

## Common Fields (Reference)

For developers needing more detail, the full API includes:

- `meta`: Entry metadata (id, unique id, stems for searching)
- `hom`: Homograph number (distinguishes "wind" noun vs. "wind" verb)
- `prs`: Array of pronunciations (phonetic + audio)
- `ins`: Inflections (conjugations, plurals)
- `def`: Full definition section (nested sense structures)
- `et`: Etymology/word origin
- `date`: First known use
- `vis`: Verbal illustrations (example sentences)

See [official documentation](https://dictionaryapi.com/products/json#sec-2) for complete structure.

## Rate Limiting & Quotas

Free tier API key:

- ~1000 requests per day
- Only fetch definitions when user adds a new word

Store fetched definitions in Core Data so the same word is never looked up twice. This should be done when the user adds new words.

---

**Last Updated:** March 5, 2026  
**API Version:** Merriam-Webster API v1

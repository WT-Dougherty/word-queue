//
//  DictionaryService.swift
//  WordQueue
//
//  Created by Will Dougherty on 1/14/26.
//

import Foundation

struct DictionaryResult {
    let word: String
    let partOfSpeech: String
    let definition: String
}

class DictionaryService: ObservableObject {
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil

    private let apiKey: String

    var hasAPIKey: Bool {
        !apiKey.isEmpty
    }

    init() {
        self.apiKey = ProcessInfo.processInfo.environment["DICTIONARY_API_KEY"] ?? ""
    }

    func searchWord(_ term: String) async -> DictionaryResult? {
        guard hasAPIKey else {
            await MainActor.run { errorMessage = "API key not configured" }
            return nil
        }

        let encodedTerm = term.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? term
        let urlString = "https://dictionaryapi.com/api/v3/references/collegiate/json/\(encodedTerm)?key=\(apiKey)"

        guard let url = URL(string: urlString) else {
            await MainActor.run { errorMessage = "Invalid URL" }
            return nil
        }

        await MainActor.run {
            isLoading = true
            errorMessage = nil
        }

        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            let result = parseResponse(data: data)
            await MainActor.run {
                isLoading = false
                if result == nil { errorMessage = "Word not found" }
            }
            return result
        } catch {
            await MainActor.run {
                isLoading = false
                errorMessage = error.localizedDescription
            }
            return nil
        }
    }

    func parseResponse(data: Data) -> DictionaryResult? {
        guard let json = try? JSONSerialization.jsonObject(with: data) as? [[String: Any]],
              let first = json.first,
              let hwi = first["hwi"] as? [String: Any],
              let hw = hwi["hw"] as? String,
              let fl = first["fl"] as? String,
              let shortdefs = first["shortdef"] as? [String],
              let definition = shortdefs.first
        else { return nil }

        return DictionaryResult(word: hw.replacingOccurrences(of: "*", with: ""), partOfSpeech: fl, definition: definition)
    }
}

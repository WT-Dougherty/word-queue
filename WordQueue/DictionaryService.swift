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

    private let endpoint = URL(string: "https://word-queue-agent.vercel.app/word")!

    func searchWord(_ term: String) async -> DictionaryResult? {
        var request = URLRequest(url: endpoint)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        guard let body = try? JSONSerialization.data(withJSONObject: ["word": term]) else {
            await MainActor.run { errorMessage = "Failed to encode request" }
            return nil
        }
        request.httpBody = body

        await MainActor.run {
            isLoading = true
            errorMessage = nil
        }

        do {
            let (data, _) = try await URLSession.shared.data(for: request)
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
        guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let word = json["word"] as? String,
              let partOfSpeech = json["partOfSpeech"] as? String,
              let definition = json["definition"] as? String
        else { return nil }

        return DictionaryResult(word: word, partOfSpeech: partOfSpeech, definition: definition)
    }
}

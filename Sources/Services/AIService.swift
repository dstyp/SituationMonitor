// AIService.swift
// SituationMonitor — on-device NLP + optional Groq cloud summarisation
//
// Tier 1 (future): Apple Foundation Models — when tvOS gains support
// Tier 2: NaturalLanguage framework — entity extraction, language detection
//          Built-in, zero download, works on all Apple TV hardware
// Tier 3: Groq API (cloud) — fast summaries if user provides a key
//
// All tiers degrade gracefully — the app works without any AI configured.

import Foundation
import NaturalLanguage

actor AIService {
    static let shared = AIService()
    private init() {}

    // MARK: - Entity Extraction (NLTagger — always available)

    /// Extract named entities (people, places, organisations) from text.
    /// Uses Apple's NLTagger — no model download, works offline.
    nonisolated func extractEntities(from text: String) -> [NewsItem.NamedEntity] {
        let tagger = NLTagger(tagSchemes: [.nameType])
        tagger.string = text

        var entities: [NewsItem.NamedEntity] = []
        var seen = Set<String>()

        let options: NLTagger.Options = [.omitPunctuation, .omitWhitespace, .joinNames]
        tagger.enumerateTags(in: text.startIndex..<text.endIndex,
                             unit: .word,
                             scheme: .nameType,
                             options: options) { tag, range in
            guard let tag else { return true }
            let entity = String(text[range]).trimmingCharacters(in: .whitespaces)
            guard entity.count > 1, !seen.contains(entity) else { return true }
            seen.insert(entity)

            let type: NewsItem.NamedEntity.EntityType
            switch tag {
            case .personalName:     type = .person
            case .placeName:        type = .place
            case .organizationName: type = .organization
            default:                return true
            }
            entities.append(.init(text: entity, type: type))
            return true
        }
        return entities
    }

    // MARK: - Language Detection

    /// Detect the dominant language of a text string.
    /// Returns BCP-47 language code, e.g. "en", "ar", "ru", "zh-Hans"
    nonisolated func detectLanguage(of text: String) -> String? {
        let recogniser = NLLanguageRecognizer()
        recogniser.processString(text)
        return recogniser.dominantLanguage?.rawValue
    }

    // MARK: - AI Summary via Groq (optional, cloud)

    /// Summarise a news article using Groq's free cloud API.
    /// Returns nil immediately if no Groq key is configured.
    func summarise(article: NewsItem) async -> String? {
        guard let key = KeychainService.load(key: .groqAPIKey),
              !key.trimmingCharacters(in: .whitespaces).isEmpty
        else { return nil }

        return await callGroq(
            prompt: buildPrompt(for: article),
            apiKey: key
        )
    }

    // MARK: - Private

    private func buildPrompt(for article: NewsItem) -> String {
        """
        You are a concise intelligence analyst. Summarise this news article in exactly 2 sentences. \
        Focus on facts: who, what, where, why it matters. No opinions, no padding.

        Title: \(article.title)
        Source: \(article.source)
        Content: \(article.description.truncated(to: 600))
        """
    }

    private func callGroq(prompt: String, apiKey: String) async -> String? {
        guard let url = URL(string: AppConstants.API.groq) else { return nil }

        let body: [String: Any] = [
            "model": AppConstants.groqModel,
            "messages": [["role": "user", "content": prompt]],
            "max_tokens": 180,
            "temperature": 0.3,
        ]

        guard let bodyData = try? JSONSerialization.data(withJSONObject: body) else { return nil }

        var request = URLRequest(url: url, timeoutInterval: 12)
        request.httpMethod  = "POST"
        request.httpBody    = bodyData
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json",  forHTTPHeaderField: "Content-Type")

        do {
            let (data, _) = try await URLSession.shared.data(for: request)
            let json      = try JSONSerialization.jsonObject(with: data) as? [String: Any] ?? [:]
            let choices   = json["choices"] as? [[String: Any]] ?? []
            let message   = choices.first?["message"] as? [String: Any] ?? [:]
            return message["content"] as? String
        } catch {
            return nil
        }
    }
}

import Foundation
import SwiftUI

@MainActor
class Deck: ObservableObject {
    @Published var cards: [Card] = []
    @Published var currentCard: Card?

    init() {
        load()
        pickNext()
    }

    func dueCount() -> Int {
        let now = Date()
        return cards.filter { $0.nextDue <= now }.count
    }

    func pickNext() {
        let now = Date()
        let due = cards.filter { $0.nextDue <= now && $0.id != currentCard?.id }
        if let next = due.randomElement() {
            currentCard = next
        } else {
            currentCard = cards.filter { $0.id != currentCard?.id }.randomElement() ?? cards.first
        }
    }

    func grade(_ g: Grade) {
        guard let card = currentCard,
              let idx = cards.firstIndex(where: { $0.id == card.id }) else { return }
        var updated = cards[idx]
        applySRS(&updated, grade: g)
        cards[idx] = updated
        save()
        pickNext()
    }

    // MARK: - Persistence

    private func saveURL() -> URL {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("ChineseVocab", isDirectory: true)
        try? FileManager.default.createDirectory(at: base, withIntermediateDirectories: true)
        return base.appendingPathComponent("deck.json")
    }

    func save() {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        if let data = try? encoder.encode(cards) {
            try? data.write(to: saveURL())
        }
    }

    func load() {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        if let data = try? Data(contentsOf: saveURL()),
           let saved = try? decoder.decode([Card].self, from: data),
           !saved.isEmpty {
            cards = mergeWithSeed(saved: saved)
        } else {
            cards = loadSeed()
            save()
        }
    }

    /// If the seed has new words the user doesn't have yet, add them.
    private func mergeWithSeed(saved: [Card]) -> [Card] {
        let seed = loadSeed()
        let existing = Set(saved.map { $0.chinese })
        let additions = seed.filter { !existing.contains($0.chinese) }
        return saved + additions
    }

    private func loadSeed() -> [Card] {
        struct Seed: Codable {
            let chinese: String
            let pinyin: String
            let english: String
        }
        guard let url = Bundle.module.url(forResource: "hsk1", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let seeds = try? JSONDecoder().decode([Seed].self, from: data) else {
            return []
        }
        return seeds.map { Card(chinese: $0.chinese, pinyin: $0.pinyin, english: $0.english) }
    }
}

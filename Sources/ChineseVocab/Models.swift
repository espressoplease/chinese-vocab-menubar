import Foundation

struct Card: Codable, Identifiable, Equatable {
    var id: UUID = UUID()
    let chinese: String
    let pinyin: String
    let english: String

    var easeFactor: Double = 2.5
    var interval: Int = 0
    var repetitions: Int = 0
    var nextDue: Date = Date()
}

enum Grade: Int {
    case again = 0, hard = 1, good = 2, easy = 3
}

func applySRS(_ card: inout Card, grade: Grade) {
    let q: Double = [0, 3, 4, 5][grade.rawValue]
    if grade == .again {
        card.repetitions = 0
        card.interval = 1
    } else {
        card.repetitions += 1
        switch card.repetitions {
        case 1: card.interval = 1
        case 2: card.interval = 6
        default: card.interval = max(1, Int(Double(card.interval) * card.easeFactor))
        }
        let delta = 0.1 - (5 - q) * (0.08 + (5 - q) * 0.02)
        card.easeFactor = max(1.3, card.easeFactor + delta)
    }
    card.nextDue = Calendar.current.date(byAdding: .day, value: card.interval, to: Date()) ?? Date()
}

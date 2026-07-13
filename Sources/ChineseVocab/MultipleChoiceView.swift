import SwiftUI

struct MultipleChoiceView: View {
    let card: Card
    @ObservedObject var deck: Deck
    let direction: Direction
    let autoSpeak: Bool

    @State private var choices: [Card] = []
    @State private var selected: UUID? = nil

    var body: some View {
        VStack(spacing: 10) {
            prompt

            VStack(spacing: 4) {
                ForEach(choices) { choice in
                    choiceRow(choice)
                }
            }
        }
        .onAppear {
            buildChoices()
            if autoSpeak {
                SpeechService.shared.speak(card.chinese)
            }
        }
    }

    @ViewBuilder
    private var prompt: some View {
        switch direction {
        case .zhToEn:
            VStack(spacing: 4) {
                Text(card.chinese).font(.system(size: 38))
                HStack(spacing: 6) {
                    Text(card.pinyin).font(.body).foregroundStyle(.secondary)
                    Button {
                        SpeechService.shared.speak(card.chinese)
                    } label: {
                        Image(systemName: "speaker.wave.2.fill")
                    }
                    .buttonStyle(.borderless)
                }
            }
        case .enToZh:
            Text(card.english).font(.title)
        }
    }

    private func choiceRow(_ choice: Card) -> some View {
        Button {
            handleSelect(choice)
        } label: {
            HStack {
                choiceLabel(choice)
                Spacer()
                if let s = selected, s == choice.id || choice.id == card.id {
                    Image(systemName: choice.id == card.id ? "checkmark.circle.fill" : "xmark.circle.fill")
                        .foregroundStyle(choice.id == card.id ? .green : .red)
                }
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .frame(maxWidth: .infinity)
            .background(background(for: choice))
            .cornerRadius(6)
        }
        .buttonStyle(.plain)
        .disabled(selected != nil)
    }

    @ViewBuilder
    private func choiceLabel(_ choice: Card) -> some View {
        switch direction {
        case .zhToEn:
            Text(choice.english)
        case .enToZh:
            HStack(spacing: 8) {
                Text(choice.chinese).font(.system(size: 18))
                Text(choice.pinyin).font(.caption).foregroundStyle(.secondary)
            }
        }
    }

    private func background(for choice: Card) -> Color {
        guard let s = selected else { return Color.gray.opacity(0.08) }
        if choice.id == card.id { return Color.green.opacity(0.20) }
        if choice.id == s { return Color.red.opacity(0.20) }
        return Color.gray.opacity(0.08)
    }

    private func buildChoices() {
        let distractors = deck.cards
            .filter { $0.id != card.id }
            .shuffled()
            .prefix(3)
        choices = (Array(distractors) + [card]).shuffled()
        selected = nil
    }

    private func handleSelect(_ choice: Card) {
        selected = choice.id
        let correct = choice.id == card.id

        // For EN→中, speak the correct Chinese on selection so the ear learns it.
        if direction == .enToZh {
            SpeechService.shared.speak(card.chinese)
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            deck.grade(correct ? .good : .again)
        }
    }
}

import SwiftUI

struct FlashcardView: View {
    let card: Card
    let direction: Direction
    @Binding var revealed: Bool
    let autoSpeak: Bool
    let onGrade: (Grade) -> Void

    var body: some View {
        VStack(spacing: 10) {
            promptSide

            if revealed {
                Divider().padding(.vertical, 2)
                answerSide
                gradeButtons
            } else {
                Button("Show Answer") { revealed = true }
                    .keyboardShortcut(.space, modifiers: [])
            }
        }
        .onAppear {
            revealed = false
            if autoSpeak {
                SpeechService.shared.speak(card.chinese)
            }
        }
    }

    @ViewBuilder
    private var promptSide: some View {
        switch direction {
        case .zhToEn:
            chineseBlock
        case .enToZh:
            Text(card.english)
                .font(.title)
                .multilineTextAlignment(.center)
        }
    }

    @ViewBuilder
    private var answerSide: some View {
        switch direction {
        case .zhToEn:
            Text(card.english)
                .font(.title2)
                .multilineTextAlignment(.center)
        case .enToZh:
            chineseBlock
        }
    }

    private var chineseBlock: some View {
        VStack(spacing: 4) {
            Text(card.chinese)
                .font(.system(size: 44))
            HStack(spacing: 8) {
                Text(card.pinyin)
                    .font(.title3)
                    .foregroundStyle(.secondary)
                Button {
                    SpeechService.shared.speak(card.chinese)
                } label: {
                    Image(systemName: "speaker.wave.2.fill")
                }
                .buttonStyle(.borderless)
            }
        }
    }

    private var gradeButtons: some View {
        HStack(spacing: 6) {
            gradeButton("Again", grade: .again, color: .red, key: "1")
            gradeButton("Hard",  grade: .hard,  color: .orange, key: "2")
            gradeButton("Good",  grade: .good,  color: .blue, key: "3")
            gradeButton("Easy",  grade: .easy,  color: .green, key: "4")
        }
    }

    private func gradeButton(_ title: String, grade: Grade, color: Color, key: Character) -> some View {
        Button {
            onGrade(grade)
        } label: {
            Text(title)
                .font(.caption)
                .frame(maxWidth: .infinity)
        }
        .keyboardShortcut(KeyEquivalent(key), modifiers: [])
        .tint(color)
    }
}

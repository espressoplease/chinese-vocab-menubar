import SwiftUI
import AppKit

enum StudyMode: String { case flashcard, multipleChoice }
enum Direction: String { case zhToEn, enToZh }

struct ContentView: View {
    @ObservedObject var deck: Deck
    @AppStorage("autoSpeak") private var autoSpeak: Bool = true
    @AppStorage("mode") private var modeRaw: String = StudyMode.flashcard.rawValue
    @AppStorage("direction") private var directionRaw: String = Direction.zhToEn.rawValue
    @State private var revealed = false

    private var mode: StudyMode { StudyMode(rawValue: modeRaw) ?? .flashcard }
    private var direction: Direction { Direction(rawValue: directionRaw) ?? .zhToEn }

    var body: some View {
        VStack(spacing: 10) {
            controls

            Divider()

            if let card = deck.currentCard {
                Group {
                    switch mode {
                    case .flashcard:
                        FlashcardView(
                            card: card,
                            direction: direction,
                            revealed: $revealed,
                            autoSpeak: autoSpeak,
                            onGrade: { g in
                                deck.grade(g)
                                revealed = false
                            }
                        )
                    case .multipleChoice:
                        MultipleChoiceView(
                            card: card,
                            deck: deck,
                            direction: direction,
                            autoSpeak: autoSpeak
                        )
                    }
                }
                .id(card.id)  // force fresh state per card
            } else {
                Text("No cards loaded.").foregroundStyle(.secondary)
            }

            Divider()

            footer
        }
        .padding(12)
        .frame(width: 340)
    }

    private var controls: some View {
        VStack(spacing: 6) {
            Picker("", selection: $modeRaw) {
                Text("Flashcard").tag(StudyMode.flashcard.rawValue)
                Text("Multiple Choice").tag(StudyMode.multipleChoice.rawValue)
            }
            .pickerStyle(.segmented)
            .labelsHidden()

            HStack {
                Picker("", selection: $directionRaw) {
                    Text("中 → EN").tag(Direction.zhToEn.rawValue)
                    Text("EN → 中").tag(Direction.enToZh.rawValue)
                }
                .pickerStyle(.segmented)
                .labelsHidden()

                Toggle("Auto-speak", isOn: $autoSpeak)
                    .toggleStyle(.checkbox)
                    .font(.caption)
            }
        }
    }

    private var footer: some View {
        HStack {
            Text("\(deck.dueCount()) due")
                .font(.caption)
                .foregroundStyle(.secondary)
            Spacer()
            Button("Skip") {
                deck.pickNext()
                revealed = false
            }
            .buttonStyle(.plain)
            .font(.caption)
            Button("Quit") { NSApp.terminate(nil) }
                .buttonStyle(.plain)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
}

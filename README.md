# ChineseVocab

A macOS menu bar app for learning Chinese vocabulary with spaced repetition. It lives in
the menu bar as 中 — click it to review whatever is due, then get back to what you were doing.

Ships with the 151-word HSK 1 list as a starter deck.

## Features

- **Spaced repetition** — SM-2 scheduling with the usual four grades (Again / Hard / Good / Easy).
  Cards you find hard come back sooner; cards you know drift further out.
- **Two review modes** — flashcards (recall, then grade yourself) and multiple choice.
- **Pronunciation** — tap to hear the word via macOS text-to-speech.
- **Local progress** — your deck is saved to `~/Library/Application Support/ChineseVocab/deck.json`.
  Nothing leaves your machine.
- **Deck merging** — new words added to the seed list get picked up without wiping your progress.

## Requirements

macOS 13 (Ventura) or later, and a Swift 5.9 toolchain (Xcode 15+).

## Build and run

```bash
swift run
```

The app has no dock icon — look for 中 in the menu bar.

## Layout

| File | Role |
|---|---|
| `ChineseVocabApp.swift` | `MenuBarExtra` entry point |
| `Models.swift` | `Card` model and the SM-2 algorithm |
| `Deck.swift` | Deck state, scheduling, persistence |
| `ContentView.swift` | Popover shell and mode switching |
| `FlashcardView.swift` | Flashcard review |
| `MultipleChoiceView.swift` | Multiple-choice review |
| `SpeechService.swift` | Text-to-speech |
| `Resources/hsk1.json` | Seed vocabulary |

## Adding vocabulary

Append to `Sources/ChineseVocab/Resources/hsk1.json`:

```json
{"chinese": "苹果", "pinyin": "píngguǒ", "english": "apple"}
```

On next launch the new entries are merged into your existing deck.

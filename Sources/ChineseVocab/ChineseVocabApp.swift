import SwiftUI
import AppKit

class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
    }
}

@main
struct ChineseVocabApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    @StateObject private var deck = Deck()

    var body: some Scene {
        MenuBarExtra("中", systemImage: "character.book.closed") {
            ContentView(deck: deck)
        }
        .menuBarExtraStyle(.window)
    }
}

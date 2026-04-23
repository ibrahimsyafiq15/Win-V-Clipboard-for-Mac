import SwiftUI

struct ContentView: View {
    @ObservedObject var manager = ClipboardManager.shared
    @ObservedObject var settings = SettingsManager.shared

    var body: some View {
        ClipboardHistoryView(
            manager: manager,
            settings: settings,
            onSelect: { item in
                manager.copyToClipboard(item)
            },
            onSettings: {
                NSApp.sendAction(Selector(("showSettingsWindow:")), to: nil, from: nil)
            }
        )
    }
}

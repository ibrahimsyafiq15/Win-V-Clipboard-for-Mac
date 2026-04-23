import SwiftUI

@main
struct Win_V_ClipboardApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    @Environment(\.openSettings) private var openSettings

    var body: some Scene {
        MenuBarExtra("Win+V Clipboard", systemImage: "clipboard") {
            ClipboardHistoryView(
                manager: ClipboardManager.shared,
                settings: SettingsManager.shared,
                onSelect: { item in
                    ClipboardManager.shared.copyToClipboard(item)
                },
                onSettings: {
                    openSettings()
                }
            )
        }
        .menuBarExtraStyle(.window)

        Settings {
            SettingsView(settings: SettingsManager.shared) {
                appDelegate.hotkeyManager?.updateShortcut(
                    modifiers: SettingsManager.shared.shortcutModifiers,
                    keyCode: SettingsManager.shared.shortcutKeyCode
                )
            }
        }
    }
}

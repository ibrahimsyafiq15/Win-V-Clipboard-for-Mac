import SwiftUI
import AppKit

class AppDelegate: NSObject, NSApplicationDelegate {
    var settingsManager: SettingsManager!
    var hotkeyManager: GlobalHotkeyManager!
    private var floatingPanel: NSPanel?

    func applicationDidFinishLaunching(_ notification: Notification) {
        settingsManager = SettingsManager.shared

        hotkeyManager = GlobalHotkeyManager(
            modifiers: settingsManager.shortcutModifiers,
            keyCode: settingsManager.shortcutKeyCode
        )
        hotkeyManager.onShortcutPressed = { [weak self] in
            self?.toggleFloatingPanel()
        }
    }

    @MainActor
    private func toggleFloatingPanel() {
        if let panel = floatingPanel, panel.isVisible {
            panel.close()
        } else {
            showFloatingPanel()
        }
    }

    @MainActor
    private func showFloatingPanel() {
        if floatingPanel == nil {
            let panel = NSPanel(
                contentRect: NSRect(x: 0, y: 0, width: 380, height: 500),
                styleMask: [.nonactivatingPanel, .titled, .closable, .resizable, .fullSizeContentView],
                backing: .buffered,
                defer: false
            )
            panel.level = .floating
            panel.isFloatingPanel = true
            panel.titleVisibility = .hidden
            panel.titlebarAppearsTransparent = true
            panel.isMovableByWindowBackground = true
            panel.hidesOnDeactivate = true
            panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]

            let manager = ClipboardManager.shared
            let settings = self.settingsManager!

            let rootView = ClipboardHistoryView(
                manager: manager,
                settings: settings,
                onSelect: { [weak panel] (item: ClipboardItem) in
                    Task { @MainActor in
                        manager.copyToClipboard(item)
                    }
                    panel?.close()
                },
                onSettings: {
                    NSApp.sendAction(Selector(("showSettingsWindow:")), to: nil, from: nil)
                }
            )
            panel.contentView = NSHostingView(rootView: rootView)
            floatingPanel = panel
        }

        floatingPanel?.center()
        floatingPanel?.orderFrontRegardless()
        floatingPanel?.makeKey()
        NSApp.activate(ignoringOtherApps: true)
    }
}

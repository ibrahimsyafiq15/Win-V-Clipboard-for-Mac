import SwiftUI
import AppKit

struct SettingsView: View {
    @ObservedObject var settings: SettingsManager
    var onShortcutChanged: (() -> Void)?
    @State private var isRecording = false

    var body: some View {
        Form {
            Section("General") {
                Toggle("Launch at Login", isOn: $settings.runAtStartup)

                Picker("Maximum Items", selection: $settings.maxItems) {
                    Text("25").tag(25)
                    Text("50").tag(50)
                    Text("100").tag(100)
                    Text("200").tag(200)
                    Text("Unlimited").tag(9999)
                }
            }

            Section("Keyboard Shortcut") {
                HStack {
                    Text("Show Clipboard")
                    Spacer()
                    if isRecording {
                        Text("Press shortcut…")
                            .foregroundColor(.secondary)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(
                                RoundedRectangle(cornerRadius: 4)
                                    .stroke(Color.accentColor, lineWidth: 1)
                            )
                    } else {
                        Text(settings.shortcutDisplayString)
                            .font(.system(.body, design: .monospaced))
                            .tracking(1)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(
                                RoundedRectangle(cornerRadius: 4)
                                    .fill(Color(nsColor: .controlBackgroundColor))
                            )
                        Button("Edit Shortcut") {
                            isRecording = true
                        }
                    }
                }

                if isRecording {
                    ShortcutRecorderView(
                        onRecord: { modifiers, keyCode in
                            settings.shortcutModifiers = modifiers
                            settings.shortcutKeyCode = keyCode
                            isRecording = false
                            onShortcutChanged?()
                        },
                        onCancel: {
                            isRecording = false
                        }
                    )
                    .frame(height: 24)
                }

                if !isRecording && !settings.isDefaultShortcut {
                    HStack {
                        Spacer()
                        Button("Reset to Default") {
                            settings.resetShortcutToDefault()
                            onShortcutChanged?()
                        }
                    }
                }

                Text("Requires at least one modifier key (⌘⌥⌃⇧). Press Esc to cancel.")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .formStyle(.grouped)
        .frame(width: 400, height: 320)
    }
}

struct ShortcutRecorderView: NSViewRepresentable {
    var onRecord: (UInt, UInt16) -> Void
    var onCancel: () -> Void

    func makeNSView(context: Context) -> RecorderNSView {
        let view = RecorderNSView()
        view.onRecord = onRecord
        view.onCancel = onCancel
        DispatchQueue.main.async {
            view.window?.makeFirstResponder(view)
        }
        return view
    }

    func updateNSView(_ nsView: RecorderNSView, context: Context) {}
}

class RecorderNSView: NSView {
    var onRecord: ((UInt, UInt16) -> Void)?
    var onCancel: (() -> Void)?

    override var acceptsFirstResponder: Bool { true }
    override var canBecomeKeyView: Bool { true }

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        window?.makeFirstResponder(self)
    }

    override func keyDown(with event: NSEvent) {
        if event.keyCode == 53 {
            onCancel?()
            return
        }

        let modifiers = event.modifierFlags.intersection(.deviceIndependentFlagsMask)
        if modifiers.isEmpty { return }

        let modifierOnlyKeyCodes: Set<UInt16> = [54, 55, 56, 57, 58, 59, 60, 61, 62]
        if modifierOnlyKeyCodes.contains(event.keyCode) { return }

        onRecord?(modifiers.rawValue, event.keyCode)
    }
}

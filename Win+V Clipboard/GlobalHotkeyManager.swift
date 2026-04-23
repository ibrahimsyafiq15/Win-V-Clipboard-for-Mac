import AppKit

class GlobalHotkeyManager {
    var onShortcutPressed: (() -> Void)?
    private var globalMonitor: Any?
    private var localMonitor: Any?
    private var currentModifiers: UInt
    private var currentKeyCode: UInt16

    init(modifiers: UInt, keyCode: UInt16) {
        self.currentModifiers = modifiers
        self.currentKeyCode = keyCode
        startMonitoring()
    }

    func updateShortcut(modifiers: UInt, keyCode: UInt16) {
        currentModifiers = modifiers
        currentKeyCode = keyCode
        startMonitoring()
    }

    func startMonitoring() {
        stopMonitoring()

        let mods = currentModifiers
        let code = currentKeyCode

        globalMonitor = NSEvent.addGlobalMonitorForEvents(matching: .keyDown) { [weak self] event in
            let expected = NSEvent.ModifierFlags(rawValue: mods)
            let actual = event.modifierFlags.intersection(.deviceIndependentFlagsMask)
            if actual == expected && event.keyCode == code {
                DispatchQueue.main.async { self?.onShortcutPressed?() }
            }
        }

        localMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            let expected = NSEvent.ModifierFlags(rawValue: mods)
            let actual = event.modifierFlags.intersection(.deviceIndependentFlagsMask)
            if actual == expected && event.keyCode == code {
                DispatchQueue.main.async { self?.onShortcutPressed?() }
                return nil
            }
            return event
        }
    }

    func stopMonitoring() {
        if let monitor = globalMonitor {
            NSEvent.removeMonitor(monitor)
            globalMonitor = nil
        }
        if let monitor = localMonitor {
            NSEvent.removeMonitor(monitor)
            localMonitor = nil
        }
    }

    deinit {
        stopMonitoring()
    }
}

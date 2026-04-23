import SwiftUI
import ServiceManagement

@MainActor
class SettingsManager: ObservableObject {
    static let shared = SettingsManager()

    static let defaultShortcutModifiers = NSEvent.ModifierFlags.command.rawValue | NSEvent.ModifierFlags.shift.rawValue
    static let defaultShortcutKeyCode: UInt16 = 9

    @Published var runAtStartup: Bool {
        didSet {
            UserDefaults.standard.set(runAtStartup, forKey: "runAtStartup")
            updateLoginItem()
        }
    }

    @Published var maxItems: Int {
        didSet { UserDefaults.standard.set(maxItems, forKey: "maxItems") }
    }

    @Published var shortcutModifiers: UInt {
        didSet { UserDefaults.standard.set(Int(shortcutModifiers), forKey: "shortcutModifiers") }
    }

    @Published var shortcutKeyCode: UInt16 {
        didSet { UserDefaults.standard.set(Int(shortcutKeyCode), forKey: "shortcutKeyCode") }
    }

    var modifierFlags: NSEvent.ModifierFlags {
        NSEvent.ModifierFlags(rawValue: shortcutModifiers)
    }

    var shortcutDisplayString: String {
        let flags = modifierFlags
        var parts: [String] = []
        if flags.contains(.control) { parts.append("⌃") }
        if flags.contains(.option) { parts.append("⌥") }
        if flags.contains(.shift) { parts.append("⇧") }
        if flags.contains(.command) { parts.append("⌘") }
        parts.append(KeyCodeHelper.keyName(for: shortcutKeyCode))
        return parts.joined()
    }

    var isDefaultShortcut: Bool {
        shortcutModifiers == Self.defaultShortcutModifiers && shortcutKeyCode == Self.defaultShortcutKeyCode
    }

    func resetShortcutToDefault() {
        shortcutModifiers = Self.defaultShortcutModifiers
        shortcutKeyCode = Self.defaultShortcutKeyCode
    }

    private init() {
        let defaults = UserDefaults.standard

        let startup = defaults.bool(forKey: "runAtStartup")
        var max = defaults.integer(forKey: "maxItems")
        if max == 0 { max = 50 }

        let mods = UInt(defaults.integer(forKey: "shortcutModifiers"))
        let code = UInt16(defaults.integer(forKey: "shortcutKeyCode"))

        self.runAtStartup = startup
        self.maxItems = max
        self.shortcutModifiers = mods == 0
            ? NSEvent.ModifierFlags.command.rawValue | NSEvent.ModifierFlags.shift.rawValue
            : mods
        self.shortcutKeyCode = code == 0 ? 9 : code
    }

    private func updateLoginItem() {
        do {
            if runAtStartup {
                try SMAppService.mainApp.register()
            } else {
                try SMAppService.mainApp.unregister()
            }
        } catch {
            print("Login item error: \(error)")
        }
    }
}

struct KeyCodeHelper {
    static func keyName(for keyCode: UInt16) -> String {
        switch keyCode {
        case 0: return "A"
        case 1: return "S"
        case 2: return "D"
        case 3: return "F"
        case 4: return "H"
        case 5: return "G"
        case 6: return "Z"
        case 7: return "X"
        case 8: return "C"
        case 9: return "V"
        case 10: return "B"
        case 11: return "Q"
        case 12: return "W"
        case 13: return "E"
        case 14: return "R"
        case 15: return "Y"
        case 16: return "T"
        case 17: return "1"
        case 18: return "2"
        case 19: return "3"
        case 20: return "4"
        case 21: return "5"
        case 22: return "6"
        case 23: return "7"
        case 24: return "8"
        case 25: return "9"
        case 26: return "0"
        case 27: return "-"
        case 28: return "="
        case 30: return "]"
        case 31: return "O"
        case 32: return "U"
        case 33: return "["
        case 34: return "."
        case 35: return "/"
        case 36: return "↩"
        case 37: return "L"
        case 38: return "J"
        case 39: return "'"
        case 40: return "K"
        case 41: return ";"
        case 42: return "\\"
        case 43: return ","
        case 45: return "N"
        case 46: return "M"
        case 48: return "⇥"
        case 49: return "Space"
        case 50: return "`"
        case 51: return "⌫"
        case 53: return "⎋"
        case 123: return "←"
        case 124: return "→"
        case 125: return "↓"
        case 126: return "↑"
        default: return "Key\(keyCode)"
        }
    }
}

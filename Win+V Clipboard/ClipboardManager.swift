import SwiftUI
import AppKit

@MainActor
class ClipboardManager: ObservableObject {
    static let shared = ClipboardManager(settings: SettingsManager.shared)

    @Published var items: [ClipboardItem] = []
    @Published var searchText: String = ""

    private var timer: Timer?
    private var lastChangeCount: Int = 0
    private let pasteboard = NSPasteboard.general
    private let settings: SettingsManager

    var filteredItems: [ClipboardItem] {
        guard !searchText.isEmpty else { return items }
        return items.filter { item in
            switch item.content {
            case .text(let text):
                return text.localizedCaseInsensitiveContains(searchText)
            case .image:
                return false
            }
        }
    }

    private init(settings: SettingsManager) {
        self.settings = settings
        startMonitoring()
        loadFromDisk()
    }

    func startMonitoring() {
        lastChangeCount = pasteboard.changeCount
        timer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.checkClipboard()
            }
        }
    }

    func stopMonitoring() {
        timer?.invalidate()
        timer = nil
    }

    private func checkClipboard() {
        guard pasteboard.changeCount != lastChangeCount else { return }
        lastChangeCount = pasteboard.changeCount

        if let image = NSImage(pasteboard: pasteboard),
           let tiffData = image.tiffRepresentation,
           let bitmap = NSBitmapImageRep(data: tiffData),
           let pngData = bitmap.representation(using: .png, properties: [:]) {
            let item = ClipboardItem(content: .image(pngData))
            add(item)
        } else if let text = pasteboard.string(forType: .string), !text.isEmpty {
            let item = ClipboardItem(content: .text(text))
            add(item)
        }
    }

    private func add(_ item: ClipboardItem) {
        if let existingIndex = items.firstIndex(where: {
            $0.content == item.content
        }) {
            items.remove(at: existingIndex)
        }

        items.insert(item, at: 0)

        let maxItems = settings.maxItems
        if items.count > maxItems {
            let pinned = items.filter { $0.isPinned }
            let unpinned = items.filter { !$0.isPinned }
            items = pinned + Array(unpinned.prefix(max(0, maxItems - pinned.count)))
        }

        saveToDisk()
    }

    func copyToClipboard(_ item: ClipboardItem) {
        switch item.content {
        case .text(let text):
            pasteboard.clearContents()
            pasteboard.setString(text, forType: .string)
        case .image(let data):
            pasteboard.clearContents()
            if let image = NSImage(data: data) {
                pasteboard.writeObjects([image])
            }
        }
        lastChangeCount = pasteboard.changeCount
    }

    func delete(_ item: ClipboardItem) {
        items.removeAll { $0.id == item.id }
        saveToDisk()
    }

    func togglePin(_ item: ClipboardItem) {
        if let index = items.firstIndex(where: { $0.id == item.id }) {
            items[index].isPinned.toggle()
            resort()
            saveToDisk()
        }
    }

    func clearAll() {
        items.removeAll()
        saveToDisk()
    }

    func clearUnpinned() {
        items.removeAll { !$0.isPinned }
        saveToDisk()
    }

    private func resort() {
        let pinned = items.filter { $0.isPinned }.sorted { $0.timestamp > $1.timestamp }
        let unpinned = items.filter { !$0.isPinned }.sorted { $0.timestamp > $1.timestamp }
        items = pinned + unpinned
    }

    private func saveToDisk() {
        let encoder = JSONEncoder()
        if let data = try? encoder.encode(items) {
            let url = getAppSupportURL().appendingPathComponent("clipboard_history.json")
            try? data.write(to: url, options: .atomic)
        }
    }

    private func loadFromDisk() {
        let url = getAppSupportURL().appendingPathComponent("clipboard_history.json")
        guard let data = try? Data(contentsOf: url) else { return }
        let decoder = JSONDecoder()
        if let decoded = try? decoder.decode([ClipboardItem].self, from: data) {
            items = decoded
        }
    }

    private func getAppSupportURL() -> URL {
        let url = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
            .appendingPathComponent("WinVClipboard", isDirectory: true)
        try? FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        return url
    }
}

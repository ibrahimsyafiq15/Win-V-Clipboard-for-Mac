import SwiftUI

struct ClipboardItem: Identifiable, Codable, Equatable {
    let id: UUID
    let content: ClipboardContent
    let timestamp: Date
    var isPinned: Bool
    var appName: String?

    init(content: ClipboardContent, isPinned: Bool = false, appName: String? = nil) {
        self.id = UUID()
        self.content = content
        self.timestamp = Date()
        self.isPinned = isPinned
        self.appName = appName
    }

    static func == (lhs: ClipboardItem, rhs: ClipboardItem) -> Bool {
        lhs.id == rhs.id
    }

    var preview: String {
        switch content {
        case .text(let text):
            return String(text.prefix(120))
        case .image:
            return "[Image]"
        }
    }

    var shortPreview: String {
        switch content {
        case .text(let text):
            let firstLine = text.components(separatedBy: .newlines).first ?? ""
            return String(firstLine.prefix(60))
        case .image:
            return "[Image]"
        }
    }
}

enum ClipboardContent: Codable, Equatable {
    case text(String)
    case image(Data)

    var isText: Bool {
        if case .text = self { return true }
        return false
    }

    var isImage: Bool {
        if case .image = self { return true }
        return false
    }
}

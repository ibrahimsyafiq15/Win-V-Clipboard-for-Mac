import SwiftUI

struct ClipboardHistoryView: View {
    @ObservedObject var manager: ClipboardManager
    @ObservedObject var settings: SettingsManager
    var onSelect: (ClipboardItem) -> Void
    var onSettings: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            searchBar
            Divider()
            if manager.filteredItems.isEmpty {
                emptyState
            } else {
                itemList
            }
            Divider()
            footer
        }
        .frame(width: 380, height: 500)
    }

    private var searchBar: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.secondary)
            TextField("Search clipboard...", text: $manager.searchText)
                .textFieldStyle(.plain)
            if !manager.searchText.isEmpty {
                Button(action: { manager.searchText = "" }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.secondary)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(10)
        .background(Color(nsColor: .controlBackgroundColor))
    }

    private var emptyState: some View {
        VStack(spacing: 8) {
            Spacer()
            Image(systemName: "clipboard")
                .font(.system(size: 40))
                .foregroundColor(.secondary)
            Text(manager.searchText.isEmpty ? "No clipboard history yet" : "No results found")
                .foregroundColor(.secondary)
            Text(manager.searchText.isEmpty ? "Copy something to get started" : "Try a different search")
                .font(.caption)
                .foregroundStyle(.tertiary)
            Spacer()
        }
        .frame(maxWidth: .infinity)
    }

    private var itemList: some View {
        ScrollViewReader { proxy in
            List(selection: Binding<UUID?>(get: { nil }, set: { _ in })) {
                ForEach(manager.filteredItems) { item in
                    ClipboardItemRow(item: item)
                        .tag(item.id)
                        .onTapGesture(count: 2) {
                            onSelect(item)
                        }
                        .onTapGesture(count: 1) {
                            manager.copyToClipboard(item)
                        }
                        .contextMenu {
                            Button("Copy") {
                                manager.copyToClipboard(item)
                            }
                            Button(item.isPinned ? "Unpin" : "Pin") {
                                manager.togglePin(item)
                            }
                            Divider()
                            Button("Delete", role: .destructive) {
                                manager.delete(item)
                            }
                        }
                        .id(item.id)
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
        }
    }

    private var footer: some View {
        HStack {
            Text("\(manager.items.count) item\(manager.items.count == 1 ? "" : "s")")
                .font(.caption)
                .foregroundColor(.secondary)
            Text(settings.shortcutDisplayString)
                .font(.system(size: 10, weight: .medium, design: .default))
                .tracking(0.5)
                .foregroundColor(Color(nsColor: .secondaryLabelColor))
                .padding(.horizontal, 6)
                .padding(.vertical, 3)
                .background(
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color(nsColor: .tertiaryLabelColor).opacity(0.3))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 4)
                        .stroke(Color(nsColor: .separatorColor), lineWidth: 0.5)
                )
            Spacer()
            Button(action: onSettings) {
                Image(systemName: "gear")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .buttonStyle(.plain)
            Button("Clear All") {
                manager.clearUnpinned()
            }
            .buttonStyle(.plain)
            .font(.caption)
            .foregroundColor(.secondary)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Color(nsColor: .controlBackgroundColor))
    }
}

struct ClipboardItemRow: View {
    let item: ClipboardItem

    private var timestampString: String {
        let formatter = DateFormatter()
        let calendar = Calendar.current

        if calendar.isDateInToday(item.timestamp) {
            formatter.dateFormat = "HH:mm"
        } else if calendar.isDateInYesterday(item.timestamp) {
            formatter.dateFormat = "'Yesterday' HH:mm"
        } else {
            formatter.dateFormat = "dd/MM/yyyy HH:mm"
        }
        return formatter.string(from: item.timestamp)
    }

    var body: some View {
        HStack(spacing: 10) {
            contentView
            VStack(alignment: .leading, spacing: 3) {
                Text(item.shortPreview)
                    .lineLimit(1)
                    .font(.system(size: 13))
                Text(timestampString)
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
            Spacer()
            if item.isPinned {
                Image(systemName: "pin.fill")
                    .font(.caption2)
                    .foregroundColor(.orange)
            }
        }
        .padding(.vertical, 6)
        .padding(.horizontal, 8)
    }

    @ViewBuilder
    private var contentView: some View {
        switch item.content {
        case .text:
            RoundedRectangle(cornerRadius: 6)
                .fill(Color.accentColor.opacity(0.1))
                .frame(width: 40, height: 40)
                .overlay {
                    Image(systemName: "doc.text")
                        .foregroundColor(.accentColor)
                }
        case .image(let data):
            if let nsImage = NSImage(data: data) {
                Image(nsImage: nsImage)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: 40, height: 40)
                    .clipShape(RoundedRectangle(cornerRadius: 6))
            } else {
                RoundedRectangle(cornerRadius: 6)
                    .fill(Color.accentColor.opacity(0.1))
                    .frame(width: 40, height: 40)
                    .overlay {
                        Image(systemName: "photo")
                            .foregroundColor(.accentColor)
                    }
            }
        }
    }
}

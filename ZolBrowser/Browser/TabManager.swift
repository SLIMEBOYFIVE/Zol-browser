import Foundation
import Combine

struct BrowserTab: Identifiable, Equatable {
    let id: UUID
    var title: String
    var url: URL?
    var isLoading: Bool
    var canGoBack: Bool
    var canGoForward: Bool
    var estimatedProgress: Double

    init(id: UUID = UUID(),
         title: String = "New Tab",
         url: URL? = nil,
         isLoading: Bool = false,
         canGoBack: Bool = false,
         canGoForward: Bool = false,
         estimatedProgress: Double = 0) {
        self.id = id
        self.title = title
        self.url = url
        self.isLoading = isLoading
        self.canGoBack = canGoBack
        self.canGoForward = canGoForward
        self.estimatedProgress = estimatedProgress
    }
}

final class TabManager: ObservableObject {
    @Published var tabs: [BrowserTab] = []
    @Published var selectedTabID: UUID?

    @Published var bookmarks: [Bookmark] = []
    @Published var history: [HistoryEntry] = []

    private let bookmarksKey = "zol.bookmarks"
    private let historyKey = "zol.history"
    private let maxHistory = 200

    init() {
        loadPersistedData()
        if tabs.isEmpty {
            addNewTab(url: URL(string: "https://duckduckgo.com"))
        }
    }

    var selectedTab: BrowserTab? {
        guard let id = selectedTabID else { return nil }
        return tabs.first { $0.id == id }
    }

    var selectedTabIndex: Int? {
        guard let id = selectedTabID else { return nil }
        return tabs.firstIndex { $0.id == id }
    }

    func addNewTab(url: URL? = nil) {
        let tab = BrowserTab(url: url)
        tabs.append(tab)
        selectedTabID = tab.id
    }

    func closeTab(id: UUID) {
        tabs.removeAll { $0.id == id }
        if selectedTabID == id {
            selectedTabID = tabs.last?.id
        }
        if tabs.isEmpty {
            addNewTab()
        }
    }

    func selectTab(id: UUID) {
        selectedTabID = id
    }

    func updateTab(id: UUID, mutate: (inout BrowserTab) -> Void) {
        guard let idx = tabs.firstIndex(where: { $0.id == id }) else { return }
        mutate(&tabs[idx])
    }

    // MARK: - Bookmarks & History

    func addBookmark(title: String, url: URL) {
        let bookmark = Bookmark(title: title.isEmpty ? (url.host ?? "Bookmark") : title,
                                urlString: url.absoluteString)
        if !bookmarks.contains(where: { $0.urlString == bookmark.urlString }) {
            bookmarks.insert(bookmark, at: 0)
            saveBookmarks()
        }
    }

    func removeBookmark(id: UUID) {
        bookmarks.removeAll { $0.id == id }
        saveBookmarks()
    }

    func recordHistory(title: String, url: URL) {
        let entry = HistoryEntry(title: title.isEmpty ? (url.host ?? url.absoluteString) : title,
                                 urlString: url.absoluteString)
        // Deduplicate consecutive same URL
        if history.first?.urlString == entry.urlString {
            history[0] = entry
        } else {
            history.insert(entry, at: 0)
            if history.count > maxHistory {
                history = Array(history.prefix(maxHistory))
            }
        }
        saveHistory()
    }

    func clearHistory() {
        history.removeAll()
        saveHistory()
    }

    private func loadPersistedData() {
        if let data = UserDefaults.standard.data(forKey: bookmarksKey),
           let decoded = try? JSONDecoder().decode([Bookmark].self, from: data) {
            bookmarks = decoded
        }
        if let data = UserDefaults.standard.data(forKey: historyKey),
           let decoded = try? JSONDecoder().decode([HistoryEntry].self, from: data) {
            history = decoded
        }
    }

    private func saveBookmarks() {
        if let data = try? JSONEncoder().encode(bookmarks) {
            UserDefaults.standard.set(data, forKey: bookmarksKey)
        }
    }

    private func saveHistory() {
        if let data = try? JSONEncoder().encode(history) {
            UserDefaults.standard.set(data, forKey: historyKey)
        }
    }
}

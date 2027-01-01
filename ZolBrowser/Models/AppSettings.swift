import SwiftUI
import Combine

final class AppSettings: ObservableObject {
    @AppStorage("searchEngine") var searchEngine: String = "duckduckgo" // duckduckgo | google | bing
    @AppStorage("forceDarkMode") var forceDarkMode: Bool = false
    @AppStorage("desktopMode") var desktopMode: Bool = false
    @AppStorage("blockAds") var blockAds: Bool = true
    @AppStorage("keepAwakeWhileGaming") var keepAwakeWhileGaming: Bool = true
    @AppStorage("showVirtualKeyboardByDefault") var showVirtualKeyboardByDefault: Bool = false
    @AppStorage("showGamepadByDefault") var showGamepadByDefault: Bool = false
    @AppStorage("hapticFeedback") var hapticFeedback: Bool = true
    @AppStorage("customUserAgent") var customUserAgent: String = ""
    @AppStorage("ruffleEnabled") var ruffleEnabled: Bool = true

    var searchURLTemplate: String {
        switch searchEngine {
        case "google":
            return "https://www.google.com/search?q="
        case "bing":
            return "https://www.bing.com/search?q="
        default:
            return "https://duckduckgo.com/?q="
        }
    }

    func makeSearchURL(from query: String) -> URL? {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty { return nil }

        // Looks like a URL already?
        if trimmed.contains(".") && !trimmed.contains(" ") {
            var candidate = trimmed
            if !candidate.hasPrefix("http://") && !candidate.hasPrefix("https://") {
                candidate = "https://" + candidate
            }
            return URL(string: candidate)
        }

        let encoded = trimmed.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? trimmed
        return URL(string: searchURLTemplate + encoded)
    }
}

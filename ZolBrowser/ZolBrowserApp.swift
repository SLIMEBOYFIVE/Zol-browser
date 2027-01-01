import SwiftUI

@main
struct ZolBrowserApp: App {
    @StateObject private var tabManager = TabManager()
    @StateObject private var settings = AppSettings()
    @StateObject private var keyMapper = KeyMapper()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(tabManager)
                .environmentObject(settings)
                .environmentObject(keyMapper)
                .preferredColorScheme(settings.forceDarkMode ? .dark : nil)
        }
    }
}

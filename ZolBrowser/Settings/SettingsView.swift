import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var settings: AppSettings
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section("Search") {
                    Picker("Search Engine", selection: $settings.searchEngine) {
                        Text("DuckDuckGo").tag("duckduckgo")
                        Text("Google").tag("google")
                        Text("Bing").tag("bing")
                    }
                }

                Section("Appearance") {
                    Toggle("Force Dark Mode", isOn: $settings.forceDarkMode)
                    Toggle("Request Desktop Site", isOn: $settings.desktopMode)
                }

                Section("Privacy & Content") {
                    Toggle("Block Ads (basic)", isOn: $settings.blockAds)
                    Toggle("Enable Ruffle (Flash)", isOn: $settings.ruffleEnabled)
                }

                Section("Gaming") {
                    Toggle("Keep Screen Awake while Gaming", isOn: $settings.keepAwakeWhileGaming)
                    Toggle("Haptic Feedback", isOn: $settings.hapticFeedback)
                    Toggle("Show Virtual Keyboard by Default", isOn: $settings.showVirtualKeyboardByDefault)
                    Toggle("Show Gamepad by Default", isOn: $settings.showGamepadByDefault)
                }

                Section("Advanced") {
                    TextField("Custom User-Agent (optional)", text: $settings.customUserAgent, axis: .vertical)
                        .font(.system(.footnote, design: .monospaced))
                        .lineLimit(2...4)
                }

                Section {
                    Link("Ruffle Project", destination: URL(string: "https://ruffle.rs")!)
                    Link("Original Repo Concept", destination: URL(string: "https://github.com/SLIMEBOYFIVE/Zol-browser")!)
                } footer: {
                    Text("Zol Browser — built specifically for iPhone with Flash + gamepad support.")
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

struct TabsSheet: View {
    @EnvironmentObject var tabManager: TabManager
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                ForEach(tabManager.tabs) { tab in
                    Button {
                        tabManager.selectTab(id: tab.id)
                        dismiss()
                    } label: {
                        HStack {
                            VStack(alignment: .leading) {
                                Text(tab.title.isEmpty ? "New Tab" : tab.title)
                                    .lineLimit(1)
                                Text(tab.url?.host ?? "")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            if tab.id == tabManager.selectedTabID {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundStyle(Color.accentColor)
                            }
                        }
                    }
                    .swipeActions {
                        Button(role: .destructive) {
                            tabManager.closeTab(id: tab.id)
                        } label: {
                            Label("Close", systemImage: "xmark")
                        }
                    }
                }
            }
            .navigationTitle("Tabs")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { dismiss() }
                }
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        tabManager.addNewTab()
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
        }
    }
}

struct BookmarksHistoryView: View {
    @EnvironmentObject var tabManager: TabManager
    @Environment(\.dismiss) private var dismiss
    @State private var segment = 0

    var body: some View {
        NavigationStack {
            VStack {
                Picker("", selection: $segment) {
                    Text("Bookmarks").tag(0)
                    Text("History").tag(1)
                }
                .pickerStyle(.segmented)
                .padding()

                List {
                    if segment == 0 {
                        ForEach(tabManager.bookmarks) { b in
                            Button {
                                open(urlString: b.urlString)
                            } label: {
                                VStack(alignment: .leading) {
                                    Text(b.title).lineLimit(1)
                                    Text(b.urlString)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                        .lineLimit(1)
                                }
                            }
                            .swipeActions {
                                Button(role: .destructive) {
                                    tabManager.removeBookmark(id: b.id)
                                } label: { Label("Delete", systemImage: "trash") }
                            }
                        }
                    } else {
                        ForEach(tabManager.history) { h in
                            Button {
                                open(urlString: h.urlString)
                            } label: {
                                VStack(alignment: .leading) {
                                    Text(h.title).lineLimit(1)
                                    Text(h.urlString)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                        .lineLimit(1)
                                }
                            }
                        }
                        if !tabManager.history.isEmpty {
                            Button("Clear History", role: .destructive) {
                                tabManager.clearHistory()
                            }
                        }
                    }
                }
            }
            .navigationTitle("Library")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    private func open(urlString: String) {
        guard let url = URL(string: urlString) else { return }
        tabManager.addNewTab(url: url)
        dismiss()
    }
}

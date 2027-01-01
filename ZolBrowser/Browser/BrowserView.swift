import SwiftUI

struct BrowserView: View {
    let tab: BrowserTab
    @Binding var addressText: String
    @Binding var showKeyboard: Bool
    @Binding var showGamepad: Bool
    @Binding var showMouse: Bool
    @Binding var activeCoordinator: WebView.Coordinator?

    var onAddressSubmit: () -> Void

    @EnvironmentObject var tabManager: TabManager
    @EnvironmentObject var settings: AppSettings
    @State private var localTitle = ""
    @State private var localURL: URL?
    @State private var isLoading = false
    @State private var canGoBack = false
    @State private var canGoForward = false
    @State private var progress: Double = 0

    var body: some View {
        VStack(spacing: 0) {
            if isLoading {
                ProgressView(value: progress)
                    .progressViewStyle(.linear)
                    .frame(height: 2)
            }

            HStack(spacing: 10) {
                Button { } label: {
                    Image(systemName: "chevron.backward")
                }
                .disabled(!canGoBack)
                .opacity(canGoBack ? 1 : 0.35)

                Button { } label: {
                    Image(systemName: "chevron.forward")
                }
                .disabled(!canGoForward)
                .opacity(canGoForward ? 1 : 0.35)

                HStack {
                    Image(systemName: isLoading ? "xmark.circle.fill" : "magnifyingglass")
                        .foregroundStyle(.secondary)
                    TextField("Search or enter address", text: $addressText)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .keyboardType(.URL)
                        .submitLabel(.go)
                        .onSubmit(onAddressSubmit)
                }
                .padding(8)
                .background(Color(.systemGray6), in: RoundedRectangle(cornerRadius: 10))

                Menu {
                    Button { showKeyboard.toggle() } label: {
                        Label(showKeyboard ? "Hide Keyboard" : "Virtual Keyboard", systemImage: "keyboard")
                    }
                    Button { showGamepad.toggle() } label: {
                        Label(showGamepad ? "Hide Gamepad" : "Gamepad", systemImage: "gamecontroller")
                    }
                    Button { showMouse.toggle() } label: {
                        Label(showMouse ? "Hide Mouse" : "Virtual Mouse", systemImage: "computermouse")
                    }
                    Divider()
                    Button {
                        if let url = localURL {
                            tabManager.addBookmark(title: localTitle, url: url)
                        }
                    } label: {
                        Label("Add Bookmark", systemImage: "bookmark")
                    }
                    Button {
                        activeCoordinator?.webView?.evaluateJavaScript("window.zolLoadRuffle && window.zolLoadRuffle()", completionHandler: nil)
                    } label: {
                        Label("Force Load Ruffle", systemImage: "play.rectangle")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)

            WebView(
                tabID: tab.id,
                url: Binding(
                    get: { localURL ?? tab.url },
                    set: { newURL in
                        localURL = newURL
                        if let newURL {
                            tabManager.updateTab(id: tab.id) { $0.url = newURL }
                        }
                    }
                ),
                title: $localTitle,
                isLoading: $isLoading,
                canGoBack: $canGoBack,
                canGoForward: $canGoForward,
                estimatedProgress: $progress,
                onNavigate: { url in
                    tabManager.recordHistory(title: localTitle, url: url)
                    addressText = url.absoluteString
                },
                ruffleEnabled: settings.ruffleEnabled,
                desktopMode: settings.desktopMode,
                customUserAgent: settings.customUserAgent,
                blockAds: settings.blockAds
            )
            .onAppear {
                localURL = tab.url
                localTitle = tab.title
            }
            .background(CoordinatorCatcher(coordinator: $activeCoordinator))
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if !showKeyboard && !showGamepad {
                BottomToolbar(
                    canGoBack: canGoBack,
                    canGoForward: canGoForward,
                    showKeyboard: $showKeyboard,
                    showGamepad: $showGamepad,
                    showMouse: $showMouse
                )
            }
        }
    }
}

private struct CoordinatorCatcher: UIViewRepresentable {
    @Binding var coordinator: WebView.Coordinator?

    func makeUIView(context: Context) -> UIView {
        let v = UIView()
        v.isHidden = true
        return v
    }

    func updateUIView(_ uiView: UIView, context: Context) {}
}

struct BottomToolbar: View {
    var canGoBack: Bool
    var canGoForward: Bool
    @Binding var showKeyboard: Bool
    @Binding var showGamepad: Bool
    @Binding var showMouse: Bool

    @EnvironmentObject var tabManager: TabManager
    @State private var showTabs = false
    @State private var showSettings = false
    @State private var showLibrary = false

    var body: some View {
        HStack {
            Button { showLibrary = true } label: {
                Image(systemName: "book")
            }
            Spacer()
            Button { showKeyboard.toggle() } label: {
                Image(systemName: "keyboard")
                    .foregroundStyle(showKeyboard ? Color.accentColor : .primary)
            }
            Spacer()
            Button { showGamepad.toggle() } label: {
                Image(systemName: "gamecontroller")
                    .foregroundStyle(showGamepad ? Color.accentColor : .primary)
            }
            Spacer()
            Button { tabManager.addNewTab() } label: {
                Image(systemName: "plus")
            }
            Spacer()
            Button { showTabs = true } label: {
                Image(systemName: "square.on.square")
            }
            Spacer()
            Button { showSettings = true } label: {
                Image(systemName: "gearshape")
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 10)
        .background(.bar)
        .sheet(isPresented: $showTabs) { TabsSheet() }
        .sheet(isPresented: $showSettings) { SettingsView() }
        .sheet(isPresented: $showLibrary) { BookmarksHistoryView() }
    }
}

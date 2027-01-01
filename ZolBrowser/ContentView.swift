import SwiftUI

struct ContentView: View {
    @EnvironmentObject var tabManager: TabManager
    @EnvironmentObject var settings: AppSettings
    @EnvironmentObject var keyMapper: KeyMapper

    @State private var showTabs = false
    @State private var showSettings = false
    @State private var showBookmarks = false
    @State private var addressText = ""
    @State private var showKeyboard = false
    @State private var showGamepad = false
    @State private var showMouse = false
    @State private var isLandscapeGaming = false

    // We keep a weak reference style bridge via the active web coordinator
    @State private var activeCoordinator: WebView.Coordinator?

    var body: some View {
        GeometryReader { geo in
            let isLandscape = geo.size.width > geo.size.height

            ZStack {
                // Main browser
                if let tab = tabManager.selectedTab {
                    BrowserView(
                        tab: tab,
                        addressText: $addressText,
                        showKeyboard: $showKeyboard,
                        showGamepad: $showGamepad,
                        showMouse: $showMouse,
                        activeCoordinator: $activeCoordinator,
                        onAddressSubmit: submitAddress
                    )
                    .ignoresSafeArea(edges: isLandscape && (showKeyboard || showGamepad) ? .bottom : [])
                } else {
                    ProgressView("Starting…")
                }

                // Overlays
                VStack {
                    Spacer()
                    if showKeyboard {
                        VirtualKeyboardView(
                            onKey: { key, code, keyCode, down in
                                activeCoordinator?.injectKey(key: key, code: code, keyCode: keyCode, down: down)
                            },
                            onDismiss: { showKeyboard = false }
                        )
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                    if showGamepad {
                        GamepadView(
                            onButton: { button, down in
                                let keys = keyMapper.keys(for: button)
                                for k in keys {
                                    let (key, code, keyCode) = Self.mapKeyString(k)
                                    activeCoordinator?.injectKey(key: key, code: code, keyCode: keyCode, down: down)
                                }
                            },
                            onDismiss: { showGamepad = false }
                        )
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                }
                .animation(.easeInOut(duration: 0.2), value: showKeyboard)
                .animation(.easeInOut(duration: 0.2), value: showGamepad)
                .zIndex(10)

                if showMouse {
                    VirtualMouseView(
                        onMove: { x, y in
                            activeCoordinator?.injectMouseMove(x: x, y: y)
                        },
                        onClick: { x, y, down in
                            activeCoordinator?.injectMouseClick(x: x, y: y, button: 0, down: down)
                        },
                        onDismiss: { showMouse = false }
                    )
                    .zIndex(9)
                }
            }
        }
        .sheet(isPresented: $showTabs) {
            TabsSheet()
        }
        .sheet(isPresented: $showSettings) {
            SettingsView()
        }
        .sheet(isPresented: $showBookmarks) {
            BookmarksHistoryView()
        }
        .onAppear {
            showKeyboard = settings.showVirtualKeyboardByDefault
            showGamepad = settings.showGamepadByDefault
            if let url = tabManager.selectedTab?.url {
                addressText = url.absoluteString
            }
        }
        .onChange(of: tabManager.selectedTabID) { _ in
            if let url = tabManager.selectedTab?.url {
                addressText = url.absoluteString
            }
        }
        .onChange(of: showGamepad) { gaming in
            if settings.keepAwakeWhileGaming {
                UIApplication.shared.isIdleTimerDisabled = gaming || showKeyboard
            }
        }
        .onChange(of: showKeyboard) { gaming in
            if settings.keepAwakeWhileGaming {
                UIApplication.shared.isIdleTimerDisabled = gaming || showGamepad
            }
        }
    }

    private func submitAddress() {
        guard let url = settings.makeSearchURL(from: addressText) else { return }
        guard let id = tabManager.selectedTabID else { return }
        tabManager.updateTab(id: id) { tab in
            tab.url = url
        }
        addressText = url.absoluteString
    }

    /// Very small helper that turns common key names into KeyboardEvent fields.
    static func mapKeyString(_ s: String) -> (String, String, Int) {
        switch s {
        case "ArrowUp": return ("ArrowUp", "ArrowUp", 38)
        case "ArrowDown": return ("ArrowDown", "ArrowDown", 40)
        case "ArrowLeft": return ("ArrowLeft", "ArrowLeft", 37)
        case "ArrowRight": return ("ArrowRight", "ArrowRight", 39)
        case "Space": return (" ", "Space", 32)
        case "Enter": return ("Enter", "Enter", 13)
        case "Escape": return ("Escape", "Escape", 27)
        case "Tab": return ("Tab", "Tab", 9)
        case "Backspace": return ("Backspace", "Backspace", 8)
        case "Shift", "ShiftLeft": return ("Shift", "ShiftLeft", 16)
        default:
            if s.hasPrefix("Key"), s.count == 4 {
                let ch = String(s.suffix(1))
                let upper = ch.uppercased()
                let code = Int(upper.unicodeScalars.first?.value ?? 0)
                return (ch.lowercased(), s, code)
            }
            if s.hasPrefix("Digit"), let d = Int(s.dropFirst(5)) {
                return (String(d), s, 48 + d)
            }
            return (s, s, 0)
        }
    }
}

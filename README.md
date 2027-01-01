# Zol Browser

**A browser built SPECIFICALLY for iPhone — with Flash (Ruffle), virtual keyboard/mouse, and a mappable gamepad.**

Zol is a gaming-oriented web browser for iOS focused on iPhone. It is designed for:

- Playing classic Flash games via the **Ruffle** emulator
- Sites and games that expect a keyboard + mouse
- Fast, lightweight browsing with tabs, bookmarks, and history
- Landscape / fullscreen gaming sessions

> Based on the original concept at [SLIMEBOYFIVE/Zol-browser](https://github.com/SLIMEBOYFIVE/Zol-browser).

---

## No Mac? Build on GitHub

You **do not need a Mac** to develop or compile this project.

The repo is set up so that:

1. You push code from any computer (Windows, Linux, Chromebook, phone…).
2. **GitHub Actions** uses a free **macOS runner** to generate the Xcode project and compile the app.
3. The resulting `.app` (simulator build) is uploaded as a workflow artifact you can download.

### One-time setup on GitHub

1. Create a new repository on GitHub (or fork / push to the original).
2. Upload / push the contents of this folder.
3. Go to the **Actions** tab → enable workflows if asked.
4. Every push to `main` (or a manual “Run workflow”) will:
   - Install **XcodeGen**
   - Generate `ZolBrowser.xcodeproj` from `project.yml`
   - Download Ruffle (best-effort)
   - Build for the **iOS Simulator** (no Apple Developer account needed for this step)
   - Upload the build as an artifact

You can also trigger a build manually: **Actions → iOS Build → Run workflow**.

### What you get without a Mac

| Goal | Possible without Mac? |
|------|------------------------|
| Edit Swift / JS source | Yes (any editor + GitHub) |
| Compile for Simulator | Yes (GitHub Actions) |
| Run on a real iPhone | Needs a one-time signed build (see below) |
| Publish to App Store / TestFlight | Needs Apple Developer account + signing certificates |

### Installing on a real iPhone without owning a Mac

Options:

- **AltStore / Sideloadly / TrollStore** (if your device & iOS version allow) using a simulator or ad-hoc build produced elsewhere.
- **KSign / ESign** (if you have NO cert at all)
- **Cloud Mac services** (MacStadium, AWS EC2 Mac, GitHub Codespaces with a Mac host, etc.) for a one-time archive + export.
- Ask a friend with a Mac + free Apple ID to archive once and send you the IPA.
- Later: add the commented “archive” job in the workflow and supply secrets (`APPLE_TEAM_ID`, certificates, provisioning profile) so Actions produces a real device IPA for you.

For day-to-day coding you only need the simulator build from Actions.

---

## Features

### Browser Core
- Modern **WKWebView** engine (Safari WebKit)
- Multiple tabs
- Address bar + search (DuckDuckGo / Google / Bing)
- Bookmarks + History (persisted)
- Desktop site / Mobile site toggle
- Custom User-Agent
- Dark mode
- Basic ad-blocking toggle

### Gaming / Flash
- **Ruffle** Flash emulator
- **Virtual Keyboard** – injects real keyboard events
- **Virtual Mouse** – on-screen cursor + click
- **Mappable Gamepad** – D-pad + face buttons + shoulders, fully configurable key mapping with saved profiles
- Haptics + keep-screen-awake while gaming

### iPhone-specific
- iPhone-only target
- Portrait + landscape
- Safe-area aware

---

## Project layout

```
Zol-browser/
├── .github/workflows/ios-build.yml   # GitHub Actions – builds on macOS runners
├── project.yml                       # XcodeGen definition (source of truth)
├── ZolBrowser/                       # All Swift + JS source
│   ├── ZolBrowserApp.swift
│   ├── ContentView.swift
│   ├── Browser/
│   ├── Flash/
│   ├── Input/
│   ├── Models/
│   └── Settings/
├── Resources/Ruffle/                 # ruffle.js + .wasm (downloaded in CI)
├── docs/SETUP.md
├── LICENSE
└── README.md
```

The `.xcodeproj` is **generated** by XcodeGen from `project.yml`. You never have to maintain the pbxproj by hand.

---

## Local development (if you ever get a Mac or cloud Mac)

```bash
# Install XcodeGen once
brew install xcodegen

# Generate the Xcode project
xcodegen generate

# Open it
open ZolBrowser.xcodeproj
```

Or just open the generated project after a successful Actions run (download the workspace if you attach it).

---

## How the input system works

Virtual keyboard, mouse and gamepad all inject DOM events into the current page:

```js
document.dispatchEvent(new KeyboardEvent('keydown', {
  key: 'ArrowLeft', code: 'ArrowLeft', keyCode: 37, bubbles: true
}));
```

Most classic Flash games only listen for keyboard events, so this is what makes them playable on an iPhone.

Gamepad mappings are stored as profiles and can be edited in-app (button → key list).

---

## Limitations

- Ruffle is still under active development; some complex AS3 games may not run perfectly.
- Simulator builds from Actions cannot be installed on a physical iPhone without re-signing.
- App Store distribution requires an Apple Developer Program membership and proper signing (can still be automated later with secrets).

---

## Credits

- [Ruffle](https://ruffle.rs) – Flash emulator
- Original empty-repo idea: [SLIMEBOYFIVE/Zol-browser](https://github.com/SLIMEBOYFIVE/Zol-browser)

## License

MIT – see `LICENSE`.
When you bundle Ruffle, respect its own Apache-2.0 / MIT license.

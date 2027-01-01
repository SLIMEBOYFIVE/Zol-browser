# Zol Browser — Setup (especially without a Mac)

## Recommended path: GitHub only

1. Push this whole folder to a GitHub repository.
2. Open the **Actions** tab and run (or wait for) the **iOS Build** workflow.
3. When it finishes, download the artifact – that is a simulator build of the app.

You can edit the Swift/JS files in the GitHub web editor, VS Code + GitHub, Codespaces, or any Git client. Every push rebuilds the app on a Mac runner provided by GitHub.

## How the project is generated

We use **XcodeGen**. The file `project.yml` is the single source of truth. On the CI Mac it runs:

```bash
xcodegen generate
```

That creates `ZolBrowser.xcodeproj`. You never need to edit the pbxproj by hand.

## Ruffle

The workflow tries to download a self-hosted Ruffle build automatically.  
You can also place files manually:

```
Resources/Ruffle/
├── ruffle.js
└── *.wasm
```

These are gitignored (they are large); CI fetches them.

## Real-device / IPA builds later

When you are ready for a physical iPhone:

1. Get a free or paid Apple Developer account.
2. Create a distribution / development certificate + provisioning profile.
3. Uncomment / extend the archive job in `.github/workflows/ios-build.yml`.
4. Store the certificate, profile, and team ID as GitHub **Secrets**.
5. Actions will produce a signed IPA you can install via AltStore, Apple Configurator, or TestFlight.

## If you ever use a Mac

```bash
brew install xcodegen
xcodegen generate
open ZolBrowser.xcodeproj
```

Set your Team in Signing & Capabilities and run on a device or simulator.

That’s all you need.

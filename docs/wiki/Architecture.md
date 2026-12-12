# Architecture

XOS iOS is a native SwiftUI app targeting iOS 17 and later.

- `XOSIOSApp.swift` defines the app entry point.
- `ContentView.swift` implements the XOS-style workspace, launcher, dock, file import, wallpaper, local settings, and internal app panels.
- `NoteFile` exports plain-text Notes using Apple's document exporter.
- `.github/workflows/ios-ipa.yml` builds and packages an unsigned iPhone/iPad app on macOS.

The iOS sandbox remains in effect. XOS only imports files selected through Apple's picker and stores local data in its own container. CI does not sign the app.

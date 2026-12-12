# Architecture

XOS iOS is a native SwiftUI application for iPhone and iPad (iOS 17+). It presents an XOS-inspired workspace inside a regular iOS app; it does not replace SpringBoard or escape iOS sandboxing.

## Components

- `XOSIOSApp.swift`: app entry point and the main window.
- `ContentView.swift`: workspace, app launcher, dock, persistent preferences, file import, and wallpaper selection.
- `XOSWindow`: movable app panel and the Files, Notes, Personalization, and About views.
- `NoteFile`: plain-text document type for exporting Notes through Apple's document exporter.
- `.github/workflows/ios-ipa.yml`: macOS build and unsigned IPA packaging workflow.

## Storage and privacy

Notes and settings use local app storage. The wallpaper is copied into the app's Documents folder. Files selected through the iOS picker are copied into the app sandbox; XOS doesn't scan the device or request broad file access. No account or XOS network service is required by the app.

## Signing boundary

The repository workflow sets `CODE_SIGNING_ALLOWED=NO` and packages the resulting app as an unsigned IPA. Sideloadly signs it on the user's computer using the Apple ID entered there. No Apple signing key, provisioning profile, or password is stored in this repository or CI.

# Development status

XOS iOS is an early development project for iPhone and iPad. The SwiftUI app source and unsigned IPA workflow are in the repository. It brings the XOS workspace style into a normal iOS app while respecting iOS sandbox and signing rules.

## Implemented in the initial app source

- XOS-inspired desktop, searchable app launcher, top bar, and dock.
- Movable app panels for Files, Notes, Personalization, and About.
- Local Notes with export through the iOS share sheet.
- User-selected file import and wallpaper selection.
- iPhone touch layout and iPad pointer/keyboard support.
- macOS GitHub Actions workflow for an unsigned IPA, ready for Sideloadly signing.

## Before a stable release

- The first macOS runner build succeeded and produced an unsigned IPA with `Payload/XOS.app`.
- Release 0.1.1 adds and validates `CFBundleExecutable` in the packaged app; the executable and bundle version were checked in the generated IPA.
- Test Sideloadly signing and installation on a real device.
- Exercise the app on a real iPhone and iPad across supported iOS versions.
- Review accessibility, layout, and file import/export behavior.

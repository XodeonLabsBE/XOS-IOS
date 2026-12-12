# Development status

XOS iOS is an early development project for iPhone and iPad. It aims to bring the XOS workspace style into a normal iOS app while respecting iOS sandbox and signing rules.

## Planned initial experience

- XOS-inspired desktop, searchable app launcher, top bar, and dock.
- Movable app panels for Files, Notes, Personalization, and About.
- Local Notes with export through the iOS share sheet.
- User-selected file import and wallpaper selection.
- iPhone touch layout and iPad pointer/keyboard support.
- Unsigned IPA from macOS GitHub Actions, ready for Sideloadly signing.

## Before a stable release

- Build the native project on a macOS runner.
- Verify the unsigned IPA structure and Sideloadly signing flow.
- Exercise the app on a real iPhone and iPad across supported iOS versions.
- Review accessibility, layout, and file import/export behavior.

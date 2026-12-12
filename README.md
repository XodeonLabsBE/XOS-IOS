# XOS for iPhone and iPad

XOS iOS is a free, touch-first companion to the XOS desktop. The planned iPhone and iPad app brings an XOS-inspired workspace, app dock, launcher, draggable app panels, Notes, imported files, and personalization into one native SwiftUI app.

[![Install for Apple Device](install-button-apple.png)](https://github.com/XodeonLabsBE/XOS-IOS/releases/tag/XOS-Release)

## Free sideloading

XOS iOS is free to download and use. A paid Apple Developer membership is not required for personal sideloading. The downloadable IPA is unsigned; Sideloadly signs it with the Apple ID you provide in Sideloadly before installation. Free Apple account signing is temporary: you may need to refresh the app about every 7 days, and Sideloadly documents a limit of 3 simultaneously sideloaded apps for free accounts. See the [Sideloadly FAQ](https://sideloadly.io/faq) for current limits.

1. Download the current IPA from [XOS-Release](https://github.com/XodeonLabsBE/XOS-IOS/releases/tag/XOS-Release).
2. Install Sideloadly on a Windows or Mac computer and connect your iPhone or iPad.
3. Add the IPA in Sideloadly, enter your Apple ID there, and start sideloading.
4. If iOS asks you to trust the developer, follow the device's Settings prompt.

Use the [XOS-OLD archive](https://github.com/XodeonLabsBE/XOS-IOS/releases/tag/XOS-OLD) for previous IPA versions. `XOS-Release` is reserved for the current IPA and has one IPA asset.

## What it is

XOS iOS is a normal app running within iOS. It cannot replace the iOS Home Screen, boot as an operating system, or run Windows `.exe` programs. Files are selected through Apple's document and photo pickers. Notes and preferences are stored locally in the app; notes can be exported through the iOS share sheet.

## Build from source

See [BUILD.md](BUILD.md) for the unsigned IPA workflow and [ARCHITECTURE.md](ARCHITECTURE.md) for the project layout. The GitHub Actions workflow builds on a macOS runner and publishes an unsigned IPA artifact; Sideloadly performs signing on your computer.

## Documentation

- [User guide](USER_GUIDE.md)
- [Build and release notes](BUILD.md)
- [Architecture](ARCHITECTURE.md)
- [Development status](DEVELOPMENT_STATUS.md)
- [GitHub Wiki](https://github.com/XodeonLabsBE/XOS-IOS/wiki)

## README screenshots

Once the app is running on an iPhone or iPad, capture the workspace and dock, launcher search, Notes window, Files import screen, and Personalization screen. Save clean screenshots under `docs/screenshots/`; hide personal files, Apple ID details, and notifications.

## Release layout

- `XOS-Release`: latest source tag with exactly one current IPA asset; marked Latest.
- `XOS-OLD`: archive tag and release for superseded IPA versions.

Each new IPA release must be built from source already pushed to `main`. Move the old IPA asset to `XOS-OLD` before replacing the one asset on `XOS-Release`.

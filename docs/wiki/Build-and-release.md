# Build and release

The repository includes a free macOS GitHub Actions build that creates an unsigned IPA. It runs on pushes to `main` that change `ios/`, or can be started manually from the Actions tab.

The IPA is built with code signing disabled, and packaged with `Payload/XOS.app`. Sideloadly signs it on the user's own Windows or Mac computer. Keep Apple ID credentials in Sideloadly; never add credentials, certificates, or provisioning profiles to the repository.

Release tags follow this convention:

- `XOS-Release`: one current IPA, marked Latest.
- `XOS-OLD`: archived previous IPA versions.

See [BUILD.md](https://github.com/XodeonLabsBE/XOS-IOS/blob/main/BUILD.md) for the exact build commands.

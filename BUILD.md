# Build and release notes

## Toolchain

- Xcode with the iOS SDK on macOS (the project targets iOS 17 and later).
- GitHub Actions `macos-15` runner for the repository's unsigned IPA workflow.
- No paid Apple Developer membership is needed to compile an unsigned app bundle or create an unsigned IPA.

## Build the unsigned IPA

The workflow in `.github/workflows/ios-ipa.yml` runs for changes under `ios/` on `main` and can also be started manually. It builds with code signing disabled, packages `Payload/XOS.app` as `XOS-iOS-unsigned.ipa`, and publishes the IPA as a downloadable Actions artifact.

From a Mac with Xcode, the equivalent commands are:

```sh
xcodebuild -project ios/XOS.xcodeproj \
  -scheme XOS \
  -configuration Release \
  -sdk iphoneos \
  -derivedDataPath build/DerivedData \
  CODE_SIGNING_ALLOWED=NO build

mkdir -p build/ipa/Payload
cp -R build/DerivedData/Build/Products/Release-iphoneos/XOS.app build/ipa/Payload/XOS.app
(cd build/ipa && ditto -c -k --sequesterRsrc --keepParent Payload XOS-iOS-unsigned.ipa)
```

The IPA is unsigned. Use Sideloadly on a Mac or Windows PC to sign and install it with your Apple ID. Keep signing credentials in Sideloadly; never add them to this repository or GitHub Actions.

## Release layout

- `XOS-Release`: current IPA only, as the Latest release.
- `XOS-OLD`: old IPA versions only.

Update the iOS version/build number, push source to `main`, let the macOS workflow build the IPA, then publish the IPA. Archive the superseded IPA in `XOS-OLD` before replacing the asset on `XOS-Release`.

## Free-account sideloading notes

Sideloadly uses a free Apple ID to sign for personal sideloading. Free signing has account and validity limits; check the current [Sideloadly FAQ](https://sideloadly.io/faq). A paid Apple Developer membership is not required for this workflow.

# Troubleshooting

## Sideloadly reports a signing error

Check that the Apple ID can sign apps for personal use, that the connected device is trusted, and that Sideloadly is up to date. Review the current [Sideloadly FAQ](https://sideloadly.io/faq). The downloaded IPA is intentionally unsigned; Sideloadly performs signing.

## The installer reports a missing app executable

Download the latest IPA from [XOS-Release](https://github.com/XodeonLabsBE/XOS-IOS/releases/tag/XOS-Release). The initial 0.1.0 archive had incomplete bundle metadata and remains under [XOS-OLD](https://github.com/XodeonLabsBE/XOS-IOS/releases/tag/XOS-OLD) for history only. Version 0.1.1 includes and checks the executable metadata.

## The app stops opening after several days

Free Apple ID provisioning expires periodically. Connect the device again and refresh or sideload the app with Sideloadly using the same Apple ID. Refer to Sideloadly for current validity limits.

## I cannot see files from another app

XOS only sees files you explicitly choose in Apple's file picker. Import the file again if it was moved or deleted.

## The app does not replace the iPhone Home Screen

XOS iOS is a regular app. iOS does not allow it to replace the system Home Screen.

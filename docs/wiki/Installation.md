# Installation

1. Download the current IPA from [XOS-Release](https://github.com/XodeonLabsBE/XOS-IOS/releases/tag/XOS-Release). If no IPA is published yet, download the `XOS-iOS-unsigned.ipa` artifact from the latest successful **Build iOS IPA** workflow run.
2. Install Sideloadly on a Windows or Mac computer and connect your iPhone or iPad.
3. Add the IPA in Sideloadly. Enter your Apple ID in Sideloadly so it can sign the app for your device, then start sideloading.
4. If iOS asks you to trust the developer, follow the device's Settings prompt.

The IPA from CI is unsigned. Sideloadly signs it using your Apple ID; you do not need to buy an Apple Developer membership for personal use. Free-account signatures expire periodically and may need refreshing. Refer to the current [Sideloadly FAQ](https://sideloadly.io/faq).

## Update

Sideload a newer build using the same Apple ID and bundle identifier. Keep the existing app installed if you want to preserve its local data.

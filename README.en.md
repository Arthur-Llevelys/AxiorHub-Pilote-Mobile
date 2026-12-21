# AxiorHub Pilote Mobile

[Français](README.md) · [Test release 5.6.128-mobile.1](https://github.com/Arthur-Llevelys/AxiorHub-Pilote-Mobile/releases/tag/v5.6.128-mobile.1)

Review drafts, look up cases, check email and follow deadlines on your phone. Both clients connect to an existing AxiorHub Pilote server. Your server manages access permissions and runs AI tasks. No offline processing or native push notifications are included.

> [!IMPORTANT]
> Use a test account and synthetic data only. The Android package uses a test signature. The iPhone project requires compilation and signing. Neither client has been tested on a physical phone.

## Get started

- **Android 9 or later** — [Download the test APK](https://github.com/Arthur-Llevelys/AxiorHub-Pilote-Mobile/releases/download/v5.6.128-mobile.1/AxiorHub-Pilote-5.6.128-Android-test.apk). Check its [SHA-256 checksum](https://github.com/Arthur-Llevelys/AxiorHub-Pilote-Mobile/releases/download/v5.6.128-mobile.1/SHA256SUMS.txt). Open the APK on an authorized test phone and follow the installer. [Android build guide in French](Android/README.md).
- **iOS 16 or later** — [Download the Xcode project](https://github.com/Arthur-Llevelys/AxiorHub-Pilote-Mobile/releases/download/v5.6.128-mobile.1/AxiorHub-Pilote-5.6.128-iPhone-Xcode.zip) on a Mac. In the iPhone directory run `bash verifier-mac.sh`, open `Pilote.xcodeproj`, select your Apple team and run the Pilote scheme on your device. [Xcode guide in French](iPhone/README.md).
- **iPhone without a Mac** — Open the server’s `/mobile?vue=file` page in Safari, tap Share and choose Add to Home Screen. Use an address without a pairing token. This opens the web interface in a separate session.

## Connect

1. Enable the phone’s screen lock and check that the patched AxiorHub Pilote 5.6.128 test server is reachable over HTTPS.
2. Enter the complete base URL, including any path prefix, or paste a single-use pairing link from your account settings. Verify the domain before signing in.
3. Sign in with a second factor if requested. Save your edits before switching tabs. Open the system browser for downloads if necessary.

Use **Oublier ce serveur** to clear the app’s local session. Revoke the device separately in the server settings. Never post private records, pairing links or unredacted logs in public issues.

[Apache License 2.0](LICENSE)

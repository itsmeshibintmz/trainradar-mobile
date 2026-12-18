# 🚆 TrainRadar for Android and iOS

[**Download Android APK or iOS IPA**](https://github.com/itsmeshibintmz/trainradar-mobile/releases/latest) · [Release history](https://github.com/itsmeshibintmz/trainradar-mobile/releases) · [Report an issue](https://github.com/itsmeshibintmz/trainradar-mobile/issues/new)

![TrainRadar Mobile for Android and iOS](images/banner.svg)

> An unofficial mobile client for [TrainRadar](https://trainradar.co.in/), built with Flutter and the system WebView.

## ✨ Features

- 🗺️ **Explore India’s rail network.** Pan across the map and tap a train to follow its journey.
- 🔍 **Find a train or station.** Search by name or number and check station boards.
- 📍 **Identify passing trains.** Use your location when prompted or drop a pin manually.
- 📱 **Navigate naturally.** Use Android Back or iOS swipe gestures. External HTTPS links open outside the app.
- 🔄 **Reconnect.** Retry a failed page load without restarting the app.

## 📸 Screenshot

<p align="center">
  <img src="images/android.png" width="310" alt="Android map of India showing train markers, station search and nearby controls">
</p>

## 📥 Installation

### Android

1. Open the [latest release](https://github.com/itsmeshibintmz/trainradar-mobile/releases/latest) and download the APK under **Assets**.
2. Open the file on your phone and follow the Android installation prompts.

If you installed the earlier debug APK, uninstall it once before installing the signed release. This clears its local data. Future signed releases can install over this version.

### iOS

The IPA is unsigned. Downloading it in Safari alone will not install it. Use [AltStore Classic with a Mac](https://faq.altstore.io/altstore-classic/how-to-install-altstore-macos) to sign it for your own iPhone.

1. Install AltServer on your Mac. Connect and unlock your iPhone, trust the Mac and enable **Show this iPhone when on Wi-Fi** in Finder. Click **Apply**.
2. From the AltServer menu bar icon, select **Install AltStore** and your iPhone. Follow the Apple Account prompts.
3. On the iPhone, trust your developer profile under **Settings → General → VPN & Device Management**. On iOS 16 or later, enable **Settings → Privacy & Security → Developer Mode** and restart when prompted.
4. Keep AltServer running. Download the unsigned IPA from [Releases](https://github.com/itsmeshibintmz/trainradar-mobile/releases/latest) on your iPhone. In AltStore Classic, open **My Apps → +** and select the file from Downloads.
5. With a free Apple account, use **My Apps → Refresh All** before seven days pass. Keep the Mac running AltServer on the same Wi-Fi or connect by USB. [Refresh details](https://faq.altstore.io/altstore-classic/your-altstore)

To build from source instead, run `flutter pub get`, open `ios/Runner.xcworkspace`, select your team under **Runner → Signing & Capabilities**, and run on your iPhone.

## 🛠️ Development

Use Flutter 3.47.5, Dart 3.13.4, JDK 21 and the Android SDK, or Xcode for iOS.

```sh
git clone https://github.com/itsmeshibintmz/trainradar-mobile.git
cd trainradar-mobile
flutter pub get --enforce-lockfile
flutter analyze
flutter test
flutter run
```

## 📦 Maintainer release build

Website changes appear through the live site. Tag a new app version for wrapper changes, compatibility fixes or a tested website milestone. Releases are manual.

1. Increase both numbers in `pubspec.yaml`, for example from `1.0.0+1` to `1.0.1+2`.
2. Add `releases/v1.0.1.md` following [the first release](releases/v1.0.0.md). The first heading becomes the release title. Separate website changes from app changes.
3. Run `./scripts/release.sh` on the signing Mac. Test the signed APK from `build/releases/` over the previous version. Check the map, search, location denial, Back and offline retry. Test the unsigned IPA with personal signing on an iPhone when available.
4. Commit and push to main, then run `./scripts/release.sh publish`. It rebuilds, verifies the signing certificate and version, and creates a public GitHub release with a tag, signed APK, unsigned IPA, notes and SHA-256 checksums.

The maintainer script uses GitHub CLI, Xcode, Android build tools 36.0.0, `~/.android/trainradar-mobile/release.p12` and the login Keychain item `com.itsmeshibintmz.trainradar.release`. Back up both securely outside Git. Losing the signing key prevents in-place Android updates.

## 🛤️ Roadmap

- [ ] Verify nearby search and 3D rides on physical Android and iOS devices.
- [ ] Add a native share action for train links.
- [ ] Evaluate TestFlight distribution.

## 🤝 Contributing

Open an [issue](https://github.com/itsmeshibintmz/trainradar-mobile/issues) with the app version, OS version and steps to reproduce. Remove location and other personal details from screenshots.

## Disclaimer

This project is independent of TrainRadar and Indian Railways. Sarthak Aggarwal created [TrainRadar](https://trainradar.co.in/). Its website supplies the map, data and web features, which require an internet connection. Location access is optional.

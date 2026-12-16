<img src="ios/CaffeineRhythm/Assets.xcassets/AppIcon.appiconset/AppIcon-1024.png" width="92" alt="Caffeine Rhythm">

# Caffeine Rhythm

[简体中文](README.zh-CN.md) · [日本語](README.ja.md) · [Download the signed Android APK](https://github.com/Tsubasa0907/CaffeineRhythm/releases/latest)

**How much caffeine may still be there at bedtime?** Choose a drink and serving size to preview the estimate. Only confirm the cups you actually drink. Version 1.1 opens directly to the tracker. No sign-in, payment, ads or cloud sync.

## Get started

- **Android 8 or later** — download the `.apk` asset from [Releases](https://github.com/Tsubasa0907/CaffeineRhythm/releases/latest), not the source archive. Compare its SHA-256 to the release checksum. Android requires the same signing certificate for an in-place upgrade; an installation from Google Play or a debug build may not match. **Do not uninstall to fix a conflict.** Export and verify your records first; a CSV is a readable copy, not an automatic restore.
- **iOS 18 or later** — this repository contains the 1.1 source. The [App Store listing](https://apps.apple.com/app/id6804570601) has its own review timeline. Check the version before updating. Export your local records **before upgrading**. The 1.0 backup address is unavailable. Do not use cloud actions in 1.0 or share your recovery code. Version 1.1 cannot open old online backups. Updating does not itself cancel existing subscriptions. See [legacy support](https://caffeine-cutoff-tool.netlify.app/support/).
- **Web** — run the static browser edition locally. Its data belongs to that browser and origin. The mobile preview has separate storage. No server database is required.

The native apps include drink presets, custom drinks, estimates through the day, trends and CSV export. iOS also includes a shareable year in review. The browser edition is a smaller calculator. English, Simplified Chinese and Japanese are available in the native apps. Values are estimates, not medical advice or personal safety limits. Before clearing storage or switching devices, export anything you want to keep. Device-level backups are controlled by your operating system.

## Build and check

| Target | Local build |
| --- | --- |
| Android | JDK 17+, Android SDK 36. From `android/`: `./gradlew testDebugUnitTest assembleDebug`. Signing keys are not included. |
| iOS | Open `ios/CaffeineRhythm.xcodeproj` in Xcode. Select the **CaffeineRhythm** scheme and an iOS 18+ simulator, then Run or Test. Select **CaffeineRhythmInteractionTests** for UI tests. |
| Web | Node 24, from `web/`: `npm ci`, then `npm test` to build static pages in `out/` and run the tests. `npm run dev` starts a local preview. Run tests from a complete checkout; they also guard both native apps against network and billing dependencies. |

## Source terms

Source-available, not an open-source license. You can inspect, fork on GitHub and build the unmodified app for personal use. Get prior written permission **before modifying, redistributing or publishing** source or binaries. See [LICENSE](LICENSE) and [third-party notices](THIRD_PARTY.md). For a proposed change, [open an issue](https://github.com/Tsubasa0907/CaffeineRhythm/issues) first. Do not attach personal logs, health data or recovery codes.

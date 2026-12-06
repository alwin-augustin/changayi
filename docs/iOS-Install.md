# Changayi on iPhone (personal install)

This project can run on a personal iPhone without the paid Apple Developer Program. It uses Xcode's free **Personal Team** signing. The app is rebuilt and re-signed every 7 days.

## What the free account allows

- Provisioning expires **7 days** after it is issued.
- Up to **3 apps** installed this way per device.
- Up to **10 App IDs** and **3 devices** per 7-day window.
- Your own devices only. No TestFlight, App Store, remote push, or sharing the build with other people.
- Local notifications work; they do not need the push capability.

The app is fully installable for personal reading. It is not a distribution channel.

## One-time setup

1. Install Xcode (27.x) and sign in with your Apple ID in **Xcode → Settings → Accounts**. A free account appears as **Personal Team**.
2. Install Flutter (stable) and CocoaPods:
   ```bash
   brew install --cask flutter
   brew install cocoapods
   ```
3. Connect and unlock the iPhone, tap **Trust** on the phone, and enable **Developer Mode** (Settings → Privacy & Security → Developer Mode), then restart the phone if prompted.
4. Open `ios/Runner.xcworkspace`, select the **Runner** target → **Signing & Capabilities**, and choose your **Personal Team**. The bundle ID is `com.alchamentry.changayi` and must match the Firebase iOS app.
5. Let Xcode register the phone once (Run with the phone selected). This creates the development profile.

## Build and install

From the repository root:

```bash
bash scripts/reinstall_app.sh
```

The script:

- finds the first connected physical iPhone (or uses `DEVICE_ID=<udid>`),
- runs `flutter pub get`,
- runs `pod install` with a UTF-8 locale (CocoaPods 1.17 on Ruby 4 needs it),
- builds an unsigned Flutter release, then a signed Release with `xcodebuild -allowProvisioningUpdates`,
- installs and launches the app with `devicectl`.

The signed app is written to `build/ios_device/Build/Products/Release-iphoneos/Runner.app`. Build logs are in `build/logs/`.

If iOS blocks the first launch, go to **Settings → General → VPN & Device Management → Apple Development: alwinaugustin@gmail.com → Trust**.

### Re-signing every 7 days

Run the same script before the profile expires. It creates a fresh 7-day profile and reinstalls. `SKIP_BUILD=1 bash scripts/reinstall_app.sh` reinstalls the last built app without rebuilding.

## Current limitations

- **No iOS home widget** in this build. The Android widget remains Android-only.
- **No App Store / TestFlight**. Those require the paid program.
- **No remote push**. The daily reminder is a local notification scheduled on-device.
- **Firebase Analytics** may be blocked on some networks. The app falls back to a no-op analytics service and remains fully usable.
- The app's first launch on iOS is a Debug/Release build signed with a development profile; it is not a distribution build.
- The physical install cannot be completed unless the iPhone is connected and unlocked.

## Troubleshooting

| Symptom | Fix |
|---|---|
| `No physical iPhone found` | Connect, unlock, trust the Mac, enable Developer Mode, then rerun. |
| `No signing certificate` / `No profiles` | Open `ios/Runner.xcworkspace` → Runner → Signing & Capabilities, select the Personal Team, and let Xcode register the device. |
| CocoaPods `Unicode Normalization` error | Run with `LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8`; the script already exports these. |
| SwiftPM cannot fetch Firebase | `rm -rf build/ios/SourcePackages ios/Flutter/ephemeral` then rerun; this rebuilds the package cache from the current project path. |
| App icon opens then closes | Trust the developer certificate in Settings → General → VPN & Device Management. |
| App stops opening after a week | The free profile expired. Rerun `scripts/reinstall_app.sh`. |

## Verification status

- `flutter build ios --release --no-codesign` — passed.
- `flutter build ios --simulator --debug` — passed; installed and launched on iPhone 18 Pro simulator.
- `flutter test` — 516 tests passed.
- Signed Release build with the existing Apple Development certificate — passed; embedded profile expires 2026-11-29.
- Physical install — not yet performed; the iPhone was not connected during this build.

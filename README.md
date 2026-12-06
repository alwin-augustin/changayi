# Changayi — ചങ്ങായി

A Malayalam-first daily observation app for Android. Each morning at 7 AM, Changayi
shows you one short observation in Malayalam — a sentence to sit with for the
day. Save the ones that resonate as "stones", jot your own notes, and that's it.

Changayi is calm by design: one accent per screen, one observation, lots of air.
The calligraphy (Chilanka handwriting) is the product.

## Privacy stance

Changayi is **local-only**. It makes zero network requests and ships zero
third-party SDKs that collect data. The Android release build does not even
declare the `INTERNET` permission, so the OS itself blocks any accidental
outbound call. See [PRIVACY.md](PRIVACY.md) for the full policy and
[STORE_LISTING.md](STORE_LISTING.md) for the Play Store data-safety copy.

A test in this repo (`test/no_network_imports_test.dart`) fails the build if
any future change introduces a network-capable import under `lib/`.

## Tech stack

- **Flutter** (stable channel, Dart SDK ^3.11.1) — Android-only build target
- **flutter_local_notifications** for the daily 7 AM reminder
- **drift** (local SQLite, `app.sqlite`) for on-device storage of saved
  stones, notes, and theme preference
- **share_plus** for the native share sheet
- **intl** + **flutter_localizations** for Malayalam (`ml`) UI strings

## Repo layout

```
lib/             Dart source
  main.dart      Entry point + MaterialApp
  screens/       Today, Kallukal (stones), Notes, Settings
  components/    Reusable UI (core, forms, patterns, navigation)
  data/          drift database, tables, DAOs (local SQLite storage)
  repositories/  Repository over the local database
  models/        Observation, SavedStone, Note
  state/         App state controller
  theme/         Tokens + theme controller
  utils/         Notification service, share helpers
  l10n/          Generated Malayalam localizations
android/         Android-only platform code, signing config
assets/          content.json, fonts (Manjari + Chilanka), launcher icons
test/            widget tests + privacy invariant test
docs/            Internal notes (content source markdown)
```

## Running locally

You need Flutter 3.41+ on the stable channel.

```bash
flutter pub get
flutter run                       # debug build on a connected Android device
```

Static analysis and tests:

```bash
flutter analyze
flutter test
```

## Building for Play Store

See [RELEASE.md](RELEASE.md) for the one-time signing-key and Wear OS track
setup. Once the keystore is configured:

```bash
flutter build appbundle --release --flavor mobile --split-debug-info=build/symbols/mobile --obfuscate
flutter build appbundle --release --flavor wear --split-debug-info=build/symbols/wear --obfuscate
```

The signed `.aab` files land at
`build/app/outputs/bundle/mobileRelease/app-mobile-release.aab` and
`build/app/outputs/bundle/wearRelease/app-wear-release.aab`.

## Continuous integration

Two workflows live in `.github/workflows/`:

- **`ci.yml`** — runs on every push and pull request against `main`. Installs
  Flutter, runs `flutter analyze` and `flutter test`, builds **debug APKs**
  (`mobile` + `wear`), and uploads them as workflow artifacts you can sideload.
- **`release.yml`** — runs when you push a Git tag matching `v*` (e.g.
  `v1.0.0`). Signs the build with the production keystore (loaded from GitHub
  Actions secrets), builds the release **AABs** (`mobile` + `wear`) and
  **split-per-ABI APKs**, and publishes a GitHub Release with the artifacts.

To enable signed releases, add the following GitHub Actions secrets under
**Settings → Secrets and variables → Actions**:

| Secret | What it is |
|---|---|
| `KEYSTORE_BASE64` | `base64 -i ~/.changayi-keys/changayi-upload.jks` output |
| `KEYSTORE_PASSWORD` | The keystore password from `RELEASE.md` step 1 |
| `KEY_PASSWORD` | The key password (same as keystore password if you pressed RETURN) |
| `KEY_ALIAS` | `changayi-upload` |

Cutting a release:

```bash
git tag v1.0.0
git push origin v1.0.0
```

The workflow does the rest.

## Contributing

Changayi is a personal project with a strong privacy stance and a specific
content voice. Read [PRIVACY.md](PRIVACY.md) and `docs/content.md` before
proposing changes.

House rules:

- **Don't add network code.** The privacy invariant test will fail.
- **Don't add third-party SDKs that collect data.** Analytics, crash
  reporting, ads — none of it ships.
- **Match the content voice.** Observe, never advise. See the Content Bible
  in `docs/`.
- **Run `flutter analyze` and `flutter test` before opening a PR.**

## License

This repository's source code is private — no license is granted for reuse.
The Malayalam fonts (Manjari, Chilanka) ship under the SIL Open Font License.

## Contact

For questions: **alwinaugustin@gmail.com**

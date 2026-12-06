# Release signing — one-time setup

The release build is now wired to use a real keystore if `android/key.properties`
exists, and to fall back to the debug key otherwise (for local development).

You need to do this **once** to publish a real release.

## 1. Generate the upload keystore

Pick somewhere SAFE to store the keystore — _not_ inside the repo, e.g. `~/.changayi-keys/`.

```bash
mkdir -p ~/.changayi-keys
keytool -genkey -v \
  -keystore ~/.changayi-keys/changayi-upload.jks \
  -keyalg RSA -keysize 2048 -validity 10000 \
  -alias changayi-upload
```

It will ask you to set:
- a **keystore password** (write it down — without it you cannot sign future updates)
- the same again to confirm
- your name, organization, locality, country code (these go in the certificate;
  `Alwin Augustin`, blank/`-`, `Kerala`, `IN` is fine)
- a **key password** — when prompted "press RETURN if same as keystore password",
  press RETURN so you only have one password to remember.

## 2. Back up the keystore IMMEDIATELY

Lose this file → you can never publish updates to the same Play Store listing.
You'd have to publish a brand-new app under a new package name and ask users
to migrate.

Back it up in at least two places that are NOT this laptop:
- a password manager attachment (1Password, Bitwarden support file attachments)
- an encrypted USB drive in a drawer
- iCloud Drive folder protected by your Apple ID + 2FA

## 3. Create `android/key.properties`

This file is gitignored already. Create it with the values you just used:

```properties
storePassword=<your keystore password>
keyPassword=<same as storePassword if you pressed RETURN>
keyAlias=changayi-upload
storeFile=/Users/alwinaugustin/.changayi-keys/changayi-upload.jks
```

Note: `storeFile` is the ABSOLUTE path. If you ever move the keystore, update this.

## 4. Build the signed releases (all form factors)

Changayi builds two Android flavors under the same `applicationId`
(`com.alchamentry.changayi`):
- **`mobile`** (default): phones, foldables, tablets, and ChromeOS (`versionCode` = `<pubspec build>`).
- **`wear`**: standalone Wear OS watches (`versionCode` = `1000000 + <pubspec build>`, `minSdk = 30`).

```bash
# Phones, foldables, and tablets (default flavor)
flutter build appbundle --release --flavor mobile --split-debug-info=build/symbols/mobile --obfuscate

# Wear OS watches
flutter build appbundle --release --flavor wear --split-debug-info=build/symbols/wear --obfuscate
```

Outputs:
- `build/app/outputs/bundle/mobileRelease/app-mobile-release.aab`
- `build/app/outputs/bundle/wearRelease/app-wear-release.aab`

For sideload/F-Droid/GitHub Releases:
```bash
flutter build apk --release --flavor mobile --split-per-abi --split-debug-info=build/symbols/mobile --obfuscate
flutter build apk --release --flavor wear --split-per-abi --split-debug-info=build/symbols/wear --obfuscate
```

## How to know it worked

```bash
keytool -printcert -jarfile build/app/outputs/bundle/mobileRelease/app-mobile-release.aab
keytool -printcert -jarfile build/app/outputs/bundle/wearRelease/app-wear-release.aab
```

The `Owner:` line should show the name you typed in step 1, not "Android Debug".

## Play Store: upload key vs. app signing key

When you upload your first AAB, Play Store will ask if you want **Play App Signing**.
Say **yes** — Google stores a separate signing key in their hardware HSM and
re-signs your APKs for delivery. Your upload key only needs to prove it's you
uploading; if you ever lose it, Google can issue you a new upload key while
keeping users on the same signing certificate (no migration needed).

Without Play App Signing, losing the upload key = losing the app.

## Wear OS form factor in Play Console

Google Play requires a separate watch package (`android.hardware.type.watch`)
rather than a single universal mobile+watch bundle:
1. Play Console → **Test and release** → **Setup** → **Advanced settings** → **Form factors** → add **Wear OS**.
2. Create the initial release on the Wear OS track with `app-wear-release.aab` (subsequent pushes to `main` upload to `wear:production` automatically).

# Publishing to Google Play (push to main)

`.github/workflows/deploy-playstore.yml` ships every push to `main` to both
**production** (`mobile`) and **wear:production** (`wear`), with per-locale
release notes (`whatsnew-<locale>`, each ≤ 500 chars) and each obfuscation
`mapping.txt` attached. Both signed AABs are also archived as workflow artifacts
before the Play upload step.

## One-time: GitHub secrets

The keystore secrets are shared with `release.yml`; only the service account
is new:

- `KEYSTORE_BASE64`, `KEYSTORE_PASSWORD`, `KEY_PASSWORD`, `KEY_ALIAS`
  — already configured for tag releases.
- `PLAY_STORE_SERVICE_ACCOUNT_JSON` — a Play Console **service account key**:
  1. Play Console → Users & permissions → Invite new user → grant it the
     *Release to production* permission on this app.
  2. Create a JSON key for that service account in Google Cloud IAM.
  3. Paste the full JSON as the secret value.

## Release notes

- `store/release-notes/default.txt` — used when no version-specific note exists.
- `store/release-notes/<versionCode>.txt` (e.g. `7.txt`) — optional override
  for a specific release; takes priority over the default.

Keep them under 500 characters (Play's limit). Edit before merging to main.

## Discipline

Bump `version: X.Y.Z+N` in `pubspec.yaml` for every production push —
Play rejects an upload whose versionCode already exists. The workflow fails
fast with a clear error if the version line is unparseable.

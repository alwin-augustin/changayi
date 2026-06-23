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

## 4. Build the signed release

```bash
flutter build appbundle --release --split-debug-info=build/symbols --obfuscate
```

The output `build/app/outputs/bundle/release/app-release.aab` is now signed
with YOUR upload key, ready to upload to Play Store.

For sideload/F-Droid/GitHub Releases:
```bash
flutter build apk --release --split-per-abi --split-debug-info=build/symbols --obfuscate
```

## How to know it worked

```bash
keytool -printcert -jarfile build/app/outputs/bundle/release/app-release.aab
```

The `Owner:` line should show the name you typed in step 1, not "Android Debug".

## Play Store: upload key vs. app signing key

When you upload your first AAB, Play Store will ask if you want **Play App Signing**.
Say **yes** — Google stores a separate signing key in their hardware HSM and
re-signs your APKs for delivery. Your upload key only needs to prove it's you
uploading; if you ever lose it, Google can issue you a new upload key while
keeping users on the same signing certificate (no migration needed).

Without Play App Signing, losing the upload key = losing the app.

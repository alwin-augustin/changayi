# Privacy Policy — Aliya

_Last updated: 2026-06-19_

Aliya is a Malayalam-first daily observation app.

## What we collect

**Nothing.** Aliya does not collect, transmit, or share any personal data.

## What stays on your device

The following data is created and stored only on your device. It never leaves
your device, and there is no server we control or have access to:

- Observations you save ("stones")
- Notes you write
- Your theme preference

This data is stored in a local SQLite database (`aliya.sqlite`) inside Aliya's
app-private data directory, protected by the Android app sandbox. Aliya also
disables Android Auto Backup and excludes its database from cloud backup and
device-transfer, so this data is never copied off the device to Google Drive or
transferred to a new device by the system.

## Permissions

- **Notifications** — to show you a daily reminder at 7 AM.
- **Receive boot completed** — to reschedule the daily reminder after your
  phone restarts, so notifications keep working.

## Network

Aliya does not make any network requests. The Android release build does not
even declare the `INTERNET` permission, so the operating system itself will
block any accidental outbound call — this is enforced structurally, not just
by the app's code.

A test in the repository (`test/no_network_imports_test.dart`) fails the build
if any future change introduces a network-capable import in `lib/`.

## Third-party services

None. Aliya does not use analytics, crash reporting, advertising, or any
third-party SDK that processes user data.

## Children

Aliya is suitable for all ages. We do not knowingly collect data from anyone,
including children.

## Changes

This policy is published publicly at:
`<HOSTED_PRIVACY_POLICY_URL>` (e.g. a GitHub Pages link to this file). That URL
is the one submitted to the Google Play Console listing. If this policy ever
changes, the updated version will be published at the same location.

> Action before submitting to Play: host this file (GitHub Pages, a gist, or any
> static URL) and replace `<HOSTED_PRIVACY_POLICY_URL>` above with the real link.

## Contact

For questions: alwinaugustin@gmail.com

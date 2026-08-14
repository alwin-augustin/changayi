# Privacy Policy — Changayi

_Last updated: 2026-06-19_

Changayi is a Malayalam-first daily observation app.

## What we collect

**Nothing.** Changayi does not collect, transmit, or share any personal data.

## What stays on your device

The following data is created and stored only on your device. It never leaves
your device, and there is no server we control or have access to:

- Observations you save ("stones")
- Notes you write
- Your theme preference

This data is stored in a local SQLite database (`app.sqlite`) inside Changayi's
app-private data directory, protected by the Android app sandbox. Changayi also
disables Android Auto Backup and excludes its database from cloud backup and
device-transfer, so this data is never copied off the device to Google Drive or
transferred to a new device by the system.

## Permissions

- **Notifications** — to show you a daily reminder at 7 AM.
- **Receive boot completed** — to reschedule the daily reminder after your
  phone restarts, so notifications keep working.

## Network

Changayi makes network requests only for two specific features:
- **Content Sync**: Fetching the latest daily observations from Firebase Hosting.
- **Analytics**: Anonymous usage statistics via Firebase Analytics.

A test in the repository (`test/network_allowlist_test.dart`) enforces that only the specific sync and analytics files can touch the network.

## Third-party services

We use Firebase Analytics for anonymous usage statistics. No personal data, accounts, or PII are collected. The content of your notes and saved stones remains entirely on your device and is never sent to our servers. We do not use ads or any third-party SDK that processes user data.

## Children

Changayi is suitable for all ages. We do not knowingly collect data from anyone,
including children.

## Changes

This policy is published publicly at:
https://changayi.vercel.app/privacy — that URL is the one submitted to the
Google Play Console listing. If this policy ever changes, the updated version
will be published at the same location.

## Contact

For questions: hello@alchamentry.com

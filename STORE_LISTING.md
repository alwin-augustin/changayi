# Changayi — store listing copy

## Data safety (Play Console)

**Does your app collect or share any user data?** No.

All data is stored only on the user's device, in a local SQLite database
(`app.sqlite`) in Changayi's app-private storage, protected by the OS app sandbox
(not separately encrypted by the app):

- Saved observations ("stones"): local-only
- Notes: local-only
- Theme preference: local-only

The app also disables Android Auto Backup (`android:allowBackup="false"`) so
this data is never copied off-device to Google Drive.

No analytics, no crash reporting, no ads, no third-party SDKs that collect data.
No network requests are made — the app does not declare the `INTERNET` permission in release builds.

**Data types collected:** none
**Data types shared:** none
**Data encryption at rest:** OS-level only (Android app sandbox + device file-based encryption when the user sets a lock screen).
**Data encryption in transit:** N/A (no network use)
**Data deletion:** all data is deleted automatically when the user uninstalls the app.

## Permissions justification

- `POST_NOTIFICATIONS` — to show one daily reminder at 7 AM.
- `RECEIVE_BOOT_COMPLETED` — to reschedule the daily reminder after device restart so notifications continue to fire.
- `VIBRATE` — added transitively by the local-notifications plugin so the daily
  reminder can vibrate. No runtime prompt or Play declaration is required for this
  permission.

## Short description (≤80 chars)

ദിവസവും ഒരു ചെറിയ കാഴ്ച. A small Malayalam observation, every morning.

## Full description (draft)

Changayi is a Malayalam-first daily companion. Every morning at 7 AM, it shows you
one short observation — a sentence to sit with for the day.

- Save the ones that resonate as "stones" — a quiet collection of moments you
  want to return to.
- Jot your own notes in Malayalam.
- Choose paper, day, or night themes.
- Nothing is sent anywhere. Everything stays on your device.

Built with care for Malayalam typography (Manjari and Chilanka fonts).

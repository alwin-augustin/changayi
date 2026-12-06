# Changayi — Engagement Review

**Date:** 2026-11-22
**Scope:** Retention and growth analysis of the current Flutter app, plus the iOS build assessment.
**Framing:** Changayi deliberately rejects streaks, badges, likes, and engagement engineering. This review treats that as a constraint, not an obstacle. The goal is not more opens. The goal is more days that actually felt noticed, and a collection worth returning to.

---

## 1. Executive summary

Changayi has a strong, specific product: one Malayalam observation a day, a quiet reading surface, a personal cairn of saved stones, and unusually good share cards. The core loop works. What is missing is everything around the loop:

1. **The content runway is already exhausted.** The app bundles 124 observations ending 2026-11-18; the live feed ends 2026-11-13. Today is 2026-11-22. The app is already rotating older entries. There are also three disagreeing content sources.
2. **The only re-engagement channel is under-built.** The notification promises 7 AM, fires at 9 AM, and says the same thing every day. Notification taps are not measured.
3. **The only acquisition surface is a dead end.** Share cards are beautiful and carry no link, URL, QR, or attribution. Every share is a leak.
4. **Activation has no first action.** A first-time reader can finish the observation and leave without ever learning what a stone is.
5. **The collection — the real moat — is buried, and notes cannot attach to observations** even though the data model already supports it.
6. **Measurement cannot answer "why did retention move?"** There is no first-action funnel, no notification-open event, no opt-in property, and no content-freshness signal.
7. **iOS is a strategic gap**, but free provisioning is personal testing only: 7-day expiry, three apps per device, own devices only. Distribution needs the paid program.

**Thesis:** This is not a growth-hacking problem. It is a supply-chain and loop-completion problem. Fix content supply first, then the daily ritual, then activation, then accumulation, then identity. Adding streaks or push pressure would violate the product's constitution and would not fix the underlying leaks.

---

## 2. Current state (verified)

| Signal | Value |
|---|---|
| App version | `1.4.0+8` |
| Platforms | Android release; iOS target scaffolded, previously installed via free provisioning |
| Bundled observations | 124 entries, 2026-07-18 → 2026-11-18 |
| Hosted feed (`changayiapp.web.app/content.json`) | 91 entries, 2026-08-15 → 2026-11-13 |
| Repo `public/content.json` | 69 entries, 2026-08-04 → 2026-10-11 |
| Today | 2026-11-22 |
| Notification promise | 7 AM (`notifPrimeBody`, README) |
| Notification actual | 9 AM (`scheduleDaily9AM`) |
| Share payload | Observation text + `— ചങ്ങായി`; no link |
| Analytics | Firebase Analytics, 13 custom events, no user properties |
| Home widget | Android only; no iOS WidgetKit extension |
| iOS signing | Apple Development cert present (`alwinaugustin@gmail.com`), team `GKCVR82HSA` |

The README's "local-only, zero network" claim is outdated. The app syncs content over HTTPS and logs anonymous analytics. That is not a problem in itself, but the privacy documentation and store copy should be brought in line before the next release.

### Content category mix

Target annual mix (Content Framework): notice 35%, perspective 20%, relief 15%, continue 15%, wonder 10%, smile 5%.

| Category | Bundled (124) | Bundled share | Live feed (91) | Live share | Target |
|---|---:|---:|---:|---:|---:|
| notice | 71 | 57% | 15 | 16% | 35% |
| perspective | 14 | 11% | 42 | 46% | 20% |
| relief | 11 | 9% | 11 | 12% | 15% |
| continue | 11 | 9% | 4 | 4% | 15% |
| wonder | 10 | 8% | 18 | 20% | 10% |
| smile | 7 | 6% | 1 | 1% | 5% |

The bundled corpus is notice-heavy; the live feed is perspective-heavy and nearly smile-free. A reader who syncs gets a different product from a reader who stays offline. That inconsistency matters more than any single ratio.

---

## 3. The engagement model

Changayi's ceiling is roughly one meaningful session per day. DAU is therefore a weak metric: it cannot distinguish a person who read today's observation from a person who opened the app by accident. The better model is:

**North Star: Weekly Reading Days (WRD).** The number of distinct days in a week on which a user completed an observation. Target: 4+.

Supporting metrics:

- **Activation:** first stone, first note, or first share within 24 hours of first open. Target 30%.
- **Save rate:** stones saved ÷ observations completed. Target 15–25%.
- **Share rate:** shares completed ÷ observations completed. Target 5%.
- **Notification opt-in:** target 60%.
- **D7 / D30 retention:** target 35% / 15–20% for a daily ritual product.
- **Content freshness:** days of unique content ahead of today. Never below 30; target 365.

### The three loops

| Loop | Path | Current leak |
|---|---|---|
| Ritual | Notification → open → read | Wrong time, generic copy, no open measurement |
| Accumulation | Read → save → revisit → note | No first-action prompt; notes unlinked; collection buried |
| Identity | Read → share → new reader | No link, no attribution, no QR |

The loops are ordered by dependency. A share link cannot fix a product that has run out of content. A first-stone nudge cannot fix a notification that arrives two hours late. Fix in order.

---

## 4. Findings

### 4.1 Content supply is the existential issue

**Evidence.** The bundled asset ends on 2026-11-18. The live feed ends on 2026-11-13. Today is 2026-11-22. `AppStateController._resolveObservationIndex` falls back to deterministic rotation once today is outside the loaded range:

```dart
final daysSinceEpoch = DateTime(now.year, now.month, now.day)
    .difference(firstDate).inDays;
index = ((daysSinceEpoch % len) + len) % len;
```

With 124 entries starting 2026-07-18, today's index is `127 % 124 = 3` — the observation from 2026-07-21. The app is serving a four-month-old repeat and will keep cycling.

**Why it matters.** A daily product is a subscription box. Running out of inventory is not a content bug; it is the product ending. No notification, share card, or onboarding change can compensate.

**Fragmentation.** There are three corpora: 124 bundled, 91 live, 69 in `public/`. They do not match in count, date range, or category mix. The live feed is not a superset of the bundle, so which observations a reader sees depends on whether they were online at the right moment. There is no content version in the sync response and no freshness check in CI.

**Recommendation (P0).**

1. Make one canonical feed the single source of truth, generated from approved content and deployed by CI.
2. Ship a 365-day buffer; publish weekly; never let the feed fall below 30 days ahead.
3. Add a deploy gate: fail if `max(date) - today < 30 days`, if dates are missing, or if the category mix drifts beyond tolerance.
4. Put a content version/hash in the feed and log it in `content_sync` so retention can be correlated with freshness.
5. Rebalance editorially: the bundled corpus needs more perspective, relief, and continue; the live feed needs more notice and smile.

### 4.2 The notification is the heartbeat, and it is off by two hours

**Evidence.** `lib/l10n/app_ml.arb` promises "രാവിലെ 7 മണിക്ക്" (7 AM). `NotificationService.scheduleDaily9AM` schedules 09:00. The body is the constant `notificationBody` — "ഒരു നിമിഷം. വെറുതെ ഇതൊന്നു വായിച്ചു നോക്കൂ." — every day. `_onDidReceive` only calls `debugPrint`. The primer's `accepted` state is never re-checked against the OS permission, so a user who accepts the primer and then denies the OS prompt is never offered a path back.

**Why it matters.** A daily ritual lives or dies on the reliability and specificity of its cue. A generic notification becomes wallpaper within two weeks. A two-hour mismatch is worse: the promise and the product disagree.

**Recommendation (P0).**

1. Pick one time and make the copy, code, and README agree. Default to 7 AM, the original promise.
2. Put the first line of today's observation in the notification body; keep the full text for the app. This makes the notification itself carry value.
3. Reschedule after content sync and on day rollover, so the body is never yesterday's.
4. Add `notification_opened` with the observation date; add a `notification_opt_in` user property.
5. Fix `app_open`: it currently fires on every `resumed` event. Log once per process, or rename it `app_resume` and use Firebase's `session_start` for sessions.
6. In Settings, show notification status and a deep link to OS settings when permission is denied. Do not re-prompt the OS dialog.

### 4.3 Shares are a beautiful dead end

**Evidence.** `buildShareText` returns the observation plus `— ചങ്ങായി`. No URL. The share card carries the cairn and wordmark but no link or QR. The code comment explicitly says the site is on a temporary domain and a link will be added when a short domain lands. `shareCompleted` fires before `ShareUtils.shareBuiltWidget` is awaited, and the `ShareResult` is ignored.

**Why it matters.** Sharing is the only acquisition channel that fits the product. Every card is a potential ad, but a recipient cannot find the app. There is also no way to attribute an install, so the channel cannot be evaluated.

**Recommendation (P0).**

1. Land a short domain (or use a stable landing page) and add it to share text and, ideally, the card footer.
2. Add UTM/referral parameters; log `share_completed` only after a successful `ShareResult`.
3. Default image shares to 9:16 for WhatsApp Status; remember the last-used format.
4. Add a QR only if it can be done without breaking the card's quiet composition. A short line of text is often enough.
5. Measure shares per 100 reading days, not per install.

### 4.4 Activation has no first action

**Evidence.** Actions are hidden until the composition finishes (`_readingDone`), which is a good calm decision. But nothing then points a first-time reader toward saving, noting, or sharing. Kallukal's empty state says there are no stones yet; it does not explain why keeping one is worth it. `Note.observationId` is never set by the composer, so notes are standalone.

**Why it matters.** A reader who never saves a stone has no accumulation loop and no reason to prefer Changayi over a screenshot. The first stone is the activation event.

**Recommendation (P1).**

1. After the first completed read, show one quiet margin note: keeping this as a stone is possible. One time only. No modal, no carousel, no confetti.
2. Log `first_stone_saved`, `first_note_created`, `first_share_completed` within 24 hours.
3. Do not gate the observation behind onboarding. The reading is the product.

### 4.5 The collection is the moat, but it is buried and notes are disconnected

**Evidence.** Kallukal's main list shows only the current month; older stones live behind the Time Index button. Notes are a separate tab with a free-form composer. The `Notes` table has `observation_id`, but `NotesScreen._keep` creates a note without it. The analytics event already accepts `linkedToObservation`, which is always false in practice.

**Why it matters.** Saved stones and notes are the only things a user creates. They are the switching cost. If they are hard to see and cannot be attached to the observation that prompted them, the product stays a daily read rather than becoming a personal archive.

**Recommendation (P1).**

1. Add "note on this observation" to the Today screen and the stone reading sheet.
2. Show linked notes inside the stone sheet.
3. Add a local "on this day" surface: a stone or note from a previous month/year, shown quietly in Kallukal or Notes. No streak fields, no badges.
4. Keep the current-month list, but make the total shelf count and the Time Index more discoverable.
5. Long term: an archive of unsaved observations, so the 365 pieces are not lost if the reader did not save them.

### 4.6 Passive surfaces are underused

**Evidence.** The Android widget reads `observation_body` from `SharedPreferences` and is updated only by `HomeWidgetService.update` during app init/resume. If the app is not opened, the widget can show yesterday's observation at 9 AM. There is no iOS widget target or App Group entitlement.

**Why it matters.** A home-screen widget is the calmest retention surface: it delivers the product without opening the app. A stale widget actively damages trust.

**Recommendation (P1/P2).**

1. Update the widget on a daily WorkManager job (Android), or at least when the daily notification is scheduled.
2. On iOS, add a WidgetKit extension later. App Groups appears available to a free Personal Team in Apple's capability table, but it is inconsistently documented; verify in Xcode before committing.
3. Keep the widget useful without a tap: observation text, date, and the cairn mark.

### 4.7 Measurement is not decision-grade

**Evidence.**

- `app_open` fires on every resume, not once per launch.
- `observation_read` fires when the Today screen builds, not when the reading animation finishes; a user who immediately switches tabs still counts as a read.
- `share_completed` fires before the OS share sheet is invoked and ignores the result.
- No `notification_opened`, no `first_*` events, no user properties, no content-freshness metadata.
- No crash reporting; a silent SQLite or notification failure is invisible in aggregate.
- The only time-index event explicitly avoids tracking month/day behavior, which is a defensible privacy choice, but it also means the memory loop cannot be evaluated.

**Recommendation (P0).** Instrument a small funnel and stop there:

| Event | When | Key params |
|---|---|---|
| `app_open` | Once per process launch | `source` = direct / notification / widget |
| `observation_read` | Screen build (existing) | `date`, `category`, `content_version` |
| `observation_finished` | Composition completes | `date`, `category`, `seconds_bucket` |
| `stone_saved` | Existing | `category`, `first_time` |
| `note_created` | Existing | `linked_to_observation`, `first_time` |
| `share_started` / `share_completed` | Sheet open / actual result | `category`, `format`, `surface`, `status` |
| `notification_opened` | Tap handler | `date`, `days_since_install` |
| `content_sync` | Existing | `result`, `entry_count`, `days_ahead` |

User properties: `notification_opt_in`, `theme`, `stones_bucket`, `install_week`, `platform`. Never note text, stone text, or a user identifier.

Dashboards: activation funnel by install week, WRD distribution, D7/D30 cohorts, notification open rate, content freshness, share rate by format.

### 4.8 iOS is a strategic gap, but free provisioning is not distribution

**Evidence.** The iOS target exists, the bundle ID matches Firebase, and a development certificate is present. The prior install script used a free Personal Team. Apple's current limits: provisioning expires after 7 days, up to 3 apps per device, 10 App IDs per 7 days, own devices only. No TestFlight, App Store, remote push, or distribution to other people.

**Why it matters.** The Malayalam diaspora is iPhone-heavy. An Android-only product misses a meaningful share of the audience that most needs a Malayalam daily reading habit. But a free-signed personal build is a validation tool, not a launch.

**Recommendation (P2).**

1. Use the personal install to validate the iOS experience and the notification loop.
2. If retention holds, enroll in the paid program ($99/year) and ship through TestFlight, then the App Store.
3. Until then, do not promise iOS availability publicly.

---

## 5. Prioritized roadmap

### P0 — this week

| Action | Effort | Expected effect |
|---|---|---|
| One canonical feed, 365-day buffer, CI freshness gate | 1–2 days + editorial | Stops the product from repeating itself |
| 7 AM notification with today's first line; reschedule after sync | 0.5–1 day | Higher open and read rates; restores the promise |
| Notification-open event; fix `app_open` semantics; opt-in property | 0.5 day | Makes the ritual measurable |
| Share link + UTM + actual `ShareResult` logging | 1 day + domain | Turns shares into a measurable acquisition channel |
| First-action funnel events | 0.5 day | Answers "where do new readers drop?" |

### P1 — 2–4 weeks

| Action | Effort | Expected effect |
|---|---|---|
| One-time first-stone nudge | 0.5 day | More first-session saves |
| Linked notes from Today and stone sheet | 2–3 days | Deeper reflection; more return value |
| "On this day" resurfacing | 1–2 days | Memory loop without streaks |
| Reminder time setting (7/8/9) | 0.5 day | Higher opt-in and better fit with routines |
| Android widget daily refresh | 1 day | A passive surface that is never stale |

### P2 — next quarter

| Action | Why |
|---|---|
| Archive of unsaved observations | The 365 pieces should not disappear if not saved |
| Collections and premium one-time purchase | Deepens the cairn; aligns revenue with retention |
| Search across stones and notes | Necessary once the archive is real |
| iOS WidgetKit extension | Passive retention on the diaspora's platform |
| App Store launch via paid account | Actual distribution |
| Editorial rebalance and seasonal collections | Keeps the voice fresh across a year |

---

## 6. Experiments and guardrails

Each experiment should run for at least two weeks or until a pre-registered sample size is reached. With a small user base, prefer before/after cohorts by install week and supplement with five qualitative interviews per change.

| Hypothesis | Change | Primary metric | Guardrail |
|---|---|---|---|
| A specific notification lifts reading | First line in the body, 7 AM | WRD, notification open rate | Uninstall rate, notification disable rate |
| A share link creates attributable installs | URL + UTM on card/text | Share-to-install rate | Share rate unchanged or higher |
| A first-stone nudge raises activation | One-time margin note | First save within 24h | Time-to-first-read, session length |
| Linked notes deepen retention | Note action on Today | Notes per saver, D30 | Note deletion rate |
| Memory resurfacing brings people back | "On this day" card | WRD, stones revisited | Notification opt-out |

**Guardrails, always:**

- At most one notification per day.
- No streak counters, badges, points, leaderboards, or loss-framed copy.
- Do not track note content, stone content, or any identifier.
- Do not add a second daily session prompt.
- Do not optimize for notification opens at the expense of reading days.

---

## 7. What not to do

- **Do not add streaks.** The product's own constitution rejects them, and they convert curiosity into obligation.
- **Do not add engagement notifications.** One daily cue is the product.
- **Do not add social features.** No likes, comments, followers, or public profiles.
- **Do not add AI-generated daily observations.** The voice is the moat.
- **Do not add more tabs or a dashboard.** The four-screen structure is a strength.
- **Do not chase DAU.** A calm daily product should be judged by reading days and stones kept.

---

## 8. iOS build assessment

A personal iPhone install is possible without the paid program. The constraints are Apple's, not the project's:

- Provisioning profiles expire after **7 days**; rebuild and reinstall weekly.
- Up to **3 apps** per device and **10 App IDs** per 7 days.
- Own devices only; no TestFlight, App Store, or remote push.
- Local notifications work; they do not need the push capability.
- App Groups may work on a free Personal Team, but verify in Xcode before building a widget.

The project already has a matching Firebase iOS app (`com.alchamentry.changayi`), an Apple Development certificate, and a prior install script. The practical path is: reinstall Flutter and CocoaPods, refresh pods, build unsigned to catch compile errors, then sign with the existing Personal Team and install through `devicectl`. The 7-day expiry means this build is for personal validation, not for handing to other readers.

---

## 9. Appendix — verification notes

- Content counts and date ranges were read directly from `assets/content.json`, `public/content.json`, and the live feed on 2026-11-22.
- Notification timing was read from `lib/utils/notification_service.dart` and `lib/l10n/app_ml.arb`.
- Share payload was read from `lib/utils/share_utils.dart`.
- Note linkage was read from `lib/models/note.dart` (via its consumers) and `lib/screens/notes_screen.dart`.
- Widget refresh behavior was read from `lib/utils/home_widget_service.dart` and the Android `ChangayiWidgetProvider`.
- iOS limits were checked against Apple's developer account documentation; platform policy can change.

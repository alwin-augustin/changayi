# Changayi — Performance, Build-Size & Database Audit

_Audited 2026-06-19 against the release build (Flutter 3.41.4, obfuscated AAB/APKs)._

This is a read-only audit. It measures the real release artifacts and reviews the
drift/SQLite layer. Severity tags: **🔴 Ship-blocker for the feature**,
**🟡 Worth doing**, **🟢 Verified good — no action**.

---

## 1. Build size — the real numbers

The 43 MB `app-release.aab` is **misleading as a user-facing size**: ~48 MB of it
is `BUNDLE-METADATA/.../*.so.sym` debug symbols and a 9 MB `proguard.map`, none of
which install on a device. What actually matters is the per-device split that Play
delivers. Measured from `flutter build apk --release --split-per-abi --obfuscate`:

| ABI | Standalone APK | Who gets it |
|-----|---------------:|-------------|
| **arm64-v8a** | **20.4 MB** | ~all modern phones |
| armeabi-v7a | 17.8 MB | old 32-bit phones |
| x86_64 | 21.9 MB | emulators / ChromeOS |

So a typical user installs **~20 MB** (Play's delivered download is in this range
or a bit smaller — it re-splits base + config APKs). What's inside the arm64 APK:

| Component | Size | Reducible? |
|-----------|-----:|------------|
| `libflutter.so` | 11.3 MB | ❌ Flutter engine floor — fixed |
| `libapp.so` (your Dart, AOT) | 5.3 MB | ❌ essentially fixed at this app size |
| `libsqlite3.so` | 1.5 MB | ❌ needed by drift |
| `classes.dex` + `classes2.dex` | 1.5 MB | ❌ Flutter/plugin glue |
| `Chilanka-Regular.ttf` | 345 KB | ⚠️ subsettable but fragile (see below) |
| `Manjari` Thin+Regular+Bold | 455 KB | 🟡 **148 KB removable** (Thin unused) |

### Honest conclusion
**There is no large build-size win available.** ~16 MB of the ~20 MB install is the
fixed Flutter engine + AOT floor and cannot be shrunk. The only clean removal found
is **~148 KB (0.7% of the install)**. Treat this as a tidy-up, not a size project.

### ✅ 1a. Remove the unused `Manjari-Thin` font (~148 KB) — DONE 2026-06-19
The theme uses Manjari only at `w400` and `w700`; no `w100`/`FontWeight.thin`
usage exists. Deleted the `weight: 100` entry from `pubspec.yaml` and removed
`assets/fonts/Manjari-Thin.ttf`. Verified gone from the rebuilt release APK
(only Manjari-Regular + Manjari-Bold remain).
- (Note: code uses `w600` in a few places but no Manjari-SemiBold ships — Flutter
  synthesizes it from w400/w700, which is fine and intended.)

### ⚠️ 1b. Font subsetting — mention, don't recommend
`Chilanka-Regular.ttf` (345 KB) renders the **fixed** observation corpus, so it
*could* be glyph-subset. But:
- **Manjari cannot be safely subset** — it renders **user-typed notes** (arbitrary
  Malayalam), so it must keep full glyph coverage.
- Chilanka subsetting is **fragile**: it breaks the moment `content.json` gains a
  glyph not in the subset, and this app's own README says "the calligraphy is the
  product." Not worth the maintenance risk for ~200 KB.

### 🟢 Already optimal — no action
- **Obfuscation + split-debug-info** are on (`--obfuscate --split-debug-info`):
  symbols are stripped from `libapp.so` and retained out-of-band for crash
  de-obfuscation. Good.
- **Icon tree-shaking** works (MaterialIcons 1.6 MB → 1.3 KB, 99.9%).
- **Per-ABI delivery** via AAB is correct. Do **not** drop `x86_64` — Play ships
  per-device, so it costs phone users nothing and keeps emulators/ChromeOS working.
- **R8/minify stays off** (Flutter default). Don't enable it without tested
  keep-rules for drift/sqlite3/notifications — it would risk breakage for no
  meaningful Dart-side size win (Dart is already AOT-compiled, not in the dex).

---

## 2. Performance

The app is light: 4 small tables, a 57-row content set, single-user, all writes
serialized through `WriteQueue`. No performance hotspots exist at this scale.
Verified-good points:

- **🟢 Indexes match the queries.** `onCreate` creates
  `idx_observation_date(publish_date)`, `idx_notes_created(created_at)`,
  `idx_notes_observation(observation_id)`. These line up with `getToday()`
  (filters `publish_date`), `NoteDao.list()` (orders by `created_at`), and the
  notes→observation FK. No missing or unused index of note.
- **🟢 DB opened off the UI isolate** via `NativeDatabase.createInBackground`
  (`database.dart:241`) behind a `LazyDatabase` — first query doesn't block startup
  on the platform channel.
- **🟢 `WriteQueue` correctness** — chains writes so on-disk order matches optimistic
  UI order; per-key instances. Reasoning is sound.
- **🟢 `foreign_keys = ON`** set in `beforeOpen` every open (not just create) — FK
  enforcement is reliable.
- **🟢 No N+1.** `StoneDao.list()` uses a single `innerJoin`, not per-stone lookups.

Nothing to optimize here. WAL mode is **not** worth recommending for a single-user,
write-serialized app — it adds extra files for no benefit.

---

## 3. Database audit

### ✅ 3a. New content can NEVER reach existing users (the headline issue) — FIXED 2026-06-19
`_importObservationsFromAssets()` is wired **only** to `onCreate`
(`database.dart:48`) and bails if any row already exists (`database.dart:64–65`).
`schemaVersion` is `1` and there is **no `onUpgrade`**. Consequences:

- On a future app update where you add entries to `assets/content.json`, the DB
  already exists → `onCreate` never fires → the new observations are **never
  imported**. Installed users stay frozen at the 57 they got on first launch.
- This turns the earlier "short content runway (57 ≈ 2 months)" note from a product
  nicety into an **architectural gap**: growing the corpus is not just "edit the
  JSON." It requires a **schema-version bump + an `onUpgrade` step that re-runs a
  (now upsert-style) import**.

**Fix applied:**
1. `schemaVersion` bumped to `2`.
2. Added `onUpgrade: (m, from, to) async { if (from < 2) await _importObservationsFromAssets(); }`.
3. Removed the early `if (existing.isNotEmpty) return;` guard so the import is
   **additive** — each entry uses `InsertMode.insertOrIgnore`, adding only new
   observations while existing rows (and saved stones) are untouched. Existing
   observations are intentionally left frozen (no `insertOnConflictUpdate`) so a
   content edit never silently changes what a user already saved.
4. Added a `@visibleForTesting importObservationsFromAssets()` seam and two tests
   (`re-import is idempotent and additive`, `re-import adds newly bundled
   observations to an existing DB`) proving the upgrade path.

Now: to ship new observations to existing users, add them to `assets/content.json`
**and bump `schemaVersion`** (e.g. 2→3, extending the `onUpgrade` `from < N` guard)
so the import re-runs on update.

### ✅ 3b. `getToday()` throws if two observations share a date — FIXED 2026-06-19
`ObservationDao.getToday()` used `getSingleOrNull()` on the non-unique
`publish_date`, which would throw if `content.json` ever had two entries for the
same date. Added `..limit(1)` so it returns the first match instead of throwing.

### ✅ 3c. No `onUpgrade` safety net — FIXED 2026-06-19
`onUpgrade` scaffolding now exists (added with 3a). Future schema changes (new
column/table) add a `from < N` branch to the same `onUpgrade` block, so users
upgrade in place without data loss.

### 🟢 Verified good — no action
- **Migration idempotence is carefully reasoned.** `_migrateFromSharedPreferences`
  marks migrated **before** clearing prefs (comment at `database.dart:148–155`), so a
  crash mid-migration is safe; the marker is checked first. Sound.
- **`search()` is NOT a SQL-injection risk.** `LIKE '%$query%'` *looks* alarming but
  drift binds `.like()`'s argument as a **parameter**, not string-concatenated SQL.
  Safe. (Unescaped `%`/`_` wildcards are irrelevant at 57 rows.)
- **FKs are declared** (`SavedStones`/`Notes` → `Observations`) and enforced; the
  migrator deliberately uses `insertOrIgnore` to drop orphan stones whose
  observation left `content.json` — intentional, covered by tests.
- DB lives in app-private `getApplicationDocumentsDirectory()`, excluded from
  backup — consistent with the privacy posture.

---

## 4. Resource / memory-leak audit

Enumerated every leak-prone resource type by grep (`AnimationController`, `Timer`,
`StreamController`/`StreamSubscription`, `ScrollController`, `TextEditingController`,
`FocusNode`, `addListener`) — this bounds the surface; no need to read every widget.

### ✅ Verified clean — no leaks
- **No `AnimationController`s anywhere** (animations use implicit `AnimatedSize`/
  `AnimatedSwitcher`, which self-dispose). No `Timer`/`StreamController`.
- **Every disposable is disposed.** `TextEditingController` (`notes_screen.dart:30`)
  and `FocusNode` + its listener (`app_text_field.dart:47–48`,
  `removeListener` then `dispose`) are paired correctly. The only `addListener`
  in the app has a matching `removeListener`.
- **Top-level lifecycle is owned and torn down.** `main.dart` `dispose()` disposes
  both controllers and **closes the database** (`_database.close()`).
- **Share path frees native memory.** `share_utils.dart` calls `image.dispose()`
  (native GPU image) and deletes the temp PNG in a `finally` block.

### ✅ 4a. `ChangeNotifier.notifyListeners()` after `await` — HARDENED 2026-06-19
`AppStateController._init()` had a single `notifyListeners()` that runs **after**
its `await`s (the others notify synchronously before any await, so they were already
safe). If the controller were disposed mid-load, that notify would trip a
**debug-only assert** (in release the listener list is already empty → no-op). The
only realistic trigger is hot-reload / test teardown — not a production crash. Even
so, added `bool _disposed` + a `dispose()` override and an `if (_disposed) return;`
guard before that one notify. `ThemeController` was checked too — it is fully
synchronous, no post-await notify, nothing to guard.

### ✅ 4b. `context` use in a post-frame callback — HARDENED 2026-06-19
`MainScreen._ensureNotifications()` is registered via `addPostFrameCallback` from
`didChangeDependencies`, then reads `AppLocalizations.of(context)`. Same latent
"fires after unmount" class as 4a. Added `if (!mounted) return;` at the top. (The
later `await`s are already safe — `l` is captured before them and no `context` is
used afterward.)

> Deliberately **not** adding `mounted`/`_disposed` checks to the optimistic-update
> methods (`toggleSave`, `addNote`, …): they each `notifyListeners()` **before**
> their `await`, so they are already correct and the extra checks would be noise.

---

## 5. Security audit

The threat model is a single-user, offline, local-only app. The surface is small
and **verified clean** — no findings.

### ✅ Verified — no action
- **No network at all.** Release manifest declares no `INTERNET` permission; no
  network-capable imports (guarded by `test/no_network_imports_test.dart`). Nothing
  to intercept, no TLS/cert concerns, no data exfiltration path.
- **No SQL injection.** All queries go through drift's typed builder; the one
  `LIKE '%$query%'` in `search()` is **parameter-bound** by drift, not string-
  concatenated.
- **No injection / code-exec primitives.** No `Process.run`, no `dart:mirrors`, no
  eval. `jsonDecode` only ever parses **bundled assets** and the app's own legacy
  SharedPreferences blobs — never untrusted external input.
- **Logs leak nothing sensitive.** Error logs print the exception object (`$e`),
  never note/stone text; the user-action logs are `kDebugMode`-guarded and stripped
  from release.
- **Minimal exported surface.** Only `MainActivity` is `exported="true"` (required
  for the launcher); both notification receivers are `exported="false"`.
- **Permissions are least-privilege.** Only `POST_NOTIFICATIONS` and
  `RECEIVE_BOOT_COMPLETED`, both justified by the daily-reminder feature.
- **Data at rest stays in the sandbox.** DB in app-private storage; backup &
  device-transfer excluded (`data_extraction_rules.xml` + `allowBackup="false"`).

### Considered and intentionally NOT recommended
- **At-rest DB encryption (SQLCipher / encrypted drift).** For a local-only personal
  observation app whose threat model is the OS app sandbox, this is over-engineering:
  it adds a key-management problem and a native dependency for protection the Android
  sandbox + device file-based encryption already provide. Noted so it's clear this
  was weighed, not missed. Revisit only if the app ever stores genuinely sensitive
  data or adds export/sync.

---

## Net assessment

- **Build size:** ~20 MB arm64 install is **near the Flutter floor**; only a
  **148 KB** clean removal (unused Manjari-Thin) was available — done. Not a size project.
- **Performance:** nothing to fix at this scale; indexing/threading/FKs are correct.
- **Database:** the one 🔴 issue (no content-update path) and both 🟡 robustness
  items are **fixed** (see §3).
- **Memory / leaks:** no leaks. Two latent liveness spots **hardened** (§4); they
  were debug-assert / hot-reload class, never production crashes.
- **Security:** **clean, no findings.** Local-only, no network, no injection surface,
  least-privilege permissions. SQLCipher considered and intentionally declined.

Nothing here blocks release. The only remaining ship-blocker across all audits is the
release **signing keystore** (tracked in the Play-readiness plan, owner action).

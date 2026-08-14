Architecture Revision (SQLite First)

Architecture Philosophy

Changayi is a content product.

The simplest architecture that can deliver the experience should be preferred.

For MVP:

No backend.

No authentication.

No user accounts.

No cloud sync.

⸻

High-Level Architecture

┌───────────────────┐
│   Flutter App     │
└─────────┬─────────┘
          │
          ▼
┌───────────────────┐
│      SQLite       │
└───────────────────┘

Everything runs locally.

⸻

Why SQLite?

Changayi’s primary use cases:

* Read observation
* Save observation
* Create note
* Share observation

All can be handled locally.

Benefits:

* Zero server cost
* Offline by default
* Faster
* Simpler
* Easier deployment

⸻

Storage Strategy

Use:

SQLite

through:

Drift ORM

Recommended stack:

Flutter
Drift
SQLite
Riverpod

⸻

Data Sources

Observation Content

Bundled with the application.

Example:

assets/content/
2027.json
2028.json

Each file contains scheduled observations.

⸻

User Data

Stored locally.

Examples:

* Saved stones
* Notes
* Preferences

⸻

Application Layers

lib/
├── presentation/
├── domain/
├── data/
├── shared/
└── app/

Same Clean Architecture.

⸻

Content Loading

At startup:

App Launch
↓
Get Today's Date
↓
Find Observation
↓
Display

No network call.

No loading spinner.

⸻

Kallukal Storage

Stored in SQLite.

Example:

saved_stones

Contains:

* observation_id
* saved_at

⸻

Notes Storage

Stored in SQLite.

Example:

notes

Contains:

* id
* observation_id
* content
* created_at

⸻

Preferences Storage

Stored in SQLite.

Contains:

* theme
* font size
* widget settings

⸻

Search

Search local database.

No server.

Expected response:

< 50ms

⸻

Widgets

Widgets read directly from SQLite.

Process:

SQLite
↓
Widget
↓
Display

No backend dependency.

⸻

Sharing

Generated locally.

Observation
↓
Share sheet (preview + paper/charcoal choice)
↓
Flutter Canvas → PNG   ·   plain text
↓
OS share sheet / clipboard

No server rendering.

The card carries no date — the observations are timeless, and a stone kept in
March and shared in August had no honest date to print. It carries one
attribution (cairn + wordmark) and no link. The PNG always goes out with the
observation as share text, so targets that drop the image still get the words.

Card shape: 992px wide, height intrinsic but never below ~990px, so a short
observation shares as a square rather than a letterbox. Long observations grow
the slip into portrait and are never cut.

⸻

Backup Strategy

MVP:

None required.

Device backup handled by:

* iCloud
* Google Backup

⸻

Current Sync

Flutter
↓
SQLite
↓
Sync Service (ContentSyncService)
↓
Firebase Hosting

SQLite remains the source of truth.
Firebase Hosting provides content updates on launch/resume.
Firebase Analytics provides anonymous usage stats.

⸻

MVP Database

Tables:

observations
saved_stones
notes
preferences

Only four tables.

⸻

Performance Targets

App Launch:

< 1 second

Observation Load:

Instant

Search:

< 50ms

Share Card:

< 1 second

⸻

Technical North Star

The user should be able to install the app on an airplane, open it without internet, and experience the entire product.

If the internet disappears, Changayi should still work.
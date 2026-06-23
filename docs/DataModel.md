08_DataModel.md

Changayi (ചങ്ങായി)

Data Model

Version 1.0

⸻

Purpose

This document defines the data model for Changayi.

The goals are:

* Simplicity
* Offline-first operation
* Fast local queries
* Future sync compatibility

The database should remain small, understandable, and maintainable.

⸻

Database Technology

Storage Engine

SQLite

⸻

ORM

Drift

Recommended.

Benefits:

* Type safety
* Migrations
* Query generation
* Testing support

⸻

Database Overview

SQLite
├── observations
├── saved_stones
├── notes
└── preferences

MVP requires only four tables.

⸻

Entity Relationship Diagram

observations
    │
    │ 1
    │
    │ N
saved_stones
observations
    │
    │ 1
    │
    │ N
notes
preferences
    │
    │
    └── standalone

⸻

Table: observations

Purpose

Stores all published observations.

This is the core content table.

⸻

Schema

CREATE TABLE observations (
    id TEXT PRIMARY KEY,
    publish_date TEXT NOT NULL,
    content TEXT NOT NULL,
    category TEXT NOT NULL,
    tags TEXT,
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL
);

⸻

Example

{
  "id": "2027-06-01",
  "publish_date": "2027-06-01",
  "content": "ചങ്ങായി,\n\nഒരേ പാട്ട്\n\nവേറെ ദിവസങ്ങളിൽ\n\nവേറെ കഥ പറയും.",
  "category": "notice",
  "tags": "music,memory"
}

⸻

Field Definitions

id

Unique identifier.

Recommended:

2027-06-01

One observation per day.

⸻

publish_date

Date observation becomes active.

⸻

content

Full observation text.

⸻

category

Allowed values:

notice
perspective
relief
continue
wonder
smile

⸻

tags

Comma-separated tags.

Example:

rain,time,change

Future versions may normalize this.

⸻

Indexes

CREATE INDEX idx_observation_date
ON observations(publish_date);

⸻

Table: saved_stones

Purpose

Stores observations saved by user.

⸻

Schema

CREATE TABLE saved_stones (
    observation_id TEXT PRIMARY KEY,
    saved_at TEXT NOT NULL,
    FOREIGN KEY(observation_id)
    REFERENCES observations(id)
);

⸻

Example

{
  "observation_id": "2027-06-01",
  "saved_at": "2027-06-05T12:45:00Z"
}

⸻

Notes

A user can save an observation only once.

Therefore:

PRIMARY KEY = observation_id

⸻

Table: notes

Purpose

Stores personal reflections.

⸻

Schema

CREATE TABLE notes (
    id TEXT PRIMARY KEY,
    observation_id TEXT,
    content TEXT NOT NULL,
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL,
    FOREIGN KEY(observation_id)
    REFERENCES observations(id)
);

⸻

Example

{
  "id": "note_001",
  "observation_id": "2027-06-01",
  "content": "This reminds me of...",
  "created_at": "...",
  "updated_at": "..."
}

⸻

Notes Rules

Observation link is optional.

Users may create standalone notes.

⸻

Indexes

CREATE INDEX idx_notes_created
ON notes(created_at);

⸻

CREATE INDEX idx_notes_observation
ON notes(observation_id);

⸻

Table: preferences

Purpose

Store user preferences.

⸻

Schema

CREATE TABLE preferences (
    key TEXT PRIMARY KEY,
    value TEXT NOT NULL
);

⸻

Examples

{
  "key": "theme",
  "value": "paper"
}

⸻

{
  "key": "font_size",
  "value": "large"
}

⸻

{
  "key": "widget_enabled",
  "value": "true"
}

⸻

Content Storage Strategy

Option A (Recommended)

Bundle observations inside application assets.

assets/content/
2027.json
2028.json

⸻

Example Structure

[
  {
    "id": "2027-01-01",
    "category": "notice",
    "content": "..."
  }
]

⸻

Import Process

First app launch:

Assets
↓
SQLite
↓
Ready

Only once.

⸻

Repository Interfaces

ObservationRepository

Responsibilities:

* getToday()
* getByDate()
* search()

⸻

StoneRepository

Responsibilities:

* save()
* remove()
* list()

⸻

NotesRepository

Responsibilities:

* create()
* update()
* delete()
* list()

⸻

PreferencesRepository

Responsibilities:

* get()
* set()

⸻

Search Strategy

MVP:

Simple LIKE search.

Example:

SELECT *
FROM observations
WHERE content LIKE '%മരം%';

⸻

Future:

SQLite FTS5.

Only if needed.

⸻

Widget Data Access

Widget should read:

today_observation

from SQLite.

Never calculate content itself.

⸻

Migrations

Version 1

observations
saved_stones
notes
preferences

⸻

Version 2

Possible additions:

collections
themes
bookmarks_metadata

⸻

Version 3

Possible additions:

cloud_sync
user_profiles

⸻

Data Retention

Observations:

Permanent.

⸻

Saved Stones:

Permanent unless removed.

⸻

Notes:

Permanent unless deleted.

⸻

Preferences:

Permanent.

⸻

Backup Considerations

SQLite database automatically included in:

iOS

iCloud backup

⸻

Android

Google Backup

⸻

No custom backup system required for MVP.

⸻

Performance Targets

Today’s Observation Query

< 10ms

⸻

Saved Stones Query

< 50ms

⸻

Search

< 100ms

⸻

Notes Listing

< 50ms

⸻

Future-Proofing

If cloud sync is introduced later:

SQLite
     ↓
 Sync Layer
     ↓
 Cloud Backend

SQLite remains source of truth.

The app should never depend on network access.

⸻

Technical North Star

All user data should fit comfortably in a local database.

The database should remain understandable by a single engineer reading this document for the first time.

If the schema requires a diagram to explain it, it is probably too complicated for Changayi.
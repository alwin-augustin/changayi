06_UserFlows.md

Changayi (ചങ്ങായി)

User Flows

Version 1.0

⸻

Purpose

This document defines how users move through Changayi.

The goal is to keep navigation extremely simple.

Changayi is not a feature-heavy application.

Users should never feel lost.

Most journeys should require no more than 2-3 taps.

⸻

Design Principle

The shortest path should always lead to today’s observation.

Everything else is secondary.

⸻

Primary Navigation

Today
Kallukal
Notes
Settings

⸻

Information Architecture

Changayi
├── Today
│
├── Kallukal
│
├── Notes
│
└── Settings

⸻

User Journey 1

Read Today’s Observation

Goal

Consume today’s observation.

⸻

Flow

Launch App
↓
Today Screen
↓
Read Observation
↓
Exit App

⸻

Notes

This is expected to be the most common user flow.

The observation should be visible immediately.

No loading screen.

No onboarding interruption.

⸻

User Journey 2

Save Observation

Goal

Add observation to Kallukal.

⸻

Flow

Today Screen
↓
Tap Save
↓
Stone Added
↓
Visual Feedback
↓
Remain On Today Screen

⸻

Success State

User sees:

“Added to Kallukal”

or equivalent visual feedback.

⸻

Failure State

Offline storage fallback.

No data loss.

⸻

User Journey 3

View Saved Observations

Goal

Browse saved observations.

⸻

Flow

Today
↓
Kallukal
↓
Select Stone
↓
Observation Detail

⸻

Notes

Users should feel like they are revisiting memories.

Not browsing bookmarks.

⸻

User Journey 4

Search Kallukal

Goal

Find previously saved observation.

⸻

Flow

Kallukal
↓
Search
↓
Results
↓
Open Observation

⸻

Search Criteria

* Observation content
* Tags
* Date

⸻

User Journey 5

Share Observation

Goal

Share today’s observation.

⸻

Flow

Today
↓
Share
↓
Generate Card
↓
Native Share Sheet
↓
WhatsApp / Instagram / Telegram

⸻

Success Criteria

Share card generated in under 2 seconds.

⸻

User Journey 6

Create Personal Note

Goal

Capture reflection.

⸻

Flow

Observation
↓
Open Notes
↓
Create Note
↓
Write
↓
Auto Save

⸻

Notes

Saving should be automatic.

No Save button required.

⸻

User Journey 7

Edit Existing Note

Flow

Notes
↓
Select Note
↓
Edit
↓
Auto Save

⸻

User Journey 8

Delete Note

Flow

Notes
↓
Select Note
↓
Delete
↓
Confirm
↓
Removed

⸻

Safety

Confirmation required.

Prevent accidental deletion.

⸻

User Journey 9

Open Widget

Goal

Read observation without opening app.

⸻

Flow

Home Screen
↓
Widget
↓
Read
↓
Optional Tap
↓
Changayi App

⸻

Notes

Widget should be useful independently.

⸻

User Journey 10

First Launch

Goal

Introduce Changayi.

⸻

Flow

Launch
↓
Welcome
↓
One Short Explanation
↓
Today Screen

⸻

Copy Example

“ഒരു ചെറിയ നിരീക്ഷണം.
ഒരു ദിവസം.”

⸻

Rules

Maximum:

2 screens.

Avoid lengthy onboarding.

⸻

User Journey 11

Change Theme

Flow

Settings
↓
Appearance
↓
Select Theme
↓
Apply

⸻

Themes

* Paper
* Light
* Dark

⸻

User Journey 12

Browse Older Observations (Future)

Flow

Archive
↓
Month
↓
Observation
↓
Read

⸻

Status

Future Version

Not MVP.

⸻

Empty States

Kallukal Empty

Example:

ഇനിയും കല്ലുകളില്ല.
ഇഷ്ടപ്പെട്ട നിരീക്ഷണങ്ങൾ
ഇവിടെ സൂക്ഷിക്കാം.

⸻

Notes Empty

Example:

ഒരു കുറിപ്പ് എഴുതാം.

⸻

Error States

Observation Load Failure

Example:

ഇന്നത്തെ നിരീക്ഷണം ലഭ്യമല്ല.
വീണ്ടും ശ്രമിക്കൂ.

⸻

Sync Failure

Example:

ഓഫ്‌ലൈനായി സൂക്ഷിച്ചു.
കണക്ഷൻ ലഭിക്കുമ്പോൾ
സമന്വയിപ്പിക്കും.

⸻

Navigation Rules

Rule 1

Users should always reach Today’s Observation in one tap or less.

⸻

Rule 2

No flow should require more than three levels of navigation.

⸻

Rule 3

The observation should always remain the primary focus.

⸻

Rule 4

New features must not complicate navigation.

⸻

MVP Flows

Required:

✓ Read Observation

✓ Save Observation

✓ View Kallukal

✓ Share Observation

✓ Create Note

✓ Widget Access

⸻

Future Flows

Not MVP:

* Community submissions
* Observation archive
* Premium themes
* Content collections
* Export journals

⸻

North Star

Every flow should answer one question:

Does this help the user spend more time with the observation and less time with the interface?

If yes, keep it.

If no, simplify it.
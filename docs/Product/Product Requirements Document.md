

Version: 2.0

Status: Living Document

Owner: Alchamentry Studios

---

# Overview

Changayi is an offline-first editorial reading application for Malayalam.

Every day, readers receive exactly one carefully curated observation about ordinary life.

Readers may save meaningful observations as Stones, write private Notes, and revisit previous observations without distraction.

Changayi intentionally rejects the engagement patterns common in modern software.

Instead, it values reflection, privacy, typography, and calm.

---

# Problem Statement

Modern applications compete aggressively for attention.

Notifications.

Feeds.

Recommendations.

Algorithms.

Infinite scrolling.

Achievements.

These mechanisms increase interaction but reduce reflection.

Meanwhile, quote applications suffer from a different problem.

They prioritise quantity over quality.

Hundreds of motivational quotes become disposable.

Readers consume them without remembering them.

Changayi exists to solve a different problem.

It helps readers notice ordinary life through one carefully crafted observation each day.

---

# Goals

Primary goals

• Encourage slow reading

• Encourage reflection

• Protect attention

• Respect privacy

• Build a daily literary ritual

---

Secondary goals

• Encourage private writing

• Build a personal archive of meaningful observations

• Become a trusted Malayalam publication

---

Non-goals

Changayi is not designed to

• maximise engagement

• increase screen time

• become a social network

• replace journaling software

• teach productivity

• become a meditation platform

---

# Target Users

Primary

Readers who

• enjoy books

• enjoy Malayalam

• appreciate quiet experiences

• prefer reflection over entertainment

• value privacy

---

Secondary

People learning Malayalam

Readers interested in literature

People looking for a calmer relationship with technology

---

# Core Experience

Every morning

↓

Reader opens Changayi

↓

Reads today's observation

↓

Pauses

↓

Optionally saves it

↓

Optionally writes a note

↓

Leaves

The application asks for nothing more.

---

# User Stories

## Daily Reading

As a reader

I want one thoughtful observation every day

so that I can begin the day with something worth carrying.

---

## Saving

As a reader

I want to save meaningful observations

so I can return to them later.

---

## Notes

As a reader

I want to write my own thoughts

so the application becomes part of my personal reflection.

---

## Offline Reading

As a reader

I want the application to work without internet

so it feels dependable anywhere.

---

## Themes

As a reader

I want comfortable reading themes

so I can read in different lighting conditions.

---

## Widgets

As a reader

I want today's observation on my home screen

so I don't always need to open the application.

---

## Notifications

As a reader

I want one gentle notification

without pressure

so that I remember today's observation.

---

# Functional Requirements

## Observation

Exactly one observation per day.

Observations are stored locally.

Previous observations remain accessible.

Future observations remain hidden until their scheduled day.

---

## Stones

Readers can save observations.

Readers can remove them later.

Saving should feel lightweight.

No collections.

No folders.

No tags.

---

## Notes

Private only.

Markdown not required.

Rich text not required.

Everything stored locally.

Associated with observations.

---

## Search

Search

Observations

Stones

Notes

Full-text search.

Offline.

Instant.

---

## Themes

Paper

Day

Night

Reader preference persists.

---

## Sharing

Generate beautifully formatted editorial cards.

No screenshots required.

Consistent margins.

Typography-first.

Small Changayi signature.

---

## Widget

Home screen widget.

Displays today's observation.

Updates automatically.

---

## Notifications

One notification per day.

Quiet wording.

Never promotional.

Never engagement-driven.

---

# Non-functional Requirements

Application startup

< 500ms

Database query

< 50ms

Search

< 100ms

Memory usage

Minimal

Battery

Negligible

Offline

100%

---

# Privacy Requirements

No account

No analytics

No advertising

No tracking

No cloud dependency

Everything stored locally

Reader owns all data

---

# Accessibility

Dynamic text scaling

High contrast themes

Screen reader compatibility

Comfortable line spacing

Comfortable reading width

No colour-only indicators

---

# Design Requirements

Typography first

Paper aesthetic

Handcrafted identity

Large margins

Editorial composition

Minimal navigation

No unnecessary illustrations

No decorative clutter

---

# Success Metrics

Not DAU.

Not MAU.

Not screen time.

Instead

Reader satisfaction

Observation completion

Rereading frequency

Notes written

Stones collected

Widget adoption

Organic recommendations

Play Store rating

---

# Anti-Metrics

We do NOT optimise

Notifications opened

Session duration

Daily active users

Retention through pressure

Time spent scrolling

Feature usage for its own sake

---

# Future Expansion

Editorial submissions

Printed anthologies

Publishing platform

Companion journals

Desktop application

Wearables

Physical books

Widgets for other platforms

Publishing house

---

# Constraints

Offline-first

Flutter

SQLite

Riverpod

No backend for MVP

No login

No cloud sync

No recurring costs

Minimal dependencies

---

# Risks

Editorial quality

Content consistency

Long-term sustainability

Maintaining quietness while adding features

Protecting the product philosophy

---

# Release Criteria

Before any release

Every feature must satisfy

• improves reading

• preserves calm

• protects privacy

• aligns with Constitution

• aligns with Editorial Philosophy

• does not increase unnecessary complexity

If not,

it should not ship.

---

# Final Statement

Changayi is successful not when people use it more,

but when they carry today's observation with them after closing it.
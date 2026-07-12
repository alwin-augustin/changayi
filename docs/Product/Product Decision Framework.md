# Product Decision Framework

Version: 1.0

Status: Canonical

---

> "Every feature is a trade-off.
>
> We document the trade-offs before we build the feature."

---

# Purpose

Software rarely becomes complicated because of one large mistake.

It becomes complicated because of hundreds of individually reasonable decisions.

Each new feature appears harmless.

Each exception appears justified.

Each shortcut appears temporary.

Over time,

the product slowly becomes something nobody originally intended.

This document exists to prevent that.

It provides a consistent framework for evaluating every future decision.

Every proposal should be measured against these principles before implementation.

---

# The Decision Hierarchy

Every decision follows this order.

Product Philosophy

↓

Editorial Philosophy

↓

Reader Experience

↓

Engineering

↓

Implementation

Notice that implementation appears last.

The easiest solution is not automatically the correct solution.

---

# The First Question

Never begin by asking

"Can we build this?"

Begin by asking

"Should Changayi build this?"

Many features are technically possible.

Very few are philosophically correct.

---

# The Five Filters

Every feature proposal must pass five filters.

---

## Filter 1

### Does this deepen the reading experience?

The observation remains the centre of Changayi.

Everything else exists to support reading.

Examples

✓ Comfortable typography

✓ Better widgets

✓ Better note-taking

✓ Better search

Examples that fail

✗ Attention-grabbing animations

✗ Decorative effects

✗ Complicated navigation

---

## Filter 2

### Does this reduce or increase noise?

Every feature introduces noise.

Visual noise.

Mental noise.

Interaction noise.

The default assumption is

Every new feature increases complexity.

The burden of proof belongs to the feature.

---

## Filter 3

### Does this respect the reader?

Respect means

Privacy

Patience

Honesty

Ownership

No manipulation.

No guilt.

No pressure.

No hidden incentives.

---

## Filter 4

### Does this fit our editorial voice?

Changayi has a voice.

Quiet.

Observant.

Warm.

Literary.

Features should sound like Changayi.

Not like Android.

Not like social media.

Not like productivity software.

---

## Filter 5

### Will this still feel right ten years from now?

Ignore trends.

Ignore fashion.

Ignore launch excitement.

Imagine opening Changayi in 2036.

Would this still belong?

If not,

reconsider it.

---

# The Cost of Features

Every feature has a cost.

Not only engineering.

Also

Maintenance

Testing

Documentation

Translation

Accessibility

Performance

Complexity

Cognitive load

Editorial implications

Future migration

Every proposal should include these costs.

---

# Product Debt

Technical debt is well understood.

Product debt is not.

Product debt happens when

a feature remains after its original purpose disappeared.

Examples

Unused settings.

Duplicate actions.

Old onboarding.

Legacy navigation.

Unused themes.

Product debt should be removed continuously.

---

# Default Answer

The default answer is

"No."

Features earn their place.

They do not receive it automatically.

Rejecting features is one of the primary responsibilities of product design.

---

# The Feature Ladder

Every proposal belongs somewhere on this ladder.

Level 1

Essential

The app cannot exist without it.

Examples

Daily Observation

Notes

Stones

---

Level 2

Supportive

Improves the experience.

Examples

Themes

Widgets

Search

---

Level 3

Delight

Adds warmth.

Never required.

Examples

Subtle paper transitions

Seasonal greetings

Tiny microcopy improvements

---

Level 4

Decoration

Looks interesting.

Provides little value.

Usually reject.

---

Level 5

Distraction

Competes with the observation.

Always reject.

---

# Questions Every Feature Must Answer

Why does this exist?

Why now?

Why here?

Why in Changayi?

What becomes simpler because of it?

What becomes more complicated?

Can it be removed later?

Would the printed book version need this?

---

# The Printed Book Test

Imagine Changayi were a printed book.

Would this feature still make sense?

If yes,

it probably aligns with the product.

If not,

ask why.

This test is especially useful for

animations

navigation

sharing

typography

layout

editorial decisions

---

# The Quiet Test

Close your eyes.

Imagine using the feature.

Does it make the experience quieter?

Or louder?

If louder,

it probably doesn't belong.

---

# Decision Records

Every important decision should produce a Decision Record.

Template

---

Decision

Date

Context

Problem

Alternatives considered

Decision

Trade-offs

Expected consequences

Review date

Related documents

---

Decision Records should remain forever.

Future contributors should understand

not only what was decided,

but why.

---

# The Final Rule

If a feature makes Changayi feel more like

Instagram

LinkedIn

Twitter

Facebook

TikTok

Medium

or a productivity app,

it should almost certainly be rejected.

If it makes Changayi feel more like

a notebook,

a letter,

a book,

or a quiet conversation,

it is probably moving in the right direction.

---

# Closing Thought

Readers should never notice how many decisions were made.

Only how little they need to think while using the product.
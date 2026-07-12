05_DesignSystem.md

Changayi (ചങ്ങായി)

Design System

Version 1.1

⸻

Purpose

This document defines the visual language of Changayi.

The design system exists to ensure every screen, widget, share card, and future feature feels like it belongs to the same product.

Changayi is not a feature-driven product.

Changayi is a feeling-driven product.

The design system should reinforce:

* calm
* clarity
* warmth
* humanity
* literary minimalism

⸻

Design Philosophy

Typography Is The Product

Most apps use typography to support the interface.

Changayi uses the interface to support typography.

Words are the primary visual element.

Everything else is secondary.

⸻

Silence Is A Feature

Whitespace is not empty space.

Whitespace is breathing space.

The interface should never feel crowded.

⸻

Restraint Wins

If a design decision makes the interface more impressive but less calm:

Reject it.

⸻

Emotional Attributes

The app should feel:

Warm

Not cold.

⸻

Human

Not machine-generated.

⸻

Literary

Not corporate.

⸻

Personal

Not broadcast.

⸻

Timeless

Not trendy.

⸻

Visual Identity

Inspiration

Emotionally inspired by:

* handwritten letters
* personal notebooks
* books with notes in margins
* independent bookstores
* quiet reading rooms
* paper journals

⸻

Avoid

* social media aesthetics
* startup aesthetics
* wellness aesthetics
* corporate SaaS aesthetics
* gamification

⸻

Design North Star

When designing a screen ask:

Does this help the observation breathe?

If yes:

Keep it.

If no:

Remove it.
⸻

Motion

(v1.1)

Motion should feel like paper.

Not like software. Every movement answers one question: "If this were a
notebook instead of an app, what would happen?" Paper doesn't bounce,
overshoot, wobble, or spring. It settles, slides, rests, reveals. Motion in
Changayi is almost invisible — you notice it only when it's missing.

Immutable rules

| Rule | Reason |
| --- | --- |
| Never bounce | Paper doesn't bounce |
| Never overshoot | Calm products don't feel elastic |
| Maximum movement 12dp | Motion should whisper |
| Motion supports reading | It never competes with text |
| One animation per interaction | Avoid layered effects |
| Fade is preferred over scale | Feels more editorial |
| Motion finishes before reading resumes | Keep attention on the words |

Tokens (lib/theme/tokens.dart — AppMotion)

Durations

| Token | Value | Used for |
| --- | --- | --- |
| instant | 0ms | reduce-motion collapse |
| quick | 160ms | Settle: post-action confirmations |
| normal | 240ms | state changes: labels, borders, fills |
| reading | 340ms | Reveal + Turn: content arriving, tab switches |
| page | 420ms | Lift: sheets rising onto the desk |
| slow | 600ms | theme cross-dissolve, empty states, post-reading reveal |
| drift | 900ms | RESERVED — the signature save-a-stone drift only |
| strokeDraw | 800ms | PencilStrokeLoading: one pen pass draws itself |
| strokeRest | 400ms | PencilStrokeLoading: the finished stroke rests |
| noteHold | 4s | margin note rest time before it fades out |

Curves — exactly two. standard Cubic(0.2, 0, 0, 1) for every eased motion;
linear for fades that must not "arrive" (pulses, the typewriter, the press
dip). Elastic, bounce, spring and overshoot curves are banned.

Distances — revealShift 6dp, turnShift 10dp, liftShift 8dp. 12dp is the
hard ceiling for any choreographed movement.

Handwriting pace — writePerGrapheme 90ms, clamped writeMin 1.2s /
writeMax 7s, always linear (typewriter_handwritten_text.dart).

The four verbs

| Verb | Meaning | Recipe | Component |
| --- | --- | --- | --- |
| Reveal | content arrives | fade + 6dp rise, reading | Reveal (components/motion/reveal.dart) |
| Turn | sections switch | 10dp slide + fade, reading | paperPageTurn (paper_page_turn.dart) |
| Settle | a state quietly becomes true | fade only, quick | Settle (settle.dart) |
| Lift | a sheet rises onto the desk | fade + 8dp rise, page | showPaperSheet (paper_sheet.dart) |

Surface recipes

- Tab switch — Turn via PageTransitionSwitcher; direction reverses going
  back. Icons switch instantly; only the label animates (ink darkens).
- Transient confirmations — Material SnackBar is banned. Use
  showMarginNote (margin_note.dart): a quiet handwritten line above the
  tab bar, fade in / rest / fade out; Undo is a second margin annotation.
- Loading — CircularProgressIndicator is banned. PencilStrokeLoading: a
  small pencil stroke draws itself, rests, repeats.
- Empty states — Reveal with shift 0 at slow. Fade only. Never "Ta-da!".
- Theme change — MaterialApp cross-dissolve at slow (main.dart).
- Buttons — press is a subtle scale dip at quick (tactile exemption).
- Cursor — fades in and out (cursorOpacityAnimates) instead of hard
  blinking; a pen resting on paper.
- Scroll — clamped on Android, no glow, no stretch
  (paper_scroll_behavior.dart). No pull-to-refresh anywhere.

The signature moment

Saving today's observation: the observation stays perfectly still; a tiny
hand-drawn stone drifts 900ms (drift) from the bookmark down into the
കല്ലുകൾ tab; the tab icon inks briefly; "കല്ലുകളിൽ ചേർത്തു." appears as a
margin note. No confetti, no vibration — the feeling of placing a stone
into a collection. Un-saving is silent. (stone_drift.dart)

Exemptions

Direct manipulation may exceed 12dp and keep its physics: Dismissible
swipe-to-delete, the segmented-control thumb, scrolling. One sanctioned
scale exemption: the button press dip.

Reduce-motion contract

Every animated duration passes through context.motion(...) from
motion_scope.dart, which collapses it to zero when the OS asks for reduced
motion. The typewriter renders its text fully written; the stone drift is
skipped (the margin note still appears). Any new animation must honour
this contract.

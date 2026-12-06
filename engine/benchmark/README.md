# Changayi Gold & Reject Benchmark Suite

This directory contains the machine-readable dataset (`examples.jsonl`) and documentation used to evaluate Changayi judge agents and prompt variants.

## Categories in Benchmark

1. **Gold**: Exceptional observations that perfectly embody the Changayi voice, physical truth, silence, and emotional recognition.
2. **Good**: Solid observations passing all criteria but perhaps slightly familiar.
3. **Rewrite**: Promising physical premises ruined by explicit morals, excess words, or clunky translation.
4. **Reject**: Preachy, motivational, abstract, cliché, or AI-sounding symmetric lessons.

## Labeling Guidelines for Human Editors

When scoring examples (0-2 for each dimension):
- **Concrete**: Must start with physical reality (0 = abstract/philosophical, 2 = tangible physical behavior/object).
- **Fresh**: Unexplored angle (0 = cliché metaphor, 2 = unique observation).
- **Human**: Spoken intimacy (0 = guru/robot, 2 = gentle friend).
- **Economy**: Brevity and word choice (0 = wordy/verbose, 2 = sparse, poetic weight).
- **Interpretation**: Room left for reader (0 = explicitly tells moral, 2 = leaves pure silence).
- **Shareability**: 1-to-1 resonance (0 = broadcast/generic, 2 = deeply personal recognition).

Mark `needs_human_label: true` on any ambiguous or disputed examples.

# changayi-content-engine

Editorial content production and evaluation engine for the Malayalam-first app **ചങ്ങായി (Changayi)**.

## Core Purpose

Changayi is a quiet, offline-first daily observation application. This engine is **not** a generic AI text generator; it is a multi-model editorial pipeline enforcing rigorous editorial standards to prevent content drift into clichés, motivation, unsolicited advice, or AI-style empty philosophical symmetry.

### Editorial Lifecycle
```
Real World → Raw Observation → Unusual Angle → Verse Draft → Critique & Filters → Multi-Model Judging → Consensus & Disagreement → Human Review CLI → assets/content.json
```

## Quick Start

### 1. Installation
```bash
cd engine
pip install -e .
```

### 2. Configure Environment
```bash
cp .env.example .env
# Add at least one provider API key (e.g. GEMINI_API_KEY, ANTHROPIC_API_KEY, or OPENAI_API_KEY)
```

### 3. CLI Commands

- **Generate observations**:
  ```bash
  changayi generate --count 10 --topic "tea"
  ```

- **Evaluate a run**:
  ```bash
  changayi evaluate <run_id>
  ```

- **Interactive Human Review**:
  ```bash
  changayi review <run_id>
  ```

- **Run Gold/Reject Benchmark**:
  ```bash
  changayi benchmark
  ```

- **Inspect Library Stats & Topic Saturation**:
  ```bash
  changayi stats
  ```

- **Audit Published Content**:
  ```bash
  changayi audit
  ```

- **Export to Flutter App**:
  ```bash
  changayi export --target ../assets/content.json
  ```

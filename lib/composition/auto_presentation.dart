import 'dart:math' as math;

import '../models/observation.dart';
import '../models/presentation.dart';
import 'vocabulary.dart';

CompositionFamily _familyFor({
  required String category,
  required int lineCount,
  required int charCount,
  required int seed,
}) {
  final len = charCount;
  final lines = lineCount;

  if (category == 'smile') {
    final pool = const [
      CompositionFamily.quietAccent,
      CompositionFamily.stacked,
      CompositionFamily.dense,
    ];
    return pool[seed % pool.length];
  }
  if (category == 'wonder') {
    final pool = const [
      CompositionFamily.open,
      CompositionFamily.quiet,
      CompositionFamily.quietAccent,
    ];
    return pool[seed % pool.length];
  }
  if (category == 'relief') {
    final pool = const [
      CompositionFamily.pause,
      CompositionFamily.open,
      CompositionFamily.balanced,
    ];
    return pool[seed % pool.length];
  }
  if (category == 'continue') {
    final pool = const [
      CompositionFamily.margin,
      CompositionFamily.rule,
      CompositionFamily.offset,
    ];
    return pool[seed % pool.length];
  }
  if (category == 'perspective') {
    final pool = const [
      CompositionFamily.offset,
      CompositionFamily.open,
      CompositionFamily.split,
      CompositionFamily.longRead,
    ];
    return pool[seed % pool.length];
  }

  // notice — use content shape to decide
  if (lines == 1 && len <= 80) {
    return seed % 2 == 0 ? CompositionFamily.quiet : CompositionFamily.dense;
  }
  if (lines == 1) {
    return seed % 2 == 0
        ? CompositionFamily.quietAccent
        : CompositionFamily.balanced;
  }
  if (lines <= 3 && len <= 200) {
    final pool = const [
      CompositionFamily.stacked,
      CompositionFamily.rule,
      CompositionFamily.balanced,
    ];
    return pool[seed % pool.length];
  }
  if (lines <= 3) {
    final pool = const [
      CompositionFamily.open,
      CompositionFamily.rule,
      CompositionFamily.offset,
    ];
    return pool[seed % pool.length];
  }
  if (len > 400) {
    final pool = const [
      CompositionFamily.longRead,
      CompositionFamily.split,
      CompositionFamily.open,
    ];
    return pool[seed % pool.length];
  }
  final pool = const [
    CompositionFamily.balanced,
    CompositionFamily.open,
    CompositionFamily.rule,
    CompositionFamily.pause,
  ];
  return pool[seed % pool.length];
}

CompositionScale _scaleFor(int charCount, int lineCount, int seed) {
  if (lineCount == 1 && charCount <= 60) return CompositionScale.large;
  if (lineCount == 1 && charCount <= 120) return CompositionScale.medium;
  if (charCount > 400) return CompositionScale.small;
  final choices = CompositionScale.values;
  return choices[seed % choices.length];
}

CompositionPosition _positionFor(String category, int lineCount, int seed) {
  if (category == 'smile' && lineCount <= 2) return CompositionPosition.upper;
  if (category == 'wonder') return CompositionPosition.upper;
  if (category == 'relief' && lineCount <= 3) return CompositionPosition.inset;
  if (lineCount == 1) {
    return seed % 2 == 0 ? CompositionPosition.upper : CompositionPosition.center;
  }
  if (lineCount >= 5) return CompositionPosition.center;
  final choices = [
    CompositionPosition.upper,
    CompositionPosition.center,
    CompositionPosition.center,
  ];
  return choices[seed % choices.length];
}

CompositionAlignment _alignmentFor(int lineCount, int charCount, int seed) {
  if (lineCount == 1 && charCount <= 60) {
    return seed % 3 == 0 ? CompositionAlignment.center : CompositionAlignment.centerLeft;
  }
  if (lineCount == 1) return CompositionAlignment.left;
  return CompositionAlignment.left;
}

CompositionLineSpacing _lineSpacingFor(int lineCount, String category, int seed) {
  if (category == 'relief' || category == 'pause') {
    return CompositionLineSpacing.veryLoose;
  }
  if (category == 'smile') return CompositionLineSpacing.loose;
  if (lineCount == 1) return CompositionLineSpacing.normal;
  if (lineCount >= 5) return CompositionLineSpacing.tight;
  final choices = CompositionLineSpacing.values;
  return choices[seed % choices.length];
}

CompositionAccent _accentFor(CompositionFamily family, int seed) {
  final builtin = switch (family) {
    CompositionFamily.quiet => CompositionAccent.rule,
    CompositionFamily.quietAccent => CompositionAccent.dot,
    CompositionFamily.rule => CompositionAccent.shortMark,
    CompositionFamily.open => CompositionAccent.dot,
    _ => null,
  };
  if (builtin != null) return builtin;

  final pool = [
    CompositionAccent.none,
    CompositionAccent.none,
    CompositionAccent.dot,
  ];
  return pool[seed % pool.length];
}

PresentationMetadata assignPresentation({
  required Observation observation,
  required int seed,
}) {
  final lines = observation.content
      .split('\n')
      .map((l) => l.trim())
      .where((l) => l.isNotEmpty)
      .toList(growable: false);
  final lineCount = lines.isEmpty ? 1 : lines.length;
  final charCount = observation.content.length;
  final rng = math.Random(seed);

  final family = _familyFor(
    category: observation.category,
    lineCount: lineCount,
    charCount: charCount,
    seed: rng.nextInt(1000),
  );
  final scale = _scaleFor(charCount, lineCount, rng.nextInt(1000));
  final position = _positionFor(observation.category, lineCount, rng.nextInt(1000));
  final alignment = _alignmentFor(lineCount, charCount, rng.nextInt(1000));
  final lineSpacing = _lineSpacingFor(lineCount, observation.category, rng.nextInt(1000));
  final accent = _accentFor(family, rng.nextInt(1000));
  final variation = rng.nextInt(4);

  return PresentationMetadata(
    version: 1,
    family: family.name,
    density: lineCount >= 5 ? 'high' : (lineCount <= 2 ? 'low' : 'medium'),
    scale: scale.name,
    alignment: alignment.name,
    position: position.name,
    lineSpacing: lineSpacing.name,
    accent: accent.name,
    variation: variation,
  );
}

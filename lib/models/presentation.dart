import 'dart:convert';

import '../composition/vocabulary.dart';

String? tryEncodePresentationJson(Map<String, dynamic>? presentation) {
  if (presentation == null) return null;
  return jsonEncode(presentation);
}

class PresentationMetadata {
  static const int _currentVersion = 1;

  final int version;
  final String family;
  final String density;
  final String scale;
  final String alignment;
  final String position;
  final String lineSpacing;
  final String accent;
  final int variation;
  final String? motif;

  const PresentationMetadata({
    required this.version,
    required this.family,
    required this.density,
    required this.scale,
    required this.alignment,
    required this.position,
    required this.lineSpacing,
    required this.accent,
    required this.variation,
    this.motif,
  });

  factory PresentationMetadata.fromJson(Map<String, dynamic>? json) {
    if (json == null) return fallback;

    return PresentationMetadata(
      version: _readInt(json, 'version') ?? _currentVersion,
      family: _validated(
        _readString(json, 'family'),
        CompositionFamily.values.map((e) => e.name).toSet(),
        fallback.family,
      ),
      density: _validated(
        _readString(json, 'density'),
        _validDensities,
        fallback.density,
      ),
      scale: _validated(
        _readString(json, 'scale'),
        _validScales,
        fallback.scale,
      ),
      alignment: _validated(
        _readString(json, 'alignment'),
        _validAlignments,
        fallback.alignment,
      ),
      position: _validated(
        _readString(json, 'position'),
        _validPositions,
        fallback.position,
      ),
      lineSpacing: _validated(
        _readString(json, 'lineSpacing'),
        _validLineSpacings,
        fallback.lineSpacing,
      ),
      accent: _validated(
        _readString(json, 'accent'),
        _validAccents,
        fallback.accent,
      ),
      variation: _clampInt(json['variation'], 0, 3),
      motif: _readString(json, 'motif'),
    );
  }

  Map<String, dynamic> toJson() => {
        'version': version,
        'family': family,
        'density': density,
        'scale': scale,
        'alignment': alignment,
        'position': position,
        'lineSpacing': lineSpacing,
        'accent': accent,
        'variation': variation,
        if (motif != null) 'motif': motif,
      };

  String toJsonString() => jsonEncode(toJson());

  static const fallback = PresentationMetadata(
    version: _currentVersion,
    family: 'balanced',
    density: 'medium',
    scale: 'medium',
    alignment: 'left',
    position: 'center',
    lineSpacing: 'normal',
    accent: 'none',
    variation: 0,
  );

  static const _validDensities = {'low', 'medium', 'high'};
  static const _validScales = {'small', 'medium', 'large'};
  static const _validAlignments = {'left', 'centerLeft', 'center'};
  static const _validPositions = {'upper', 'center', 'lower', 'inset'};
  static const _validLineSpacings = {'tight', 'normal', 'loose', 'veryLoose'};
  static const _validAccents = {'none', 'rule', 'shortMark', 'dot'};

  static String? _readString(Map<String, dynamic> json, String key) {
    final v = json[key];
    if (v is! String) return null;
    final trimmed = v.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  static int? _readInt(Map<String, dynamic> json, String key) {
    final v = json[key];
    return v is int ? v : null;
  }

  static String _validated(
    String? value,
    Set<String> allowed,
    String fallbackValue,
  ) {
    if (value == null || !allowed.contains(value)) return fallbackValue;
    return value;
  }

  static int _clampInt(dynamic v, int min, int max) {
    if (v is int) return v.clamp(min, max);
    return min;
  }
}

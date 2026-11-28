import 'package:flutter/painting.dart';
import 'motifs.dart';
import 'vocabulary.dart';

enum RendererType { home, share }

class ResolvedComposition {
  final CompositionFamily family;
  final double fontSize;
  final double lineHeight;
  final double maxWidth;
  final TextAlign alignment;
  final EdgeInsets margins;
  final double verticalPosition;
  final CompositionAccent accent;
  final int accentVariation;
  final double paragraphSpacing;
  final double tailGap;
  final bool overflowAllowed;
  final ObservationMotif? motif;

  const ResolvedComposition({
    required this.family,
    required this.fontSize,
    required this.lineHeight,
    required this.maxWidth,
    required this.alignment,
    required this.margins,
    required this.verticalPosition,
    required this.accent,
    required this.accentVariation,
    required this.paragraphSpacing,
    this.tailGap = 0.0,
    this.overflowAllowed = false,
    this.motif,
  });
}

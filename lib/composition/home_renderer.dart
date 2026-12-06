import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../models/observation.dart';
import '../theme/layout_tokens.dart';
import '../theme/tokens.dart';
import 'alignment.dart';
import 'resolver.dart';
import 'resolved.dart';
import 'vocabulary.dart';
import 'marks.dart';
import 'motifs.dart';
import '../components/patterns/handwritten_text.dart';
import '../components/patterns/typewriter_handwritten_text.dart';

class CompositionRenderer extends StatefulWidget {
  final Observation observation;
  final Object seed;
  final VoidCallback onComplete;
  final ValueListenable<bool>? readingDone;
  final double fontScaleMultiplier;
  final bool typewriterEnabled;

  const CompositionRenderer({
    super.key,
    required this.observation,
    required this.seed,
    required this.onComplete,
    this.readingDone,
    this.fontScaleMultiplier = 1.0,
    this.typewriterEnabled = true,
  });

  @override
  State<CompositionRenderer> createState() => _CompositionRendererState();
}

class _CompositionRendererState extends State<CompositionRenderer> {
  ResolvedComposition? _resolved;
  double _availableHeight = 0;
  double _availableWidth = 0;
  TextScaler _textScaler = TextScaler.noScaling;
  double _fontScaleMultiplier = 1.0;

  @override
  void didUpdateWidget(CompositionRenderer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.observation.content != widget.observation.content ||
        oldWidget.observation.category != widget.observation.category ||
        oldWidget.observation.presentation != widget.observation.presentation ||
        oldWidget.fontScaleMultiplier != widget.fontScaleMultiplier ||
        !listEquals(oldWidget.observation.tags, widget.observation.tags)) {
      _resolved = null;
    }
    if (oldWidget.typewriterEnabled && !widget.typewriterEnabled) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onComplete();
      });
    }
  }

  /// Resolves against the box this renderer actually occupies, not an
  /// estimate of the screen chrome around it — the parent layout decides how
  /// much room there is, and only [LayoutBuilder] knows that for certain.
  ResolvedComposition _resolve(
    BoxConstraints constraints,
    TextScaler textScaler,
  ) {
    final isLargeCanvas = AppLayout.isExpandedWindow(context) &&
        constraints.maxWidth >= 520.0 &&
        constraints.maxHeight >= 560.0;

    // Keep the text measure faithful to AppPrinciples.readingMeasure (~38–45
    // Malayalam characters per line) even on tablets; extra tablet room expands
    // margins and breathing space, never line length.
    final availableWidth = math.min(
      AppPrinciples.readingMeasure + 48.0,
      constraints.maxWidth,
    );

    _availableWidth = constraints.maxWidth;
    _availableHeight = constraints.maxHeight;
    _textScaler = textScaler;
    _fontScaleMultiplier = widget.fontScaleMultiplier;

    final meta = widget.observation.presentation;
    final effectiveScale =
        widget.fontScaleMultiplier * (isLargeCanvas ? 1.1 : 1.0);

    return resolvePresentation(
      malayalamText: widget.observation.content,
      meta: meta,
      tags: widget.observation.tags,
      category: widget.observation.category,
      availableWidth: availableWidth,
      availableHeight: _availableHeight,
      rendererType: RendererType.home,
      textScaler: textScaler,
      fontScaleMultiplier: effectiveScale,
    );
  }

  Widget? _buildTailDecoration(ResolvedComposition resolved, Color inkColor) {
    final motif = resolved.motif;
    if (motif != null) {
      final listenable = widget.readingDone;
      if (listenable == null) {
        return ObservationMotifWidget(
          motif: motif,
          variation: resolved.accentVariation,
          color: inkColor,
        );
      }
      return ValueListenableBuilder<bool>(
        valueListenable: listenable,
        builder: (context, isDone, _) {
          return ObservationMotifWidget(
            motif: motif,
            variation: resolved.accentVariation,
            color: inkColor,
            animate: true,
            revealed: isDone,
          );
        },
      );
    }
    if (resolved.accent != CompositionAccent.none) {
      return CompositionAccentWidget(
        accent: resolved.accent,
        variation: resolved.accentVariation,
        color: inkColor,
      );
    }
    return null;
  }

  Widget _buildObservationText(
    ResolvedComposition resolved,
    TextStyle textStyle,
  ) {
    if (!widget.typewriterEnabled) {
      if (widget.readingDone?.value == false) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) widget.onComplete();
        });
      }
      return HandwrittenText(
        text: widget.observation.content,
        seed: widget.seed,
        style: textStyle,
        textAlign: resolved.alignment,
      );
    }
    return TypewriterHandwrittenText(
      text: widget.observation.content,
      seed: widget.seed,
      onComplete: widget.onComplete,
      style: textStyle,
      textAlign: resolved.alignment,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).app;
    final textScaler = MediaQuery.textScalerOf(context);

    return Expanded(
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (_resolved == null ||
              _availableHeight != constraints.maxHeight ||
              _availableWidth != constraints.maxWidth ||
              _textScaler != textScaler ||
              _fontScaleMultiplier != widget.fontScaleMultiplier) {
            _resolved = _resolve(constraints, textScaler);
          }

          final resolved = _resolved!;
          final textStyle = AppTypography.hand(
            fontSize: resolved.fontSize,
            height: resolved.lineHeight,
          ).copyWith(color: theme.text);
          final tailDecoration = _buildTailDecoration(
            resolved,
            resolved.motif != null ? theme.text : theme.textSecondary,
          );

          final contentAlignment = resolved.alignment == TextAlign.center
              ? Alignment.center
              : Alignment.centerLeft;

          return resolved.overflowAllowed
              ? SingleChildScrollView(
                  padding: resolved.margins,
                  child: Align(
                    alignment: contentAlignment,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: resolved.maxWidth),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: crossAxisAlignmentFor(
                          resolved.alignment,
                        ),
                        children: [
                          _buildObservationText(resolved, textStyle),
                          if (tailDecoration != null) ...[
                            SizedBox(height: resolved.tailGap),
                            tailDecoration,
                          ],
                        ],
                      ),
                    ),
                  ),
                )
              : Align(
                  alignment: contentAlignment,
                  child: Padding(
                    padding: resolved.margins,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: resolved.maxWidth),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: crossAxisAlignmentFor(
                          resolved.alignment,
                        ),
                        children: [
                          SizedBox(
                            height:
                                resolved.verticalPosition *
                                _availableHeight *
                                0.3,
                          ),
                          _buildObservationText(resolved, textStyle),
                          if (tailDecoration != null) ...[
                            SizedBox(height: resolved.tailGap),
                            tailDecoration,
                          ],
                        ],
                      ),
                    ),
                  ),
                );
        },
      ),
    );
  }
}

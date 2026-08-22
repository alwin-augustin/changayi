import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../models/observation.dart';
import '../models/presentation.dart';
import '../theme/tokens.dart';
import 'alignment.dart';
import 'resolver.dart';
import 'resolved.dart';
import 'vocabulary.dart';
import 'marks.dart';
import '../components/patterns/typewriter_handwritten_text.dart';

class CompositionRenderer extends StatefulWidget {
  final Observation observation;
  final Object seed;
  final VoidCallback onComplete;

  const CompositionRenderer({
    super.key,
    required this.observation,
    required this.seed,
    required this.onComplete,
  });

  @override
  State<CompositionRenderer> createState() => _CompositionRendererState();
}

class _CompositionRendererState extends State<CompositionRenderer> {
  ResolvedComposition? _resolved;
  double _availableHeight = 0;

  @override
  void didUpdateWidget(CompositionRenderer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.observation.content != widget.observation.content ||
        oldWidget.observation.presentation != widget.observation.presentation) {
      _resolved = null;
    }
  }

  /// Resolves against the box this renderer actually occupies, not an
  /// estimate of the screen chrome around it — the parent layout decides how
  /// much room there is, and only [LayoutBuilder] knows that for certain.
  ResolvedComposition _resolve(BoxConstraints constraints) {
    final size = MediaQuery.sizeOf(context);
    final isTablet = size.width >= 600;

    // Cap by the real box width: on narrow screens the reading measure would
    // promise more room than exists and the text would wrap past its fit.
    final availableWidth = math.min(
      isTablet ? 720.0 : AppPrinciples.readingMeasure,
      constraints.maxWidth,
    );

    _availableHeight = constraints.maxHeight;

    final meta =
        widget.observation.presentation ?? PresentationMetadata.fallback;

    return resolvePresentation(
      malayalamText: widget.observation.content,
      meta: meta,
      availableWidth: availableWidth,
      availableHeight: _availableHeight,
      rendererType: RendererType.home,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).app;

    return Expanded(
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (_resolved == null || _availableHeight != constraints.maxHeight) {
            _resolved = _resolve(constraints);
          }

          final resolved = _resolved!;
          final textStyle = AppTypography.hand(
            fontSize: resolved.fontSize,
            height: resolved.lineHeight,
          ).copyWith(color: theme.text);

          return resolved.overflowAllowed
              ? SingleChildScrollView(
                  padding: resolved.margins,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: resolved.maxWidth),
                      child: TypewriterHandwrittenText(
                        text: widget.observation.content,
                        seed: widget.seed,
                        onComplete: widget.onComplete,
                        style: textStyle,
                        textAlign: resolved.alignment,
                      ),
                    ),
                  ),
                )
              : Align(
                  alignment: Alignment.centerLeft,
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
                          TypewriterHandwrittenText(
                            text: widget.observation.content,
                            seed: widget.seed,
                            onComplete: widget.onComplete,
                            style: textStyle,
                            textAlign: resolved.alignment,
                          ),
                          if (resolved.accent != CompositionAccent.none) ...[
                            SizedBox(height: resolved.paragraphSpacing),
                            CompositionAccentWidget(
                              accent: resolved.accent,
                              variation: resolved.accentVariation,
                              color: theme.textSecondary,
                            ),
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

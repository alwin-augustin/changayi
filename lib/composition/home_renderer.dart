import 'package:flutter/material.dart';
import '../models/observation.dart';
import '../models/presentation.dart';
import '../theme/tokens.dart';
import 'alignment.dart';
import 'resolver.dart';
import 'resolved.dart';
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
  late ResolvedComposition _resolved;
  bool _measured = false;
  double _availableHeight = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _measure();
  }

  @override
  void didUpdateWidget(CompositionRenderer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.observation.content != widget.observation.content ||
        oldWidget.observation.presentation != widget.observation.presentation) {
      _measured = false;
      _measure();
    }
  }

  void _measure() {
    final theme = Theme.of(context).app;
    final size = MediaQuery.sizeOf(context);
    final isTablet = size.width >= 600;

    final headerHeight = isTablet ? 100.0 : 70.0;
    final footerHeight = 148.0;
    final safeInsets = MediaQuery.paddingOf(context);
    final availableHeight = size.height - headerHeight - footerHeight -
        safeInsets.top - safeInsets.bottom;
    final availableWidth =
        (isTablet ? 720.0 : AppPrinciples.readingMeasure) -
            AppSpacing.gutter * 2;

    _availableHeight = availableHeight;

    final meta = widget.observation.presentation ?? PresentationMetadata.fallback;

    _resolved = resolvePresentation(
      malayalamText: widget.observation.content,
      meta: meta,
      availableWidth: availableWidth,
      availableHeight: availableHeight,
      rendererType: RendererType.home,
    );

    _measured = true;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).app;

    if (!_measured) _measure();

    final resolved = _resolved;
    final textStyle = AppTypography.hand(
      fontSize: resolved.fontSize,
      height: resolved.lineHeight,
    ).copyWith(color: theme.text);

    return Expanded(
      child: resolved.overflowAllowed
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
                    crossAxisAlignment: crossAxisAlignmentFor(resolved.alignment),
                    children: [
                      SizedBox(
                        height: resolved.verticalPosition *
                            _availableHeight * 0.3,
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
            ),
    );
  }
}

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/layout_tokens.dart';
import '../../theme/tokens.dart';
import '../motion/motion_scope.dart';

/// Two-pane "open book on a desk" layout for wide Android tablets.
///
/// The left pane acts as an index (chronological list or inline Time Trail)
/// separated by a subtle hairline book crease; the right pane centers the
/// active reading or writing page within [AppPrinciples.readingMeasure] so line
/// lengths stay restful on large displays.
class BookSpread extends StatelessWidget {
  final double paneWidth;

  /// Scrollable index column rendered in the left pane.
  final Widget indexPane;

  /// Detail reading or composer content rendered on the right page.
  final Widget detailPane;

  /// Optional stable key for cross-fading [detailPane] gently when the active
  /// selection changes.
  final Object? detailKey;

  const BookSpread({
    super.key,
    required this.paneWidth,
    required this.indexPane,
    required this.detailPane,
    this.detailKey,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).app;
    final bottomChrome = AppLayout.bottomChromePadding(context);
    final outerGutter = paneWidth >= 960.0 ? 40.0 : 28.0;
    final spreadWidth = math.min(paneWidth, AppLayout.spreadMaxWidth);
    final indexWidth = (spreadWidth * 0.36).clamp(300.0, 390.0);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppLayout.spreadMaxWidth),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: indexWidth,
              child: Semantics(
                container: true,
                explicitChildNodes: true,
                child: FocusTraversalGroup(child: indexPane),
              ),
            ),
            // Soft spine crease — inset vertically so the spread still reads
            // as open sheets of paper, not rigid window panes.
            Padding(
              padding: EdgeInsets.only(
                top: 24.0,
                bottom: 24.0 + bottomChrome,
              ),
              child: Container(width: 1.0, color: theme.hairline),
            ),
            Expanded(
              child: Semantics(
                container: true,
                explicitChildNodes: true,
                child: FocusTraversalGroup(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(
                      outerGutter,
                      24.0,
                      outerGutter,
                      36.0 + bottomChrome,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: AppPrinciples.readingMeasure,
                        ),
                        child: AnimatedSwitcher(
                          duration: context.motion(AppMotion.reading),
                          switchInCurve: AppMotion.standard,
                          switchOutCurve: AppMotion.standard,
                          child: KeyedSubtree(
                            key: ValueKey<Object?>(detailKey),
                            child: detailPane,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

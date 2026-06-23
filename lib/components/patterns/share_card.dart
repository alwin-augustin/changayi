import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../l10n/app_localizations.dart';
import '../../theme/tokens.dart';
import 'hand_underline.dart';
import 'handwritten_text.dart';

/// A self-contained 9:16 card rendered off-screen and captured to a PNG when
/// the user shares an observation. It re-creates the Today screen's character —
/// the hand-lettered wordmark and wobbly underline, the editorial date, and the
/// handwritten observation on the paper background — so a shared image reads as
/// part of the app rather than a bare crop of text.
///
/// Laid out at a fixed logical size (so the output is device-independent) and
/// captured at pixelRatio 3.0 → 1080×1920. Follows the active theme, so a share
/// from dark mode produces a dark card.
class ShareCard extends StatelessWidget {
  /// The observation text, including its embedded line breaks.
  final String text;

  /// The date shown in the editorial column.
  final DateTime date;

  /// Stable per-observation seed so the handwriting matches the in-app hand.
  final Object seed;

  /// Fixed logical dimensions — 9:16. Captured at pixelRatio 3 → 1080×1920.
  static const double width = 360.0;
  static const double height = 640.0;

  const ShareCard({
    super.key,
    required this.text,
    required this.date,
    required this.seed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).app;
    final l = AppLocalizations.of(context)!;

    return SizedBox(
      width: width,
      height: height,
      child: Container(
        color: theme.bg,
        padding: const EdgeInsets.fromLTRB(32.0, 40.0, 32.0, 36.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hand-lettered head: wordmark + wobbly underline (as on Today).
            Text(
              l.appWordmark,
              style: AppTypography.wordmark.copyWith(
                color: theme.text,
                fontSize: 30.0,
              ),
            ),
            const SizedBox(height: 2.0),
            Padding(
              padding: const EdgeInsets.only(left: 2.0),
              child: HandUnderline(width: 86.0, color: theme.text),
            ),
            const SizedBox(height: 28.0),

            // Editorial date.
            _DateRow(date: date),
            const SizedBox(height: 28.0),

            // The observation, centred in the remaining space. Scales down only
            // if a long observation would otherwise overflow, so the longest
            // entries stay readable without clipping.
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: width - 64.0),
                    child: HandwrittenText(
                      text: text,
                      seed: seed,
                      rotate: false,
                      style: AppTypography.hero.copyWith(
                        color: theme.text,
                        fontSize: 30.0,
                        height: 1.5,
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Quiet footer signature so the card is recognisably from the app.
            const SizedBox(height: 16.0),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                l.appWordmark,
                style: AppTypography.caption.copyWith(
                  color: theme.textMuted,
                  letterSpacing: 0.4,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Horizontal editorial date — month, day, weekday — mirroring the Today
/// screen's date column but laid out in a row to suit the card head.
class _DateRow extends StatelessWidget {
  final DateTime date;

  const _DateRow({required this.date});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).app;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(
          DateFormat('d').format(date),
          style: AppTypography.display.copyWith(
            color: theme.text,
            fontSize: 36.0,
            height: 1.0,
          ),
        ),
        const SizedBox(width: 8.0),
        Text(
          '${DateFormat('MMM').format(date).toUpperCase()} · '
          '${DateFormat('EEE').format(date)}',
          style: AppTypography.caption.copyWith(
            color: theme.textMuted,
            letterSpacing: 0.6,
          ),
        ),
      ],
    );
  }
}

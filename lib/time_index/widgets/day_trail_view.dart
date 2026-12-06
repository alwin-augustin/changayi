import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../components/core/app_button.dart';
import '../../components/core/app_icon_button.dart';
import '../../components/core/app_icon.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/tokens.dart';
import '../../utils/ml_date.dart';
import '../time_index_model.dart';
import '../time_index_mode.dart';
import 'time_index_marker.dart';

/// How many day rows the trail unfolds at first, and how many more each
/// "show more" step adds. The whole month's data is resident; this only
/// keeps the built/laid-out widget subtree small.
const int _kInitialDays = 10;
const int _kDaysPerStep = 12;

/// One selected month, unfolded into a vertical trail of the days that hold
/// something. Only days with entries exist; the eye walks backward down the
/// line, newest first. Long months unfold in steps rather than all at once.
class DayTrailView extends StatefulWidget {
  final TimeIndexYear year;
  final TimeIndexMonth month;
  final TimeIndexMode mode;

  /// Preview line for one entry id (already-resident data; no lookups here).
  final String? Function(String entryId) previewFor;
  final void Function(TimeIndexDay day) onDaySelected;
  final VoidCallback onBack;
  final DateTime today;

  const DayTrailView({
    super.key,
    required this.year,
    required this.month,
    required this.mode,
    required this.previewFor,
    required this.onDaySelected,
    required this.onBack,
    required this.today,
  });

  @override
  State<DayTrailView> createState() => _DayTrailViewState();
}

class _DayTrailViewState extends State<DayTrailView> {
  int _visibleCount = _kInitialDays;

  void _revealMore() {
    setState(() => _visibleCount += _kDaysPerStep);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).app;
    final l = AppLocalizations.of(context);
    final now = DateTime(widget.today.year, widget.today.month, widget.today.day);
    // Display from the 1st of the month upward (ascending), not newest-first.
    final days = List<TimeIndexDay>.of(widget.month.days)
      ..sort((a, b) => a.date.compareTo(b.date));
    final shown = math.min(_visibleCount, days.length);
    final hasMore = shown < days.length;
    final showMoreLabel = l?.timeIndexShowMore ?? 'കൂടുതൽ';
    final backLabel = l?.actionBack ?? 'തിരികെ പോകുക';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Month header with a way back to the year index — the trail is a
        // level of the index, not a page of its own.
        Row(
          children: [
            AppIconButton(
              icon: AppIconData.back,
              semanticLabel: backLabel,
              size: AppIconButtonSize.sm,
              variant: AppIconButtonVariant.ghost,
              onPressed: widget.onBack,
            ),
            Expanded(
              child: Text(
                '${mlMonthFull(widget.month.month)} ${widget.year.year}',
                style: AppTypography.hand(
                  fontSize: 17.0,
                  height: 1.3,
                ).copyWith(color: theme.textSecondary),
              ),
            ),
            const SizedBox(width: 40.0),
          ],
        ),
        const SizedBox(height: 14.0),
        for (int i = 0; i < shown; i++) ...[
          _DayRow(
            day: days[i],
            mode: widget.mode,
            isToday: _sameDay(days[i].date, now),
            preview: _stripCounts(widget.previewFor(days[i].entryIds.first)),
            onTap: () => widget.onDaySelected(days[i]),
          ),
          // The imperfect hand-drawn link between marks.
          if (i < shown - 1 || hasMore)
            Padding(
              padding: const EdgeInsets.only(left: 51.0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: TrailLink(color: theme.textMuted.withAlpha(140)),
              ),
            ),
        ],
        // The trail continues below the fold — one quiet invitation, not a
        // scrollbar.
        if (hasMore)
          Center(
            child: AppButton(
              label: showMoreLabel,
              variant: AppButtonVariant.ghost,
              size: AppButtonSize.md,
              onPressed: _revealMore,
            ),
          ),
      ],
    );
  }
}

bool _sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

final RegExp _parenNumber = RegExp(r'\s*\(\d+\)');

String? _stripCounts(String? text) => text?.replaceAll(_parenNumber, '');

class _DayRow extends StatefulWidget {
  final TimeIndexDay day;
  final TimeIndexMode mode;
  final bool isToday;
  final String? preview;
  final VoidCallback onTap;

  const _DayRow({
    required this.day,
    required this.mode,
    required this.isToday,
    required this.preview,
    required this.onTap,
  });

  @override
  State<_DayRow> createState() => _DayRowState();
}

class _DayRowState extends State<_DayRow> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).app;

    return Semantics(
      button: true,
      label: formatMlDate(widget.day.date),
      child: FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        onShowHoverHighlight: (v) => setState(() => _hovered = v),
        onShowFocusHighlight: (v) => setState(() => _focused = v),
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              widget.onTap();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 48.0),
            padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 6.0),
            decoration: BoxDecoration(
              color: _hovered
                  ? theme.surfaceQuiet.withValues(alpha: 0.55)
                  : null,
              borderRadius: BorderRadius.circular(AppRadius.sm),
              border: _focused
                  ? Border.all(color: theme.focusRing, width: 2.0)
                  : null,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(
                  width: 34.0,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${widget.day.date.day}',
                        style: AppTypography.hand(
                          fontSize: 15.0,
                          height: 1.2,
                        ).copyWith(color: theme.textMuted),
                        textAlign: TextAlign.right,
                      ),
                      // Today is an ink mark, not a badge — a whisper of clay.
                      if (widget.isToday)
                        Container(
                          width: 10.0,
                          height: 2.0,
                          margin: const EdgeInsets.only(top: 2.0),
                          decoration: BoxDecoration(
                            color: theme.accentSoft,
                            borderRadius: BorderRadius.circular(1.0),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 10.0),
                TimeIndexMarker(mode: widget.mode, color: theme.textSecondary),
                const SizedBox(width: 12.0),
                Expanded(
                  child: Text(
                    widget.preview ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.hand(
                      fontSize: 16.0,
                      height: 1.4,
                    ).copyWith(color: theme.textSecondary),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

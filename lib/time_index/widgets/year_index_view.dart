import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/tokens.dart';
import '../../components/motion/motion_scope.dart';
import '../../utils/ml_date.dart';
import '../time_index_mode.dart';
import '../time_index_model.dart';
import 'time_index_marker.dart';

/// The first level of the Time Index: years, and beneath each a quiet row of
/// months whose dots say *days with something in them*. Empty months do not
/// exist here — density is the whole message.
///
/// Not a calendar grid: no weekday columns, no empty dates.
class YearIndexView extends StatelessWidget {
  final List<TimeIndexYear> years;
  final TimeIndexMode mode;

  /// Currently open year/month (null month = year view only).
  final int selectedYear;
  final int? selectedMonth;
  final void Function(int year, int month) onMonthSelected;

  const YearIndexView({
    super.key,
    required this.years,
    required this.mode,
    required this.selectedYear,
    required this.selectedMonth,
    required this.onMonthSelected,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).app;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        for (final year in years) ...[
          Text(
            '${year.year}',
            style: AppTypography.hand(
              fontSize: 20.0,
              height: 1.3,
            ).copyWith(color: theme.textSecondary),
          ),
          const SizedBox(height: 12.0),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 26.0,
            runSpacing: 16.0,
            children: [
              for (final month in year.months)
                _MonthCell(
                  label: month.month,
                  dayCount: month.days.length,
                  mode: mode,
                  selected:
                      year.year == selectedYear && month.month == selectedMonth,
                  onTap: () => onMonthSelected(year.year, month.month),
                ),
            ],
          ),
          SizedBox(height: year == years.last ? 0.0 : AppSpacing.sectionGap),
        ],
      ],
    );
  }
}

class _MonthCell extends StatelessWidget {
  final int label;
  final int dayCount;
  final TimeIndexMode mode;
  final bool selected;
  final VoidCallback onTap;

  const _MonthCell({
    required this.label,
    required this.dayCount,
    required this.mode,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).app;
    final name = mlMonthFull(label);

    return Semantics(
      button: true,
      label: '$name $dayCount',
      child: FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              onTap();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 6.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  name,
                  style: AppTypography.hand(
                    fontSize: 15.0,
                    height: 1.3,
                  ).copyWith(
                    color: selected ? theme.accentInk : theme.textSecondary,
                  ),
                ),
                // Selected month carries the house underline mark, nothing more.
                AnimatedContainer(
                  duration: context.motion(AppMotion.normal),
                  curve: AppMotion.standard,
                  height: 2.0,
                  width: selected ? 28.0 : 0.0,
                  margin: const EdgeInsets.only(top: 2.0),
                  decoration: BoxDecoration(
                    color: theme.accentSoft,
                    borderRadius: BorderRadius.circular(1.0),
                  ),
                ),
                const SizedBox(height: 7.0),
                SizedBox(
                  width: 44.0,
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 3.5,
                    runSpacing: 3.5,
                    children: [
                      // A capped cluster: enough dots to feel like history,
                      // never enough to become analytics.
                      for (int i = 0; i < math.min(dayCount, 9); i++)
                        TimeIndexMarker(
                          mode: mode,
                          color: theme.textSecondary,
                          size: 5.0,
                        ),
                    ],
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

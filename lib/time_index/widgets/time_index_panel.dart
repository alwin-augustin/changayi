import 'package:flutter/material.dart';

import '../../components/motion/motion_scope.dart';
import '../../components/motion/reveal.dart';
import '../../theme/layout_tokens.dart';
import '../../theme/tokens.dart';
import '../time_index_mode.dart';
import '../time_index_model.dart';
import 'day_trail_view.dart';
import 'year_index_view.dart';

/// The visible stages of an open index. `closed` is not a stage — a closed
/// index is simply absent from the tree.
enum _Stage { yearIndex, monthTrail }

/// The Time Index, revealed in place beneath a screen's header. Same paper,
/// same ink — no card, no modal, no calendar grid.
///
/// Notes and Kallukal share this panel wholesale; only [mode] differs.
class TimeIndexPanel extends StatefulWidget {
  final List<TimeIndexYear> years;
  final TimeIndexMode mode;
  final String? Function(String entryId) previewFor;
  final void Function(TimeIndexDay day) onDaySelected;
  final VoidCallback onClose;

  const TimeIndexPanel({
    super.key,
    required this.years,
    required this.mode,
    required this.previewFor,
    required this.onDaySelected,
    required this.onClose,
  });

  @override
  State<TimeIndexPanel> createState() => _TimeIndexPanelState();
}

class _TimeIndexPanelState extends State<TimeIndexPanel> {
  _Stage _stage = _Stage.yearIndex;
  int? _selectedYear;
  int? _selectedMonth;

  @override
  void initState() {
    super.initState();
    // Open onto the present: the newest year that holds something. No month
    // is pre-selected — choosing one is the user's gesture.
    if (widget.years.isNotEmpty) {
      _selectedYear = widget.years.first.year;
    }
  }

  void _openMonth(int year, int month) {
    setState(() {
      _selectedYear = year;
      _selectedMonth = month;
      _stage = _Stage.monthTrail;
    });
  }

  /// Back one level; returns true if this call consumed the navigation.
  bool _collapseOneLevel() {
    if (_stage == _Stage.monthTrail) {
      setState(() => _stage = _Stage.yearIndex);
      return true;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).app;
    final selectedYearObj = widget.years
        .where((y) => y.year == _selectedYear)
        .firstOrNull;
    final selectedMonthObj = selectedYearObj?.months
        .where((m) => m.month == _selectedMonth)
        .firstOrNull;
    final now = DateTime.now();

    // System back walks the trail backward before it leaves the screen.
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (!_collapseOneLevel()) widget.onClose();
      },
      child: AnimatedSize(
        duration: context.motion(AppMotion.reading),
        curve: AppMotion.standard,
        alignment: Alignment.topCenter,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppLayout.centeredPageMaxWidth,
            ),
            child: Padding(
              padding: const EdgeInsets.only(top: 4.0, bottom: AppSpacing.stack),
              child: Column(
                children: [
                  // Hairline rules echo the page's divider language — the index
                  // sits between two pencil lines, not inside a card.
                  Container(height: 1.0, color: theme.hairline),
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(vertical: AppSpacing.s5),
                    child: Reveal(
                      duration: AppMotion.reading,
                      child: AnimatedSwitcher(
                        duration: context.motion(AppMotion.normal),
                        switchInCurve: AppMotion.standard,
                        switchOutCurve: AppMotion.standard,
                        transitionBuilder: (child, animation) => FadeTransition(
                          opacity: animation,
                          child: SlideTransition(
                            position: Tween<Offset>(
                              begin: const Offset(0, 0.02),
                              end: Offset.zero,
                            ).animate(animation),
                            child: child,
                          ),
                        ),
                        child: _stage == _Stage.yearIndex ||
                                selectedMonthObj == null
                            ? YearIndexView(
                                key: const ValueKey('year-index'),
                                years: widget.years,
                                mode: widget.mode,
                                selectedYear: _selectedYear ?? now.year,
                                selectedMonth: _selectedMonth,
                                onMonthSelected: _openMonth,
                              )
                            : DayTrailView(
                                key: ValueKey(
                                    'month-trail-$_selectedYear-$_selectedMonth'),
                                year: selectedYearObj!,
                                month: selectedMonthObj,
                                mode: widget.mode,
                                previewFor: widget.previewFor,
                                onDaySelected: widget.onDaySelected,
                                onBack: _collapseOneLevel,
                                today: now,
                              ),
                      ),
                    ),
                  ),
                  Container(height: 1.0, color: theme.hairline),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

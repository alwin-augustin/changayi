import 'package:flutter/material.dart';
import '../../theme/tokens.dart';
import '../motion/motion_scope.dart';

class AppSegmentedControl<T> extends StatefulWidget {
  final T value;
  final List<T> segments;
  final String Function(T) labelBuilder;
  final ValueChanged<T> onChanged;

  const AppSegmentedControl({
    super.key,
    required this.value,
    required this.segments,
    required this.labelBuilder,
    required this.onChanged,
  });

  @override
  State<AppSegmentedControl<T>> createState() => _AppSegmentedControlState<T>();
}

class _AppSegmentedControlState<T> extends State<AppSegmentedControl<T>> {
  int? _focusedIndex;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).app;
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final minHeight = 48.0 * textScale.clamp(1.0, 2.0);

    return Container(
      constraints: BoxConstraints(minHeight: minHeight),
      padding: const EdgeInsets.all(4.0),
      decoration: BoxDecoration(
        color: theme.surfaceQuiet,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: theme.hairline, width: 1.0),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final segmentWidth = constraints.maxWidth / widget.segments.length;
          final rawIndex = widget.segments.indexOf(widget.value);
          final selectedIndex = rawIndex < 0 ? 0 : rawIndex;

          return IntrinsicHeight(
            child: Stack(
              children: [
                AnimatedPositioned(
                  duration: context.motion(AppMotion.normal),
                  curve: AppMotion.standard,
                  left: selectedIndex * segmentWidth,
                  top: 0,
                  bottom: 0,
                  width: segmentWidth,
                  child: Container(
                    decoration: BoxDecoration(
                      color: theme.surface,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      boxShadow: AppShadows.soft,
                      border: Border.all(color: theme.hairline, width: 1.0),
                    ),
                  ),
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (int i = 0; i < widget.segments.length; i++)
                      Expanded(
                        child: Semantics(
                          button: true,
                          selected: widget.segments[i] == widget.value,
                          inMutuallyExclusiveGroup: true,
                          label: widget.labelBuilder(widget.segments[i]),
                          child: FocusableActionDetector(
                            mouseCursor: SystemMouseCursors.click,
                            onShowFocusHighlight: (focused) {
                              setState(() {
                                if (focused) {
                                  _focusedIndex = i;
                                } else if (_focusedIndex == i) {
                                  _focusedIndex = null;
                                }
                              });
                            },
                            actions: <Type, Action<Intent>>{
                              ActivateIntent: CallbackAction<ActivateIntent>(
                                onInvoke: (_) {
                                  widget.onChanged(widget.segments[i]);
                                  return null;
                                },
                              ),
                            },
                            child: GestureDetector(
                              onTap: () => widget.onChanged(widget.segments[i]),
                              behavior: HitTestBehavior.opaque,
                              child: ExcludeSemantics(
                                child: Container(
                                  decoration: BoxDecoration(
                                    borderRadius:
                                        BorderRadius.circular(AppRadius.pill),
                                    border: _focusedIndex == i
                                        ? Border.all(
                                            color: theme.focusRing,
                                            width: 1.8,
                                          )
                                        : null,
                                  ),
                                  alignment: Alignment.center,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6.0,
                                    vertical: 8.0,
                                  ),
                                  child: AnimatedDefaultTextStyle(
                                    duration: context.motion(AppMotion.normal),
                                    curve: AppMotion.standard,
                                    style: AppTypography.label.copyWith(
                                      color: widget.segments[i] == widget.value
                                          ? theme.text
                                          : theme.textSecondary,
                                    ),
                                    child: Text(
                                      widget.labelBuilder(widget.segments[i]),
                                      textAlign: TextAlign.center,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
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
              ],
            ),
          );
        },
      ),
    );
  }
}

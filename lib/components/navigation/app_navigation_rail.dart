import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../theme/layout_tokens.dart';
import '../../theme/tokens.dart';
import '../core/app_hand_icon.dart';
import '../motion/motion_scope.dart';
import '../patterns/hand_underline.dart';
import 'app_tab_bar.dart';

/// AppNavigationRail — handcrafted vertical navigation rail for tablets and
/// large screens. Drawn in the same paper-and-ink voice as the rest of the app.
class AppNavigationRail extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<AppTabBarItem> items;

  /// The tab whose icon can be pulsed and targeted by the save-a-stone drift.
  final int? pulseIndex;
  final GlobalKey? pulseItemKey;
  final ValueListenable<bool>? pulse;

  const AppNavigationRail({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
    this.pulseIndex,
    this.pulseItemKey,
    this.pulse,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).app;

    return FocusTraversalGroup(
      child: SizedBox(
        width: AppLayout.railWidth,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: ColoredBox(
                color: theme.bg,
                child: SafeArea(
                  right: false,
                  child: Column(
                    children: [
                      const SizedBox(height: 20.0),
                      // Hand-lettered brand head 'ച' at top of the rail.
                      ExcludeSemantics(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'ച',
                              style: AppTypography.wordmark.copyWith(
                                color: theme.text,
                                fontSize: 26.0,
                                height: 1.1,
                              ),
                            ),
                            const SizedBox(height: 4.0),
                            HandUnderline(
                              width: 38.0,
                              color: theme.accentInk.withValues(alpha: 0.72),
                              strokeWidth: 1.8,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 32.0),

                      // Navigation destinations
                      Expanded(
                        child: SingleChildScrollView(
                          child: Column(
                            children: [
                              for (int i = 0; i < items.length; i++) ...[
                                _RailTab(
                                  item: items[i],
                                  selected: currentIndex == i,
                                  onTap: () => onTap(i),
                                  iconKey:
                                      i == pulseIndex ? pulseItemKey : null,
                                  pulse: i == pulseIndex ? pulse : null,
                                ),
                                const SizedBox(height: 14.0),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            // Soft inset crease instead of a full-bleed rigid frame border.
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 28.0),
              child: Container(width: 1.0, color: theme.hairline),
            ),
          ],
        ),
      ),
    );
  }
}

class _RailTab extends StatefulWidget {
  final AppTabBarItem item;
  final bool selected;
  final VoidCallback onTap;
  final GlobalKey? iconKey;
  final ValueListenable<bool>? pulse;

  const _RailTab({
    required this.item,
    required this.selected,
    required this.onTap,
    this.iconKey,
    this.pulse,
  });

  @override
  State<_RailTab> createState() => _RailTabState();
}

class _RailTabState extends State<_RailTab> {
  bool _hovered = false;
  bool _focused = false;

  Widget _icon(BuildContext context, {required double accentBlend}) {
    final theme = Theme.of(context).app;
    final restColor = widget.selected
        ? theme.accentInk
        : (_hovered ? theme.textSecondary : theme.textMuted);
    return AppHandIcon(
      widget.item.icon,
      size: 26.0,
      color: Color.lerp(restColor, theme.accentInk, accentBlend),
      strokeWidth: widget.selected ? 1.9 : 1.5,
      seed: 5,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).app;

    Widget icon = widget.pulse == null
        ? _icon(context, accentBlend: 0)
        : ValueListenableBuilder<bool>(
            valueListenable: widget.pulse!,
            builder: (context, pulsing, _) => TweenAnimationBuilder<double>(
              tween: Tween(end: pulsing ? 1.0 : 0.0),
              duration: context
                  .motion(pulsing ? AppMotion.quick : AppMotion.normal),
              curve: AppMotion.standard,
              builder: (context, t, _) => _icon(context, accentBlend: t),
            ),
          );

    if (widget.iconKey != null) {
      icon = KeyedSubtree(key: widget.iconKey, child: icon);
    }

    final Color pillColor = widget.selected
        ? theme.accentWash
        : (_hovered ? theme.surfaceQuiet.withValues(alpha: 0.7) : Colors.transparent);

    return Semantics(
      button: true,
      selected: widget.selected,
      label: widget.item.label,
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
          onTap: widget.onTap,
          behavior: HitTestBehavior.opaque,
          child: ExcludeSemantics(
            child: AnimatedContainer(
              duration: context.motion(AppMotion.normal),
              curve: AppMotion.standard,
              width: 92.0,
              padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 6.0),
              decoration: BoxDecoration(
                color: pillColor,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: _focused
                    ? Border.all(color: theme.focusRing, width: 2.0)
                    : null,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  icon,
                  const SizedBox(height: 6.0),
                  AnimatedDefaultTextStyle(
                    duration: context.motion(AppMotion.normal),
                    curve: AppMotion.standard,
                    style: AppTypography.micro.copyWith(
                      color: widget.selected ? theme.text : theme.textMuted,
                      fontSize: 13.0,
                    ),
                    child: Text(
                      widget.item.label,
                      maxLines: 2,
                      softWrap: true,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

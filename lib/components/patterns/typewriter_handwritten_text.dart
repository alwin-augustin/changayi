import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../theme/tokens.dart';
import '../motion/motion_scope.dart';
import 'handwritten_text.dart';

/// Writes a [HandwrittenText] onto the page grapheme by grapheme, like a pen
/// working across paper. The full text is laid out from the first frame (the
/// unwritten tail is painted transparent) so nothing reflows mid-animation.
///
/// The animation runs once each time [text] changes; remounting with the same
/// text (e.g. switching tabs) replays it only if the widget was disposed.
class TypewriterHandwrittenText extends StatefulWidget {
  final String text;
  final Object seed;
  final TextStyle? style;
  final TextAlign? textAlign;

  /// Pace per grapheme. Total duration is clamped to [minDuration] and
  /// [maxDuration] so short lines don't blink and long ones don't drag.
  final Duration perCharacter;
  final Duration minDuration;
  final Duration maxDuration;

  /// Called once the text is fully written — immediately (post-frame) when
  /// the text already played this session. Fires again if [text] changes.
  final VoidCallback? onComplete;

  const TypewriterHandwrittenText({
    super.key,
    required this.text,
    required this.seed,
    this.style,
    this.textAlign,
    this.perCharacter = AppMotion.writePerGrapheme,
    this.minDuration = AppMotion.writeMin,
    this.maxDuration = AppMotion.writeMax,
    this.onComplete,
  });

  @override
  State<TypewriterHandwrittenText> createState() =>
      _TypewriterHandwrittenTextState();
}

class _TypewriterHandwrittenTextState extends State<TypewriterHandwrittenText>
    with SingleTickerProviderStateMixin {
  /// Texts already written out this app session. A text animates only the
  /// first time it appears; remounts (tab switches, rebuilds) render static.
  ///
  /// Bounded ([_PlayedTexts]): keys are full texts, so an uncapped set would
  /// grow for the lifetime of the process.
  static final _PlayedTexts _playedThisSession = _PlayedTexts();

  late AnimationController _controller;
  late int _clusterCount;
  int _lastVisible = 0;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this);
    _controller.addListener(() {
      final visible = (_controller.value * _clusterCount).round();
      if (visible > _lastVisible) {
        final newChars = widget.text.characters.skip(_lastVisible).take(visible - _lastVisible).toString();
        _lastVisible = visible;
        if (newChars.trim().isNotEmpty) {
          HapticFeedback.lightImpact();
        }
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Started here, not in initState, so MediaQuery (reduce-motion) is
    // available on the first pass.
    if (!_started) {
      _started = true;
      _start();
    }
  }

  @override
  void didUpdateWidget(TypewriterHandwrittenText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text) _start();
  }

  void _start() {
    _lastVisible = 0;
    _clusterCount = widget.text.characters.length;
    // Under reduce-motion the text is simply there, fully written.
    if (context.reduceMotion || !_playedThisSession.add(widget.text)) {
      _controller.duration = Duration.zero;
      _controller.value = 1.0;
      _notifyComplete();
      return;
    }
    final total = widget.perCharacter * _clusterCount;
    _controller.duration = Duration(
      milliseconds: total.inMilliseconds.clamp(
        widget.minDuration.inMilliseconds,
        widget.maxDuration.inMilliseconds,
      ),
    );
    _controller.forward(from: 0.0).whenComplete(_notifyComplete);
  }

  /// Post-frame so a synchronous completion (already-played text during
  /// initState) can't call setState on an ancestor mid-build.
  void _notifyComplete() {
    if (widget.onComplete == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onComplete?.call();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final visible = (_controller.value * _clusterCount).round();
        return HandwrittenText(
          text: widget.text,
          seed: widget.seed,
          style: widget.style,
          textAlign: widget.textAlign,
          visibleCharacters: _controller.isCompleted ? null : visible,
        );
      },
    );
  }
}

/// Insertion-ordered set of played texts, bounded to [_maxEntries]. When the
/// cap is hit the oldest text is evicted — it will simply animate again if
/// it is ever shown that far back.
class _PlayedTexts {
  static const _maxEntries = 50;

  final Map<String, void> _entries = <String, void>{};

  /// Returns true when [text] was not present before (and is now marked
  /// played), mirroring `Set.add`.
  bool add(String text) {
    if (_entries.containsKey(text)) return false;
    if (_entries.length >= _maxEntries) {
      _entries.remove(_entries.keys.first);
    }
    _entries[text] = null;
    return true;
  }
}

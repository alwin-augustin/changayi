import 'dart:ui' as ui;
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// The plain-text form of a shared observation — what survives when the image
/// does not. Twitter, a notes app, a plain SMS and every "copy" target get
/// this; on WhatsApp and Telegram it rides along as the image's caption.
///
/// No link: the site is on a long temporary domain, so nothing points at it
/// from a shared card yet. When a short domain lands, adding it is one line
/// here.
String buildShareText(String observation) =>
    '${observation.trim()}\n\n— ചങ്ങായി\nhttps://changayi.vercel.app';

class ShareUtils {
  static File? _previousShareFile;
  static bool _sharing = false;

  /// Shares [text] through the native sheet with no image attached — the
  /// quiet fallback when a card capture fails, so the reader's words still
  /// leave the app even when its paper does not.
  static Future<void> shareText(String text) async {
    try {
      await SharePlus.instance.share(ShareParams(text: text));
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Error sharing text fallback: $e');
      }
    }
  }

  /// Builds [widget] off-screen just for the duration of the capture, then
  /// shares it as a PNG. The widget is mounted in the root overlay (so it
  /// inherits Theme/Localizations), painted for one frame, captured, and
  /// removed — nothing stays resident in the tree between shares. This keeps
  /// heavyweight compositions (the grainy share card) from being laid out and
  /// rasterised on every list build.
  ///
  /// [text] rides along as the share's text payload, so targets that cannot
  /// take an image still receive the observation.
  ///
  /// Returns whether the image actually reached the share sheet; a false
  /// return lets the caller fall back to a text-only share instead of the
  /// reader tapping Share and watching nothing happen.
  static Future<bool> shareBuiltWidget(
    BuildContext context,
    Widget widget, {
    String? text,
  }) async {
    if (_sharing) return false;
    _sharing = true;
    final overlay = Overlay.of(context, rootOverlay: true);
    final key = GlobalKey();
    final entry = OverlayEntry(
      builder: (_) => Positioned(
        left: -10000.0,
        top: 0.0,
        child: RepaintBoundary(key: key, child: widget),
      ),
    );
    overlay.insert(entry);
    try {
      // Two frames: one to lay out and paint, one so the boundary's layer is
      // definitely clean before toImage().
      await WidgetsBinding.instance.endOfFrame;
      await WidgetsBinding.instance.endOfFrame;
      final shared = await shareWidgetAsImage(key, text: text);
      return shared;
    } finally {
      if (entry.mounted) entry.remove();
      _sharing = false;
    }
  }

  /// Captures the widget inside the RepaintBoundary as a PNG image and opens
  /// the native share sheet. [pixelRatio] multiplies the boundary's logical
  /// size; the share card is laid out in output pixels, so the default 1.0
  /// captures it exactly (with transparency preserved). The previous share's PNG is cleared
  /// before writing a new one; the current file remains available after the
  /// sheet closes so Android targets can finish reading it.
  ///
  /// Returns false when anything along capture → encode → hand-off fails;
  /// every failure is logged here and handled by the caller, never thrown.
  static Future<bool> shareWidgetAsImage(
    GlobalKey key, {
    double pixelRatio = 1.0,
    String? text,
  }) async {
    try {
      await _removePreviousShareFile();
      final boundary =
          key.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return false;

      final ui.Image image = await boundary.toImage(pixelRatio: pixelRatio);
      final ByteData? byteData;
      try {
        byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      } finally {
        // Free native GPU memory even if encoding throws.
        image.dispose();
      }
      final pngBytes = byteData?.buffer.asUint8List();

      if (pngBytes == null) return false;

      // Save to temporary directory with a unique name to avoid stale caches.
      final tempDir = await getTemporaryDirectory();
      final stamp = DateTime.now().microsecondsSinceEpoch;
      final file = await File('${tempDir.path}/app_quote_$stamp.png').create();
      await file.writeAsBytes(pngBytes);
      _previousShareFile = file;

      // Invoke native share sheet
      await SharePlus.instance.share(
        ShareParams(files: [XFile(file.path)], text: text),
      );
      return true;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Error sharing image: $e');
      }
      return false;
    }
  }

  static Future<void> _removePreviousShareFile() async {
    final previous = _previousShareFile;
    _previousShareFile = null;
    if (previous == null) return;
    try {
      if (await previous.exists()) await previous.delete();
    } catch (_) {
      // Best-effort cleanup; OS will eventually evict the temporary file.
    }
  }
}

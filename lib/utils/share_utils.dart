import 'dart:ui' as ui;
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class ShareUtils {
  static File? _previousShareFile;

  /// Builds [widget] off-screen just for the duration of the capture, then
  /// shares it as a PNG. The widget is mounted in the root overlay (so it
  /// inherits Theme/Localizations), painted for one frame, captured, and
  /// removed — nothing stays resident in the tree between shares. This keeps
  /// heavyweight compositions (the grainy ShareCard) from being laid out and
  /// rasterised on every list build.
  static Future<void> shareBuiltWidget(
    BuildContext context,
    Widget widget,
  ) async {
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
      await shareWidgetAsImage(key);
    } finally {
      entry.remove();
    }
  }

  /// Captures the widget inside the RepaintBoundary as a PNG image and opens
  /// the native share sheet. [pixelRatio] multiplies the boundary's logical
  /// size; the ShareCard is laid out in output pixels, so the default 1.0
  /// captures it exactly (with transparency preserved). The previous share's PNG is cleared
  /// before writing a new one; the current file remains available after the
  /// sheet closes so Android targets can finish reading it.
  static Future<void> shareWidgetAsImage(
    GlobalKey key, {
    double pixelRatio = 1.0,
  }) async {
    try {
      await _removePreviousShareFile();
      final boundary =
          key.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return;

      final ui.Image image = await boundary.toImage(pixelRatio: pixelRatio);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      final pngBytes = byteData?.buffer.asUint8List();

      // Dispose the image to free native GPU memory
      image.dispose();

      if (pngBytes == null) return;

      // Save to temporary directory with a unique name to avoid stale caches.
      final tempDir = await getTemporaryDirectory();
      final stamp = DateTime.now().microsecondsSinceEpoch;
      final file = await File('${tempDir.path}/app_quote_$stamp.png').create();
      await file.writeAsBytes(pngBytes);
      _previousShareFile = file;

      // Invoke native share sheet
      await SharePlus.instance.share(ShareParams(files: [XFile(file.path)]));
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Error sharing image: $e');
      }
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

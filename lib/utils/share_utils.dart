import 'dart:ui' as ui;
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class ShareUtils {
  /// Captures the widget inside the RepaintBoundary as a high-quality PNG image
  /// and opens the native share sheet. The PNG is written to the OS temp dir
  /// for the duration of the share and deleted immediately after, so old
  /// observations don't accumulate as a content history in the cache.
  static Future<void> shareWidgetAsImage(GlobalKey key) async {
    File? file;
    try {
      final boundary = key.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return;

      // Render boundary to image (pixel ratio 3.0 for crisp text)
      final ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      final pngBytes = byteData?.buffer.asUint8List();

      // Dispose the image to free native GPU memory
      image.dispose();

      if (pngBytes == null) return;

      // Save to temporary directory with a unique name to avoid stale caches.
      final tempDir = await getTemporaryDirectory();
      final stamp = DateTime.now().microsecondsSinceEpoch;
      file = await File('${tempDir.path}/aliya_quote_$stamp.png').create();
      await file.writeAsBytes(pngBytes);

      // Invoke native share sheet
      await SharePlus.instance.share(ShareParams(files: [XFile(file.path)]));
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Error sharing image: $e');
      }
    } finally {
      // Clean up the temp PNG so the cache doesn't accumulate a record of
      // every observation the user has ever shared.
      try {
        if (file != null && await file.exists()) {
          await file.delete();
        }
      } catch (_) {
        // Best-effort cleanup; OS will eventually evict cache.
      }
    }
  }
}

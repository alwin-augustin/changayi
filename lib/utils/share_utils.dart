import 'dart:ui' as ui;
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class ShareUtils {
  /// Captures the widget inside the RepaintBoundary as a high-quality PNG image
  /// and opens the native share sheet.
  static Future<void> shareWidgetAsImage(GlobalKey key) async {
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

      // Save to temporary directory
      final tempDir = await getTemporaryDirectory();
      final file = await File('${tempDir.path}/aliya_quote_share.png').create();
      await file.writeAsBytes(pngBytes);

      // Invoke native share sheet
      await SharePlus.instance.share(ShareParams(files: [XFile(file.path)]));
    } catch (e) {
      debugPrint('Error sharing image: $e');
    }
  }
}

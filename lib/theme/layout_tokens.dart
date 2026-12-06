import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Window-size classes derived from Android's large-screen breakpoints.
enum AppWindowClass {
  /// `< 600dp`: phones and narrow split-screen windows. Bottom tab bar shell.
  compact,

  /// `600dp .. 839dp`: 7–8" portrait tablets, unfolded foldables, 50/50 split.
  /// Side rail shell paired with single-column centered reading pages.
  medium,

  /// `>= 840dp`: landscape and large Android tablets.
  /// Side rail shell paired with the two-pane book spread and proofing studio.
  expanded,
}

/// Centralized responsive breakpoints and pane-width rules for Android tablets
/// and multi-window postures. Layout choices inside screens inspect the actual
/// pane width from [LayoutBuilder] rather than guessing from full window width.
class AppLayout {
  static const MethodChannel _deviceChannel =
      MethodChannel('com.alchamentry.changayi/device');
  static bool? _isWatchHardware;

  static const double watchMaxShortestSide = 280.0;
  static const double compactMax = 600.0;
  static const double expandedMin = 840.0;

  /// Queries Android `PackageManager.FEATURE_WATCH` once on startup so
  /// resizable phone/tablet windows never flip into [WristShell].
  static Future<void> detectWatchHardware() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      _isWatchHardware = false;
      return;
    }
    try {
      final result = await _deviceChannel.invokeMethod<bool>('isWatch');
      _isWatchHardware = result ?? false;
    } catch (_) {
      _isWatchHardware = false;
    }
  }

  /// True when the active host reported Android `FEATURE_WATCH`.
  static bool get isWatchDevice => _isWatchHardware == true;

  /// Width of [AppNavigationRail] when shown.
  static const double railWidth = 104.0;

  /// Minimum content-pane width (after the rail) needed for a comfortable
  /// two-pane book spread (~310dp index + spine + ~410dp reading page).
  /// Matches `expandedMin - railWidth = 736dp`.
  static const double bookSpreadMinPaneWidth = 736.0;

  /// Minimum content-pane width for a two-column Settings split so the 4-tab
  /// segmented control always stays comfortably above 340dp without clipping
  /// Malayalam labels.
  static const double twoColumnSettingsMinPaneWidth = 820.0;

  /// Maximum single-column page width on Medium tablets (`600..839dp`).
  static const double centeredPageMaxWidth = 600.0;

  /// Maximum width of a two-pane book spread on huge displays (12.4"+ tablets).
  static const double spreadMaxWidth = 1080.0;

  static AppWindowClass windowClassOf(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width < compactMax) return AppWindowClass.compact;
    if (width < expandedMin) return AppWindowClass.medium;
    return AppWindowClass.expanded;
  }

  /// True when running on a Wear OS watch (`FEATURE_WATCH` on Android, or
  /// `shortestSide <= 280dp` fallback in widget tests where no host channel runs).
  static bool isWatch(BuildContext context) =>
      _isWatchHardware ??
      (MediaQuery.sizeOf(context).shortestSide <= watchMaxShortestSide);

  /// True when the outer shell uses the vertical [AppNavigationRail] instead
  /// of the bottom [AppTabBar] (`width >= 600dp`).
  static bool isRailShell(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= compactMax;

  /// True when the viewport is in Android's Expanded width class (`>= 840dp`).
  static bool isExpandedWindow(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= expandedMin;

  /// True when both the outer window is Expanded (`>= 840dp`) and this pane
  /// has enough horizontal room (`>= 736dp`) for the two-pane book spread.
  static bool useBookSpread(BuildContext context, double paneWidth) =>
      isExpandedWindow(context) && paneWidth >= bookSpreadMinPaneWidth;

  /// True when Settings has enough horizontal width for its two-column layout
  /// without cramping the 4-option segmented controls (drops to single column
  /// at high OS font scales so labels remain legible).
  static bool useTwoColumnSettings(BuildContext context, double paneWidth) {
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);
    return isExpandedWindow(context) &&
        paneWidth >= twoColumnSettingsMinPaneWidth &&
        textScale <= 1.35;
  }

  /// True when vertical height is tight (split-screen, short landscape, or
  /// large OS font scale).
  static bool isCompactHeight(double paneHeight, {double textScale = 1.0}) =>
      paneHeight < 620.0 || textScale > 1.2;

  /// Horizontal screen gutter scaled gracefully from phone to wide tablet.
  static double horizontalGutter(double paneWidth) {
    if (paneWidth >= 736.0) return 48.0;
    if (paneWidth >= 500.0) return 36.0;
    return 24.0;
  }

  /// Extra bottom clearance needed when the shell omits [AppTabBar] so content
  /// stays clear of Android's transparent Taskbar or 3-button navigation bar.
  static double bottomChromePadding(BuildContext context) {
    if (!isRailShell(context)) return 0.0;
    return MediaQuery.paddingOf(context).bottom;
  }
}

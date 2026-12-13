import 'package:flutter/material.dart';

/// App Design System Tokens
/// Ported from CSS tokens (colors.css, spacing.css, typography.css)

/// Approved identity colors for the Changayi stone mark. The logo itself is
/// restricted to these treatments — no other color may be applied to it.
class AppBrand {
  /// Primary branded version, used on warm paper surfaces.
  static const Color logoGreen = Color(0xFF455240);

  /// Monochrome variant for system/utility contexts.
  static const Color logoCharcoal = Color(0xFF1C1C1A);

  /// The brand paper the stone rests on: splash and launcher background.
  static const Color paper = Color(0xFFEEE9DD);
}

class AppColors {
  // ---- Paper (warm neutrals, light → deep) ----
  static const Color paper50 = Color(0xFFFCFAF4);
  static const Color paper100 = Color(0xFFF8F4ED);
  static const Color paper200 = Color(0xFFF1EBDF);
  static const Color paper300 = Color(0xFFE9E1D2);
  static const Color paper400 = Color(0xFFDBD0BD);
  static const Color paper500 = Color(0xFFC9BDA6);

  // ---- Ink (warm near-black → faint) ----
  static const Color ink900 = Color(0xFF211D17);
  static const Color ink700 = Color(0xFF423C32);
  static const Color ink500 = Color(0xFF6E665A);
  static const Color ink400 = Color(0xFF8C8475);
  static const Color ink300 = Color(0xFFABA28F);
  static const Color ink200 = Color(0xFFC7BFAE);

  // ---- Clay (the single accent) ----
  static const Color clay700 = Color(0xFF8E5230);
  static const Color clay600 = Color(0xFFA6633B);
  static const Color clay500 = Color(0xFFC07A4B);
  static const Color clay400 = Color(0xFFD49A6E);
  static const Color clay300 = Color(0xFFDDB78C);
  static const Color clay200 = Color(0xFFECD6BC);
  static const Color clay100 = Color(0xFFF4E8D8);

  // ---- Leaf (botanical green) ----
  static const Color leaf500 = Color(0xFF7C8A63);
  static const Color leaf200 = Color(0xFFD7DCC9);
}

class AppSpacing {
  static const double s0 = 0;
  static const double s1 = 4.0;
  static const double s2 = 8.0;
  static const double s3 = 12.0;
  static const double s4 = 16.0;
  static const double s5 = 20.0;
  static const double s6 = 24.0;
  static const double s7 = 32.0;
  static const double s8 = 40.0;
  static const double s9 = 48.0;
  static const double s10 = 64.0;
  static const double s11 = 80.0;
  static const double s12 = 96.0;

  static const double gutter = 24.0;
  static const double gutterTight = 20.0;
  static const double stack = 20.0;
  static const double sectionGap = 40.0;

  static const double deviceWidth = 390.0;
  static const double deviceHeight = 844.0;
  static const double readable = 640.0;

  /// Height of the bottom tab bar; overlays (margin notes) anchor above it.
  static const double tabBarHeight = 64.0;
}

/// Changayi reading principles, as enforceable tokens.
///
/// Attention — only one primary focal point per page.
/// Silence   — minimum space after every observation (--silence-min).
/// Reading   — maximum ~45 characters per line (--reading-measure).
/// Pause     — no interaction immediately after reading.
/// Memory    — observation occupies 25–35% of the viewport (--observation-vh-*).
/// Trust     — no promotional UI on reading pages.
/// Material  — every theme feels like a physical material, not a colour palette.
class AppPrinciples {
  /// --silence-min: breathing room after an observation, in dp.
  static const double silenceMin = 48.0;

  /// --silence: the full pause between an observation and its primary
  /// action, in dp (Editorial rhythm: Observation → 72dp → Primary Action).
  static const double silence = 72.0;

  /// --reading-measure: max line width for observation text, in dp.
  /// ~45 characters at reading sizes.
  static const double readingMeasure = 560.0;

}

class AppRadius {
  static const double sm = 12.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
  static const double pill = 999.0;
}

/// Changayi motion — "motion should feel like paper".
///
/// Paper settles, slides, rests, reveals. It never bounces, overshoots,
/// wobbles or springs. Choreographed movement never exceeds 12dp. One
/// animation per interaction. Fade is preferred over scale. Motion
/// finishes before reading resumes.
///
/// The vocabulary has four verbs, each a recipe over these tokens:
///   Reveal — content arrives: fade + [revealShift] rise, [reading].
///   Turn   — sections switch: [turnShift] slide + fade, [reading].
///   Settle — a state quietly becomes true: fade only, [quick].
///   Lift   — a sheet rises: fade + [liftShift] rise, [page].
class AppMotion {
  // ---- Durations ----
  static const Duration instant = Duration.zero;

  /// Settle: post-action confirmations (save label, shelf text).
  static const Duration quick = Duration(milliseconds: 160);

  /// State changes: labels, borders, fills, selection.
  static const Duration normal = Duration(milliseconds: 240);

  /// Reveal + Turn: content arriving, tab switches.
  static const Duration reading = Duration(milliseconds: 340);

  /// Lift: sheets rising onto the desk.
  static const Duration page = Duration(milliseconds: 420);

  /// Theme cross-dissolve, empty states, post-reading action reveal.
  static const Duration slow = Duration(milliseconds: 600);

  /// Reserved exclusively for the signature save-a-stone drift.
  static const Duration drift = Duration(milliseconds: 900);

  /// Pencil-stroke loading: one pen pass draws itself…
  static const Duration strokeDraw = Duration(milliseconds: 800);

  /// …then the finished stroke rests before the pass repeats.
  static const Duration strokeRest = Duration(milliseconds: 400);

  /// Margin note: how long the handwriting rests before fading out.
  static const Duration noteHold = Duration(seconds: 4);

  // ---- Curves: exactly two. Never elastic, bounce, spring, overshoot. ----
  static const Curve standard = Cubic(0.2, 0, 0, 1);
  static const Curve linear = Curves.linear;

  // ---- Movement distances (dp). 12dp is the hard ceiling. ----
  /// Reveal rise — half the ceiling, so stacked reveals never sum to noise.
  static const double revealShift = 6.0;

  /// Turn slide — visible but quiet; a sheet sliding over another.
  static const double turnShift = 10.0;

  /// Lift rise — a page lifted off the desk, not thrown.
  static const double liftShift = 8.0;

  // ---- Handwriting pace (typewriter reveal; always linear) ----
  static const Duration writePerGrapheme = Duration(milliseconds: 90);
  static const Duration writeMin = Duration(milliseconds: 1200);
  static const Duration writeMax = Duration(milliseconds: 7000);
}

class AppShadows {
  static const List<BoxShadow> none = [];

  static const List<BoxShadow> soft = [
    BoxShadow(color: Color(0x0A211D17), offset: Offset(0, 1), blurRadius: 2),
    BoxShadow(color: Color(0x09211D17), offset: Offset(0, 2), blurRadius: 8),
  ];

  static const List<BoxShadow> card = [
    BoxShadow(color: Color(0x0D211D17), offset: Offset(0, 2), blurRadius: 14),
  ];
}

/// One pen for the whole app: everything is written in Chilanka. Like the
/// observation's handwriting, the app's hand drifts slightly each day — a
/// deterministic day-seeded nudge to letter spacing and line height, small
/// enough that you'd never point at it, present enough that today's page
/// never sits exactly like yesterday's.
class AppTypography {
  static const String fontHand = 'Chilanka';
  static const String fontText = 'Chilanka';
  static const String fontDisplay = 'Chilanka';

  /// Today's hand. Seeded by the date, so it holds still all day and
  /// changes overnight. Spacing drifts ±0.25, line height ±0.03.
  ///
  /// The seed is days-since-epoch, so the hand never repeats on a calendar:
  /// the same date next year writes differently.
  static int get _daySeed =>
      DateTime.now().difference(DateTime(2000, 1, 1)).inDays;

  static double get _spacingDrift =>
      ((_daySeed * 2654435761) % 1000) / 1000.0 * 0.5 - 0.25;

  static double get _heightDrift =>
      ((_daySeed * 40503) % 1000) / 1000.0 * 0.06 - 0.03;

  /// A hand style at an explicit size/height with today's drift applied.
  /// Use this instead of `copyWith(height: …)` on a role style — copyWith
  /// would overwrite the drifted height and freeze the daily hand.
  static TextStyle hand({
    required double fontSize,
    required double height,
    FontWeight fontWeight = FontWeight.w400,
  }) {
    return TextStyle(
      fontFamily: fontHand,
      fontSize: fontSize,
      height: height + _heightDrift,
      letterSpacing: _spacingDrift,
      fontWeight: fontWeight,
    );
  }

  // Base text styles mapping to roles. Chilanka is taller than a text
  // face, so the small roles carry a touch more line height than they
  // did under Manjari.
  static TextStyle get micro => hand(fontSize: 12.0, height: 1.45);

  static TextStyle get caption => hand(fontSize: 14.0, height: 1.45);

  static TextStyle get label => hand(fontSize: 15.0, height: 1.45);

  static TextStyle get body => hand(fontSize: 18.0, height: 1.7);

  // Chilanka ships a single weight — asking for w700 makes the engine smear
  // the outline into a synthetic bold, exactly the machine artifact the hand
  // aesthetic forbids. Headings stay at the pen's true weight and carry
  // hierarchy through size alone.
  static TextStyle get title => hand(fontSize: 28.0, height: 1.3);

  static TextStyle get display => hand(fontSize: 32.0, height: 1.3);

  static TextStyle get wordmark => hand(fontSize: 32.0, height: 1.3);

  static TextStyle get hero => hand(fontSize: 34.0, height: 1.52);

  // Additional roles
  static TextStyle get handBody => hand(fontSize: 18.0, height: 1.7);
}

class AppThemeExtension extends ThemeExtension<AppThemeExtension> {
  final Color bg;
  final Color bgElevated;
  final Color surface;
  final Color surfaceQuiet;
  final Color surfaceClay;

  final Color text;
  final Color textSecondary;
  final Color textMuted;
  final Color textFaint;
  final Color textOnAccent;
  final Color textOnInk;

  final Color accent;
  final Color accentHover;
  final Color accentPress;
  final Color accentSoft;
  final Color accentWash;

  final Color border;
  final Color borderStrong;
  final Color hairline;

  final Color inkFill;
  final Color inkFillHover;

  final Color scrim;
  final Color focusRing;

  const AppThemeExtension({
    required this.bg,
    required this.bgElevated,
    required this.surface,
    required this.surfaceQuiet,
    required this.surfaceClay,
    required this.text,
    required this.textSecondary,
    required this.textMuted,
    required this.textFaint,
    required this.textOnAccent,
    required this.textOnInk,
    required this.accent,
    required this.accentHover,
    required this.accentPress,
    required this.accentSoft,
    required this.accentWash,
    required this.border,
    required this.borderStrong,
    required this.hairline,
    required this.inkFill,
    required this.inkFillHover,
    required this.scrim,
    required this.focusRing,
  });

  @override
  AppThemeExtension copyWith({
    Color? bg,
    Color? bgElevated,
    Color? surface,
    Color? surfaceQuiet,
    Color? surfaceClay,
    Color? text,
    Color? textSecondary,
    Color? textMuted,
    Color? textFaint,
    Color? textOnAccent,
    Color? textOnInk,
    Color? accent,
    Color? accentHover,
    Color? accentPress,
    Color? accentSoft,
    Color? accentWash,
    Color? border,
    Color? borderStrong,
    Color? hairline,
    Color? inkFill,
    Color? inkFillHover,
    Color? scrim,
    Color? focusRing,
  }) {
    return AppThemeExtension(
      bg: bg ?? this.bg,
      bgElevated: bgElevated ?? this.bgElevated,
      surface: surface ?? this.surface,
      surfaceQuiet: surfaceQuiet ?? this.surfaceQuiet,
      surfaceClay: surfaceClay ?? this.surfaceClay,
      text: text ?? this.text,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      textFaint: textFaint ?? this.textFaint,
      textOnAccent: textOnAccent ?? this.textOnAccent,
      textOnInk: textOnInk ?? this.textOnInk,
      accent: accent ?? this.accent,
      accentHover: accentHover ?? this.accentHover,
      accentPress: accentPress ?? this.accentPress,
      accentSoft: accentSoft ?? this.accentSoft,
      accentWash: accentWash ?? this.accentWash,
      border: border ?? this.border,
      borderStrong: borderStrong ?? this.borderStrong,
      hairline: hairline ?? this.hairline,
      inkFill: inkFill ?? this.inkFill,
      inkFillHover: inkFillHover ?? this.inkFillHover,
      scrim: scrim ?? this.scrim,
      focusRing: focusRing ?? this.focusRing,
    );
  }

  @override
  AppThemeExtension lerp(ThemeExtension<AppThemeExtension>? other, double t) {
    if (other is! AppThemeExtension) {
      return this;
    }
    return AppThemeExtension(
      bg: Color.lerp(bg, other.bg, t)!,
      bgElevated: Color.lerp(bgElevated, other.bgElevated, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceQuiet: Color.lerp(surfaceQuiet, other.surfaceQuiet, t)!,
      surfaceClay: Color.lerp(surfaceClay, other.surfaceClay, t)!,
      text: Color.lerp(text, other.text, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      textFaint: Color.lerp(textFaint, other.textFaint, t)!,
      textOnAccent: Color.lerp(textOnAccent, other.textOnAccent, t)!,
      textOnInk: Color.lerp(textOnInk, other.textOnInk, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentHover: Color.lerp(accentHover, other.accentHover, t)!,
      accentPress: Color.lerp(accentPress, other.accentPress, t)!,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t)!,
      accentWash: Color.lerp(accentWash, other.accentWash, t)!,
      border: Color.lerp(border, other.border, t)!,
      borderStrong: Color.lerp(borderStrong, other.borderStrong, t)!,
      hairline: Color.lerp(hairline, other.hairline, t)!,
      inkFill: Color.lerp(inkFill, other.inkFill, t)!,
      inkFillHover: Color.lerp(inkFillHover, other.inkFillHover, t)!,
      scrim: Color.lerp(scrim, other.scrim, t)!,
      focusRing: Color.lerp(focusRing, other.focusRing, t)!,
    );
  }

  // Predefined themes — each one is a physical writing surface. Only the
  // surface (and how ink sits on it) changes between themes; the accent is
  // the same terracotta pigment throughout, re-tuned per surface.

  /// Paper (കടലാസ്) — an aged notebook page, warm and slightly yellowed.
  /// The default surface.
  static const paper = AppThemeExtension(
    bg: Color(0xFFF2EDE0),
    bgElevated: Color(0xFFF8F4E9),
    surface: Color(0xFFF7F3E8),
    surfaceQuiet: Color(0xFFEAE3D2),
    surfaceClay: Color(0xFFEDDFD0),
    text: Color(0xFF26221B),
    textSecondary: Color(0xFF5C554A),
    textMuted: Color(0xFF6A6256),
    textFaint: Color(0xFF7B7366),
    textOnAccent: Color(0xFFFCF9F0),
    textOnInk: Color(0xFFF4EFE2),
    accent: AppColors.clay500,
    accentHover: AppColors.clay400,
    accentPress: AppColors.clay600,
    accentSoft: AppColors.clay300,
    accentWash: Color(0xFFEDDFD0),
    border: Color(0xFFDDD5C2),
    borderStrong: Color(0xFFCCC2AA),
    hairline: Color(0x1426221B), // ink at 8%
    inkFill: Color(0xFF26221B),
    inkFillHover: Color(0xFF4A443A),
    scrim: Color(0x5226221B), // ink at 32%
    focusRing: AppColors.clay700,
  );

  /// Clay (കളിമണ്ണ്) — unfired earthenware, sun-dried. Warm rose-earth
  /// cast; ink dries a shade warmer here.
  static const clay = AppThemeExtension(
    bg: Color(0xFFE7D5C3),
    bgElevated: Color(0xFFF1E4D6),
    surface: Color(0xFFF0E2D3),
    surfaceQuiet: Color(0xFFDEC9B4),
    surfaceClay: Color(0xFFE2C8B0),
    text: Color(0xFF2B211C),
    textSecondary: Color(0xFF55443A),
    textMuted: Color(0xFF655246),
    textFaint: Color(0xFF776255),
    textOnAccent: Color(0xFFFBF4EC),
    textOnInk: Color(0xFFF0E2D3),
    accent: Color(0xFF9A5232), // deeper terracotta, so it stands off clay
    accentHover: Color(0xFFB56A46),
    accentPress: Color(0xFF864226),
    accentSoft: Color(0xFFD2A081),
    accentWash: Color(0xFFE2C8B0),
    border: Color(0xFFD1B9A2),
    borderStrong: Color(0xFFBC9F84),
    hairline: Color(0x142B211C),
    inkFill: Color(0xFF2B211C),
    inkFillHover: Color(0xFF52453D),
    scrim: Color(0x522B211C),
    focusRing: Color(0xFF864226),
  );

  /// Cotton (പരുത്തി) — fresh khadi cloth, unbleached but bright. The
  /// airiest surface, least yellow.
  static const cotton = AppThemeExtension(
    bg: Color(0xFFFAF7F0),
    bgElevated: Color(0xFFFDFCF7),
    surface: Color(0xFFFDFCF7),
    surfaceQuiet: Color(0xFFF0ECE0),
    surfaceClay: Color(0xFFF1E2D5),
    text: Color(0xFF211E19),
    textSecondary: Color(0xFF534F47),
    textMuted: Color(0xFF666157),
    textFaint: Color(0xFF787266),
    textOnAccent: Color(0xFFFCFAF4),
    textOnInk: Color(0xFFF6F1E7),
    accent: AppColors.clay500,
    accentHover: AppColors.clay400,
    accentPress: AppColors.clay600,
    accentSoft: AppColors.clay300,
    accentWash: Color(0xFFF1E2D5),
    border: Color(0xFFE2DDD0),
    borderStrong: Color(0xFFCFC8B6),
    hairline: Color(0x12211E19),
    inkFill: Color(0xFF211E19),
    inkFillHover: Color(0xFF45413A),
    scrim: Color(0x52211E19),
    focusRing: AppColors.clay700,
  );

  /// Charcoal (കരി) — a sheet shaded over with a charcoal stick: warm
  /// soot-grey, not night-mode black, written in pale chalk-ink. The
  /// rubbed-smudge grain comes from the surface texture overlay.
  static const charcoal = AppThemeExtension(
    bg: Color(0xFF231F1B),
    bgElevated: Color(0xFF38322B),
    surface: Color(0xFF342E28),
    surfaceQuiet: Color(0xFF2B2622),
    surfaceClay: Color(0xFF453628),
    text: Color(0xFFEDE7DC),
    textSecondary: Color(0xFFCEC4B4),
    textMuted: Color(0xFFBCB2A2),
    textFaint: Color(0xFFA19788),
    textOnAccent: Color(0xFF231F1B),
    textOnInk: Color(0xFF231F1B),
    accent: Color(0xFFE1A97E),
    accentHover: Color(0xFFE8BD98),
    accentPress: Color(0xFFC9895B),
    accentSoft: Color(0xFF9E6743),
    accentWash: Color(0xFF453628),
    border: Color(0xFF433C35),
    borderStrong: Color(0xFF585045),
    hairline: Color(0x1FEDE7DC),
    inkFill: Color(0xFFEDE7DC),
    inkFillHover: Color(0xFFD5CDC0),
    scrim: Color(0x8C120F0C),
    focusRing: Color(0xFFE1A97E),
  );

  /// Readable accent ink meeting WCAG AA (≥ 5:1) on both light and dark
  /// materials: deeper burnt clay on Paper/Clay/Cotton, luminous clay on Charcoal.
  Color get accentInk => bg.computeLuminance() < 0.5
      ? accent
      : (bg == clay.bg ? const Color(0xFF864226) : AppColors.clay700);
}

extension AppThemeGetter on ThemeData {
  AppThemeExtension get app =>
      extension<AppThemeExtension>() ?? AppThemeExtension.paper;
}

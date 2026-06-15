import 'package:flutter/material.dart';

/// Aliya Design System Tokens
/// Ported from CSS tokens (colors.css, spacing.css, typography.css)

class AliyaColors {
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

class AliyaSpacing {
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
}

class AliyaRadius {
  static const double xs = 8.0;
  static const double sm = 12.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
  static const double pill = 999.0;
}

class AliyaMotion {
  static const Duration durFast = Duration(milliseconds: 160);
  static const Duration dur = Duration(milliseconds: 240);
  static const Duration durSlow = Duration(milliseconds: 420);
  static const Duration durPage = Duration(milliseconds: 600);

  static const Curve easeSoft = Cubic(0.4, 0, 0.2, 1);
  static const Curve easeOut = Cubic(0.22, 1, 0.36, 1);
  static const Curve easeInOut = Cubic(0.65, 0, 0.35, 1);
}

class AliyaShadows {
  static const List<BoxShadow> none = [];
  
  static const List<BoxShadow> soft = [
    BoxShadow(color: Color(0x0A211D17), offset: Offset(0, 1), blurRadius: 2),
    BoxShadow(color: Color(0x09211D17), offset: Offset(0, 2), blurRadius: 8),
  ];
  
  static const List<BoxShadow> card = [
    BoxShadow(color: Color(0x0D211D17), offset: Offset(0, 2), blurRadius: 14),
  ];
  
  static const List<BoxShadow> raised = [
    BoxShadow(color: Color(0x14211D17), offset: Offset(0, 8), blurRadius: 30),
  ];
  
  static const List<BoxShadow> float = [
    BoxShadow(color: Color(0x1F211D17), offset: Offset(0, 16), blurRadius: 48),
  ];
}

class AliyaTypography {
  static const String fontHand = 'Chilanka';
  static const String fontText = 'Manjari';
  static const String fontDisplay = 'Manjari';

  // Base text styles mapping to roles
  static TextStyle get micro => const TextStyle(
        fontFamily: fontText,
        fontSize: 12.0,
        height: 1.4,
        fontWeight: FontWeight.w400,
      );

  static TextStyle get caption => const TextStyle(
        fontFamily: fontText,
        fontSize: 14.0,
        height: 1.4,
        fontWeight: FontWeight.w400,
      );

  static TextStyle get label => const TextStyle(
        fontFamily: fontText,
        fontSize: 15.0,
        height: 1.4,
        fontWeight: FontWeight.w400,
      );

  static TextStyle get body => const TextStyle(
        fontFamily: fontText,
        fontSize: 18.0,
        height: 1.7,
        fontWeight: FontWeight.w400,
      );

  static TextStyle get bodyLg => const TextStyle(
        fontFamily: fontText,
        fontSize: 20.0,
        height: 1.7,
        fontWeight: FontWeight.w400,
      );

  static TextStyle get title => const TextStyle(
        fontFamily: fontDisplay,
        fontSize: 28.0,
        height: 1.2,
        fontWeight: FontWeight.w700,
      );

  static TextStyle get display => const TextStyle(
        fontFamily: fontDisplay,
        fontSize: 32.0,
        height: 1.2,
        fontWeight: FontWeight.w700,
      );

  static TextStyle get wordmark => const TextStyle(
        fontFamily: fontDisplay,
        fontSize: 32.0,
        height: 1.2,
        fontWeight: FontWeight.w700,
      );

  static TextStyle get hero => const TextStyle(
        fontFamily: fontHand,
        fontSize: 34.0,
        height: 1.52,
        fontWeight: FontWeight.w400,
      );

  static TextStyle get heroLg => const TextStyle(
        fontFamily: fontHand,
        fontSize: 42.0,
        height: 1.52,
        fontWeight: FontWeight.w400,
      );

  static TextStyle get displayXl => const TextStyle(
        fontFamily: fontDisplay,
        fontSize: 52.0,
        height: 1.2,
        fontWeight: FontWeight.w700,
      );

  // Additional roles
  static TextStyle get handBody => const TextStyle(
        fontFamily: fontHand,
        fontSize: 18.0,
        height: 1.7,
        fontWeight: FontWeight.w400,
      );
}

class AliyaThemeExtension extends ThemeExtension<AliyaThemeExtension> {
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

  const AliyaThemeExtension({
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
  AliyaThemeExtension copyWith({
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
    return AliyaThemeExtension(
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
  AliyaThemeExtension lerp(ThemeExtension<AliyaThemeExtension>? other, double t) {
    if (other is! AliyaThemeExtension) {
      return this;
    }
    return AliyaThemeExtension(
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

  // Predefined themes
  static const paper = AliyaThemeExtension(
    bg: AliyaColors.paper100,
    bgElevated: AliyaColors.paper50,
    surface: AliyaColors.paper50,
    surfaceQuiet: AliyaColors.paper200,
    surfaceClay: AliyaColors.clay100,
    text: AliyaColors.ink900,
    textSecondary: AliyaColors.ink500,
    textMuted: AliyaColors.ink400,
    textFaint: AliyaColors.ink300,
    textOnAccent: Color(0xFFFCFAF4),
    textOnInk: Color(0xFFF6F1E7),
    accent: AliyaColors.clay500,
    accentHover: AliyaColors.clay400,
    accentPress: AliyaColors.clay600,
    accentSoft: AliyaColors.clay300,
    accentWash: AliyaColors.clay100,
    border: AliyaColors.paper300,
    borderStrong: AliyaColors.paper400,
    hairline: Color(0x14211D17), // rgba(33, 29, 23, 0.08)
    inkFill: AliyaColors.ink900,
    inkFillHover: AliyaColors.ink700,
    scrim: Color(0x52211D17), // rgba(33, 29, 23, 0.32)
    focusRing: Color(0x73C07A4B), // rgba(192, 122, 75, 0.45)
  );

  static const day = AliyaThemeExtension(
    bg: Color(0xFFFBFAF7),
    bgElevated: Color(0xFFFFFFFF),
    surface: Color(0xFFFFFFFF),
    surfaceQuiet: Color(0xFFF3F1EC),
    surfaceClay: AliyaColors.clay100, // Fallback to paper
    text: AliyaColors.ink900,
    textSecondary: AliyaColors.ink500,
    textMuted: AliyaColors.ink400,
    textFaint: AliyaColors.ink300,
    textOnAccent: Color(0xFFFCFAF4),
    textOnInk: Color(0xFFF6F1E7),
    accent: AliyaColors.clay500,
    accentHover: AliyaColors.clay400,
    accentPress: AliyaColors.clay600,
    accentSoft: AliyaColors.clay300,
    accentWash: AliyaColors.clay100,
    border: Color(0xFFECE8E0),
    borderStrong: Color(0xFFDED9CE),
    hairline: Color(0x12211D17), // rgba(33, 29, 23, 0.07)
    inkFill: AliyaColors.ink900,
    inkFillHover: AliyaColors.ink700,
    scrim: Color(0x52211D17),
    focusRing: Color(0x73C07A4B),
  );

  static const night = AliyaThemeExtension(
    bg: Color(0xFF1A1712),
    bgElevated: Color(0xFF221E18),
    surface: Color(0xFF241F19),
    surfaceQuiet: Color(0xFF2C261F),
    surfaceClay: Color(0xFF33291F),
    text: Color(0xFFEFE9DD),
    textSecondary: Color(0xFFB7AE9F),
    textMuted: Color(0xFF8E8678),
    textFaint: Color(0xFF6E665A),
    textOnAccent: Color(0xFF1A1712),
    textOnInk: Color(0xFFEFE9DD),
    accent: Color(0xFFD49A6E),
    accentHover: Color(0xFFDDB78C),
    accentPress: Color(0xFFC07A4B),
    accentSoft: Color(0xFF8E5230),
    accentWash: Color(0xFF33291F),
    border: Color(0xFF352E25),
    borderStrong: Color(0xFF453D31),
    hairline: Color(0x1AEFE9DD), // rgba(239, 233, 221, 0.10)
    inkFill: Color(0xFFEFE9DD),
    inkFillHover: Color(0xFFD8D0C1),
    scrim: Color(0x8C000000), // rgba(0, 0, 0, 0.55)
    focusRing: Color(0x80D49A6E), // rgba(212, 154, 110, 0.5)
  );
}

extension AliyaThemeGetter on ThemeData {
  AliyaThemeExtension get aliya => extension<AliyaThemeExtension>() ?? AliyaThemeExtension.paper;
}

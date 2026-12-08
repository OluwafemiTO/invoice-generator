import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Colours that change between light and dark mode.
/// Read them with `context.pal.<name>`.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  final Color page, surface, text, muted, line, accent, accentFg, warnBg, warnFg;
  const AppPalette({
    required this.page,
    required this.surface,
    required this.text,
    required this.muted,
    required this.line,
    required this.accent,
    required this.accentFg,
    required this.warnBg,
    required this.warnFg,
  });

  static const light = AppPalette(
    page: Color(0xFFECEFF2),
    surface: Color(0xFFFFFFFF),
    text: Color(0xFF14202B),
    muted: Color(0xFF5B6B7A),
    line: Color(0xFFD6DDE4),
    accent: Color(0xFF0B6E6E),
    accentFg: Color(0xFFFFFFFF),
    warnBg: Color(0xFFFFF4D6),
    warnFg: Color(0xFF6B4B00),
  );

  static const dark = AppPalette(
    page: Color(0xFF0E151B),
    surface: Color(0xFF172029),
    text: Color(0xFFE6EDF3),
    muted: Color(0xFF93A3B2),
    line: Color(0xFF263340),
    accent: Color(0xFF3CC0B0),
    accentFg: Color(0xFF06201D),
    warnBg: Color(0xFF3A2F10),
    warnFg: Color(0xFFF2D98A),
  );

  @override
  AppPalette copyWith() => this;

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) =>
      other is AppPalette && t >= 0.5 ? other : this;
}

extension PaletteContext on BuildContext {
  AppPalette get pal => Theme.of(this).extension<AppPalette>()!;
}

const _tabularFigures = [FontFeature.tabularFigures()];

// Type: Space Grotesk for headings, Inter for body.
// With no colour given, text inherits the theme's text colour.
// Pass tabular: true for numbers so the digits line up.

/// Inter, the body face.
TextStyle sans(
  double s, {
  Color? c,
  FontWeight w = FontWeight.w400,
  double height = 1.5,
  double? ls,
  bool tabular = false,
}) =>
    GoogleFonts.inter(
      fontSize: s,
      color: c,
      fontWeight: w,
      height: height,
      letterSpacing: ls,
      fontFeatures: tabular ? _tabularFigures : null,
    );

/// Space Grotesk, the heading face.
TextStyle grotesk(
  double s, {
  Color? c,
  FontWeight w = FontWeight.w700,
  double height = 1.2,
  double? ls,
  bool tabular = false,
}) =>
    GoogleFonts.spaceGrotesk(
      fontSize: s,
      color: c,
      fontWeight: w,
      height: height,
      letterSpacing: ls,
      fontFeatures: tabular ? _tabularFigures : null,
    );

ThemeData buildTheme(Brightness b) {
  final p = b == Brightness.dark ? AppPalette.dark : AppPalette.light;
  final base = ThemeData(brightness: b, useMaterial3: true);
  return base.copyWith(
    scaffoldBackgroundColor: p.page,
    colorScheme: ColorScheme(
      brightness: b,
      primary: p.accent,
      onPrimary: p.accentFg,
      secondary: p.accent,
      onSecondary: p.accentFg,
      error: const Color(0xFFB3261E),
      onError: Colors.white,
      surface: p.surface,
      onSurface: p.text,
    ),
    textTheme: GoogleFonts.interTextTheme(base.textTheme)
        .apply(bodyColor: p.text, displayColor: p.text),
    extensions: [p],
  );
}
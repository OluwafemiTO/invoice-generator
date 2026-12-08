import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// The same colour tokens as the HTML version, light and dark.
class Tokens {
  const Tokens({
    required this.bg,
    required this.panel,
    required this.ink,
    required this.muted,
    required this.line,
    required this.accent,
    required this.accentInk,
    required this.warnBg,
    required this.warnInk,
  });

  final Color bg, panel, ink, muted, line, accent, accentInk, warnBg, warnInk;

  static const light = Tokens(
    bg: Color(0xFFECEFF2),
    panel: Color(0xFFFFFFFF),
    ink: Color(0xFF14202B),
    muted: Color(0xFF5B6B7A),
    line: Color(0xFFD6DDE4),
    accent: Color(0xFF0B6E6E),
    accentInk: Color(0xFFFFFFFF),
    warnBg: Color(0xFFFFF4D6),
    warnInk: Color(0xFF6B4B00),
  );

  static const dark = Tokens(
    bg: Color(0xFF0E151B),
    panel: Color(0xFF172029),
    ink: Color(0xFFE6EDF3),
    muted: Color(0xFF93A3B2),
    line: Color(0xFF263340),
    accent: Color(0xFF3CC0B0),
    accentInk: Color(0xFF06201D),
    warnBg: Color(0xFF3A2F10),
    warnInk: Color(0xFFF2D98A),
  );

  static Tokens of(BuildContext c) =>
      Theme.of(c).brightness == Brightness.dark ? dark : light;
}

const _tabular = [FontFeature.tabularFigures()];

/// Inter, the body face.
TextStyle bodyStyle(
  Color color, {
  double size = 14,
  FontWeight weight = FontWeight.w400,
  double height = 1.5,
  double? letterSpacing,
  bool tabular = false,
}) =>
    GoogleFonts.inter(
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
      fontFeatures: tabular ? _tabular : null,
    );

/// Space Grotesk, the heading face.
TextStyle headStyle(
  Color color, {
  double size = 20,
  FontWeight weight = FontWeight.w700,
  double height = 1.2,
  double? letterSpacing,
  bool tabular = false,
}) =>
    GoogleFonts.spaceGrotesk(
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
      fontFeatures: tabular ? _tabular : null,
    );

ThemeData buildTheme(Brightness b) {
  final t = b == Brightness.dark ? Tokens.dark : Tokens.light;
  final base = ThemeData(brightness: b, useMaterial3: true);
  return base.copyWith(
    scaffoldBackgroundColor: t.bg,
    colorScheme: ColorScheme(
      brightness: b,
      primary: t.accent,
      onPrimary: t.accentInk,
      secondary: t.accent,
      onSecondary: t.accentInk,
      error: const Color(0xFFB3261E),
      onError: Colors.white,
      surface: t.panel,
      onSurface: t.ink,
    ),
    textTheme: GoogleFonts.interTextTheme(base.textTheme),
  );
}

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppPalette {
  final String key;
  final String name;
  final Color bg;
  final Color card;
  final Color ink;
  final Color inkSoft;
  final Color inkMute;
  final Color line;
  final Color primary;
  final Color accent;
  final Color positive;
  final Color negative;
  final Color chip;

  const AppPalette({
    required this.key,
    required this.name,
    required this.bg,
    required this.card,
    required this.ink,
    required this.inkSoft,
    required this.inkMute,
    required this.line,
    required this.primary,
    required this.accent,
    required this.positive,
    required this.negative,
    required this.chip,
  });
}

const AppPalette coralPalette = AppPalette(
  key: 'coral',
  name: 'Coral & Ink',
  bg: Color(0xFFFFF8F0),
  card: Color(0xFFFFFFFF),
  ink: Color(0xFF1A1613),
  inkSoft: Color(0xFF5A4F46),
  inkMute: Color(0xFF8B7E72),
  line: Color(0xFFEFE4D2),
  primary: Color(0xFFE8633A),
  accent: Color(0xFF1E4D5C),
  positive: Color(0xFF3F7A5E),
  negative: Color(0xFFB84A2E),
  chip: Color(0xFFFBEFDD),
);

const AppPalette terracottaPalette = AppPalette(
  key: 'terracotta',
  name: 'Terracotta & Forest',
  bg: Color(0xFFF6F1E7),
  card: Color(0xFFFDFAF4),
  ink: Color(0xFF1C1A14),
  inkSoft: Color(0xFF524B3D),
  inkMute: Color(0xFF8B8472),
  line: Color(0xFFE6DCC7),
  primary: Color(0xFFC85A3A),
  accent: Color(0xFF2A4536),
  positive: Color(0xFF2A4536),
  negative: Color(0xFFA83D22),
  chip: Color(0xFFEFE4CE),
);

const AppPalette ochrePalette = AppPalette(
  key: 'ochre',
  name: 'Ochre & Plum',
  bg: Color(0xFFFBF6EC),
  card: Color(0xFFFFFDF7),
  ink: Color(0xFF1E1719),
  inkSoft: Color(0xFF5A4A4F),
  inkMute: Color(0xFF8B7B80),
  line: Color(0xFFECDFC8),
  primary: Color(0xFFC4862E),
  accent: Color(0xFF6B3F5A),
  positive: Color(0xFF5C6B3F),
  negative: Color(0xFF9E4A2B),
  chip: Color(0xFFF2E6CB),
);

const List<AppPalette> kPalettes = [coralPalette, terracottaPalette, ochrePalette];

ThemeData buildTheme(AppPalette p) {
  return ThemeData(
    scaffoldBackgroundColor: p.bg,
    colorScheme: ColorScheme.light(
      primary: p.primary,
      secondary: p.accent,
      surface: p.card,
    ),
    textTheme: GoogleFonts.interTextTheme().copyWith(
      bodyMedium: GoogleFonts.inter(color: p.inkSoft),
    ),
    useMaterial3: true,
  );
}

// Typography helpers
TextStyle fraunces({
  double size = 16,
  FontWeight weight = FontWeight.w500,
  Color? color,
  double letterSpacing = -0.5,
}) =>
    GoogleFonts.fraunces(
      fontSize: size,
      fontWeight: weight,
      color: color,
      letterSpacing: letterSpacing,
      height: 1.05,
    );

TextStyle mono({
  double size = 14,
  FontWeight weight = FontWeight.w600,
  Color? color,
  double letterSpacing = 0,
}) =>
    GoogleFonts.jetBrainsMono(
      fontSize: size,
      fontWeight: weight,
      color: color,
      letterSpacing: letterSpacing,
    );

TextStyle inter({
  double size = 14,
  FontWeight weight = FontWeight.w400,
  Color? color,
  double letterSpacing = 0,
}) =>
    GoogleFonts.inter(
      fontSize: size,
      fontWeight: weight,
      color: color,
      letterSpacing: letterSpacing,
    );

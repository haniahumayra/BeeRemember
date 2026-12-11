import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Palet "Bee" dari desain Figma.
class Bee {
  static const ink = Color(0xFF35302C);
  static const stone = Color(0xFFAFA79A);
  static const orange = Color(0xFFDE6202);
  static const yellow = Color(0xFFFEFBB1);
  static const cream = Color(0xFFF8F3DF);

  /// Warna titik pembicara (urut sesuai indeks narasumber).
  static const speakerColors = [
    Color(0xFF2F6FDE),
    Color(0xFF1F9D9D),
    Color(0xFF7B3FC4),
    Color(0xFFC0561B),
    Color(0xFFC03A7A),
  ];

  /// Warna latar tile pembicara di layar transkripsi.
  static const speakerTints = [
    Color(0xFFE8D5B8),
    Color(0xFF8FC4C4),
    Color(0xFFBFE3C0),
    Colors.white,
    Color(0xFFF5C2D8),
  ];

  static ThemeData theme() => ThemeData(
        useMaterial3: true,
        platform: TargetPlatform.iOS,
        scaffoldBackgroundColor: cream,
        colorScheme: ColorScheme.fromSeed(
          seedColor: orange,
          primary: orange,
          surface: cream,
        ),
        textTheme: GoogleFonts.plusJakartaSansTextTheme(
          ThemeData.light().textTheme,
        ).apply(
          bodyColor: ink,
          displayColor: ink,
        ),
      );
}

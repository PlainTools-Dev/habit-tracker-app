import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/enums.dart';

/// Amber-phosphor terminal palette. Deliberately amber, not green —
/// keeps the "vintage CRT terminal" lineage (old IBM/Wang monochrome
/// displays) without directly echoing Fallout's Pip-Boy green.
class AppColors {
  static const background = Color(0xFF0B0A08);
  static const panel = Color(0xFF17140F);
  static const panelBorder = Color(0xFF3A2E1C);
  static const phosphorAmber = Color(0xFFFFB000);
  static const phosphorDim = Color(0xFF8A6218);
  static const textPrimary = Color(0xFFF5E6C8);
  static const textDim = Color(0xFF9C8B66);
}

/// One accent color per path — layered on top of the shared amber base
/// so each path stays visually distinct without breaking the terminal feel.
extension PathAccent on PathType {
  Color get accentColor {
    switch (this) {
      case PathType.strength:
        return const Color(0xFFFF6B35); // ember orange — forge heat
      case PathType.knowledge:
        return const Color(0xFF4ECDC4); // cyan — data glow
      case PathType.spirit:
        return const Color(0xFFB983FF); // violet
      case PathType.reflection:
        return const Color(0xFF8FD9FF); // pale silver-blue
    }
  }

  String get label {
    switch (this) {
      case PathType.strength:
        return 'STRENGTH';
      case PathType.knowledge:
        return 'KNOWLEDGE';
      case PathType.spirit:
        return 'SPIRIT';
      case PathType.reflection:
        return 'REFLECTION';
    }
  }

  IconData get icon {
    switch (this) {
      case PathType.strength:
        return Icons.whatshot_outlined;
      case PathType.knowledge:
        return Icons.auto_stories_outlined;
      case PathType.spirit:
        return Icons.self_improvement_outlined;
      case PathType.reflection:
        return Icons.nights_stay_outlined;
    }
  }
}

class AppTheme {
  static ThemeData get dark {
    final base = ThemeData.dark();
    return base.copyWith(
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: base.colorScheme.copyWith(
        primary: AppColors.phosphorAmber,
        surface: AppColors.panel,
        onSurface: AppColors.textPrimary,
      ),
      textTheme: GoogleFonts.ibmPlexMonoTextTheme(base.textTheme).apply(
        bodyColor: AppColors.textPrimary,
        displayColor: AppColors.textPrimary,
      ),
      dividerColor: AppColors.panelBorder,
    );
  }

  /// Header/display text style — slightly heavier weight, wide letter
  /// spacing, all-caps by convention (applied at call site) to read
  /// like a terminal label, not a normal app title.
  static TextStyle get terminalHeader => GoogleFonts.ibmPlexMono(
        fontWeight: FontWeight.w600,
        fontSize: 16,
        letterSpacing: 2.0,
        color: AppColors.phosphorAmber,
      );

  static TextStyle get terminalLabel => GoogleFonts.ibmPlexMono(
        fontSize: 11,
        letterSpacing: 1.5,
        color: AppColors.textDim,
      );
}

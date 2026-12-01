import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AuraColors {
  // Brand Primaries
  static const Color primary = Color(0xFFB51F4B);
  static const Color primaryDark = Color(0xFF8F173B);
  static const Color primaryLight = Color(0xFFF3E4E8);
  static const Color primaryLightest = Color(0xFFFDEDF1);

  // Canvas & Surfaces
  static const Color canvas = Color(0xFFFAF5EF);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceContainerLow = Color(0xFFF8F3ED);
  static const Color surfaceContainer = Color(0xFFF2EDE7);
  static const Color surfaceContainerHigh = Color(0xFFECE7E2);
  static const Color surfaceContainerHighest = Color(0xFFE6E2DC);

  // Typography Tones
  static const Color textPrimary = Color(0xFF282326);
  static const Color textSecondary = Color(0xFF81777B);
  static const Color textMuted = Color(0xFFA3999D);
  static const Color textOnPrimary = Color(0xFFFFFFFF);

  // Accents & Functional
  static const Color border = Color(0xFFE9DFE1);
  static const Color borderLight = Color(0xFFF0E8EA);
  static const Color success = Color(0xFF1B6B3E);
  static const Color successLight = Color(0xFFE8F5EE);
  static const Color error = Color(0xFFBA1A1A);
  static const Color errorLight = Color(0xFFFFDAD6);
  static const Color warning = Color(0xFFB86200);
}

class AuraTheme {
  static ThemeData get themeData {
    final baseText = GoogleFonts.plusJakartaSansTextTheme();
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AuraColors.canvas,
      colorScheme: const ColorScheme.light(
        primary: AuraColors.primary,
        onPrimary: AuraColors.textOnPrimary,
        secondary: AuraColors.primaryDark,
        surface: AuraColors.surface,
        onSurface: AuraColors.textPrimary,
        error: AuraColors.error,
        outline: AuraColors.border,
      ),
      textTheme: baseText.apply(
        bodyColor: AuraColors.textPrimary,
        displayColor: AuraColors.textPrimary,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AuraColors.canvas,
        foregroundColor: AuraColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      dividerColor: AuraColors.border,
    );
  }

  static TextStyle serif({
    double fontSize = 24,
    FontWeight fontWeight = FontWeight.w600,
    Color color = AuraColors.textPrimary,
    FontStyle fontStyle = FontStyle.normal,
    double? height,
    double? letterSpacing,
  }) {
    return GoogleFonts.playfairDisplay(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      fontStyle: fontStyle,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  static TextStyle sans({
    double fontSize = 14,
    FontWeight fontWeight = FontWeight.w400,
    Color color = AuraColors.textPrimary,
    double? height,
    double? letterSpacing,
  }) {
    return GoogleFonts.plusJakartaSans(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );
  }
}

class AuraBrand {
  static const String name = 'AURA';
  static const String fullName = 'Aura Clothing';
  static const String tagline = 'Contemporary Ethnic & Everyday Fashion';
  static const String region = 'Tamil Nadu, India';
  static const String currency = '₹';
  static const String logoAsset = 'assets/images/aura-logo.png';
  static const String heroImageUrl =
      'https://images.unsplash.com/photo-1583391733956-3750e0ff4e8b?auto=format&fit=crop&w=1200&q=80';
  static const String heroBadge = 'Festive & Daily Edit 2026';
  static const String heroSubtitle =
      'Handpicked Kurta Sets, Tops, and fusion wear designed for modern women across Tamil Nadu.';

  static const List<String> tnDistricts = [
    'Chennai',
    'Coimbatore',
    'Madurai',
    'Tiruchirappalli',
    'Salem',
    'Tirunelveli',
    'Erode',
    'Vellore',
    'Thoothukudi',
    'Dindigul',
    'Thanjavur',
    'Ranipet',
    'Virudhunagar',
    'Karur',
    'Nilgiris',
    'Kanchipuram',
    'Tiruvallur',
  ];
}

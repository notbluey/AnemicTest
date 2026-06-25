import 'package:flutter/material.dart';

/// Custom color extension for anemia-specific status colors.
@immutable
class AppStatusColors extends ThemeExtension<AppStatusColors> {
  const AppStatusColors({
    required this.anemia,
    required this.nonAnemia,
    required this.anemiaBackground,
    required this.nonAnemiaBackground,
  });

  final Color anemia;
  final Color nonAnemia;
  final Color anemiaBackground;
  final Color nonAnemiaBackground;

  @override
  AppStatusColors copyWith({
    Color? anemia,
    Color? nonAnemia,
    Color? anemiaBackground,
    Color? nonAnemiaBackground,
  }) {
    return AppStatusColors(
      anemia: anemia ?? this.anemia,
      nonAnemia: nonAnemia ?? this.nonAnemia,
      anemiaBackground: anemiaBackground ?? this.anemiaBackground,
      nonAnemiaBackground: nonAnemiaBackground ?? this.nonAnemiaBackground,
    );
  }

  @override
  AppStatusColors lerp(ThemeExtension<AppStatusColors>? other, double t) {
    if (other is! AppStatusColors) return this;
    return AppStatusColors(
      anemia: Color.lerp(anemia, other.anemia, t)!,
      nonAnemia: Color.lerp(nonAnemia, other.nonAnemia, t)!,
      anemiaBackground: Color.lerp(
        anemiaBackground,
        other.anemiaBackground,
        t,
      )!,
      nonAnemiaBackground: Color.lerp(
        nonAnemiaBackground,
        other.nonAnemiaBackground,
        t,
      )!,
    );
  }
}

@immutable
class AppAccentColors extends ThemeExtension<AppAccentColors> {
  const AppAccentColors({
    required this.rose,
    required this.mint,
    required this.sky,
    required this.lavender,
    required this.butter,
    required this.outline,
    required this.glass,
  });

  final Color rose;
  final Color mint;
  final Color sky;
  final Color lavender;
  final Color butter;
  final Color outline;
  final Color glass;

  @override
  AppAccentColors copyWith({
    Color? rose,
    Color? mint,
    Color? sky,
    Color? lavender,
    Color? butter,
    Color? outline,
    Color? glass,
  }) {
    return AppAccentColors(
      rose: rose ?? this.rose,
      mint: mint ?? this.mint,
      sky: sky ?? this.sky,
      lavender: lavender ?? this.lavender,
      butter: butter ?? this.butter,
      outline: outline ?? this.outline,
      glass: glass ?? this.glass,
    );
  }

  @override
  AppAccentColors lerp(ThemeExtension<AppAccentColors>? other, double t) {
    if (other is! AppAccentColors) return this;
    return AppAccentColors(
      rose: Color.lerp(rose, other.rose, t)!,
      mint: Color.lerp(mint, other.mint, t)!,
      sky: Color.lerp(sky, other.sky, t)!,
      lavender: Color.lerp(lavender, other.lavender, t)!,
      butter: Color.lerp(butter, other.butter, t)!,
      outline: Color.lerp(outline, other.outline, t)!,
      glass: Color.lerp(glass, other.glass, t)!,
    );
  }
}

class AppTheme {
  AppTheme._();

  // ── Brand Colors ──────────────────────────────────────────────────────
  static const Color primary = Color(0xFF0E7C86);
  static const Color secondary = Color(0xFF2563EB);
  static const Color tertiary = Color(0xFFD97706);
  static const Color background = Color(0xFFF6F7F9);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceSoft = Color(0xFFF3F4F6);
  static const Color error = Color(0xFFDC2626);
  static const Color success = Color(0xFF16A34A);
  static const Color textPrimary = Color(0xFF111827);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color outline = Color(0xFFE5E7EB);

  // ── Status Colors ─────────────────────────────────────────────────────
  static const Color anemiaColor = Color(0xFFDC2626);
  static const Color nonAnemiaColor = Color(0xFF16A34A);
  static const Color anemiaBackground = Color(0xFFFEE2E2);
  static const Color nonAnemiaBackground = Color(0xFFDCFCE7);

  // ── Radius Constants ──────────────────────────────────────────────────
  static const double cardRadius = 16.0;
  static const double buttonRadius = 12.0;

  // ── Status Color Extension Instance ───────────────────────────────────
  static const AppStatusColors _statusColors = AppStatusColors(
    anemia: anemiaColor,
    nonAnemia: nonAnemiaColor,
    anemiaBackground: anemiaBackground,
    nonAnemiaBackground: nonAnemiaBackground,
  );

  static const AppAccentColors _accentColors = AppAccentColors(
    rose: Color(0xFFF9FAFB),
    mint: Color(0xFFF3F4F6),
    sky: Color(0xFFEFF6FF),
    lavender: Color(0xFFF8FAFC),
    butter: Color(0xFFFFFBEB),
    outline: outline,
    glass: Color(0xF7FFFFFF),
  );

  static List<BoxShadow> get softShadow => const [
    BoxShadow(color: Color(0x14000000), blurRadius: 3, offset: Offset(0, 1)),
  ];

  // ── Light Theme ───────────────────────────────────────────────────────
  static ThemeData get lightTheme {
    final baseTextTheme = Typography.material2021().black.apply(
      bodyColor: textPrimary,
      displayColor: textPrimary,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,

      // Color scheme
      colorScheme: const ColorScheme.light(
        primary: primary,
        onPrimary: Colors.white,
        secondary: secondary,
        onSecondary: Colors.white,
        surface: surface,
        surfaceContainerHighest: surfaceSoft,
        onSurface: textPrimary,
        error: error,
        onError: Colors.white,
        outline: outline,
      ),

      scaffoldBackgroundColor: background,

      // Text theme
      textTheme: baseTextTheme.copyWith(
        displayLarge: baseTextTheme.displayLarge?.copyWith(color: textPrimary),
        displayMedium: baseTextTheme.displayMedium?.copyWith(
          color: textPrimary,
        ),
        displaySmall: baseTextTheme.displaySmall?.copyWith(color: textPrimary),
        headlineLarge: baseTextTheme.headlineLarge?.copyWith(
          color: textPrimary,
          fontWeight: FontWeight.w700,
        ),
        headlineMedium: baseTextTheme.headlineMedium?.copyWith(
          color: textPrimary,
          fontWeight: FontWeight.w600,
        ),
        headlineSmall: baseTextTheme.headlineSmall?.copyWith(
          color: textPrimary,
          fontWeight: FontWeight.w600,
        ),
        titleLarge: baseTextTheme.titleLarge?.copyWith(
          color: textPrimary,
          fontWeight: FontWeight.w600,
        ),
        titleMedium: baseTextTheme.titleMedium?.copyWith(
          color: textPrimary,
          fontWeight: FontWeight.w500,
        ),
        titleSmall: baseTextTheme.titleSmall?.copyWith(
          color: textSecondary,
          fontWeight: FontWeight.w500,
        ),
        bodyLarge: baseTextTheme.bodyLarge?.copyWith(color: textPrimary),
        bodyMedium: baseTextTheme.bodyMedium?.copyWith(color: textPrimary),
        bodySmall: baseTextTheme.bodySmall?.copyWith(color: textSecondary),
        labelLarge: baseTextTheme.labelLarge?.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
        labelMedium: baseTextTheme.labelMedium?.copyWith(color: textSecondary),
        labelSmall: baseTextTheme.labelSmall?.copyWith(color: textSecondary),
      ),

      // AppBar
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: textPrimary,
        elevation: 0,
        centerTitle: true,
        scrolledUnderElevation: 0,
        titleTextStyle: const TextStyle(
          color: textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
      ),

      // Cards
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardRadius),
          side: const BorderSide(color: outline, width: 1),
        ),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        shadowColor: const Color(0x1A000000),
      ),

      // Elevated buttons
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(buttonRadius),
          ),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),

      // Outlined buttons
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primary,
          side: const BorderSide(color: outline, width: 1.2),
          backgroundColor: Colors.white.withValues(alpha: 0.65),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(buttonRadius),
          ),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),

      // Text buttons
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primary,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),

      // Floating action button
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        elevation: 4,
        shape: CircleBorder(),
      ),

      // Bottom navigation bar
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: Colors.white,
        selectedItemColor: primary,
        unselectedItemColor: textSecondary,
        type: BottomNavigationBarType.fixed,
        selectedLabelStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w400,
        ),
      ),

      // Divider
      dividerTheme: const DividerThemeData(
        color: outline,
        thickness: 1,
        space: 1,
      ),

      // Icon
      iconTheme: const IconThemeData(color: textSecondary, size: 24),

      // Extensions
      extensions: const <ThemeExtension<dynamic>>[_statusColors, _accentColors],
    );
  }
}

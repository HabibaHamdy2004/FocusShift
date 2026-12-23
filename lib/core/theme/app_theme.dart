import 'package:flutter/material.dart';

/// FocusShift visual identity: calm Petrol & Beige palette.
/// - Primary (Petrol): #1F5F6B
/// - Light Background (Beige): #F5EFE3
/// - Light Cards (Cream): #FFFBF4
/// - Dark Background (Dark Petrol): #132326
class AppColors {
  AppColors._();

  // Light Mode — Beige background, Cream cards, Petrol primary
  static const Color lightPrimary = Color(0xFF1F5F6B);
  static const Color lightOnPrimary = Color(0xFFFFFBF4);
  static const Color lightPrimaryContainer = Color(0xFFD6E7EA);
  static const Color lightOnPrimaryContainer = Color(0xFF123940);
  static const Color lightSecondary = Color(0xFF4E6E73);
  static const Color lightOnSecondary = Color(0xFFFFFBF4);
  static const Color lightSecondaryContainer = Color(0xFFEAE2D3);
  static const Color lightOnSecondaryContainer = Color(0xFF233033);
  static const Color lightBackground = Color(0xFFF5EFE3);
  static const Color lightSurface = Color(0xFFFFFBF4);
  static const Color lightSurfaceHighest = Color(0xFFEAE2D3);
  static const Color lightOnSurface = Color(0xFF18272A);
  static const Color lightOnSurfaceVariant = Color(0xFF4E5E61);
  static const Color lightOutline = Color(0xFFC5BEB0);
  static const Color lightOutlineVariant = Color(0xFFDED6C7);
  static const Color lightError = Color(0xFF9E4738);
  static const Color lightBreak = Color(0xFF8C6B47);
  static const Color lightBreakContainer = Color(0xFFEFE4D2);

  // Dark Mode — Dark Petrol background, lifted Petrol cards, Beige text
  static const Color darkPrimary = Color(0xFF6BB2BF);
  static const Color darkOnPrimary = Color(0xFF0E2428);
  static const Color darkPrimaryContainer = Color(0xFF1F5F6B);
  static const Color darkOnPrimaryContainer = Color(0xFFF5EFE3);
  static const Color darkSecondary = Color(0xFFD6CBB8);
  static const Color darkOnSecondary = Color(0xFF1D2729);
  static const Color darkSecondaryContainer = Color(0xFF233A3E);
  static const Color darkOnSecondaryContainer = Color(0xFFF5EFE3);
  static const Color darkBackground = Color(0xFF132326);
  static const Color darkSurface = Color(0xFF1A2F33);
  static const Color darkSurfaceHighest = Color(0xFF243D42);
  static const Color darkOnSurface = Color(0xFFF5EFE3);
  static const Color darkOnSurfaceVariant = Color(0xFFBAC8CA);
  static const Color darkOutline = Color(0xFF355055);
  static const Color darkOutlineVariant = Color(0xFF263E42);
  static const Color darkError = Color(0xFFE29A8B);
  static const Color darkBreak = Color(0xFFD6B892);
  static const Color darkBreakContainer = Color(0xFF2E2A22);

  static Color focusAccent(Brightness b) =>
      b == Brightness.dark ? darkPrimary : lightPrimary;

  static Color breakAccent(Brightness b) =>
      b == Brightness.dark ? darkBreak : lightBreak;

  static Color breakContainer(Brightness b) =>
      b == Brightness.dark ? darkBreakContainer : lightBreakContainer;
}

class AppTheme {
  AppTheme._();

  static ThemeData dark() => _build(
        const ColorScheme(
          brightness: Brightness.dark,
          primary: AppColors.darkPrimary,
          onPrimary: AppColors.darkOnPrimary,
          primaryContainer: AppColors.darkPrimaryContainer,
          onPrimaryContainer: AppColors.darkOnPrimaryContainer,
          secondary: AppColors.darkSecondary,
          onSecondary: AppColors.darkOnSecondary,
          secondaryContainer: AppColors.darkSecondaryContainer,
          onSecondaryContainer: AppColors.darkOnSecondaryContainer,
          error: AppColors.darkError,
          onError: Color(0xFF2C120E),
          surface: AppColors.darkBackground,
          onSurface: AppColors.darkOnSurface,
          onSurfaceVariant: AppColors.darkOnSurfaceVariant,
          outline: AppColors.darkOutline,
          outlineVariant: AppColors.darkOutlineVariant,
          surfaceContainerLowest: Color(0xFF0E1B1E),
          surfaceContainerLow: AppColors.darkSurface,
          surfaceContainer: AppColors.darkSurface,
          surfaceContainerHigh: Color(0xFF1F363B),
          surfaceContainerHighest: AppColors.darkSurfaceHighest,
        ),
        cardColor: AppColors.darkSurface,
        scaffoldBg: AppColors.darkBackground,
      );

  static ThemeData light() => _build(
        const ColorScheme(
          brightness: Brightness.light,
          primary: AppColors.lightPrimary,
          onPrimary: AppColors.lightOnPrimary,
          primaryContainer: AppColors.lightPrimaryContainer,
          onPrimaryContainer: AppColors.lightOnPrimaryContainer,
          secondary: AppColors.lightSecondary,
          onSecondary: AppColors.lightOnSecondary,
          secondaryContainer: AppColors.lightSecondaryContainer,
          onSecondaryContainer: AppColors.lightOnSecondaryContainer,
          error: AppColors.lightError,
          onError: Color(0xFFFFFBF4),
          surface: AppColors.lightBackground,
          onSurface: AppColors.lightOnSurface,
          onSurfaceVariant: AppColors.lightOnSurfaceVariant,
          outline: AppColors.lightOutline,
          outlineVariant: AppColors.lightOutlineVariant,
          surfaceContainerLowest: Color(0xFFFFFDF9),
          surfaceContainerLow: AppColors.lightSurface,
          surfaceContainer: AppColors.lightSurface,
          surfaceContainerHigh: Color(0xFFF0E9DB),
          surfaceContainerHighest: AppColors.lightSurfaceHighest,
        ),
        cardColor: AppColors.lightSurface,
        scaffoldBg: AppColors.lightBackground,
      );

  static ThemeData _build(
    ColorScheme scheme, {
    required Color cardColor,
    required Color scaffoldBg,
  }) {
    final borderRadius = BorderRadius.circular(16);
    final inputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: scheme.outline),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scaffoldBg,
      appBarTheme: AppBarTheme(
        backgroundColor: scaffoldBg,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: cardColor,
        elevation: 0,
        margin: const EdgeInsets.symmetric(vertical: 5),
        shape: RoundedRectangleBorder(
          borderRadius: borderRadius,
          side: BorderSide(color: scheme.outlineVariant, width: 1),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: cardColor,
        indicatorColor: scheme.primaryContainer,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            color: selected ? scheme.primary : scheme.onSurfaceVariant,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? scheme.onPrimaryContainer : scheme.onSurfaceVariant,
          );
        }),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: scheme.primary,
          side: BorderSide(color: scheme.outline),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: scheme.primary),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: scheme.surfaceContainerHighest,
        selectedColor: scheme.primaryContainer,
        side: BorderSide(color: scheme.outlineVariant),
        labelStyle: TextStyle(color: scheme.onSurface),
        secondaryLabelStyle: TextStyle(color: scheme.onPrimaryContainer),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHighest.withValues(alpha: 0.45),
        border: inputBorder,
        enabledBorder: inputBorder,
        focusedBorder: inputBorder.copyWith(
          borderSide: BorderSide(color: scheme.primary, width: 1.6),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: cardColor,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.primary,
        linearTrackColor: scheme.surfaceContainerHighest,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: scheme.surfaceContainerHighest,
        contentTextStyle: TextStyle(color: scheme.onSurface),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return scheme.onPrimary;
          return scheme.onSurfaceVariant;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return scheme.primary;
          return scheme.surfaceContainerHighest;
        }),
      ),
    );
  }
}

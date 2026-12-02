import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_tokens.dart';

/// Tema claro único do app, com a paleta e a tipografia Inter do design system.
abstract final class AppTheme {
  static final ThemeData light = _buildLight();

  static const ColorScheme _colors = ColorScheme(
    brightness: Brightness.light,
    primary: AppPalette.primary,
    onPrimary: AppPalette.onPrimary,
    primaryContainer: AppPalette.primaryContainer,
    onPrimaryContainer: AppPalette.onPrimaryContainer,
    secondary: AppPalette.secondary,
    onSecondary: AppPalette.onSecondary,
    secondaryContainer: AppPalette.secondaryContainer,
    onSecondaryContainer: AppPalette.onSecondaryContainer,
    tertiary: AppPalette.tertiary,
    onTertiary: AppPalette.onTertiary,
    tertiaryContainer: AppPalette.tertiaryContainer,
    onTertiaryContainer: AppPalette.onTertiaryContainer,
    error: AppPalette.error,
    onError: AppPalette.onError,
    errorContainer: AppPalette.errorContainer,
    onErrorContainer: AppPalette.onErrorContainer,
    surface: AppPalette.surface,
    onSurface: AppPalette.onSurface,
    onSurfaceVariant: AppPalette.onSurfaceVariant,
    surfaceContainerLowest: AppPalette.surfaceContainerLowest,
    surfaceContainerLow: AppPalette.surfaceContainerLow,
    surfaceContainer: AppPalette.surfaceContainer,
    surfaceContainerHigh: AppPalette.surfaceContainerHigh,
    surfaceContainerHighest: AppPalette.surfaceContainerHighest,
    outline: AppPalette.outline,
    outlineVariant: AppPalette.outlineVariant,
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    inverseSurface: AppPalette.inverseSurface,
    onInverseSurface: AppPalette.onInverseSurface,
    inversePrimary: AppPalette.inversePrimary,
    surfaceTint: AppPalette.primary,
  );

  static const RoundedRectangleBorder _card = RoundedRectangleBorder(
    borderRadius: AppRadius.containerBorder,
    side: BorderSide(color: AppPalette.outline),
  );

  static const RoundedRectangleBorder _control = RoundedRectangleBorder(
    borderRadius: AppRadius.controlBorder,
  );

  static OutlineInputBorder _inputBorder({
    Color color = AppPalette.outline,
    double width = 1,
  }) {
    return OutlineInputBorder(
      borderRadius: AppRadius.containerBorder,
      borderSide: BorderSide(color: color, width: width),
    );
  }

  static TextTheme _textTheme() {
    final base = TextTheme(
      displaySmall: const TextStyle(
        fontFamily: 'Inter',
        fontSize: 34,
        height: 40 / 34,
        fontWeight: FontWeight.w700,
        letterSpacing: -1,
        color: AppPalette.onSurface,
      ),
      headlineMedium: const TextStyle(
        fontFamily: 'Inter',
        fontSize: 26,
        height: 32 / 26,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.8,
        color: AppPalette.onSurface,
      ),
      titleLarge: const TextStyle(
        fontFamily: 'Inter',
        fontSize: 20,
        height: 26 / 20,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
        color: AppPalette.onSurface,
      ),
      titleMedium: const TextStyle(
        fontFamily: 'Inter',
        fontSize: 16,
        height: 22 / 16,
        fontWeight: FontWeight.w700,
        color: AppPalette.onSurface,
      ),
      bodyLarge: const TextStyle(
        fontFamily: 'Inter',
        fontSize: 14,
        height: 20 / 14,
        fontWeight: FontWeight.w400,
        color: AppPalette.bodyText,
      ),
      bodyMedium: const TextStyle(
        fontFamily: 'Inter',
        fontSize: 13,
        height: 18 / 13,
        fontWeight: FontWeight.w400,
        color: AppPalette.bodyText,
      ),
      bodySmall: const TextStyle(
        fontFamily: 'Inter',
        fontSize: 12,
        height: 16 / 12,
        fontWeight: FontWeight.w400,
        color: AppPalette.bodyText,
      ),
      labelLarge: const TextStyle(
        fontFamily: 'Inter',
        fontSize: 14,
        height: 20 / 14,
        fontWeight: FontWeight.w600,
        color: AppPalette.onSurface,
      ),
      labelMedium: const TextStyle(
        fontFamily: 'Inter',
        fontSize: 12,
        height: 16 / 12,
        fontWeight: FontWeight.w600,
        color: AppPalette.onSurface,
      ),
      labelSmall: const TextStyle(
        fontFamily: 'Inter',
        fontSize: 11,
        height: 14 / 11,
        fontWeight: FontWeight.w600,
        color: AppPalette.onSurfaceVariant,
      ),
    );
    // Inter via google_fonts (já presente no pubspec), mantendo tamanhos e pesos.
    return GoogleFonts.interTextTheme(base);
  }

  static ThemeData _buildLight() {
    final textTheme = _textTheme();

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: _colors,
      scaffoldBackgroundColor: AppPalette.scaffold,
      textTheme: textTheme,
      visualDensity: VisualDensity.standard,
      splashFactory: InkSparkle.splashFactory,
      appBarTheme: AppBarTheme(
        backgroundColor: AppPalette.scaffold,
        foregroundColor: AppPalette.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
      ),
      cardTheme: CardThemeData(
        color: AppPalette.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: _card,
      ),
      dividerTheme: const DividerThemeData(
        color: AppPalette.outline,
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppPalette.surfaceContainer,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.md,
        ),
        hintStyle: textTheme.bodyLarge?.copyWith(
          color: AppPalette.onSurfaceVariant,
        ),
        labelStyle: textTheme.bodyMedium?.copyWith(
          color: AppPalette.onSurfaceVariant,
        ),
        border: _inputBorder(),
        enabledBorder: _inputBorder(),
        disabledBorder: _inputBorder(color: AppPalette.outlineVariant),
        focusedBorder: _inputBorder(color: AppPalette.primary, width: 2),
        errorBorder: _inputBorder(color: AppPalette.error),
        focusedErrorBorder: _inputBorder(color: AppPalette.error, width: 2),
        errorStyle: textTheme.bodySmall?.copyWith(color: AppPalette.error),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, AppSpacing.minTapTarget),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
          shape: _control,
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, AppSpacing.minTapTarget),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
          foregroundColor: AppPalette.primary,
          side: const BorderSide(color: AppPalette.outline),
          shape: _control,
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(0, AppSpacing.minTapTarget),
          foregroundColor: AppPalette.primary,
          shape: _control,
          textStyle: textTheme.labelMedium,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size.square(AppSpacing.minTapTarget),
          foregroundColor: AppPalette.onSurface,
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppPalette.surfaceContainer,
        selectedColor: AppPalette.primaryContainer,
        side: const BorderSide(color: AppPalette.outline),
        shape: const StadiumBorder(),
        labelStyle: textTheme.labelMedium,
        secondaryLabelStyle: textTheme.labelMedium?.copyWith(
          color: AppPalette.onPrimaryContainer,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppPalette.primary,
        linearTrackColor: AppPalette.progressTrack,
        linearMinHeight: 5,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppPalette.inverseSurface,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: AppPalette.onInverseSurface,
        ),
        shape: _control,
        insetPadding: const EdgeInsets.all(AppSpacing.lg),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppPalette.surface,
        elevation: 0,
        shape: _card,
        titleTextStyle: textTheme.titleLarge,
        contentTextStyle: textTheme.bodyLarge,
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppPalette.surface,
        elevation: 0,
        showDragHandle: true,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.container),
          ),
        ),
      ),
      listTileTheme: const ListTileThemeData(
        iconColor: AppPalette.onSurfaceVariant,
        textColor: AppPalette.onSurface,
        minVerticalPadding: AppSpacing.inline,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: AppPalette.primary,
        selectionColor: AppPalette.primary.withValues(alpha: 0.18),
        selectionHandleColor: AppPalette.primary,
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
          TargetPlatform.iOS: ZoomPageTransitionsBuilder(),
        },
      ),
    );
  }
}

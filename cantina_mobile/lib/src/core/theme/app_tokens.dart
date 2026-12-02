import 'package:flutter/material.dart';

/// Tokens de cor do design system (Figma `PI5 - Cantina Facil`, tema claro).
/// Nenhuma cor deve ser escrita fora deste arquivo ou de [CantinaColors].
abstract final class AppPalette {
  // Marca / primário
  static const Color primary = Color(0xFF63191C);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color primaryContainer = Color(0xFFF5E5D6);
  static const Color onPrimaryContainer = Color(0xFF351719);

  // Secundário (texto de apoio)
  static const Color secondary = Color(0xFF594039);
  static const Color onSecondary = Color(0xFFFFFFFF);
  static const Color secondaryContainer = Color(0xFFF5E5D6);
  static const Color onSecondaryContainer = Color(0xFF422924);

  // Acento / progresso
  static const Color tertiary = Color(0xFFB4863B);
  static const Color onTertiary = Color(0xFF351719);
  static const Color tertiaryContainer = Color(0xFFEBD9B7);
  static const Color onTertiaryContainer = Color(0xFF422924);

  // Erro / alerta de saldo baixo
  static const Color error = Color(0xFF832C22);
  static const Color onError = Color(0xFFFFFFFF);
  static const Color errorContainer = Color(0xFFF2DEDA);
  static const Color onErrorContainer = Color(0xFF4A1410);

  // Superfícies
  static const Color scaffold = Color(0xFFF3E8D5);
  static const Color surface = Color(0xFFFFFCF6);
  static const Color surfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color surfaceContainerLow = Color(0xFFFAF5EC);
  static const Color surfaceContainer = Color(0xFFF6EFE3);
  static const Color surfaceContainerHigh = Color(0xFFF5E5D6);
  static const Color surfaceContainerHighest = Color(0xFFEBD9B7);

  // Texto / contorno
  static const Color onSurface = Color(0xFF351719);
  static const Color onSurfaceVariant = Color(0xFF594039);
  static const Color bodyText = Color(0xFF422924);
  static const Color outline = Color(0xFFDFD1BB);
  static const Color outlineVariant = Color(0xFFEADFCB);

  // Estados semânticos
  static const Color success = Color(0xFF376B50);
  static const Color onSuccess = Color(0xFFFFFFFF);
  static const Color successContainer = Color(0xFFE8EFE4);
  static const Color onSuccessContainer = Color(0xFF1F3B2C);
  static const Color progressTrack = Color(0xFFEBD9B7);

  // Utilitários
  static const Color inverseSurface = Color(0xFF351719);
  static const Color onInverseSurface = Color(0xFFFFFCF6);
  static const Color inversePrimary = Color(0xFFF0B9B4);
}

/// Espaçamento do design.
abstract final class AppSpacing {
  static const double screen = 20;
  static const double section = 24;
  static const double card = 16;
  static const double inline = 12;
  static const double inlineLarge = 14;
  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;

  /// Alvo mínimo de toque (48dp).
  static const double minTapTarget = 48;
}

/// Raios de canto do design.
abstract final class AppRadius {
  /// Botões, ícones e thumbs.
  static const double control = 10;

  /// Cards, inputs e topo da barra inferior.
  static const double container = 16;

  /// Chips e pills.
  static const double pill = 100;

  static const BorderRadius controlBorder =
      BorderRadius.all(Radius.circular(control));
  static const BorderRadius containerBorder =
      BorderRadius.all(Radius.circular(container));
  static const BorderRadius pillBorder =
      BorderRadius.all(Radius.circular(pill));
}

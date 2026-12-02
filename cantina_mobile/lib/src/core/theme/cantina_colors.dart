import 'package:flutter/material.dart';

import 'app_tokens.dart';

/// Nomes usados pelas telas, mapeados para os tokens do design system.
/// Mantidos para não quebrar referências; a fonte da verdade é [AppPalette].
abstract final class CantinaColors {
  // Fundos e superfícies
  static const creme = AppPalette.scaffold;
  static const fundo = AppPalette.scaffold;
  static const branco = AppPalette.surfaceContainerLowest;
  static const cardCreme = AppPalette.surface;
  static const campoLogin = AppPalette.surfaceContainer;
  static const campoCreme = AppPalette.surfaceContainer;
  static const bordaSutil = AppPalette.outline;

  // Textos
  static const textoPrincipal = AppPalette.onSurface;
  static const textoSecundario = AppPalette.onSurfaceVariant;
  static const ink = textoPrincipal;
  static const cinza = textoSecundario;

  // Marca e estados
  static const vinho = AppPalette.primary;
  static const bege = AppPalette.primaryContainer;
  static const trilho = AppPalette.progressTrack;
  static const salmao = AppPalette.errorContainer;
  static const erro = AppPalette.error;
  static const verdeFundo = AppPalette.successContainer;
  static const verdeTexto = AppPalette.success;

  // Toldo listrado (identidade da cantina)
  static const vermelhoToldo = Color(0xFFA11C22);
  static const toldoTerracota = Color(0xFF8F1D0E);
  static const toldoAmarelo = Color(0xFFF0A517);
  static const toldoMarrom = Color(0xFF590E07);
  static const sombraTerracota = Color(0xFF5A1006);
  static const sombraAmarelo = Color(0xFFC9850B);
  static const sombraMarrom = Color(0xFF380703);
}

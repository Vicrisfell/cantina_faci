import 'package:flutter/material.dart';

abstract final class CantinaColors {
  // Fundos (claros)
  static const creme = Color(0xFFF7F2E7); // fundo das telas (scaffold)
  static const fundo = creme;
  static const branco = Color(0xFFFFFFFF);
  static const cardCreme = Color(0xFFFDFBF7); // cards, inputs e modais
  static const campoLogin = cardCreme;
  static const campoCreme = cardCreme;
  static const bordaSutil = Color(0xFFE6DEC8);

  // Textos (alto contraste sobre o creme)
  static const textoPrincipal = Color(0xFF2C1E18);
  static const textoSecundario = Color(0xFF4A3525);
  static const ink = textoPrincipal;
  static const cinza = textoSecundario;

  // Marca
  static const vinho = Color(0xFF66141A);
  static const vermelhoToldo = Color(0xFFA11C22);
  static const bege = Color(0xFFEFE2C6); // seleção suave
  static const trilho = Color(0xFFE6DCCB);
  static const salmao = Color(0xFFF6D5CF);
  static const verdeFundo = Color(0xFFDFF3E4);
  static const verdeTexto = Color(0xFF1E6B3A);

  // Toldo listrado
  static const toldoTerracota = Color(0xFF8F1D0E);
  static const toldoAmarelo = Color(0xFFF0A517);
  static const toldoMarrom = Color(0xFF590E07);
  static const sombraTerracota = Color(0xFF5A1006);
  static const sombraAmarelo = Color(0xFFC9850B);
  static const sombraMarrom = Color(0xFF380703);
}

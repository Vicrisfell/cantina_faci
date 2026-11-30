import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/cantina_colors.dart';

/// Toldo listrado da cantina. A quantidade de listras acompanha a largura da
/// tela, então não há overflow em nenhum tamanho.
class CantinaAwningHeader extends StatelessWidget {
  const CantinaAwningHeader({super.key, this.altura = 44});

  final double altura;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: altura,
      child: const CustomPaint(painter: _AwningPainter()),
    );
  }
}

class _AwningPainter extends CustomPainter {
  const _AwningPainter();

  static const _cores = [
    CantinaColors.toldoTerracota,
    CantinaColors.toldoAmarelo,
    CantinaColors.toldoMarrom,
  ];
  static const _sombras = [
    CantinaColors.sombraTerracota,
    CantinaColors.sombraAmarelo,
    CantinaColors.sombraMarrom,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final largura = size.width;
    final altura = size.height;

    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = CantinaColors.creme,
    );

    // Uma listra a cada ~40px, com no mínimo 6.
    final listras = math.max(6, (largura / 40).round());
    final w = largura / listras;
    final raio = math.min(w / 2, altura * 0.42);
    final corpo = altura - raio;

    for (var i = 0; i < listras; i++) {
      final esquerda = i * w;
      final cor = _cores[i % _cores.length];
      final sombra = _sombras[i % _sombras.length];
      final arco = Rect.fromCircle(
        center: Offset(esquerda + w / 2, corpo),
        radius: raio,
      );

      canvas.drawRect(
        Rect.fromLTWH(esquerda, 0, w, corpo),
        Paint()..color = cor,
      );
      canvas.drawPath(
        Path()
          ..addArc(arco, 0, math.pi)
          ..close(),
        Paint()..color = cor,
      );
      // Faixa de sombra na dobra da listra
      canvas.drawArc(
        arco,
        0,
        math.pi,
        false,
        Paint()
          ..color = sombra
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.max(1.2, altura * 0.05),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _AwningPainter oldDelegate) => false;
}

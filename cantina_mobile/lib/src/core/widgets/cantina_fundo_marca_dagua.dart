import 'package:flutter/material.dart';

/// Logo da cantina como marca d'água, atrás do conteúdo.
/// Não recebe toques (IgnorePointer) e fica com baixa opacidade para não atrapalhar a leitura.
class CantinaFundoMarcaDagua extends StatelessWidget {
  const CantinaFundoMarcaDagua({
    super.key,
    required this.child,
    this.tamanho = 260,
    this.opacidade = 0.07,
  });

  final Widget child;
  final double tamanho;
  final double opacidade;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        IgnorePointer(
          child: Center(
            child: Opacity(
              opacity: opacidade,
              child: Image.asset(
                'assets/images/logo_cantina_facil.png',
                width: tamanho,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

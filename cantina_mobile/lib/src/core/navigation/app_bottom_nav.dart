import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';

/// Item da barra inferior. Pode ser uma aba (navegação) ou uma ação (ex.: Finalizar Venda).
class AppNavItem {
  const AppNavItem({
    required this.icone,
    required this.iconeAtivo,
    required this.rotulo,
    required this.onTap,
    this.selecionado = false,
    this.acao = false,
  });

  final IconData icone;
  final IconData iconeAtivo;
  final String rotulo;
  final VoidCallback onTap;
  final bool selecionado;
  final bool acao;
}

/// Barra inferior reutilizável. Os itens são definidos pela tela ativa,
/// então a barra muda conforme o contexto (área do responsável, PDV, histórico).
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({super.key, required this.itens});

  final List<AppNavItem> itens;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppPalette.surface,
        border: Border(top: BorderSide(color: AppPalette.outline)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          child: Row(
            children: [
              for (final item in itens)
                Expanded(child: _ItemNav(item: item)),
            ],
          ),
        ),
      ),
    );
  }
}

class _ItemNav extends StatelessWidget {
  const _ItemNav({required this.item});

  final AppNavItem item;

  @override
  Widget build(BuildContext context) {
    final destaque = item.selecionado || item.acao;
    final cor = destaque ? AppPalette.primary : AppPalette.onSurfaceVariant;
    final estilo = Theme.of(context).textTheme.labelSmall?.copyWith(
          color: cor,
          fontWeight: item.selecionado || item.acao
              ? FontWeight.w700
              : FontWeight.w600,
        );

    return InkWell(
      borderRadius: AppRadius.containerBorder,
      onTap: item.onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: item.selecionado
                    ? AppPalette.primaryContainer
                    : Colors.transparent,
                borderRadius: AppRadius.pillBorder,
              ),
              child: Icon(
                item.selecionado ? item.iconeAtivo : item.icone,
                size: 22,
                color: cor,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              item.rotulo,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: estilo,
            ),
          ],
        ),
      ),
    );
  }
}

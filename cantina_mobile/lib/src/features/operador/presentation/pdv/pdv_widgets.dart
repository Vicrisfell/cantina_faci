import 'package:flutter/material.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/operador_models.dart';

/// Seção com título, usada nas três áreas do PDV (aluno, produtos, carrinho).
class SecaoPdv extends StatelessWidget {
  const SecaoPdv({super.key, required this.titulo, required this.child});

  final String titulo;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.card),
      decoration: BoxDecoration(
        color: AppPalette.surface,
        borderRadius: AppRadius.containerBorder,
        border: Border.all(color: AppPalette.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(titulo, style: tema.titleMedium),
          const SizedBox(height: AppSpacing.inline),
          child,
        ],
      ),
    );
  }
}

/// Campo de busca (aluno e produto).
class CampoBuscaPdv extends StatelessWidget {
  const CampoBuscaPdv({
    super.key,
    required this.controller,
    required this.hint,
    this.onChanged,
  });

  final TextEditingController controller;
  final String hint;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: const Icon(Icons.search, color: AppPalette.onSurfaceVariant),
      ),
    );
  }
}

/// Card do aluno selecionado, com saldo em tempo real e botão de troca.
class CardAlunoPdv extends StatelessWidget {
  const CardAlunoPdv({
    super.key,
    required this.aluno,
    required this.total,
    required this.saldoInsuficiente,
    required this.onTrocar,
  });

  final AlunoVenda aluno;
  final double total;
  final bool saldoInsuficiente;
  final VoidCallback onTrocar;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;
    final cor = saldoInsuficiente ? AppPalette.error : AppPalette.primary;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.card),
      decoration: BoxDecoration(
        color: saldoInsuficiente
            ? AppPalette.errorContainer
            : AppPalette.primaryContainer,
        borderRadius: AppRadius.containerBorder,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(aluno.nome, style: tema.titleMedium),
          const SizedBox(height: AppSpacing.xxs),
          Text(aluno.serie, style: tema.bodyMedium),
          const SizedBox(height: AppSpacing.inline),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Saldo atual', style: tema.labelSmall),
                    Text(
                      formatReais(aluno.saldo),
                      style: tema.titleLarge?.copyWith(color: cor),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('Após a venda', style: tema.labelSmall),
                  Text(
                    formatReais(aluno.saldo - total),
                    style: tema.titleMedium?.copyWith(color: cor),
                  ),
                ],
              ),
            ],
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: onTrocar,
              icon: const Icon(Icons.swap_horiz),
              label: const Text('Trocar Aluno'),
            ),
          ),
        ],
      ),
    );
  }
}

/// Linha de produto com seletor de quantidade (-/+) limitado ao estoque.
class ProdutoPdvTile extends StatelessWidget {
  const ProdutoPdvTile({
    super.key,
    required this.produto,
    required this.quantidade,
    required this.onMenos,
    required this.onMais,
  });

  final ProdutoVenda produto;
  final int quantidade;
  final VoidCallback onMenos;
  final VoidCallback onMais;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;
    final semEstoque = produto.estoque <= 0;
    final noLimite = quantidade >= produto.estoque.floor();
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: quantidade > 0
            ? AppPalette.primaryContainer
            : AppPalette.surfaceContainerLowest,
        borderRadius: AppRadius.controlBorder,
        border: Border.all(
          color: quantidade > 0 ? AppPalette.primary : AppPalette.outline,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(produto.nome, style: tema.titleMedium),
                Text(
                  '${formatReais(produto.preco)} · Estoque: '
                  '${formatQuantidadeCurta(produto.estoque)}',
                  style: tema.bodySmall,
                ),
              ],
            ),
          ),
          if (quantidade == 0)
            OutlinedButton(
              onPressed: semEstoque ? null : onMais,
              child: const Text('Adicionar'),
            )
          else
            SeletorQuantidadePdv(
              valor: quantidade,
              onMenos: onMenos,
              onMais: noLimite ? null : onMais,
            ),
        ],
      ),
    );
  }
}

/// Seletor de quantidade `-  1  +`.
class SeletorQuantidadePdv extends StatelessWidget {
  const SeletorQuantidadePdv({
    super.key,
    required this.valor,
    required this.onMenos,
    this.onMais,
  });

  final int valor;
  final VoidCallback onMenos;
  final VoidCallback? onMais;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton.outlined(
          tooltip: 'Diminuir',
          icon: const Icon(Icons.remove),
          onPressed: onMenos,
        ),
        SizedBox(
          width: 36,
          child: Text(
            '$valor',
            textAlign: TextAlign.center,
            style: tema.titleMedium,
          ),
        ),
        IconButton.outlined(
          tooltip: 'Aumentar',
          icon: const Icon(Icons.add),
          onPressed: onMais,
        ),
      ],
    );
  }
}

/// Itens do carrinho com subtotal e total.
class ResumoCarrinhoPdv extends StatelessWidget {
  const ResumoCarrinhoPdv({super.key, required this.itens, required this.total});

  final List<ItemCarrinho> itens;
  final double total;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;
    if (itens.isEmpty) {
      return Text('Nenhum produto no carrinho.', style: tema.bodyMedium);
    }
    return Column(
      children: [
        for (final item in itens)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '${item.quantidade} × ${item.produto.nome}',
                    style: tema.bodyLarge,
                  ),
                ),
                Text(formatReais(item.subtotal), style: tema.labelLarge),
              ],
            ),
          ),
        const Divider(height: AppSpacing.xl),
        Row(
          children: [
            Expanded(child: Text('Total', style: tema.titleMedium)),
            Text(
              formatReais(total),
              style: tema.titleLarge?.copyWith(color: AppPalette.primary),
            ),
          ],
        ),
      ],
    );
  }
}

/// Forma de pagamento fixa: única forma do sistema (débito no saldo do aluno).
class CardPagamentoCredito extends StatelessWidget {
  const CardPagamentoCredito({super.key});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.card),
      decoration: BoxDecoration(
        color: AppPalette.primaryContainer,
        borderRadius: AppRadius.containerBorder,
        border: Border.all(color: AppPalette.primary, width: 1.5),
      ),
      child: Row(
        children: [
          const Icon(Icons.account_balance_wallet, color: AppPalette.primary),
          const SizedBox(width: AppSpacing.inline),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Crédito em carteira', style: tema.titleMedium),
                Text(
                  'Débito automático no saldo do aluno',
                  style: tema.bodyMedium,
                ),
              ],
            ),
          ),
          const Icon(Icons.check_circle, color: AppPalette.primary),
        ],
      ),
    );
  }
}

/// Aviso de situação (falta de aluno, saldo insuficiente).
class AvisoPdv extends StatelessWidget {
  const AvisoPdv({super.key, required this.mensagem, this.erro = false});

  final String mensagem;
  final bool erro;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.inline),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: erro ? AppPalette.errorContainer : AppPalette.surfaceContainer,
        borderRadius: AppRadius.controlBorder,
      ),
      child: Row(
        children: [
          Icon(
            erro ? Icons.error_outline : Icons.info_outline,
            color: erro ? AppPalette.error : AppPalette.onSurfaceVariant,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              mensagem,
              style: tema.bodyMedium?.copyWith(
                color: erro ? AppPalette.error : AppPalette.onSurface,
                fontWeight: erro ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Botão de conclusão da venda.
class BotaoFinalizarPdv extends StatelessWidget {
  const BotaoFinalizarPdv({
    super.key,
    required this.label,
    required this.enabled,
    required this.onPressed,
  });

  final String label;
  final bool enabled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: FilledButton(
        onPressed: enabled ? onPressed : null,
        child: Text(label),
      ),
    );
  }
}

/// Selo verde mostrado quando o saldo do aluno cobre o total do carrinho.
class SeloSaldoOkPdv extends StatelessWidget {
  const SeloSaldoOkPdv({super.key});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.inline),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppPalette.successContainer,
        borderRadius: AppRadius.controlBorder,
      ),
      child: Row(
        children: [
          const Icon(Icons.verified, color: AppPalette.success),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              'Saldo suficiente para pagar com crédito',
              style: tema.bodyMedium?.copyWith(
                color: AppPalette.success,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

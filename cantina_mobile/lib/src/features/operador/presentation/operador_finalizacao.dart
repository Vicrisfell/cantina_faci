import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/cantina_colors.dart';
import '../../../core/utils/formatters.dart';
import '../data/operador_repository.dart';
import 'operador_state.dart';
import 'pdv/pdv_providers.dart';
import 'widgets/operador_widgets.dart';

/// Finaliza a venda do PDV. Usada pela barra inferior, pela folha de carrinho e pela tela do PDV.
/// Valida tudo antes de chamar a RPC `registrar_venda`; erros mostram a mensagem exata.
Future<void> finalizarVendaPdv(BuildContext context, WidgetRef ref) async {
  final venda = ref.read(vendaProvider);
  final unidadeId = ref.read(unidadeAtivaIdProvider);
  final aluno = ref.read(alunoSelecionadoAtualProvider);

  if (venda.enviando) return;
  if (unidadeId == null) {
    mostrarSnack(context, 'Nenhuma unidade ativa. Escolha a unidade no menu (≡).');
    return;
  }
  if (aluno == null) {
    mostrarSnack(context, 'Selecione um aluno para concluir a venda.');
    return;
  }
  if (venda.itens.isEmpty) {
    mostrarSnack(context, 'Adicione pelo menos 1 produto.');
    return;
  }
  if (aluno.saldo - venda.total < 0) {
    mostrarSnack(context, 'Saldo da carteira insuficiente para concluir esta compra.');
    return;
  }
  for (final item in venda.lista) {
    if (item.quantidade > item.produto.estoque) {
      mostrarSnack(
        context,
        'Estoque insuficiente de ${item.produto.nome}: disponível '
        '${formatQuantidadeCurta(item.produto.estoque)}.',
      );
      return;
    }
  }

  final novoSaldo = aluno.saldo - venda.total;
  final notifier = ref.read(vendaProvider.notifier);
  notifier.setEnviando(true);
  try {
    final idVenda = await ref.read(operadorRepositoryProvider).registrarVenda(
          unidadeId: unidadeId,
          idAluno: aluno.idAluno,
          itens: venda.lista,
        );
    notifier.limpar();
    ref.invalidate(catalogoProvider);
    ref.invalidate(historicoVendasProvider);
    if (!context.mounted) return;

    final curto = idVenda.length > 8 ? idVenda.substring(0, 8) : idVenda;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.check_circle, color: CantinaColors.vinho, size: 40),
        title: const Text('Venda concluída'),
        content: Text(
          'Venda nº $curto paga.\n'
          'Novo saldo de ${aluno.nome}: ${formatReais(novoSaldo)}',
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Nova Venda'),
          ),
        ],
      ),
    );
    if (context.mounted) GoRouter.of(context).go('/inicio');
  } catch (erro, pilha) {
    debugPrint('Falha ao registrar venda: $erro\n$pilha');
    notifier.setEnviando(false);
    if (context.mounted) {
      mostrarSnack(context, 'Venda não concluída. ${detalheErroOperador(erro)}');
    }
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/theme/cantina_colors.dart';
import '../../../core/utils/formatters.dart';
import '../data/operador_repository.dart';
import '../domain/operador_models.dart';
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

  // Valores da venda capturados antes de qualquer recarga de dados.
  final nomeAluno = aluno.nome;
  final saldoAnterior = aluno.saldo;
  final totalVenda = venda.total;
  const metodo = MetodoPagamento.carteira;

  final notifier = ref.read(vendaProvider.notifier);
  notifier.setEnviando(true);
  try {
    final idVenda = await ref.read(operadorRepositoryProvider).registrarVenda(
          unidadeId: unidadeId,
          idAluno: aluno.idAluno,
          itens: venda.lista,
        );
    if (!context.mounted) {
      notifier.limpar();
      return;
    }

    // Recarrega alunos/saldos, produtos/estoque e histórico da unidade e lê o
    // saldo real do aluno no banco. Se a leitura falhar, usa o saldo calculado.
    invalidarDadosOperador(ref);
    var novoSaldo = saldoAnterior - totalVenda;
    try {
      final catalogo = await ref.read(catalogoProvider.future);
      for (final a in catalogo.alunos) {
        if (a.idAluno == aluno.idAluno) {
          novoSaldo = a.saldo;
          break;
        }
      }
    } catch (erro) {
      debugPrint('Venda registrada, mas o saldo não foi recarregado: $erro');
    }
    if (!context.mounted) {
      notifier.limpar();
      return;
    }

    await _mostrarResumoVenda(
      context,
      idVenda: idVenda,
      nomeAluno: nomeAluno,
      metodo: metodo,
      total: totalVenda,
      saldoAnterior: saldoAnterior,
      novoSaldo: novoSaldo,
    );

    // "Concluir": limpa carrinho e aluno e volta ao início.
    notifier.limpar();
    if (context.mounted) GoRouter.of(context).go('/inicio');
  } catch (erro, pilha) {
    debugPrint('Falha ao registrar venda: $erro\n$pilha');
    notifier.setEnviando(false);
    if (context.mounted) {
      mostrarSnack(context, 'Venda não concluída. ${detalheErroOperador(erro)}');
    }
  }
}

/// Confirmação imediata pós-venda. Só fecha pelo botão "Concluir".
Future<void> _mostrarResumoVenda(
  BuildContext context, {
  required String idVenda,
  required String nomeAluno,
  required MetodoPagamento metodo,
  required double total,
  required double saldoAnterior,
  required double novoSaldo,
}) {
  final curto = idVenda.length > 8 ? idVenda.substring(0, 8) : idVenda;
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) {
      final tema = Theme.of(ctx).textTheme;
      Widget linha(String rotulo, String valor, {bool destaque = false}) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  rotulo,
                  style: tema.bodyMedium?.copyWith(color: CantinaColors.cinza),
                ),
              ),
              const SizedBox(width: 12),
              Flexible(
                child: Text(
                  valor,
                  textAlign: TextAlign.end,
                  style: (destaque ? tema.titleMedium : tema.bodyMedium)
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
        );
      }

      return PopScope(
        canPop: false,
        child: AlertDialog(
          icon: const Icon(Icons.check_circle, color: AppPalette.success, size: 48),
          title: const Text('Venda concluída!', textAlign: TextAlign.center),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                linha('Aluno', nomeAluno),
                linha('Pagamento', metodo.rotulo),
                linha('Venda nº', curto),
                const Divider(height: 24),
                linha('Total da compra', formatReais(total), destaque: true),
                linha('Saldo anterior', formatReais(saldoAnterior)),
                linha(
                  'Saldo atual',
                  formatReais(novoSaldo),
                  destaque: true,
                ),
              ],
            ),
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Concluir'),
            ),
          ],
        ),
      );
    },
  );
}

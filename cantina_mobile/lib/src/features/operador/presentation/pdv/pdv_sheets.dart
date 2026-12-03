import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/formatters.dart';
import '../../data/operador_repository.dart';
import '../../domain/operador_models.dart';
import '../operador_finalizacao.dart';
import '../operador_state.dart';
import 'pdv_providers.dart';
import 'pdv_widgets.dart';

/// Folha para trocar o aluno (ação "Trocar Aluno" da barra inferior).
Future<void> mostrarTrocarAluno(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (_) => const _SheetTrocarAluno(),
  );
}

/// Folha com o carrinho e o botão de finalizar (ação "Carrinho" da barra inferior).
Future<void> mostrarCarrinho(BuildContext context, WidgetRef ref) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (_) => _SheetCarrinho(parentContext: context, parentRef: ref),
  );
}

class _SheetTrocarAluno extends ConsumerStatefulWidget {
  const _SheetTrocarAluno();

  @override
  ConsumerState<_SheetTrocarAluno> createState() => _SheetTrocarAlunoState();
}

class _SheetTrocarAlunoState extends ConsumerState<_SheetTrocarAluno> {
  final _busca = TextEditingController();

  @override
  void dispose() {
    _busca.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final catalogo = ref.watch(catalogoProvider).value;
    final termo = _busca.text.trim().toLowerCase();
    final alunos = (catalogo?.alunos ?? const <AlunoVenda>[])
        .where((a) => termo.isEmpty || a.nome.toLowerCase().contains(termo))
        .toList();
    final altura = MediaQuery.sizeOf(context).height * 0.6;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.screen,
        AppSpacing.sm,
        AppSpacing.screen,
        AppSpacing.screen + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Trocar aluno',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.inline),
          CampoBuscaPdv(
            controller: _busca,
            hint: 'Buscar por nome ou matrícula',
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: AppSpacing.inline),
          SizedBox(
            height: altura,
            child: alunos.isEmpty
                ? const Center(child: Text('Nenhum aluno encontrado.'))
                : ListView.separated(
                    itemCount: alunos.length,
                    separatorBuilder: (_, _) =>
                        const Divider(height: 1, color: AppPalette.outline),
                    itemBuilder: (_, i) {
                      final a = alunos[i];
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(a.nome),
                        subtitle: Text(a.serie),
                        trailing: Text(formatReais(a.saldo)),
                        onTap: () {
                          ref.read(vendaProvider.notifier).selecionarAluno(a);
                          Navigator.of(context).pop();
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _SheetCarrinho extends ConsumerWidget {
  const _SheetCarrinho({required this.parentContext, required this.parentRef});

  /// Contexto e ref da tela pai, usados para finalizar após fechar a folha.
  final BuildContext parentContext;
  final WidgetRef parentRef;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final venda = ref.watch(vendaProvider);
    final aluno = ref.watch(alunoSelecionadoAtualProvider);
    final saldoInsuficiente = ref.watch(pdvSaldoInsuficienteProvider);
    final podeFinalizar = ref.watch(pdvPodeFinalizarProvider);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.screen,
        AppSpacing.sm,
        AppSpacing.screen,
        AppSpacing.screen + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            aluno == null ? 'Carrinho' : 'Carrinho · ${aluno.nome}',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.inline),
          ResumoCarrinhoPdv(itens: venda.lista, total: venda.total),
          const SizedBox(height: AppSpacing.inline),
          if (aluno == null)
            const AvisoPdv(mensagem: 'Selecione um aluno para concluir a venda.'),
          if (saldoInsuficiente)
            const AvisoPdv(
              mensagem: 'Saldo da carteira insuficiente para concluir esta compra.',
              erro: true,
            ),
          BotaoFinalizarPdv(
            label: 'Finalizar venda · ${formatReais(venda.total)}',
            enabled: podeFinalizar,
            onPressed: () {
              Navigator.of(context).pop();
              finalizarVendaPdv(parentContext, parentRef);
            },
          ),
        ],
      ),
    );
  }
}

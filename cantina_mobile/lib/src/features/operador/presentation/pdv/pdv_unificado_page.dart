import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/formatters.dart';
import '../../data/operador_repository.dart';
import '../../domain/operador_models.dart';
import '../operador_finalizacao.dart';
import '../operador_state.dart';
import '../widgets/operador_widgets.dart';
import 'pdv_providers.dart';
import 'pdv_widgets.dart';

/// PDV em fluxo contínuo: aluno, produtos, carrinho e pagamento na mesma tela.
class PdvUnificadoPage extends ConsumerStatefulWidget {
  const PdvUnificadoPage({super.key});

  @override
  ConsumerState<PdvUnificadoPage> createState() => _PdvUnificadoPageState();
}

class _PdvUnificadoPageState extends ConsumerState<PdvUnificadoPage> {
  final _buscaAluno = TextEditingController();
  final _buscaProduto = TextEditingController();

  @override
  void dispose() {
    _buscaAluno.dispose();
    _buscaProduto.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final catalogo = ref.watch(catalogoProvider);
    return catalogo.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, _) => ErroOperador(
        onTentar: () => ref.invalidate(catalogoProvider),
      ),
      data: _conteudo,
    );
  }

  Widget _conteudo(Catalogo cat) {
    final venda = ref.watch(vendaProvider);
    final aluno = ref.watch(alunoSelecionadoAtualProvider);
    final saldoInsuficiente = ref.watch(pdvSaldoInsuficienteProvider);
    final podeFinalizar = ref.watch(pdvPodeFinalizarProvider);
    final notifier = ref.read(vendaProvider.notifier);

    final termoAluno = _buscaAluno.text.trim().toLowerCase();
    final alunosEncontrados = aluno != null || termoAluno.isEmpty
        ? const <AlunoVenda>[]
        : cat.alunos
            .where((a) => a.nome.toLowerCase().contains(termoAluno))
            .take(6)
            .toList();

    final termoProduto = _buscaProduto.text.trim().toLowerCase();
    final produtos = cat.produtos
        .where((p) => termoProduto.isEmpty || p.nome.toLowerCase().contains(termoProduto))
        .toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screen,
        AppSpacing.md,
        AppSpacing.screen,
        AppSpacing.section,
      ),
      children: [
        const TituloEtapa(
          titulo: 'Nova venda',
          subtitulo: 'Escolha o aluno, adicione os produtos e finalize.',
        ),
        const SizedBox(height: AppSpacing.lg),
        SecaoPdv(
          titulo: '1. Aluno',
          child: aluno == null
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CampoBuscaPdv(
                      controller: _buscaAluno,
                      hint: 'Buscar por nome ou matrícula',
                      onChanged: (_) => setState(() {}),
                    ),
                    for (final a in alunosEncontrados)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(a.nome),
                        subtitle: Text(a.serie),
                        trailing: Text(formatReais(a.saldo)),
                        onTap: () {
                          notifier.selecionarAluno(a);
                          _buscaAluno.clear();
                          setState(() {});
                        },
                      ),
                    if (termoAluno.isNotEmpty && alunosEncontrados.isEmpty)
                      const Padding(
                        padding: EdgeInsets.only(top: AppSpacing.sm),
                        child: Text('Nenhum aluno encontrado.'),
                      ),
                    if (termoAluno.isEmpty)
                      const Padding(
                        padding: EdgeInsets.only(top: AppSpacing.sm),
                        child: Text('Selecione um aluno para liberar a venda.'),
                      ),
                  ],
                )
              : CardAlunoPdv(
                  aluno: aluno,
                  total: venda.total,
                  saldoInsuficiente: saldoInsuficiente,
                  onTrocar: () {
                    notifier.limparAluno();
                    setState(() {});
                  },
                ),
        ),
        const SizedBox(height: AppSpacing.lg),
        SecaoPdv(
          titulo: '2. Produtos',
          child: Column(
            children: [
              CampoBuscaPdv(
                controller: _buscaProduto,
                hint: 'Nome do produto',
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: AppSpacing.inline),
              for (final p in produtos)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: ProdutoPdvTile(
                    produto: p,
                    quantidade: venda.quantidadeDe(p.id),
                    onMenos: () => notifier.ajustar(p, -1),
                    onMais: () => notifier.ajustar(p, 1),
                  ),
                ),
              if (produtos.isEmpty) const Text('Nenhum produto encontrado.'),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        SecaoPdv(
          titulo: '3. Carrinho e pagamento',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ResumoCarrinhoPdv(itens: venda.lista, total: venda.total),
              const SizedBox(height: AppSpacing.inline),
              const CardPagamentoCredito(),
              const SizedBox(height: AppSpacing.inline),
              if (aluno == null)
                const AvisoPdv(mensagem: 'Selecione um aluno para concluir a venda.'),
              if (saldoInsuficiente)
                const AvisoPdv(
                  mensagem: 'Saldo da carteira insuficiente para concluir esta compra.',
                  erro: true,
                ),
              if (aluno != null && venda.itens.isNotEmpty && !saldoInsuficiente)
                const SeloSaldoOkPdv(),
              BotaoFinalizarPdv(
                label: 'Finalizar venda · ${formatReais(venda.total)}',
                enabled: podeFinalizar,
                onPressed: () => finalizarVendaPdv(context, ref),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/theme/cantina_colors.dart';
import '../../../core/widgets/cantina_app_bar.dart';
import '../../../core/widgets/cantina_fundo_marca_dagua.dart';
import '../../auth/data/papel_usuario_provider.dart';
import '../../auth/data/supabase_auth_repository.dart';
import '../../auth/domain/papel_usuario.dart';
import '../../operador/presentation/operador_state.dart';
import '../../operador/presentation/operador_utilidades_page.dart';
import '../../responsavel/presentation/responsavel_ui_state.dart';

/// Tela inicial pós-login. Mostra apenas os cards liberados para o papel logado.
class HubInicioPage extends ConsumerWidget {
  const HubInicioPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final papelAsync = ref.watch(papelUsuarioProvider);
    final userId = ref.watch(authUserIdProvider).value;
    final nome =
        userId == null ? null : ref.watch(profileProvider(userId)).value?.nome;

    return Scaffold(
      backgroundColor: CantinaColors.creme,
      appBar: CantinaAppBar(
        actions: [
          if (papelAsync.value?.areaOperador ?? false)
            IconButton(
              tooltip: 'Trocar unidade',
              icon: const Icon(Icons.swap_horiz),
              onPressed: () => context.push('/selecionar-unidade'),
            ),
          IconButton(
            tooltip: 'Sair',
            icon: const Icon(Icons.logout),
            onPressed: () => Supabase.instance.client.auth.signOut(),
          ),
        ],
      ),
      body: CantinaFundoMarcaDagua(
        child: papelAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => const Center(
          child: Text('Não foi possível carregar seu perfil.'),
        ),
        data: (papel) => _Conteudo(papel: papel, nome: nome),
        ),
      ),
    );
  }
}

class _Conteudo extends ConsumerWidget {
  const _Conteudo({required this.papel, this.nome});

  final PapelUsuario papel;
  final String? nome;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tema = Theme.of(context).textTheme;
    final cards = <Widget>[];

    if (papel.areaResponsavel) {
      cards.addAll([
        _CardAcao(
          icone: Icons.account_balance_wallet_outlined,
          titulo: 'Saldo e recarga',
          subtitulo: 'Veja o saldo e adicione crédito',
          onTap: () => _abrirResponsavel(context, ref, 0),
        ),
        _CardAcao(
          icone: Icons.schedule,
          titulo: 'Histórico de compras',
          subtitulo: 'Compras e recargas dos seus filhos',
          onTap: () => _abrirResponsavel(context, ref, 2),
        ),
        _CardAcao(
          icone: Icons.person_outline,
          titulo: 'Dados cadastrais',
          subtitulo: 'Seus dados e os dos seus dependentes',
          onTap: () => _abrirResponsavel(context, ref, 1),
        ),
      ]);
    }

    if (papel.areaOperador) {
      cards.addAll([
        _CardAcao(
          icone: Icons.add_shopping_cart,
          titulo: 'Nova venda (PDV)',
          subtitulo: 'Venda no balcão, debitada do saldo do aluno',
          onTap: () => _abrirPdv(context, ref, 0),
        ),
        _CardAcao(
          icone: Icons.receipt_long_outlined,
          titulo: 'Histórico de vendas',
          subtitulo: 'Vendas registradas na unidade',
          onTap: () => _abrirPdv(context, ref, 1),
        ),
        _CardAcao(
          icone: Icons.account_balance_wallet_outlined,
          titulo: 'Recarga de carteira',
          subtitulo: 'Lance crédito recebido no balcão',
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const RecargaPage()),
          ),
        ),
      ]);
      if (papel.gestao) {
        cards.add(
          _CardAcao(
            icone: Icons.inventory_2_outlined,
            titulo: 'Consulta e ajuste de estoque',
            subtitulo: 'Quantidades disponíveis por produto',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const EstoquePage()),
            ),
          ),
        );
      }
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      children: [
        Text(
          nome == null ? 'Olá!' : 'Olá, $nome!',
          style: tema.headlineMedium,
        ),
        const SizedBox(height: 4),
        Text(papel.rotulo, style: tema.bodyMedium),
        const SizedBox(height: AppSpacing.section),
        if (cards.isEmpty)
          Text(
            'Este perfil ainda não tem funcionalidades liberadas. '
            'Procure a administração da cantina.',
            style: tema.bodyLarge,
          )
        else
          ...cards.map(
            (c) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.inline),
              child: c,
            ),
          ),
      ],
    );
  }

  /// Seleciona a aba da área do responsável antes de navegar.
  void _abrirResponsavel(BuildContext context, WidgetRef ref, int aba) {
    ref.read(shellIndexProvider.notifier).irPara(aba);
    context.push('/responsavel');
  }

  /// Seleciona a aba do PDV antes de navegar.
  void _abrirPdv(BuildContext context, WidgetRef ref, int aba) {
    ref.read(operadorTabProvider.notifier).irPara(aba);
    context.push('/operador');
  }
}

class _CardAcao extends StatelessWidget {
  const _CardAcao({
    required this.icone,
    required this.titulo,
    required this.subtitulo,
    required this.onTap,
  });

  final IconData icone;
  final String titulo;
  final String subtitulo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;
    return Material(
      color: AppPalette.surface,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.containerBorder,
        side: const BorderSide(color: AppPalette.outline),
      ),
      child: InkWell(
        borderRadius: AppRadius.containerBorder,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.card),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  color: AppPalette.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(icone, color: AppPalette.primary),
              ),
              const SizedBox(width: AppSpacing.inline),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(titulo, style: tema.titleMedium),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(subtitulo, style: tema.bodyMedium),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppPalette.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}

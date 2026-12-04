import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/navigation/app_bottom_nav.dart';
import '../../../core/theme/cantina_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/cantina_app_bar.dart';
import '../../../core/widgets/cantina_fundo_marca_dagua.dart';
import '../../../core/widgets/cantina_logo.dart';
import '../data/operador_repository.dart';
import 'historico_vendas_page.dart';
import 'operador_drawer.dart';
import 'operador_finalizacao.dart';
import 'operador_state.dart';
import 'pdv/pdv_providers.dart';
import 'pdv/pdv_sheets.dart';
import 'pdv/pdv_unificado_page.dart';

/// PDV do operador. Abas: 0 = PDV unificado, 1 = Histórico.
/// Barra: no PDV, Trocar Aluno | Carrinho | Finalizar Venda; no histórico, Início | Nova venda | Histórico.
class OperadorShell extends ConsumerWidget {
  const OperadorShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Atualização em tempo real enquanto o operador está nesta área.
    ref.watch(operadorRealtimeProvider);
    final tab = ref.watch(operadorTabProvider);
    final venda = ref.watch(vendaProvider);
    final podeFinalizar = ref.watch(pdvPodeFinalizarProvider);
    final nav = ref.read(operadorTabProvider.notifier);

    final itens = tab == 1
        ? <AppNavItem>[
            AppNavItem(
              icone: Icons.home_outlined,
              iconeAtivo: Icons.home,
              rotulo: 'Início',
              onTap: () => context.go('/inicio'),
            ),
            AppNavItem(
              icone: Icons.add,
              iconeAtivo: Icons.add,
              rotulo: 'Nova venda',
              onTap: () => nav.irPara(0),
            ),
            AppNavItem(
              icone: Icons.schedule,
              iconeAtivo: Icons.schedule,
              rotulo: 'Histórico',
              selecionado: true,
              onTap: () => nav.irPara(1),
            ),
          ]
        : <AppNavItem>[
            AppNavItem(
              icone: Icons.storefront_outlined,
              iconeAtivo: Icons.storefront,
              rotulo: 'Trocar Aluno',
              onTap: () => mostrarTrocarAluno(context),
            ),
            AppNavItem(
              icone: Icons.shopping_basket_outlined,
              iconeAtivo: Icons.shopping_basket,
              rotulo: 'Carrinho · ${formatReais(venda.total)}',
              onTap: () => mostrarCarrinho(context, ref),
            ),
            AppNavItem(
              icone: Icons.payments_outlined,
              iconeAtivo: Icons.payments,
              rotulo: 'Finalizar Venda',
              acao: true,
              habilitado: podeFinalizar,
              onTap: () => finalizarVendaPdv(context, ref),
            ),
          ];

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.go('/inicio');
      },
      child: Scaffold(
        backgroundColor: CantinaColors.creme,
        appBar: CantinaAppBar(
          leading: IconButton(
            tooltip: 'Voltar ao Início',
            icon: const Icon(Icons.home_outlined),
            onPressed: () => context.go('/inicio'),
          ),
          title: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              CantinaLogo(tamanho: 28),
              SizedBox(width: 8),
              Text(
                'Cantina Fácil',
                style: TextStyle(
                  color: CantinaColors.vinho,
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                ),
              ),
            ],
          ),
          actions: [
            Builder(
              builder: (ctx) => IconButton(
                tooltip: 'Menu',
                icon: const Icon(Icons.menu, color: CantinaColors.vinho),
                onPressed: () => Scaffold.of(ctx).openEndDrawer(),
              ),
            ),
          ],
        ),
        endDrawer: const OperadorDrawer(),
        body: CantinaFundoMarcaDagua(
          child: SafeArea(
            bottom: false,
            child: IndexedStack(
              index: tab,
              children: const [
                PdvUnificadoPage(),
                HistoricoVendasPage(),
              ],
            ),
          ),
        ),
        bottomNavigationBar: AppBottomNav(itens: itens),
      ),
    );
  }
}

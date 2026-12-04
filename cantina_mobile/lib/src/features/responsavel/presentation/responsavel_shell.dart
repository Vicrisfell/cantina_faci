import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/navigation/app_bottom_nav.dart';
import '../../../core/theme/cantina_colors.dart';
import '../../../core/widgets/cantina_app_bar.dart';
import '../../../core/widgets/cantina_fundo_marca_dagua.dart';
import '../data/responsavel_realtime.dart';
import 'dados_page.dart';
import 'historico_page.dart';
import 'home_page.dart';
import 'responsavel_ui_state.dart';

/// Área do responsável. Abas: Saldo, Dados e Histórico; Início volta ao hub.
class ResponsavelShell extends ConsumerWidget {
  const ResponsavelShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Saldo e extrato atualizam em tempo real enquanto esta área está aberta.
    ref.watch(responsavelRealtimeProvider);
    final index = ref.watch(shellIndexProvider);
    final nav = ref.read(shellIndexProvider.notifier);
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
          title: const Text(
            'Área do responsável',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
        ),
        body: CantinaFundoMarcaDagua(
          child: SafeArea(
            bottom: false,
            child: IndexedStack(
              index: index,
              children: const [HomePage(), DadosPage(), HistoricoPage()],
            ),
          ),
        ),
        bottomNavigationBar: AppBottomNav(
          itens: [
            AppNavItem(
              icone: Icons.home_outlined,
              iconeAtivo: Icons.home,
              rotulo: 'Início',
              onTap: () => context.go('/inicio'),
            ),
            AppNavItem(
              icone: Icons.account_balance_wallet_outlined,
              iconeAtivo: Icons.account_balance_wallet,
              rotulo: 'Saldo',
              selecionado: index == 0,
              onTap: () => nav.irPara(0),
            ),
            AppNavItem(
              icone: Icons.person_outline,
              iconeAtivo: Icons.person,
              rotulo: 'Dados',
              selecionado: index == 1,
              onTap: () => nav.irPara(1),
            ),
            AppNavItem(
              icone: Icons.schedule,
              iconeAtivo: Icons.schedule,
              rotulo: 'Histórico',
              selecionado: index == 2,
              onTap: () => nav.irPara(2),
            ),
          ],
        ),
      ),
    );
  }
}

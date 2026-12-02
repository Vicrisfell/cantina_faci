import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/navigation/app_bottom_nav.dart';
import '../../../core/theme/cantina_colors.dart';
import '../../../core/widgets/cantina_app_bar.dart';
import 'dados_page.dart';
import 'historico_page.dart';
import 'home_page.dart';
import 'responsavel_ui_state.dart';

/// Área do responsável. Abas: Início, Dados e Histórico.
class ResponsavelShell extends ConsumerWidget {
  const ResponsavelShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final index = ref.watch(shellIndexProvider);
    final nav = ref.read(shellIndexProvider.notifier);
    return Scaffold(
      backgroundColor: CantinaColors.creme,
      appBar: const CantinaAppBar(showToolbar: false),
      body: SafeArea(
        bottom: false,
        child: IndexedStack(
          index: index,
          children: const [HomePage(), DadosPage(), HistoricoPage()],
        ),
      ),
      bottomNavigationBar: AppBottomNav(
        itens: [
          AppNavItem(
            icone: Icons.home_outlined,
            iconeAtivo: Icons.home,
            rotulo: 'Início',
            selecionado: index == 0,
            onTap: () => nav.irPara(0),
          ),
          AppNavItem(
            icone: Icons.schedule,
            iconeAtivo: Icons.schedule,
            rotulo: 'Histórico',
            selecionado: index == 2,
            onTap: () => nav.irPara(2),
          ),
          AppNavItem(
            icone: Icons.person_outline,
            iconeAtivo: Icons.person,
            rotulo: 'Dados',
            selecionado: index == 1,
            onTap: () => nav.irPara(1),
          ),
        ],
      ),
    );
  }
}

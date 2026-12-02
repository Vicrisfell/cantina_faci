import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/navigation/app_bottom_nav.dart';
import '../../../core/theme/cantina_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/cantina_app_bar.dart';
import '../../../core/widgets/cantina_logo.dart';
import 'historico_vendas_page.dart';
import 'operador_drawer.dart';
import 'operador_finalizacao.dart';
import 'operador_state.dart';
import 'venda_cliente_page.dart';
import 'venda_conferir_page.dart';
import 'venda_pagamento_page.dart';

/// PDV do operador. A barra inferior muda conforme a etapa:
/// no PDV: Trocar Aluno | Carrinho (total) | Finalizar Venda;
/// no histórico: Nova venda | Histórico.
class OperadorShell extends ConsumerWidget {
  const OperadorShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tab = ref.watch(operadorTabProvider);
    final venda = ref.watch(vendaProvider);
    final nav = ref.read(operadorTabProvider.notifier);

    final itens = tab == 3
        ? <AppNavItem>[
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
              onTap: () => nav.irPara(3),
            ),
          ]
        : <AppNavItem>[
            AppNavItem(
              icone: Icons.storefront_outlined,
              iconeAtivo: Icons.storefront,
              rotulo: 'Trocar Aluno',
              selecionado: tab == 0,
              onTap: () => nav.irPara(0),
            ),
            AppNavItem(
              icone: Icons.shopping_basket_outlined,
              iconeAtivo: Icons.shopping_basket,
              rotulo: 'Carrinho · ${formatReais(venda.total)}',
              selecionado: tab == 1,
              onTap: () => nav.irPara(1),
            ),
            AppNavItem(
              icone: Icons.payments_outlined,
              iconeAtivo: Icons.payments,
              rotulo: 'Finalizar Venda',
              selecionado: tab == 2,
              acao: true,
              onTap: () => finalizarVendaPdv(context, ref),
            ),
          ];

    return Scaffold(
      backgroundColor: CantinaColors.creme,
      appBar: CantinaAppBar(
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
      body: SafeArea(
        bottom: false,
        child: IndexedStack(
          index: tab,
          children: const [
            VendaClientePage(),
            VendaConferirPage(),
            VendaPagamentoPage(),
            HistoricoVendasPage(),
          ],
        ),
      ),
      bottomNavigationBar: AppBottomNav(itens: itens),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/cantina_colors.dart';
import '../../../core/widgets/cantina_app_bar.dart';
import '../../../core/widgets/cantina_fundo_marca_dagua.dart';
import '../data/operador_repository.dart';

/// Escolha da unidade logo após o login (operador/gestor) e ao trocar de unidade.
class SelecaoUnidadePage extends ConsumerWidget {
  const SelecaoUnidadePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unidades = ref.watch(unidadesProvider);
    return Scaffold(
      backgroundColor: CantinaColors.creme,
      appBar: const CantinaAppBar(
        title: Text('Escolha a unidade', style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: CantinaFundoMarcaDagua(
        child: unidades.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => const Center(
            child: Text('Não foi possível carregar as unidades.'),
          ),
          data: (lista) => lista.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      'Você não está vinculado a nenhuma unidade. Procure a administração da cantina.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                  children: [
                    for (final u in lista)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Material(
                          color: CantinaColors.branco,
                          borderRadius: BorderRadius.circular(16),
                          child: ListTile(
                            leading: const Icon(
                              Icons.storefront_outlined,
                              color: CantinaColors.vinho,
                            ),
                            title: Text(
                              u.nome,
                              style: const TextStyle(fontWeight: FontWeight.w700),
                            ),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () {
                              ref
                                  .read(unidadeSelecionadaProvider.notifier)
                                  .selecionar(u.id);
                              ref.invalidate(catalogoProvider);
                              ref.invalidate(historicoVendasProvider);
                              context.go('/inicio');
                            },
                          ),
                        ),
                      ),
                  ],
                ),
        ),
      ),
    );
  }
}

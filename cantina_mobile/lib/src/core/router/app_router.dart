import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../features/auth/data/papel_usuario_provider.dart';
import '../../features/auth/data/supabase_auth_repository.dart';
import '../../features/auth/domain/papel_usuario.dart';
import '../../features/auth/presentation/login_page.dart';
import '../../features/inicio/presentation/hub_inicio_page.dart';
import '../../features/operador/data/operador_repository.dart';
import '../../features/operador/presentation/operador_shell.dart';
import '../../features/operador/presentation/selecao_unidade_page.dart';
import '../../features/responsavel/presentation/responsavel_shell.dart';

part 'app_router.g.dart';

@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  final refresh = ValueNotifier(0);
  ref.listen(authUserIdProvider, (previous, next) {
    refresh.value++;
    // Ao sair da conta, a unidade escolhida é esquecida.
    if (next.value == null) {
      ref.read(unidadeSelecionadaProvider.notifier).limpar();
    }
  });
  ref.listen(papelUsuarioProvider, (previous, next) => refresh.value++);
  ref.listen(unidadeSelecionadaProvider, (previous, next) => refresh.value++);

  final router = GoRouter(
    initialLocation: '/',
    refreshListenable: refresh,
    redirect: (context, state) {
      final path = state.uri.path;
      const transitorias = ['/', '/login', '/carregando', '/erro-sessao'];

      final session = ref.read(authUserIdProvider);
      if (session.isLoading) {
        return path == '/carregando' ? null : '/carregando';
      }
      if (session.hasError) {
        return path == '/erro-sessao' ? null : '/erro-sessao';
      }
      if (session.value == null) {
        return path == '/login' ? null : '/login';
      }

      final papelAsync = ref.read(papelUsuarioProvider);
      if (papelAsync.isLoading) {
        return path == '/carregando' ? null : '/carregando';
      }
      if (papelAsync.hasError) {
        return path == '/erro-sessao' ? null : '/erro-sessao';
      }
      final papel = papelAsync.value ?? PapelUsuario.cliente;
      final unidadeEscolhida = ref.read(unidadeSelecionadaProvider) != null;

      // Operador/gestor escolhe a unidade antes de entrar no Hub ou no PDV.
      final precisaUnidade = papel.areaOperador && !unidadeEscolhida;

      if (path == '/selecionar-unidade') {
        return papel.areaOperador ? null : '/inicio';
      }
      if (transitorias.contains(path)) {
        return precisaUnidade ? '/selecionar-unidade' : '/inicio';
      }
      if (path == '/inicio' && precisaUnidade) return '/selecionar-unidade';
      if (path == '/operador' && precisaUnidade) return '/selecionar-unidade';
      if (path == '/responsavel' && !papel.areaResponsavel) return '/inicio';
      if (path == '/operador' && !papel.areaOperador) return '/inicio';
      return null;
    },
    routes: [
      GoRoute(path: '/', builder: (context, state) => const _LoadingPage()),
      GoRoute(
        path: '/carregando',
        builder: (context, state) => const _LoadingPage(),
      ),
      GoRoute(
        path: '/erro-sessao',
        builder: (context, state) => const _SessionErrorPage(),
      ),
      GoRoute(path: '/login', builder: (context, state) => const LoginPage()),
      GoRoute(
        path: '/selecionar-unidade',
        builder: (context, state) => const SelecaoUnidadePage(),
      ),
      GoRoute(
        path: '/inicio',
        builder: (context, state) => const HubInicioPage(),
      ),
      GoRoute(
        path: '/responsavel',
        builder: (context, state) => const ResponsavelShell(),
      ),
      GoRoute(
        path: '/operador',
        builder: (context, state) => const OperadorShell(),
      ),
    ],
  );
  ref.onDispose(() {
    router.dispose();
    refresh.dispose();
  });
  return router;
}

class _LoadingPage extends StatelessWidget {
  const _LoadingPage();

  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: Center(child: CircularProgressIndicator()));
}

class _SessionErrorPage extends ConsumerWidget {
  const _SessionErrorPage();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Não foi possível verificar a sessão.'),
            TextButton(
              onPressed: () {
                ref.invalidate(authUserIdProvider);
                ref.invalidate(papelUsuarioProvider);
              },
              child: const Text('Tentar novamente'),
            ),
          ],
        ),
      ),
    );
  }
}

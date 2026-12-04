import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Escuta de uma tabela do schema `public` no Supabase Realtime.
class AssinaturaTabela {
  const AssinaturaTabela({
    required this.tabela,
    this.eventos = const [PostgresChangeEvent.all],
    this.filtro,
  });

  final String tabela;
  final List<PostgresChangeEvent> eventos;

  /// Filtro no servidor (uma coluna). Sem filtro, a RLS da tabela já restringe
  /// os eventos às linhas que o usuário logado pode ler.
  final PostgresChangeFilter? filtro;
}

/// Canal Realtime que agrupa várias tabelas e dispara [aoMudar] com debounce.
///
/// Uma venda gera vários eventos quase simultâneos (venda, carteira, estoque,
/// movimentação); o debounce junta tudo em uma única recarga.
class CanalRealtime {
  CanalRealtime({
    required SupabaseClient client,
    required String nome,
    required List<AssinaturaTabela> tabelas,
    required this.aoMudar,
    this.debounce = const Duration(milliseconds: 400),
  })  : _client = client,
        // Sufixo único evita colidir com um canal de mesmo nome ainda em fechamento.
        _canal = client.channel('$nome-${DateTime.now().microsecondsSinceEpoch}') {
    for (final t in tabelas) {
      for (final evento in t.eventos) {
        _canal.onPostgresChanges(
          event: evento,
          schema: 'public',
          table: t.tabela,
          filter: t.filtro,
          callback: (_) => _agendar(),
        );
      }
    }
    // Ao (re)conectar, recarrega: cobre o que mudou com a tela fechada ou sem rede.
    _canal.subscribe((status, erro) {
      if (status == RealtimeSubscribeStatus.subscribed) {
        _agendar();
      } else if (erro != null) {
        debugPrint('Realtime $nome: $status $erro');
      }
    });
  }

  final SupabaseClient _client;
  final RealtimeChannel _canal;
  final VoidCallback aoMudar;
  final Duration debounce;

  Timer? _timer;
  bool _fechado = false;

  void _agendar() {
    if (_fechado) return;
    _timer?.cancel();
    _timer = Timer(debounce, () {
      if (!_fechado) aoMudar();
    });
  }

  /// Cancela recargas pendentes e fecha o canal.
  Future<void> fechar() async {
    _fechado = true;
    _timer?.cancel();
    try {
      await _client.removeChannel(_canal);
    } catch (erro) {
      debugPrint('Realtime: falha ao fechar canal: $erro');
    }
  }
}

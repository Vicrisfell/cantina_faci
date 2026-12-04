import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/realtime/canal_realtime.dart';
import 'responsavel_repository.dart';

/// Limite de valores aceito pelo filtro `in` do Supabase Realtime.
const _limiteFiltroIn = 100;

/// Mantém um canal do Supabase Realtime aberto para os dependentes do responsável.
///
/// Escuta INSERT/UPDATE em `carteira`, `venda` (filtradas pelos `id_aluno`
/// vinculados) e em `movimentacao_carteira` (sem coluna `id_aluno`; a RLS só
/// entrega movimentações das carteiras dos filhos). A cada evento invalida
/// [responsavelDataProvider], que traz dependentes, saldo da carteira e extrato
/// de compras, então saldo e histórico atualizam sem sair da tela.
///
/// Deve ser observado pela área do responsável enquanto ela estiver aberta.
final responsavelRealtimeProvider = Provider.autoDispose<void>((ref) {
  // Chave estável: o canal só é recriado quando a lista de dependentes muda,
  // e não a cada recarga dos dados.
  final chave = ref.watch(
    responsavelDataProvider.select(
      (async) => (async.value?.filhos.map((f) => f.id).toList() ?? <String>[])
          .join(','),
    ),
  );
  if (chave.isEmpty) return;
  final alunoIds = chave.split(',');

  PostgresChangeFilter? porAluno() => alunoIds.length > _limiteFiltroIn
      ? null
      : PostgresChangeFilter(
          type: PostgresChangeFilterType.inFilter,
          column: 'id_aluno',
          value: alunoIds,
        );

  const eventos = [PostgresChangeEvent.insert, PostgresChangeEvent.update];
  final canal = CanalRealtime(
    client: Supabase.instance.client,
    nome: 'responsavel',
    tabelas: [
      AssinaturaTabela(tabela: 'carteira', eventos: eventos, filtro: porAluno()),
      AssinaturaTabela(tabela: 'venda', eventos: eventos, filtro: porAluno()),
      const AssinaturaTabela(tabela: 'movimentacao_carteira', eventos: eventos),
    ],
    aoMudar: () => ref.invalidate(responsavelDataProvider),
  );
  ref.onDispose(canal.fechar);
});

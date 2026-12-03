import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/operador_repository.dart';
import '../../domain/operador_models.dart';
import '../operador_state.dart';

/// Aluno da venda com o saldo atualizado a partir do catálogo (tempo real após cada venda).
final alunoSelecionadoAtualProvider = Provider<AlunoVenda?>((ref) {
  final aluno = ref.watch(vendaProvider).aluno;
  if (aluno == null) return null;
  final catalogo = ref.watch(catalogoProvider).value;
  if (catalogo == null) return aluno;
  for (final a in catalogo.alunos) {
    if (a.idAluno == aluno.idAluno) return a;
  }
  return aluno;
});

/// Verdadeiro quando o saldo do aluno não cobre o total do carrinho.
final pdvSaldoInsuficienteProvider = Provider<bool>((ref) {
  final aluno = ref.watch(alunoSelecionadoAtualProvider);
  final total = ref.watch(vendaProvider).total;
  return aluno != null && aluno.saldo - total < 0;
});

/// Libera o "Finalizar venda": aluno, carrinho, unidade e saldo suficiente.
final pdvPodeFinalizarProvider = Provider<bool>((ref) {
  final venda = ref.watch(vendaProvider);
  final aluno = ref.watch(alunoSelecionadoAtualProvider);
  final unidade = ref.watch(unidadeAtivaIdProvider);
  final saldoOk = !ref.watch(pdvSaldoInsuficienteProvider);
  return aluno != null &&
      venda.itens.isNotEmpty &&
      !venda.enviando &&
      unidade != null &&
      saldoOk;
});

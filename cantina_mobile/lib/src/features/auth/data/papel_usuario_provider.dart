import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/papel_usuario.dart';
import 'supabase_auth_repository.dart';

/// Papel do usuário logado.
/// 1º: `cantina_profiles.role` (admin, gestor, operador, responsavel, cliente).
/// Se o role não for reconhecido: vínculo ativo em `membro_unidade` → operador;
/// vínculo em `responsavel_aluno` → responsável; caso contrário → cliente.
final papelUsuarioProvider = FutureProvider<PapelUsuario>((ref) async {
  final userId = ref.watch(authUserIdProvider).value;
  if (userId == null) {
    throw AuthException('Sessão expirada. Entre novamente.');
  }

  final perfil = await ref.watch(profileProvider(userId).future);
  final papel = PapelUsuario.fromRole(perfil.role);
  if (papel != PapelUsuario.desconhecido) return papel;

  final db = Supabase.instance.client;
  final membro = await db
      .from('membro_unidade')
      .select('id_unid')
      .eq('id_usuario', userId)
      .eq('ativo', true)
      .limit(1);
  if (membro.isNotEmpty) return PapelUsuario.operador;

  final vinculo = await db
      .from('responsavel_aluno')
      .select('id_aluno')
      .eq('id_usuario_responsavel', userId)
      .limit(1);
  if (vinculo.isNotEmpty) return PapelUsuario.responsavel;

  return PapelUsuario.cliente;
});

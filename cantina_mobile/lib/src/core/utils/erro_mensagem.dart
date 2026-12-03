import 'package:supabase_flutter/supabase_flutter.dart';

/// Mensagem exata do erro, para exibir ao usuário (inclui a mensagem da RPC).
String mensagemDeErro(Object erro) {
  if (erro is PostgrestException) return erro.message;
  if (erro is AuthException) return erro.message;
  return erro.toString();
}

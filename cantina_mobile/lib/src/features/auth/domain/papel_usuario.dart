/// Papel do usuário logado. Define quais áreas e cards aparecem no hub `/inicio`.
enum PapelUsuario {
  admin,
  gestor,
  operador,
  responsavel,
  cliente,
  desconhecido;

  /// Converte o `role` de `cantina_profiles` (sem diferenciar maiúsculas).
  static PapelUsuario fromRole(String? role) {
    return switch ((role ?? '').trim().toLowerCase()) {
      'admin' => PapelUsuario.admin,
      'gestor' => PapelUsuario.gestor,
      'operador' => PapelUsuario.operador,
      'responsavel' => PapelUsuario.responsavel,
      'cliente' => PapelUsuario.cliente,
      _ => PapelUsuario.desconhecido,
    };
  }

  /// Área do responsável (saldo, recarga, histórico e dados cadastrais).
  bool get areaResponsavel => this == PapelUsuario.responsavel;

  /// Área do PDV (venda no balcão e histórico de vendas).
  bool get areaOperador =>
      this == PapelUsuario.admin ||
      this == PapelUsuario.gestor ||
      this == PapelUsuario.operador;

  /// Gestão da unidade (ajuste de estoque, além do PDV).
  bool get gestao => this == PapelUsuario.admin || this == PapelUsuario.gestor;

  String get rotulo => switch (this) {
        PapelUsuario.admin => 'Administrador',
        PapelUsuario.gestor => 'Gestor',
        PapelUsuario.operador => 'Operador de caixa',
        PapelUsuario.responsavel => 'Responsável',
        PapelUsuario.cliente => 'Cliente',
        PapelUsuario.desconhecido => 'Perfil não identificado',
      };
}

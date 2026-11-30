import 'package:flutter/material.dart';

import '../../../core/theme/cantina_colors.dart';
import '../../../core/widgets/cantina_app_bar.dart';
import '../../../core/widgets/cantina_awning_header.dart';
import '../../auth/presentation/login_page.dart';
import '../../operador/presentation/operador_shell.dart';
import '../../operador/presentation/operador_utilidades_page.dart';
import '../../responsavel/presentation/historico_page.dart';
import '../../responsavel/presentation/responsavel_shell.dart';

/// Inspeção visual do app: identidade, paleta, componentes e atalho para as telas.
/// As telas com dados reais exigem login; sem sessão, mostram o estado de erro.
class GaleriaPage extends StatelessWidget {
  const GaleriaPage({super.key});

  static const _paleta = <(String, Color)>[
    ('Fundo creme', CantinaColors.creme),
    ('Cards', CantinaColors.cardCreme),
    ('Borda', CantinaColors.bordaSutil),
    ('Texto principal', CantinaColors.textoPrincipal),
    ('Texto secundário', CantinaColors.textoSecundario),
    ('Vinho', CantinaColors.vinho),
    ('Toldo terracota', CantinaColors.toldoTerracota),
    ('Toldo amarelo', CantinaColors.toldoAmarelo),
    ('Toldo marrom', CantinaColors.toldoMarrom),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CantinaColors.creme,
      appBar: const CantinaAppBar(
        title: Text(
          'Galeria de telas',
          style: TextStyle(
            color: CantinaColors.ink,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _titulo('Identidade visual'),
          Center(
            child: Image.asset('assets/images/logo_cantina_facil.png', height: 160),
          ),
          const SizedBox(height: 12),
          const CantinaAwningHeader(),
          _titulo('Paleta'),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final (nome, cor) in _paleta) _Amostra(nome: nome, cor: cor),
            ],
          ),
          _titulo('Componentes'),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: CantinaColors.cardCreme,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: CantinaColors.bordaSutil),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Título do card',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: CantinaColors.textoPrincipal,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Texto secundário para orientar o usuário.',
                  style: TextStyle(color: CantinaColors.textoSecundario),
                ),
                SizedBox(height: 8),
                Text(
                  'R\$ 28,50',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    color: CantinaColors.vinho,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            decoration: InputDecoration(
              hintText: 'Campo de texto (placeholder)',
              filled: true,
              fillColor: CantinaColors.cardCreme,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: CantinaColors.bordaSutil),
              ),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: CantinaColors.vinho,
              foregroundColor: Colors.white,
            ),
            onPressed: () {},
            child: const Text('Botão principal'),
          ),
          _titulo('Telas do app'),
          const Text(
            'Telas com dados reais exigem login. Entre antes de abrir uma tela.',
            style: TextStyle(color: CantinaColors.textoSecundario),
          ),
          const SizedBox(height: 12),
          _botaoTela(context, 'Login', const LoginPage()),
          _botaoTela(context, 'Portal do responsável', const ResponsavelShell()),
          _botaoTela(
            context,
            'Extrato (histórico do responsável)',
            const Scaffold(
              appBar: CantinaAppBar(),
              body: SafeArea(child: HistoricoPage()),
            ),
          ),
          _botaoTela(context, 'Recarga de carteira', const RecargaPage()),
          _botaoTela(context, 'PDV do operador', const OperadorShell()),
        ],
      ),
    );
  }

  Widget _titulo(String texto) => Padding(
        padding: const EdgeInsets.only(top: 24, bottom: 10),
        child: Text(
          texto,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: CantinaColors.textoPrincipal,
          ),
        ),
      );

  Widget _botaoTela(BuildContext context, String rotulo, Widget tela) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          foregroundColor: CantinaColors.vinho,
          side: const BorderSide(color: CantinaColors.vinho),
          minimumSize: const Size.fromHeight(48),
        ),
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => tela),
        ),
        child: Text(rotulo),
      ),
    );
  }
}

class _Amostra extends StatelessWidget {
  const _Amostra({required this.nome, required this.cor});

  final String nome;
  final Color cor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 96,
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: cor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: CantinaColors.bordaSutil),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            nome,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 11,
              color: CantinaColors.textoSecundario,
            ),
          ),
        ],
      ),
    );
  }
}

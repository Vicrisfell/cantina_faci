import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/config/app_flags.dart';
import '../../../../core/theme/cantina_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/cantina_logo.dart';
import '../../data/responsavel_repository.dart';
import '../../domain/responsavel_models.dart';

/// Número da cantina, configurável via --dart-define=CANTINA_WHATSAPP=55...
const cantinaWhatsapp =
    String.fromEnvironment('CANTINA_WHATSAPP', defaultValue: '5511999999999');

Future<void> abrirWhatsApp(BuildContext context, String mensagem) async {
  final uri = Uri.parse(
    'https://wa.me/$cantinaWhatsapp?text=${Uri.encodeComponent(mensagem)}',
  );
  var abriu = false;
  try {
    abriu = await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    abriu = false;
  }
  if (!abriu && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Não foi possível abrir o WhatsApp.')),
    );
  }
}

Future<void> mostrarRecarga(BuildContext context, Filho filho) {
  if (!kMostrarDemo) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Procure o balcão da cantina para recarregar ${filho.nome}.'),
      ),
    );
    return Future.value();
  }
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: CantinaColors.cardCreme,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _RecargaSheet(filho: filho),
  );
}

class _RecargaSheet extends ConsumerStatefulWidget {
  const _RecargaSheet({required this.filho});

  final Filho filho;

  @override
  ConsumerState<_RecargaSheet> createState() => _RecargaSheetState();
}

class _RecargaSheetState extends ConsumerState<_RecargaSheet> {
  static const _valoresRapidos = [10.0, 20.0, 50.0];
  static const _limite = 50.0;

  double? _rapido = 10;
  final _outroValor = TextEditingController();
  bool _enviando = false;

  @override
  void dispose() {
    _outroValor.dispose();
    super.dispose();
  }

  double? get _valor {
    if (_rapido != null) return _rapido;
    return double.tryParse(_outroValor.text.trim().replaceAll(',', '.'));
  }

  bool get _valido {
    final v = _valor;
    return v != null && v > 0 && v <= _limite;
  }

  Future<void> _confirmar() async {
    final valor = _valor;
    if (valor == null || !_valido) return;
    setState(() => _enviando = true);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    try {
      final novoSaldo = await ref
          .read(responsavelRepositoryProvider)
          .adicionarCredito(idAluno: widget.filho.id, valor: valor);
      ref.invalidate(responsavelDataProvider);
      navigator.pop();
      messenger.showSnackBar(
        SnackBar(
          backgroundColor: CantinaColors.verdeTexto,
          content: Text(
            'Recarga de ${formatReais(valor)} confirmada. '
            'Novo saldo: ${formatReais(novoSaldo)}',
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
          ),
        ),
      );
    } catch (erro) {
      if (mounted) setState(() => _enviando = false);
      final mensagem = erro is PostgrestException ? erro.message : erro.toString();
      messenger.showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFFB3261E),
          content: Text('Recarga não concluída: $mensagem'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bordaCampo = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: CantinaColors.bordaSutil),
    );
    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        20,
        24,
        24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Adicionar Crédito',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: CantinaColors.textoPrincipal,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Saldo atual de ${widget.filho.nome}: ${formatReais(widget.filho.saldo)}',
            style: const TextStyle(color: CantinaColors.textoSecundario),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final v in _valoresRapidos)
                ChoiceChip(
                  label: Text(formatReais(v)),
                  selected: _rapido == v,
                  backgroundColor: CantinaColors.branco,
                  selectedColor: CantinaColors.vinho,
                  labelStyle: TextStyle(
                    color: _rapido == v ? Colors.white : CantinaColors.textoPrincipal,
                    fontWeight: FontWeight.w700,
                  ),
                  onSelected: (_) => setState(() {
                    _rapido = v;
                    _outroValor.clear();
                  }),
                ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _outroValor,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: const TextStyle(color: CantinaColors.textoPrincipal),
            decoration: InputDecoration(
              labelText: 'Outro valor (até R\$ 50,00)',
              labelStyle: const TextStyle(color: CantinaColors.textoSecundario),
              hintText: '0,00',
              hintStyle: const TextStyle(color: CantinaColors.textoSecundario),
              filled: true,
              fillColor: CantinaColors.cardCreme,
              border: bordaCampo,
              enabledBorder: bordaCampo,
              focusedBorder: bordaCampo.copyWith(
                borderSide: const BorderSide(color: CantinaColors.vinho, width: 1.5),
              ),
            ),
            onChanged: (_) => setState(() => _rapido = null),
          ),
          if (_outroValor.text.isNotEmpty && !_valido)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text(
                'Informe um valor entre R\$ 0,01 e R\$ 50,00.',
                style: TextStyle(color: CantinaColors.vinho, fontWeight: FontWeight.w700),
              ),
            ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton(
              style: estiloBotaoVinho(),
              onPressed: (_enviando || !_valido) ? null : _confirmar,
              child: Text(_enviando ? 'Confirmando...' : 'Confirmar recarga'),
            ),
          ),
        ],
      ),
    );
  }
}

ButtonStyle estiloBotaoVinho() => FilledButton.styleFrom(
      backgroundColor: CantinaColors.vinho,
      foregroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      textStyle: const TextStyle(fontWeight: FontWeight.w700),
    );

class CardBranco extends StatelessWidget {
  const CardBranco({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: CantinaColors.branco,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}

class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.filho});

  final Filho filho;

  @override
  Widget build(BuildContext context) {
    final baixo = filho.saldoBaixo;
    final Color fundo;
    final Color texto;
    final String rotulo;
    if (baixo) {
      fundo = CantinaColors.salmao;
      texto = CantinaColors.vinho;
      rotulo = 'Saldo baixo';
    } else if (filho.ativo) {
      fundo = CantinaColors.verdeFundo;
      texto = CantinaColors.verdeTexto;
      rotulo = '• Ativo';
    } else {
      fundo = const Color(0xFFE9E6E3);
      texto = CantinaColors.cinza;
      rotulo = 'Inativo';
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: fundo,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        rotulo,
        style: TextStyle(
          color: texto,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class AvatarInicial extends StatelessWidget {
  const AvatarInicial({
    super.key,
    required this.inicial,
    this.selecionado = false,
    this.tamanho = 36,
  });

  final String inicial;
  final bool selecionado;
  final double tamanho;

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: tamanho / 2,
      backgroundColor: selecionado ? CantinaColors.vinho : CantinaColors.bege,
      child: Text(
        inicial,
        style: TextStyle(
          color: selecionado ? Colors.white : CantinaColors.vinho,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class ErroCarregamento extends StatelessWidget {
  const ErroCarregamento({super.key, required this.onTentar});

  final VoidCallback onTentar;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Não foi possível carregar seus dados.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: onTentar,
              child: const Text('Tentar novamente'),
            ),
          ],
        ),
      ),
    );
  }
}

class CantinaHeader extends StatelessWidget {
  const CantinaHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const CantinaLogo(tamanho: 34),
        const SizedBox(width: 8),
        const Text(
          'Cantina Fácil',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: CantinaColors.vinho,
          ),
        ),
        const Spacer(),
        Material(
          color: CantinaColors.branco,
          borderRadius: BorderRadius.circular(12),
          child: IconButton(
            tooltip: 'Sair',
            icon: const Icon(Icons.logout, color: CantinaColors.vinho),
            onPressed: () => Supabase.instance.client.auth.signOut(),
          ),
        ),
      ],
    );
  }
}

class ResponsavelCabecalhoTitulo extends StatelessWidget {
  const ResponsavelCabecalhoTitulo({
    super.key,
    required this.titulo,
    this.subtitulo,
  });

  final String titulo;
  final String? subtitulo;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          titulo,
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w800,
            color: CantinaColors.ink,
          ),
        ),
        if (subtitulo != null) ...[
          const SizedBox(height: 4),
          Text(subtitulo!, style: const TextStyle(color: CantinaColors.cinza)),
        ],
      ],
    );
  }
}

/// Trata carregamento/erro do [responsavelDataProvider] e delega o conteúdo.
Widget carregamentoOuErro(
  AsyncValue<ResponsavelData> async,
  WidgetRef ref,
  Widget Function(ResponsavelData dados) builder,
) {
  return async.when(
    loading: () => const Center(child: CircularProgressIndicator()),
    error: (_, _) => ErroCarregamento(
      onTentar: () => ref.invalidate(responsavelDataProvider),
    ),
    data: builder,
  );
}

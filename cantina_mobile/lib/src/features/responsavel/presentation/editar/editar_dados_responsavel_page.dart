import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/cantina_colors.dart';
import '../../../../core/utils/erro_mensagem.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/input_formatters.dart';
import '../../../../core/widgets/cantina_app_bar.dart';
import '../../../../core/widgets/cantina_fundo_marca_dagua.dart';
import '../../data/responsavel_repository.dart';
import '../../domain/responsavel_models.dart';

/// Edita nome e telefone do responsável. CPF e e-mail são somente leitura.
class EditarDadosResponsavelPage extends ConsumerStatefulWidget {
  const EditarDadosResponsavelPage({super.key, required this.perfil});

  final ResponsavelPerfil perfil;

  @override
  ConsumerState<EditarDadosResponsavelPage> createState() =>
      _EditarDadosResponsavelPageState();
}

class _EditarDadosResponsavelPageState
    extends ConsumerState<EditarDadosResponsavelPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nome =
      TextEditingController(text: widget.perfil.nome);
  late final TextEditingController _celular = TextEditingController(
    text: formatarTelefoneDigitos(
      (widget.perfil.celular ?? '').replaceAll(RegExp(r'\D'), ''),
    ),
  );
  bool _salvando = false;

  @override
  void dispose() {
    _nome.dispose();
    _celular.dispose();
    super.dispose();
  }

  Future<void> _salvar() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _salvando = true);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    try {
      await ref.read(responsavelRepositoryProvider).atualizarDadosResponsavel(
            nome: _nome.text.trim(),
            celular: _celular.text.replaceAll(RegExp(r'\D'), ''),
          );
      ref.invalidate(responsavelDataProvider);
      messenger.showSnackBar(
        const SnackBar(content: Text('Dados atualizados com sucesso.')),
      );
      navigator.pop();
    } catch (erro) {
      if (mounted) setState(() => _salvando = false);
      messenger.showSnackBar(
        SnackBar(content: Text('Não foi possível salvar: ${mensagemDeErro(erro)}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final perfil = widget.perfil;
    return Scaffold(
      backgroundColor: CantinaColors.creme,
      appBar: const CantinaAppBar(
        title: Text('Editar dados', style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: CantinaFundoMarcaDagua(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            children: [
              TextFormField(
                controller: _nome,
                decoration: const InputDecoration(labelText: 'Nome completo'),
                validator: (v) => (v ?? '').trim().length < 3
                    ? 'Informe o nome completo.'
                    : null,
              ),
              const SizedBox(height: AppSpacing.lg),
              TextFormField(
                initialValue: formatCpf(perfil.cpf),
                readOnly: true,
                decoration: const InputDecoration(
                  labelText: 'CPF',
                  helperText: 'Para alterar o CPF, procure a administração da cantina.',
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              TextFormField(
                initialValue: textoOuPadrao(perfil.email),
                readOnly: true,
                decoration: const InputDecoration(
                  labelText: 'E-mail de acesso',
                  helperText: 'Para alterar o e-mail, procure a administração da cantina.',
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              TextFormField(
                controller: _celular,
                keyboardType: TextInputType.phone,
                inputFormatters: const [TelefoneInputFormatter()],
                decoration: const InputDecoration(
                  labelText: 'Telefone (WhatsApp)',
                  hintText: '(00) 00000-0000',
                ),
                validator: (v) {
                  final d = (v ?? '').replaceAll(RegExp(r'\D'), '');
                  if (d.isEmpty) return null;
                  return (d.length == 10 || d.length == 11)
                      ? null
                      : 'Informe DDD e número.';
                },
              ),
              const SizedBox(height: AppSpacing.xxl),
              SizedBox(
                height: 52,
                child: FilledButton(
                  onPressed: _salvando ? null : _salvar,
                  child: Text(_salvando ? 'Salvando...' : 'Salvar alterações'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

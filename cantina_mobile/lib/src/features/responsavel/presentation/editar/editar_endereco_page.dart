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

/// Edita o endereço do responsável (membros_organizacao via RPC).
class EditarEnderecoPage extends ConsumerStatefulWidget {
  const EditarEnderecoPage({super.key, required this.perfil});

  final ResponsavelPerfil perfil;

  @override
  ConsumerState<EditarEnderecoPage> createState() => _EditarEnderecoPageState();
}

class _EditarEnderecoPageState extends ConsumerState<EditarEnderecoPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _cep = TextEditingController(
    text: formatarCepDigitos((widget.perfil.cep ?? '').replaceAll(RegExp(r'\D'), '')),
  );
  late final TextEditingController _logradouro =
      TextEditingController(text: widget.perfil.endereco ?? '');
  late final TextEditingController _numero =
      TextEditingController(text: widget.perfil.numEnd ?? '');
  late final TextEditingController _complemento =
      TextEditingController(text: widget.perfil.complemento ?? '');
  late final TextEditingController _bairro =
      TextEditingController(text: widget.perfil.bairro ?? '');
  late final TextEditingController _cidade =
      TextEditingController(text: widget.perfil.cidade ?? '');
  late final TextEditingController _uf =
      TextEditingController(text: widget.perfil.estado ?? '');
  bool _salvando = false;

  @override
  void dispose() {
    _cep.dispose();
    _logradouro.dispose();
    _numero.dispose();
    _complemento.dispose();
    _bairro.dispose();
    _cidade.dispose();
    _uf.dispose();
    super.dispose();
  }

  String? _obrigatorio(String? v, String mensagem) =>
      (v ?? '').trim().isEmpty ? mensagem : null;

  Future<void> _salvar() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _salvando = true);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    try {
      await ref.read(responsavelRepositoryProvider).atualizarEndereco(
            endereco: _logradouro.text.trim(),
            numEnd: _numero.text.trim(),
            bairro: _bairro.text.trim(),
            cep: _cep.text.replaceAll(RegExp(r'\D'), ''),
            cidade: _cidade.text.trim(),
            estado: _uf.text.trim().toUpperCase(),
            complemento: _complemento.text.trim(),
          );
      ref.invalidate(responsavelDataProvider);
      messenger.showSnackBar(
        const SnackBar(content: Text('Endereço atualizado com sucesso.')),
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
    return Scaffold(
      backgroundColor: CantinaColors.creme,
      appBar: const CantinaAppBar(
        title: Text('Editar endereço', style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: CantinaFundoMarcaDagua(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            children: [
              TextFormField(
                controller: _cep,
                keyboardType: TextInputType.number,
                inputFormatters: const [CepInputFormatter()],
                decoration: const InputDecoration(labelText: 'CEP', hintText: '00000-000'),
                validator: (v) {
                  final d = (v ?? '').replaceAll(RegExp(r'\D'), '');
                  return d.length == 8 ? null : 'Informe o CEP com 8 dígitos.';
                },
              ),
              const SizedBox(height: AppSpacing.lg),
              TextFormField(
                controller: _logradouro,
                decoration: const InputDecoration(labelText: 'Logradouro'),
                validator: (v) => _obrigatorio(v, 'Informe o logradouro.'),
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _numero,
                      decoration: const InputDecoration(labelText: 'Número'),
                      validator: (v) => _obrigatorio(v, 'Informe o número.'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: TextFormField(
                      controller: _complemento,
                      decoration: const InputDecoration(labelText: 'Complemento'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              TextFormField(
                controller: _bairro,
                decoration: const InputDecoration(labelText: 'Bairro'),
                validator: (v) => _obrigatorio(v, 'Informe o bairro.'),
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: TextFormField(
                      controller: _cidade,
                      decoration: const InputDecoration(labelText: 'Cidade'),
                      validator: (v) => _obrigatorio(v, 'Informe a cidade.'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: TextFormField(
                      controller: _uf,
                      inputFormatters: const [UfInputFormatter()],
                      decoration: const InputDecoration(labelText: 'UF', hintText: 'SP'),
                      validator: (v) => (v ?? '').trim().length == 2
                          ? null
                          : 'Use a sigla (ex.: SP).',
                    ),
                  ),
                ],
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

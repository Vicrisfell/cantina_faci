import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/cantina_colors.dart';
import '../../../../core/utils/erro_mensagem.dart';
import '../../../../core/widgets/cantina_app_bar.dart';
import '../../../../core/widgets/cantina_fundo_marca_dagua.dart';
import '../../data/responsavel_repository.dart';
import '../../domain/responsavel_models.dart';

/// Edita nome e série de um dependente (aluno vinculado ao responsável).
class EditarDependentePage extends ConsumerStatefulWidget {
  const EditarDependentePage({super.key, required this.filho});

  final Filho filho;

  @override
  ConsumerState<EditarDependentePage> createState() =>
      _EditarDependentePageState();
}

class _EditarDependentePageState extends ConsumerState<EditarDependentePage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nome =
      TextEditingController(text: widget.filho.nome);
  late final TextEditingController _serie =
      TextEditingController(text: widget.filho.serie);
  bool _salvando = false;

  @override
  void dispose() {
    _nome.dispose();
    _serie.dispose();
    super.dispose();
  }

  Future<void> _salvar() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _salvando = true);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    try {
      await ref.read(responsavelRepositoryProvider).atualizarDependente(
            idAluno: widget.filho.id,
            nome: _nome.text.trim(),
            serie: _serie.text.trim(),
          );
      // Atualiza a aba Dados e a aba Saldo, que usam a mesma lista de dependentes.
      ref.invalidate(responsavelDataProvider);
      messenger.showSnackBar(
        const SnackBar(content: Text('Dependente atualizado com sucesso.')),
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
        title: Text('Editar dependente', style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: CantinaFundoMarcaDagua(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            children: [
              TextFormField(
                controller: _nome,
                decoration: const InputDecoration(labelText: 'Nome completo do aluno'),
                validator: (v) => (v ?? '').trim().length < 3
                    ? 'Informe o nome completo.'
                    : null,
              ),
              const SizedBox(height: AppSpacing.lg),
              TextFormField(
                controller: _serie,
                decoration: const InputDecoration(
                  labelText: 'Ano / Turma',
                  hintText: 'Ex.: 3º ano',
                ),
                validator: (v) => (v ?? '').trim().isEmpty
                    ? 'Informe a série ou turma.'
                    : null,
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

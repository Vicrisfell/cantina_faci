import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/theme/cantina_colors.dart';
import '../../../core/utils/cpf_utils.dart';
import '../../../core/widgets/cantina_app_bar.dart';
import '../../galeria/presentation/galeria_page.dart';

/// Seção de apresentação. Desligue em produção com --dart-define=MOSTRAR_DEMO=false
const bool kMostrarDemo = bool.fromEnvironment('MOSTRAR_DEMO', defaultValue: true);

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _loginController = TextEditingController();
  final _senhaController = TextEditingController();
  bool _ocultarSenha = true;
  bool _lembrarDeMim = false;
  bool _carregando = false;

  @override
  void dispose() {
    _loginController.dispose();
    _senhaController.dispose();
    super.dispose();
  }

  void _mostrar(String mensagem) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(mensagem)));
  }

  Future<void> _entrar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _carregando = true);
    try {
      final email = loginToAuthEmail(_loginController.text);
      await Supabase.instance.client.auth.signInWithPassword(
        email: email,
        password: _senhaController.text,
      );
    } on FormatException {
      _mostrar('Informe um CPF com 11 dígitos ou um e-mail válido.');
    } on AuthRetryableFetchException {
      _mostrar('Sem conexão. Verifique sua internet e tente novamente.');
    } on AuthException {
      _mostrar('CPF/e-mail ou senha inválidos.');
    } catch (_) {
      _mostrar('Não foi possível entrar. Tente novamente.');
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  void _esqueciSenha() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Redefinir senha'),
        content: const Text(
          'Para redefinir sua senha, procure a administração da cantina ou da escola.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Entendi'),
          ),
        ],
      ),
    );
  }

  InputDecoration _decoracao({
    required String hint,
    required IconData icone,
    Widget? sufixo,
  }) {
    OutlineInputBorder borda(Color cor, [double largura = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: cor, width: largura),
        );
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: CantinaColors.cinza),
      prefixIcon: Icon(icone, color: CantinaColors.cinza),
      suffixIcon: sufixo,
      filled: true,
      fillColor: CantinaColors.campoLogin,
      contentPadding: const EdgeInsets.symmetric(vertical: 16),
      border: borda(const Color(0xFFD5DBE1)),
      enabledBorder: borda(const Color(0xFFD5DBE1)),
      focusedBorder: borda(CantinaColors.vinho, 1.5),
    );
  }

  @override
  Widget build(BuildContext context) {
    const rotulo = TextStyle(fontWeight: FontWeight.w700, fontSize: 15);
    return Scaffold(
      backgroundColor: CantinaColors.creme,
      appBar: const CantinaAppBar(showToolbar: false),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Image.asset(
                        'assets/images/logo_cantina_facil.png',
                        height: 190,
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Acesse sua conta para continuar',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 18, color: CantinaColors.ink),
                    ),
                    const SizedBox(height: 28),
                    const Text('CPF ou E-mail', style: rotulo),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _loginController,
                      keyboardType: TextInputType.emailAddress,
                      inputFormatters: const [LoginInputFormatter()],
                      autofillHints: const [AutofillHints.username],
                      decoration: _decoracao(
                        hint: 'Digite seu CPF ou e-mail',
                        icone: Icons.person_outline,
                      ),
                      validator: (valor) {
                        final t = (valor ?? '').trim();
                        if (t.isEmpty) return 'Informe seu CPF ou e-mail.';
                        if (t.contains('@')) {
                          return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(t)
                              ? null
                              : 'Informe um e-mail válido.';
                        }
                        final digitos = t.replaceAll(RegExp(r'\D'), '');
                        return digitos.length == 11
                            ? null
                            : 'Informe um CPF com 11 dígitos.';
                      },
                    ),
                    const SizedBox(height: 16),
                    const Text('Senha', style: rotulo),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _senhaController,
                      obscureText: _ocultarSenha,
                      autofillHints: const [AutofillHints.password],
                      onFieldSubmitted: (_) => _entrar(),
                      decoration: _decoracao(
                        hint: 'Digite sua senha',
                        icone: Icons.lock_outline,
                        sufixo: IconButton(
                          icon: Icon(
                            _ocultarSenha
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                          onPressed: () =>
                              setState(() => _ocultarSenha = !_ocultarSenha),
                        ),
                      ),
                      validator: (valor) => (valor == null || valor.isEmpty)
                          ? 'Informe sua senha.'
                          : null,
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      height: 54,
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: CantinaColors.vinho,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: _carregando ? null : _entrar,
                        child: _carregando
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.4,
                                  color: Colors.white,
                                ),
                              )
                            : const Text(
                                'Entrar',
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        InkWell(
                          onTap: () =>
                              setState(() => _lembrarDeMim = !_lembrarDeMim),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Checkbox(
                                value: _lembrarDeMim,
                                activeColor: CantinaColors.vinho,
                                onChanged: (v) =>
                                    setState(() => _lembrarDeMim = v ?? false),
                              ),
                              const Text('Lembrar de mim'),
                            ],
                          ),
                        ),
                        TextButton(
                          onPressed: _esqueciSenha,
                          child: const Text(
                            'Esqueci minha senha',
                            style: TextStyle(color: CantinaColors.vinho),
                          ),
                        ),
                      ],
                    ),
                    if (kMostrarDemo)
                      _SecaoDemo(
                        onResponsavel: () => _loginController.text = '12345678901',
                        onOperador: () => _loginController.text = 'admin@teste.com',
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SecaoDemo extends StatelessWidget {
  const _SecaoDemo({required this.onResponsavel, required this.onOperador});

  final VoidCallback onResponsavel;
  final VoidCallback onOperador;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Divider(height: 36),
        const Text(
          'Ambiente de Demonstração / Apresentação',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: CantinaColors.cinza,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton(
              onPressed: onResponsavel,
              child: const Text('Responsável teste'),
            ),
            OutlinedButton(
              onPressed: onOperador,
              child: const Text('Operador PDV'),
            ),
            OutlinedButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const GaleriaPage()),
              ),
              child: const Text('Galeria de telas'),
            ),
          ],
        ),
      ],
    );
  }
}

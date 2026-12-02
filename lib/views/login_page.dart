import 'package:material_ui/material_ui.dart';

import '../models/auth_service.dart';
import '../viewmodels/login_view_model.dart';
import 'theme/app_theme.dart';
import 'widgets/floating_gradient_background.dart';

/// VIEW: apenas desenha a tela e repassa as ações ao ViewModel.
class LoginPage extends StatefulWidget {
  const LoginPage({super.key, required this.auth});
  final AuthService auth;
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  late final LoginViewModel _vm;
  final _nome = TextEditingController();
  final _email = TextEditingController();
  final _senha = TextEditingController();

  /// Só aparência: mostra/oculta a senha digitada (não mexe no login).
  bool _senhaVisivel = false;

  @override
  void initState() {
    super.initState();
    _vm = LoginViewModel(widget.auth)..addListener(_mostrarMensagem);
  }

  @override
  void dispose() {
    _vm
      ..removeListener(_mostrarMensagem)
      ..dispose();
    _nome.dispose();
    _email.dispose();
    _senha.dispose();
    super.dispose();
  }

  void _mostrarMensagem() {
    final texto = _vm.consumirMensagem();
    if (texto != null && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(texto)));
    }
  }

  void _enviar() =>
      _vm.enviar(nome: _nome.text, email: _email.text, senha: _senha.text);

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Stack(
      fit: StackFit.expand,
      children: [
        // Fundo decorativo: gradiente amarelo-laranja flutuando devagar.
        const FloatingGradientBackground(),
        // Card centralizado em qualquer tamanho de tela.
        SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: _card(context),
              ),
            ),
          ),
        ),
      ],
    ),
  );

  Widget _card(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      color: Colors.white,
      elevation: 8,
      shadowColor: const Color(0x55B85600),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 20),
        // Redesenha a tela sempre que o ViewModel notificar.
        child: ListenableBuilder(
          listenable: _vm,
          builder: (context, _) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Image.asset(
                'assets/Logo Coolinary.png',
                height: 110,
                fit: BoxFit.contain,
                semanticLabel: 'Coolinary',
              ),
              Semantics(
                header: true,
                child: Text(
                  _vm.modoCadastro ? 'Crie sua conta' : 'Olá, seja bem-vindo!',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.onPrimaryContainer,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _vm.modoCadastro
                    ? 'Leva só um minutinho, prometo.'
                    : 'Entre para cozinhar com a gente.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 20),
              if (_vm.modoCadastro) ...[
                TextField(
                  controller: _nome,
                  autofillHints: const [AutofillHints.name],
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(labelText: 'Nome'),
                ),
                const SizedBox(height: 12),
              ],
              TextField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                decoration: const InputDecoration(labelText: 'E-mail'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _senha,
                obscureText: !_senhaVisivel,
                autofillHints: const [AutofillHints.password],
                onSubmitted: (_) => _vm.ocupado ? null : _enviar(),
                decoration: InputDecoration(
                  labelText: 'Senha',
                  suffixIcon: IconButton(
                    onPressed: () =>
                        setState(() => _senhaVisivel = !_senhaVisivel),
                    tooltip: _senhaVisivel ? 'Ocultar senha' : 'Mostrar senha',
                    icon: Icon(
                      _senhaVisivel
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                    ),
                  ),
                ),
              ),
              CheckboxListTile(
                value: _vm.manterConectado,
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                title: const Text('Manter-me conectado'),
                onChanged: _vm.ocupado
                    ? null
                    : (v) => _vm.alterarManterConectado(v ?? true),
              ),
              FilledButton(
                onPressed: _vm.ocupado ? null : _enviar,
                child: Text(
                  _vm.ocupado
                      ? (_vm.modoCadastro ? 'Cadastrando...' : 'Entrando...')
                      : (_vm.modoCadastro ? 'Cadastrar' : 'Entrar'),
                ),
              ),
              // "ou": separa visualmente as duas formas de entrar.
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  children: [
                    Expanded(child: Divider()),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12),
                      child: Text('ou'),
                    ),
                    Expanded(child: Divider()),
                  ],
                ),
              ),
              OutlinedButton.icon(
                onPressed: _vm.ocupado ? null : _vm.entrarComGoogle,
                icon: const Icon(Icons.account_circle_outlined),
                label: const Text('Continuar com Google'),
              ),
              TextButton(
                onPressed: _vm.ocupado ? null : _vm.alternarModo,
                child: Text(
                  _vm.modoCadastro
                      ? 'Já tenho conta: entrar'
                      : 'Não tenho conta: cadastrar',
                ),
              ),
              if (_vm.ocupado)
                LinearProgressIndicator(
                  semanticsLabel: _vm.modoCadastro ? 'Cadastrando' : 'Entrando',
                ),
            ],
          ),
        ),
      ),
    );
  }
}

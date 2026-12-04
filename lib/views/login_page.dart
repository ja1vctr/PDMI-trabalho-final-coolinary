import 'package:material_ui/material_ui.dart';

import '../models/auth_service.dart';
import '../viewmodels/login_view_model.dart';
import 'theme/deco_brasil.dart';
import 'widgets/deco/azulejo_tile.dart';
import 'widgets/deco/deco_ornaments.dart';

/// VIEW: apenas desenha a tela e repassa as ações ao ViewModel.
///
/// Visual "Art Déco Brasil": pôster verde e ouro com azulejos de objetos da
/// cozinha brasileira + formulário em papel creme.
/// - Telas largas (≥ 960 px): pôster à esquerda, formulário à direita.
/// - Telas estreitas: pôster vira cabeçalho e o formulário vem logo abaixo.
class LoginPage extends StatefulWidget {
  const LoginPage({super.key, required this.auth});
  final AuthService auth;
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage>
    with SingleTickerProviderStateMixin {
  static const _larguraDividida = 960.0;

  late final LoginViewModel _vm;
  final _nome = TextEditingController();
  final _email = TextEditingController();
  final _senha = TextEditingController();

  /// Entrada escalonada dos elementos (desligada com "reduzir movimento").
  late final AnimationController _entrada = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  /// Só aparência: mostra/oculta a senha digitada (não mexe no login).
  bool _senhaVisivel = false;

  @override
  void initState() {
    super.initState();
    _vm = LoginViewModel(widget.auth)..addListener(_mostrarMensagem);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _entrada.value = 1;
    } else if (_entrada.isDismissed) {
      _entrada.forward();
    }
  }

  @override
  void dispose() {
    _vm
      ..removeListener(_mostrarMensagem)
      ..dispose();
    _entrada.dispose();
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
    backgroundColor: DecoColors.papel,
    body: LayoutBuilder(
      builder: (context, c) =>
          c.maxWidth >= _larguraDividida ? _layoutLargo() : _layoutEstreito(),
    ),
  );

  Widget _layoutLargo() => Row(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Expanded(
        flex: 11,
        child: Stack(
          fit: StackFit.expand,
          children: [
            const DecoPosterBackground(side: WaveSide.right),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(56, 40, 64, 40),
                child: DecoFrame(
                  padding: const EdgeInsets.all(32),
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: _Poster(entrada: _entrada, compacto: false),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      Expanded(
        flex: 9,
        child: DecoPaperBackground(
          child: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 32,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: _formulario(context),
                ),
              ),
            ),
          ),
        ),
      ),
    ],
  );

  Widget _layoutEstreito() => DecoPaperBackground(
    child: SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Stack(
            // Moldura ocupa a largura toda, não só a do conteúdo.
            fit: StackFit.passthrough,
            children: [
              const Positioned.fill(
                child: DecoPosterBackground(side: WaveSide.bottom),
              ),
              SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 44),
                  child: DecoFrame(
                    notch: 10,
                    padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
                    child: _Poster(entrada: _entrada, compacto: true),
                  ),
                ),
              ),
            ],
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: _formulario(context),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );

  // ---------------------------------------------------------------------
  // Formulário
  // ---------------------------------------------------------------------

  /// Tema local: verde e ouro no lugar do laranja do app, cantos retos
  /// (Art Déco). O resto do app continua com o tema padrão.
  ThemeData _temaDeco(ThemeData base) {
    const raio = BorderRadius.all(Radius.circular(6));
    const borda = OutlineInputBorder(
      borderRadius: raio,
      borderSide: BorderSide(color: Color(0xFFCDBB9A)),
    );
    const formato = RoundedRectangleBorder(borderRadius: raio);
    return base.copyWith(
      colorScheme: base.colorScheme.copyWith(
        primary: DecoColors.mata,
        onSurfaceVariant: DecoColors.tinta,
      ),
      inputDecorationTheme: base.inputDecorationTheme.copyWith(
        fillColor: Colors.white,
        border: borda,
        enabledBorder: borda,
        focusedBorder: borda.copyWith(
          borderSide: const BorderSide(color: DecoColors.mata, width: 2),
        ),
        prefixIconColor: DecoColors.terracota,
        floatingLabelStyle: const TextStyle(color: DecoColors.mata),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: DecoColors.mata,
          foregroundColor: DecoColors.ouroClaro,
          disabledBackgroundColor: const Color(0xFF55645B),
          disabledForegroundColor: DecoColors.creme,
          minimumSize: const Size(48, 54),
          shape: formato,
          textStyle: DecoFonts.labelStyle(size: 15, weight: 700, spacing: 3),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: DecoColors.mata,
          backgroundColor: Colors.white.withValues(alpha: 0.6),
          side: const BorderSide(color: DecoColors.mata, width: 1.2),
          minimumSize: const Size(48, 52),
          shape: formato,
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: DecoColors.terracota,
          minimumSize: const Size(48, 48),
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? DecoColors.mata : null,
        ),
        checkColor: const WidgetStatePropertyAll(DecoColors.ouroClaro),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: DecoColors.mata,
        linearTrackColor: DecoColors.creme,
      ),
    );
  }

  Widget _formulario(BuildContext context) {
    final theme = Theme.of(context);
    return Theme(
      data: _temaDeco(theme),
      child: _Reveal(
        entrada: _entrada,
        inicio: 0.15,
        fim: 0.7,
        child: DecoFrame(
          color: DecoColors.ouroVelho,
          fill: const Color(0xFFFCF8F1),
          shadowColor: DecoColors.cacau.withValues(alpha: 0.35),
          padding: const EdgeInsets.fromLTRB(28, 32, 28, 24),
          // Redesenha a tela sempre que o ViewModel notificar.
          child: ListenableBuilder(
            listenable: _vm,
            builder: (context, _) => _camposEBotoes(context),
          ),
        ),
      ),
    );
  }

  Widget _camposEBotoes(BuildContext context) {
    final cadastro = _vm.modoCadastro;
    final ocupado = _vm.ocupado;
    const troca = Duration(milliseconds: 250);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          cadastro ? 'NOVO POR AQUI?' : 'BEM-VINDO À MESA',
          textAlign: TextAlign.center,
          style: DecoFonts.labelStyle(
            size: 13,
            spacing: 3.5,
            color: DecoColors.terracota,
          ),
        ),
        const SizedBox(height: 6),
        AnimatedSwitcher(
          duration: troca,
          child: Semantics(
            key: ValueKey(cadastro),
            header: true,
            child: Text(
              cadastro ? 'Puxe uma cadeira' : 'Que bom te ver!',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: DecoFonts.display,
                fontSize: 38,
                height: 1.1,
                fontWeight: FontWeight.w700,
                color: DecoColors.mata,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          cadastro
              ? 'Crie sua conta: leva só um minutinho, prometo.'
              : 'A mesa está posta. Entre para cozinhar com a gente.',
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 15,
            color: DecoColors.tinta,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 18),
        const DiamondDivider(color: DecoColors.ouroVelho),
        const SizedBox(height: 20),
        AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AnimatedSize(
                duration: troca,
                curve: Curves.easeOut,
                child: cadastro
                    ? Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: TextField(
                          controller: _nome,
                          autofillHints: const [AutofillHints.name],
                          textCapitalization: TextCapitalization.words,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            labelText: 'Nome',
                            prefixIcon: Icon(Icons.person_outline),
                          ),
                        ),
                      )
                    : const SizedBox(width: double.infinity),
              ),
              TextField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'E-mail',
                  prefixIcon: Icon(Icons.mail_outline),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _senha,
                obscureText: !_senhaVisivel,
                autofillHints: const [AutofillHints.password],
                onSubmitted: (_) => ocupado ? null : _enviar(),
                decoration: InputDecoration(
                  labelText: 'Senha',
                  helperText: cadastro ? 'Mínimo de 6 caracteres.' : null,
                  prefixIcon: const Icon(Icons.lock_outline),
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
            ],
          ),
        ),
        const SizedBox(height: 4),
        CheckboxListTile(
          value: _vm.manterConectado,
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          title: const Text('Manter-me conectado'),
          onChanged: ocupado
              ? null
              : (v) => _vm.alterarManterConectado(v ?? true),
        ),
        const SizedBox(height: 4),
        FilledButton(
          onPressed: ocupado ? null : _enviar,
          child: Text(
            ocupado
                ? (cadastro ? 'CADASTRANDO...' : 'ENTRANDO...')
                : (cadastro ? 'CADASTRAR' : 'ENTRAR'),
          ),
        ),
        if (ocupado)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: LinearProgressIndicator(
              semanticsLabel: cadastro ? 'Cadastrando' : 'Entrando',
            ),
          ),
        // "ou": separa visualmente as duas formas de entrar.
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 14),
          child: DiamondDivider(
            label: 'ou',
            color: DecoColors.ouroVelho,
            style: TextStyle(color: DecoColors.tinta),
          ),
        ),
        OutlinedButton.icon(
          onPressed: ocupado ? null : _vm.entrarComGoogle,
          icon: const Icon(Icons.account_circle_outlined),
          label: const Text('Continuar com Google'),
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: ocupado ? null : _vm.alternarModo,
          child: Text.rich(
            TextSpan(
              text: cadastro ? 'Já tem conta? ' : 'Ainda não tem conta? ',
              style: const TextStyle(color: DecoColors.tinta),
              children: [
                TextSpan(
                  text: cadastro ? 'Entrar' : 'Cadastre-se',
                  style: const TextStyle(
                    color: DecoColors.terracota,
                    fontWeight: FontWeight.w700,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ],
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }
}

// -----------------------------------------------------------------------
// Pôster
// -----------------------------------------------------------------------

class _Poster extends StatelessWidget {
  const _Poster({required this.entrada, required this.compacto});

  final Animation<double> entrada;

  /// Versão cabeçalho para celular.
  final bool compacto;

  static const _motivos = AzulejoMotivo.values;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        // Celular pequeno: tudo um pouco menor para o botão "Entrar"
        // continuar visível sem rolar.
        final estreito = compacto && c.maxWidth < 420;
        final tagline = DecoFonts.labelStyle(
          size: compacto ? 11.5 : 14,
          spacing: estreito ? 1.8 : (compacto ? 2.5 : 4),
        );
        // No celular, os três azulejos dividem a largura disponível.
        final tile = compacto
            ? ((c.maxWidth - 3 * 8 - 3 * 8) / 3).clamp(56.0, 80.0)
            : 116.0;
        final logo = DecoLogotype(size: compacto ? 36 : 60);
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _Reveal(
              entrada: entrada,
              inicio: 0,
              fim: 0.45,
              child: DecoEmblem(width: compacto ? 170 : 300),
            ),
            SizedBox(height: compacto ? 10 : 16),
            _Reveal(
              entrada: entrada,
              inicio: 0.1,
              fim: 0.55,
              child: compacto
                  ? FittedBox(fit: BoxFit.scaleDown, child: logo)
                  : logo,
            ),
            SizedBox(height: compacto ? 12 : 18),
            _Reveal(
              entrada: entrada,
              inicio: 0.2,
              fim: 0.65,
              child: SizedBox(
                width: compacto ? null : 560,
                child: DiamondDivider(
                  label: 'RECEITAS COM SABOR DE CASA',
                  style: tagline,
                  lineLength: estreito ? 0 : (compacto ? 24 : 44),
                ),
              ),
            ),
            SizedBox(height: compacto ? 16 : 40),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < _motivos.length; i++)
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: compacto ? 4 : 10,
                    ),
                    child: _Reveal(
                      entrada: entrada,
                      inicio: 0.3 + i * 0.1,
                      fim: 0.75 + i * 0.08,
                      child: AzulejoTile(motivo: _motivos[i], size: tile),
                    ),
                  ),
              ],
            ),
            if (!compacto) ...[
              const SizedBox(height: 36),
              _Reveal(
                entrada: entrada,
                inicio: 0.55,
                fim: 1,
                child: Text(
                  'DO BRASIL PARA A SUA MESA',
                  style: DecoFonts.labelStyle(
                    size: 12,
                    spacing: 4,
                    color: DecoColors.ouroClaro,
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

/// Surge subindo levemente dentro de um trecho da animação de entrada.
class _Reveal extends StatelessWidget {
  const _Reveal({
    required this.entrada,
    required this.inicio,
    required this.fim,
    required this.child,
  });

  final Animation<double> entrada;
  final double inicio;
  final double fim;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final curva = CurveTween(
      curve: Interval(inicio, fim.clamp(0, 1), curve: Curves.easeOutCubic),
    );
    return FadeTransition(
      opacity: entrada.drive(curva),
      child: SlideTransition(
        position: entrada.drive(
          Tween(begin: const Offset(0, 0.12), end: Offset.zero).chain(curva),
        ),
        child: child,
      ),
    );
  }
}

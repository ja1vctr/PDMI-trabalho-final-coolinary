import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/auth_service.dart';
import 'friendly_errors.dart';

/// VIEWMODEL: guarda o estado da tela de login e as regras
/// (validação, tratamento de erros). Não conhece widgets.
class LoginViewModel extends ChangeNotifier {
  LoginViewModel(this._auth);
  final AuthService _auth;
  bool ocupado = false;
  bool modoCadastro = false;
  bool manterConectado = true;
  String? mensagem;
  bool _descartado = false;

  void alternarModo() {
    modoCadastro = !modoCadastro;
    _notificar();
  }

  void alterarManterConectado(bool valor) {
    manterConectado = valor;
    _notificar();
  }

  /// Entra ou cadastra, conforme o modo atual.
  Future<void> enviar({
    required String nome,
    required String email,
    required String senha,
  }) async {
    final nomeLimpo = nome.trim();
    final emailLimpo = email.trim();
    // Diz exatamente qual campo falta e como corrigir.
    final problema = switch (true) {
      _ when modoCadastro && nomeLimpo.isEmpty =>
        'Informe seu nome para criar a conta.',
      _ when emailLimpo.isEmpty => 'Informe seu e-mail.',
      _ when !emailLimpo.contains('@') || !emailLimpo.contains('.') =>
        'Esse e-mail parece incompleto. Confira o "@" e o final '
            '(ex.: nome@gmail.com).',
      _ when senha.length < 6 => 'A senha precisa ter pelo menos 6 caracteres.',
      _ => null,
    };
    if (problema != null) {
      mensagem = problema;
      _notificar();
      return;
    }
    await _executar(() async {
      await _auth.salvarManterConectado(manterConectado);
      if (modoCadastro) {
        final logado = await _auth.cadastrar(
          nome: nomeLimpo,
          email: emailLimpo,
          senha: senha,
        );
        if (!logado) {
          mensagem = 'Conta criada! Enviamos um link para seu e-mail: confirme e depois entre.';
        }
      } else {
        await _auth.entrar(email: emailLimpo, senha: senha);
      }
    });
  }

  Future<void> entrarComGoogle() => _executar(() async {
    await _auth.salvarManterConectado(manterConectado);
    await _auth.entrarComGoogle();
  });

  /// A View lê a mensagem uma única vez para exibir o SnackBar.
  String? consumirMensagem() {
    final texto = mensagem;
    mensagem = null;
    return texto;
  }

  /// Mostra o progresso, executa a ação e converte erros em mensagem.
  Future<void> _executar(Future<void> Function() acao) async {
    ocupado = true;
    mensagem = null;
    _notificar();
    try {
      await acao();
    } on AuthException catch (e) {
      debugPrint('Erro de autenticação: ${e.message}');
      mensagem = FriendlyErrors.auth(e);
    } catch (e) {
      debugPrint('Erro inesperado no login: $e');
      mensagem = 'Não foi possível entrar agora. Verifique sua internet e tente de novo.';
    } finally {
      ocupado = false;
      _notificar();
    }
  }

  // Após o login a tela sai de cena e o ViewModel é descartado;
  // evita notificar um objeto que já foi descartado.
  void _notificar() {
    if (!_descartado) notifyListeners();
  }

  @override
  void dispose() {
    _descartado = true;
    super.dispose();
  }
}

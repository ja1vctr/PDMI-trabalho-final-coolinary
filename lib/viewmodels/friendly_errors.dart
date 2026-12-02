import 'package:supabase_flutter/supabase_flutter.dart';

/// Mensagens de erro em linguagem simples (heurísticas 2 e 9 de Nielsen):
/// dizem o que aconteceu, o motivo provável e como resolver, sem códigos
/// técnicos nem textos em inglês vindos do servidor.
abstract final class FriendlyErrors {
  static const _checkInternet =
      'Verifique sua internet e toque em "Tentar novamente".';

  /// Falha de rede ou da API de receitas.
  static String connection(String what) =>
      'Não conseguimos carregar $what. $_checkInternet';

  /// Erros do banco da comunidade (Supabase).
  static String community(PostgrestException error, String action) {
    final message = error.message.toLowerCase();
    final code = error.code ?? '';
    final noPermission =
        code == '42501' ||
        code.startsWith('PGRST3') ||
        message.contains('jwt') ||
        message.contains('permission') ||
        message.contains('row-level');
    if (noPermission) {
      return 'Não foi possível $action: sua sessão expirou. '
          'Saia da conta e entre de novo para continuar.';
    }
    return 'Não foi possível $action: o servidor da comunidade não '
        'respondeu. Aguarde alguns segundos e tente de novo.';
  }

  /// Erros de login e cadastro.
  static String auth(AuthException error) {
    final message = error.message.toLowerCase();
    if (message.contains('invalid login credentials')) {
      return 'E-mail ou senha incorretos. Confira os dados ou use '
          '"Continuar com Google".';
    }
    if (message.contains('email not confirmed')) {
      return 'Seu e-mail ainda não foi confirmado. Abra o link que enviamos '
          'para sua caixa de entrada (veja também o spam).';
    }
    if (message.contains('already registered') ||
        message.contains('already exists')) {
      return 'Já existe uma conta com esse e-mail. Toque em '
          '"Já tenho conta: entrar".';
    }
    if (message.contains('password')) {
      return 'Essa senha não foi aceita. Use pelo menos 6 caracteres.';
    }
    if (message.contains('rate limit') || error.statusCode == '429') {
      return 'Muitas tentativas seguidas. Espere um minuto e tente de novo.';
    }
    return 'Não foi possível entrar agora. Verifique sua internet e tente '
        'de novo.';
  }
}

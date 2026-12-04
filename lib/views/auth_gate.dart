import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/auth_service.dart';
import '../views/home_view.dart';
import '../views/login_page.dart';

/// NAVEGAÇÃO: a cada mudança de autenticação (login, logout,
/// retorno do Google), decide qual tela exibir.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key, required this.auth});
  final AuthService auth;

  @override
  Widget build(BuildContext context) => StreamBuilder<AuthState>(
    stream: auth.mudancas,
    builder: (context, _) {
      final usuario = auth.usuarioAtual;
      return usuario == null
          ? LoginPage(auth: auth)
          : HomeView(usuario: usuario, auth: auth);
    },
  );
}

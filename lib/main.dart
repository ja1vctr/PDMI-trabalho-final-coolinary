import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'config/supabase_config.dart';
import 'models/auth_service.dart';
import 'views/auth_gate.dart';
import 'views/theme/app_theme.dart';
import 'views/widgets/help_guide.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SupabaseConfig.validate();

  await Supabase.initialize(
    url: SupabaseConfig.url,
    publishableKey: SupabaseConfig.publishableKey,
  );

  final auth = AuthService();
  await auth.aplicarManterConectado();

  runApp(ReceitasApp(auth: auth));
}

class ReceitasApp extends StatelessWidget {
  const ReceitasApp({super.key, required this.auth});

  final AuthService auth;

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Casa Cuia',
    // Português em textos padrão do Flutter (ex.: "Voltar") e nos leitores
    // de tela, que passam a pronunciar o conteúdo no idioma certo.
    locale: const Locale('pt', 'BR'),
    supportedLocales: const [Locale('pt', 'BR')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    theme: buildAppTheme(),
    // Guia de ajuda (livrinho) disponível em todas as telas.
    navigatorKey: appNavigatorKey,
    builder: (context, child) => HelpGuideHost(child: child!),
    home: AuthGate(auth: auth),
  );
}

import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'config/supabase_config.dart';
import 'models/auth_service.dart';
import 'views/auth_gate.dart';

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
    title: 'Coolinary',
    theme: ThemeData(
      colorSchemeSeed: const Color(0xFFf57c00),
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(),
      ),
    ),
    home: AuthGate(auth: auth),
  );
}

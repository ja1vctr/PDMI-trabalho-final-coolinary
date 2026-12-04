import 'package:app_receitas/models/auth_service.dart';
import 'package:app_receitas/views/home_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// A tela inicial não pode estourar o layout em celulares pequenos nem em
/// telas largas (o museu do fundo muda de arranjo conforme a largura).
void main() {
  for (final size in const [Size(360, 740), Size(412, 915), Size(1920, 1080)]) {
    testWidgets('tela inicial cabe em ${size.width.toInt()}x'
        '${size.height.toInt()}', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final user = User(
        id: '1',
        appMetadata: const {},
        userMetadata: const {'full_name': 'Maria da Silva'},
        aud: '',
        createdAt: '',
        email: 'maria@exemplo.com',
      );
      await tester.pumpWidget(
        MaterialApp(
          home: HomeView(
            usuario: user,
            auth: AuthService(
              auth: GoTrueClient(
                url: 'http://localhost',
                autoRefreshToken: false,
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
      expect(find.text('Categorias'), findsOneWidget);
      expect(find.text('Receitas da comunidade'), findsOneWidget);

      // Desmonta a tela para encerrar o relógio do museu.
      await tester.pumpWidget(const SizedBox());
    });
  }
}

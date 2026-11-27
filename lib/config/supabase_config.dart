/// Configurações públicas do Supabase recebidas em tempo de compilação.
///
/// Use `--dart-define-from-file=.env.json` para não versionar os valores.
class SupabaseConfig {
  static const String url = String.fromEnvironment('SUPABASE_URL');
  static const String publishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
  );

  static void validate() {
    if (url.isEmpty || publishableKey.isEmpty) {
      throw StateError(
        'Configure SUPABASE_URL e SUPABASE_PUBLISHABLE_KEY no arquivo '
        '.env.json e execute com --dart-define-from-file=.env.json.',
      );
    }
  }
}

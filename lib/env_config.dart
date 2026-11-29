/// Runtime environment configuration supplied via `--dart-define-from-file=.env`.
class EnvConfig {
  EnvConfig._();

  static const String _rawSupabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
  );

  /// Normalizes accidental trailing paths (e.g. `/rest/v1/`) to the project origin.
  static String get supabaseUrl {
    final trimmed = _rawSupabaseUrl.trim();
    final uri = Uri.tryParse(trimmed);
    if (uri != null && uri.hasScheme && uri.host.isNotEmpty) {
      return uri.origin;
    }
    return trimmed;
  }

  static bool get isConfigured =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;

  static void assertConfigured() {
    if (!isConfigured) {
      throw StateError(
        'Missing SUPABASE_URL or SUPABASE_ANON_KEY. '
        'Run with --dart-define-from-file=.env',
      );
    }
  }
}

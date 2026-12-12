/// Runtime configuration passed in at build time via `--dart-define`.
///
/// Use `--dart-define-from-file=config/dev.json` (see `config/example.json`).
final class AppConfig {
  const new({required this.supabaseUrl, required this.supabasePublishableKey});

  /// Reads the configuration from compile-time environment declarations.
  ///
  /// Throws an [AppConfigException] if a required value is missing or invalid.
  factory fromEnvironment() => AppConfig.parse(
    supabaseUrl: const String.fromEnvironment('SUPABASE_URL'),
    supabasePublishableKey: const String.fromEnvironment(
      'SUPABASE_PUBLISHABLE_KEY',
    ),
  );

  /// Validates raw values and builds an [AppConfig].
  factory parse({
    required String supabaseUrl,
    required String supabasePublishableKey,
  }) {
    final missing = [
      if (supabaseUrl.trim().isEmpty) 'SUPABASE_URL',
      if (supabasePublishableKey.trim().isEmpty) 'SUPABASE_PUBLISHABLE_KEY',
    ];
    if (missing.isNotEmpty) {
      throw AppConfigException(
        'Missing configuration: ${missing.join(', ')}. '
        'Run with --dart-define-from-file=config/dev.json.',
      );
    }

    final uri = Uri.tryParse(supabaseUrl.trim());
    if (uri == null ||
        !uri.hasAuthority ||
        !(uri.isScheme('https') || uri.isScheme('http'))) {
      throw AppConfigException('SUPABASE_URL is not a valid URL: $supabaseUrl');
    }

    return AppConfig(
      supabaseUrl: uri.toString(),
      supabasePublishableKey: supabasePublishableKey.trim(),
    );
  }

  final String supabaseUrl;

  /// The publishable (formerly "anon") key. Never put a secret key here.
  final String supabasePublishableKey;
}

/// Thrown when the build-time configuration is incomplete or invalid.
final class AppConfigException implements Exception {
  const new(this.message);

  final String message;

  @override
  String toString() => 'AppConfigException: $message';
}

import 'package:fitness_app/core/config/app_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppConfig.parse', () {
    test('accepts a valid URL and key', () {
      final config = AppConfig.parse(
        supabaseUrl: ' https://abc.supabase.co ',
        supabasePublishableKey: ' sb_publishable_123 ',
      );

      expect(config.supabaseUrl, 'https://abc.supabase.co');
      expect(config.supabasePublishableKey, 'sb_publishable_123');
    });

    test('accepts a local http URL', () {
      final config = AppConfig.parse(
        supabaseUrl: 'http://127.0.0.1:54321',
        supabasePublishableKey: 'key',
      );

      expect(config.supabaseUrl, 'http://127.0.0.1:54321');
    });

    test('names all missing values', () {
      expect(
        () => AppConfig.parse(supabaseUrl: '', supabasePublishableKey: ' '),
        throwsA(
          isA<AppConfigException>().having(
            (e) => e.message,
            'message',
            allOf(
              contains('SUPABASE_URL'),
              contains('SUPABASE_PUBLISHABLE_KEY'),
            ),
          ),
        ),
      );
    });

    for (final url in [
      'not a url',
      'ftp://abc.supabase.co',
      'abc.supabase.co',
    ]) {
      test('rejects invalid URL "$url"', () {
        expect(
          () => AppConfig.parse(supabaseUrl: url, supabasePublishableKey: 'k'),
          throwsA(isA<AppConfigException>()),
        );
      });
    }
  });
}

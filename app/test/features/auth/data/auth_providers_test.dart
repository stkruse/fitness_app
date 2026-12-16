import 'package:fitness_app/features/auth/data/auth_providers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('authRedirectUrlFor', () {
    test('uses the app link on Android and iOS', () {
      for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
        expect(
          authRedirectUrlFor(isWeb: false, platform: platform),
          authRedirectUrl,
        );
      }
    });

    test('uses the site URL on desktop, where links cannot open the app', () {
      for (final platform in [
        TargetPlatform.linux,
        TargetPlatform.macOS,
        TargetPlatform.windows,
      ]) {
        expect(authRedirectUrlFor(isWeb: false, platform: platform), isNull);
      }
    });

    test('uses the site URL on the web', () {
      expect(
        authRedirectUrlFor(isWeb: true, platform: TargetPlatform.android),
        isNull,
      );
    });
  });
}

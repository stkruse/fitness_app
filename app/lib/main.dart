import 'package:fitness_app/app/fitness_app.dart';
import 'package:fitness_app/core/config/app_config.dart';
import 'package:fitness_app/features/auth/data/secure_session_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final config = AppConfig.fromEnvironment();
  await Supabase.initialize(
    url: config.supabaseUrl,
    publishableKey: config.supabasePublishableKey,
    authOptions: const FlutterAuthClientOptions(
      // Keep the refresh token in the Keychain / Keystore on mobile.
      // On the web, the SDK's default browser storage is used.
      localStorage: kIsWeb ? null : SecureSessionStorage(),
    ),
  );

  runApp(const ProviderScope(child: FitnessApp()));
}

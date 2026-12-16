import 'package:fitness_app/core/supabase/supabase_providers.dart';
import 'package:fitness_app/features/auth/data/account_deletion_api.dart';
import 'package:fitness_app/features/auth/data/supabase_auth_repository.dart';
import 'package:fitness_app/features/auth/domain/auth_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'auth_providers.g.dart';

/// Deep link that auth emails lead back to on mobile.
/// Must be listed in the Supabase redirect URLs and in the native configs.
const authRedirectUrl = 'skaifit://auth-callback';

@Riverpod(keepAlive: true)
AuthRepository authRepository(Ref ref) {
  final client = ref.watch(supabaseClientProvider);
  return SupabaseAuthRepository(
    auth: client.auth,
    accountDeletionApi: SupabaseAccountDeletionApi(client),
    // On the web, Supabase redirects to the configured site URL.
    redirectUrl: kIsWeb ? null : authRedirectUrl,
  );
}

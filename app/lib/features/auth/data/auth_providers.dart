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

/// The redirect for links in auth emails on the current platform.
///
/// Only Android and iOS can open the app from a link. Elsewhere the link
/// confirms the address on the Supabase site URL, and the user enters the
/// code from the same email in the app instead.
String? authRedirectUrlFor({
  required bool isWeb,
  required TargetPlatform platform,
}) {
  if (isWeb) return null;
  return switch (platform) {
    TargetPlatform.android || TargetPlatform.iOS => authRedirectUrl,
    TargetPlatform.fuchsia ||
    TargetPlatform.linux ||
    TargetPlatform.macOS ||
    TargetPlatform.windows => null,
  };
}

@Riverpod(keepAlive: true)
AuthRepository authRepository(Ref ref) {
  final client = ref.watch(supabaseClientProvider);
  return SupabaseAuthRepository(
    auth: client.auth,
    accountDeletionApi: SupabaseAccountDeletionApi(client),
    redirectUrl: authRedirectUrlFor(
      isWeb: kIsWeb,
      platform: defaultTargetPlatform,
    ),
  );
}

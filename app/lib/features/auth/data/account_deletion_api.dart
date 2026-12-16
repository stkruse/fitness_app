import 'package:supabase_flutter/supabase_flutter.dart';

/// Deletes the signed-in user's account on the server.
abstract interface class AccountDeletionApi {
  Future<void> deleteOwnAccount();
}

/// Calls the `delete_own_account` database function, which removes the auth
/// user and, by cascade, all of the user's data.
final class SupabaseAccountDeletionApi implements AccountDeletionApi {
  const new(this._client);

  final SupabaseClient _client;

  @override
  Future<void> deleteOwnAccount() => _client.rpc<void>('delete_own_account');
}

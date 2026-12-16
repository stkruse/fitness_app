import 'package:fitness_app/features/auth/data/auth_providers.dart';
import 'package:fitness_app/features/auth/domain/auth_status.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'auth_status_provider.g.dart';

/// The current [AuthStatus], kept in sync with the auth backend.
@Riverpod(keepAlive: true)
class AuthStatusNotifier extends _$AuthStatusNotifier {
  @override
  AuthStatus build() {
    final repository = ref.watch(authRepositoryProvider);
    final subscription = repository.watchStatus().listen(
      (status) => state = status,
    );
    ref.onDispose(subscription.cancel);
    return repository.currentStatus;
  }
}

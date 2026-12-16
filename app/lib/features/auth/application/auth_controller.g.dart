// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Runs auth actions for the screens and tracks whether one is in progress.
///
/// The state is `true` while a request is running, so screens can disable
/// their buttons. Each action returns its [Result] for the screen to show.

@ProviderFor(AuthController)
final authControllerProvider = AuthControllerProvider._();

/// Runs auth actions for the screens and tracks whether one is in progress.
///
/// The state is `true` while a request is running, so screens can disable
/// their buttons. Each action returns its [Result] for the screen to show.
final class AuthControllerProvider
    extends $NotifierProvider<AuthController, bool> {
  /// Runs auth actions for the screens and tracks whether one is in progress.
  ///
  /// The state is `true` while a request is running, so screens can disable
  /// their buttons. Each action returns its [Result] for the screen to show.
  AuthControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'authControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$authControllerHash();

  @$internal
  @override
  AuthController create() => AuthController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$authControllerHash() => r'54953b0c8322a8450d60a2259f1a7cc1741046e2';

/// Runs auth actions for the screens and tracks whether one is in progress.
///
/// The state is `true` while a request is running, so screens can disable
/// their buttons. Each action returns its [Result] for the screen to show.

abstract class _$AuthController extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

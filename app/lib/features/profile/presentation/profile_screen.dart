import 'package:fitness_app/app/theme/app_tokens.dart';
import 'package:fitness_app/core/result/result.dart';
import 'package:fitness_app/features/auth/application/auth_controller.dart';
import 'package:fitness_app/features/auth/application/auth_status_provider.dart';
import 'package:fitness_app/features/auth/domain/auth_status.dart';
import 'package:fitness_app/features/auth/presentation/auth_messages.dart';
import 'package:fitness_app/l10n/generated/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Account information, sign-out and account deletion.
class ProfileScreen extends ConsumerWidget {
  const new({super.key});

  Future<void> _deleteAccount(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => const _DeleteAccountDialog(),
    );
    if (confirmed != true) return;

    final result = await ref
        .read(authControllerProvider.notifier)
        .deleteAccount();
    if (result case Error(:final failure)) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.authFailureMessage(failure))),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final isLoading = ref.watch(authControllerProvider);
    final email = switch (ref.watch(authStatusProvider)) {
      SignedIn(:final user) || PasswordRecovery(:final user) => user.email,
      SignedOut() => '',
    };

    return Scaffold(
      appBar: AppBar(title: Text(l10n.profileTitle)),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.m),
        children: [
          Text(l10n.profileBody(email), style: theme.textTheme.bodyLarge),
          const SizedBox(height: AppSpacing.l),
          OutlinedButton.icon(
            onPressed: isLoading
                ? null
                : () => ref.read(authControllerProvider.notifier).signOut(),
            icon: const Icon(Icons.logout),
            label: Text(l10n.signOutButton),
          ),
          const SizedBox(height: AppSpacing.xxl),
          TextButton.icon(
            onPressed: isLoading ? null : () => _deleteAccount(context, ref),
            style: TextButton.styleFrom(
              foregroundColor: theme.colorScheme.error,
            ),
            icon: const Icon(Icons.delete_forever_outlined),
            label: Text(l10n.deleteAccountButton),
          ),
        ],
      ),
    );
  }
}

class _DeleteAccountDialog extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    return AlertDialog(
      title: Text(l10n.deleteAccountDialogTitle),
      content: Text(l10n.deleteAccountDialogBody),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: colorScheme.error,
            foregroundColor: colorScheme.onError,
          ),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l10n.deleteAccountConfirm),
        ),
      ],
    );
  }
}

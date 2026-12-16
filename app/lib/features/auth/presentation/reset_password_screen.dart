import 'package:fitness_app/app/theme/app_tokens.dart';
import 'package:fitness_app/core/result/result.dart';
import 'package:fitness_app/features/auth/application/auth_controller.dart';
import 'package:fitness_app/features/auth/presentation/auth_messages.dart';
import 'package:fitness_app/features/auth/presentation/widgets/auth_fields.dart';
import 'package:fitness_app/features/auth/presentation/widgets/auth_form_layout.dart';
import 'package:fitness_app/l10n/generated/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Shown after the user opened a password reset link. The router leaves
/// this screen once the new password is saved.
class ResetPasswordScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<ResetPasswordScreen> createState() =>
      _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends ConsumerState<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _password.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _error = null);

    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    final result = await ref
        .read(authControllerProvider.notifier)
        .updatePassword(_password.text);

    switch (result) {
      case Success():
        messenger.showSnackBar(SnackBar(content: Text(l10n.passwordUpdated)));
      case Error(:final failure):
        if (mounted) {
          setState(() => _error = l10n.authFailureMessage(failure));
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AuthFormLayout(
      title: l10n.resetPasswordTitle,
      children: [
        Form(
          key: _formKey,
          child: AutofillGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                PasswordField(
                  controller: _password,
                  label: l10n.newPasswordLabel,
                  validateStrength: true,
                  isNewPassword: true,
                ),
                const SizedBox(height: AppSpacing.m),
                PasswordField(
                  controller: _confirmation,
                  label: l10n.confirmPasswordLabel,
                  matches: _password,
                  isNewPassword: true,
                  onSubmitted: _submit,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.l),
        FormErrorText(_error),
        SubmitButton(
          label: l10n.resetPasswordButton,
          onPressed: _submit,
          isLoading: ref.watch(authControllerProvider),
        ),
      ],
    );
  }
}

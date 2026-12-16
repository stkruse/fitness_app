import 'package:fitness_app/app/router/app_routes.dart';
import 'package:fitness_app/app/theme/app_tokens.dart';
import 'package:fitness_app/core/result/result.dart';
import 'package:fitness_app/features/auth/application/auth_controller.dart';
import 'package:fitness_app/features/auth/domain/auth_repository.dart';
import 'package:fitness_app/features/auth/presentation/auth_messages.dart';
import 'package:fitness_app/features/auth/presentation/widgets/auth_fields.dart';
import 'package:fitness_app/features/auth/presentation/widgets/auth_form_layout.dart';
import 'package:fitness_app/features/auth/presentation/widgets/verify_code_form.dart';
import 'package:fitness_app/l10n/generated/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Registration with email and password. When the email must be confirmed
/// first, the screen asks for the code from the confirmation email.
class SignUpScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends ConsumerState<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();
  String? _error;

  /// Set once the confirmation email has been sent.
  String? _confirmationSentTo;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _error = null);

    final email = _email.text.trim();
    final result = await ref
        .read(authControllerProvider.notifier)
        .signUp(email: email, password: _password.text);

    if (!mounted) return;
    setState(() {
      switch (result) {
        case Success(value: SignUpOutcome.confirmationRequired):
          _confirmationSentTo = email;
        case Success(value: SignUpOutcome.signedIn):
          // The router navigates once the auth status changes.
          break;
        case Error(:final failure):
          _error = AppLocalizations.of(context).authFailureMessage(failure);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final sentTo = _confirmationSentTo;

    if (sentTo != null) {
      final controller = ref.read(authControllerProvider.notifier);
      return VerifyCodeForm(
        title: l10n.confirmEmailTitle,
        message: l10n.confirmEmailBody(sentTo),
        submitLabel: l10n.confirmCodeButton,
        onSubmit: (code) =>
            controller.verifySignUpCode(email: sentTo, code: code),
        onResend: () => controller.resendSignUpCode(sentTo),
        signInLabel: l10n.alreadyConfirmedLink,
      );
    }

    return AuthFormLayout(
      title: l10n.signUpTitle,
      subtitle: l10n.signUpSubtitle,
      children: [
        Form(
          key: _formKey,
          child: AutofillGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                EmailField(controller: _email),
                const SizedBox(height: AppSpacing.m),
                PasswordField(
                  controller: _password,
                  label: l10n.passwordLabel,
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
          label: l10n.signUpButton,
          onPressed: _submit,
          isLoading: ref.watch(authControllerProvider),
        ),
        const SizedBox(height: AppSpacing.l),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(l10n.haveAccountPrompt),
            TextButton(
              onPressed: () => context.go(AppRoutes.signIn),
              child: Text(l10n.signInLink),
            ),
          ],
        ),
      ],
    );
  }
}

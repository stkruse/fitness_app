import 'package:fitness_app/app/router/app_routes.dart';
import 'package:fitness_app/app/theme/app_tokens.dart';
import 'package:fitness_app/core/result/result.dart';
import 'package:fitness_app/features/auth/application/auth_controller.dart';
import 'package:fitness_app/features/auth/presentation/auth_messages.dart';
import 'package:fitness_app/features/auth/presentation/widgets/auth_fields.dart';
import 'package:fitness_app/features/auth/presentation/widgets/auth_form_layout.dart';
import 'package:fitness_app/l10n/generated/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Requests a password reset email.
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  String? _error;
  String? _sentTo;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _error = null);

    final email = _email.text.trim();
    final result = await ref
        .read(authControllerProvider.notifier)
        .sendPasswordResetEmail(email);

    if (!mounted) return;
    setState(() {
      switch (result) {
        case Success():
          _sentTo = email;
        case Error(:final failure):
          _error = AppLocalizations.of(context).authFailureMessage(failure);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final sentTo = _sentTo;

    if (sentTo != null) {
      return AuthFormLayout(
        title: l10n.resetLinkSentTitle,
        subtitle: l10n.resetLinkSentBody(sentTo),
        showBackButton: true,
        children: [
          FilledButton(
            onPressed: () => context.go(AppRoutes.signIn),
            child: Text(l10n.backToSignIn),
          ),
        ],
      );
    }

    return AuthFormLayout(
      title: l10n.forgotPasswordTitle,
      subtitle: l10n.forgotPasswordSubtitle,
      showBackButton: true,
      children: [
        Form(
          key: _formKey,
          child: EmailField(controller: _email),
        ),
        const SizedBox(height: AppSpacing.l),
        FormErrorText(_error),
        SubmitButton(
          label: l10n.sendResetLinkButton,
          onPressed: _submit,
          isLoading: ref.watch(authControllerProvider),
        ),
      ],
    );
  }
}

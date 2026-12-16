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

/// Asks for the code from an auth email.
///
/// Works on every platform. On Android and iOS the link in the same email
/// opens the app instead, so entering the code is optional there.
class VerifyCodeForm extends ConsumerStatefulWidget {
  const new({
    required this.title,
    required this.message,
    required this.submitLabel,
    required this.onSubmit,
    this.onResend,
    super.key,
  });

  final String title;
  final String message;
  final String submitLabel;

  /// Verifies the code. Navigation on success is left to the router.
  final Future<Result<void>> Function(String code) onSubmit;

  /// Sends the email again. Hidden when `null`.
  final Future<Result<void>> Function()? onResend;

  @override
  ConsumerState<VerifyCodeForm> createState() => _VerifyCodeFormState();
}

class _VerifyCodeFormState extends ConsumerState<VerifyCodeForm> {
  final _formKey = GlobalKey<FormState>();
  final _code = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _error = null);

    final result = await widget.onSubmit(_code.text);
    if (!mounted) return;
    if (result case Error(:final failure)) {
      setState(
        () => _error = AppLocalizations.of(context).authFailureMessage(failure),
      );
    }
  }

  Future<void> _resend(Future<Result<void>> Function() resend) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final result = await resend();
    messenger.showSnackBar(
      SnackBar(
        content: Text(switch (result) {
          Success() => l10n.codeResent,
          Error(:final failure) => l10n.authFailureMessage(failure),
        }),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isLoading = ref.watch(authControllerProvider);
    final onResend = widget.onResend;

    return AuthFormLayout(
      title: widget.title,
      subtitle: widget.message,
      children: [
        Form(
          key: _formKey,
          child: CodeField(controller: _code, onSubmitted: _submit),
        ),
        const SizedBox(height: AppSpacing.l),
        FormErrorText(_error),
        SubmitButton(
          label: widget.submitLabel,
          onPressed: _submit,
          isLoading: isLoading,
        ),
        const SizedBox(height: AppSpacing.m),
        if (onResend != null)
          TextButton(
            onPressed: isLoading ? null : () => _resend(onResend),
            child: Text(l10n.resendCodeButton),
          ),
        TextButton(
          onPressed: () => context.go(AppRoutes.signIn),
          child: Text(l10n.backToSignIn),
        ),
      ],
    );
  }
}

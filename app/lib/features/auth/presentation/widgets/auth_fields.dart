import 'package:fitness_app/app/theme/app_tokens.dart';
import 'package:fitness_app/features/auth/domain/credentials_validator.dart';
import 'package:fitness_app/features/auth/presentation/auth_messages.dart';
import 'package:fitness_app/l10n/generated/app_localizations.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Email input with validation.
class EmailField extends StatelessWidget {
  const new({required this.controller, super.key});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(labelText: l10n.emailLabel),
      keyboardType: TextInputType.emailAddress,
      textInputAction: TextInputAction.next,
      autofillHints: const [AutofillHints.email],
      autocorrect: false,
      validator: (value) => l10n.emailErrorMessage(
        CredentialsValidator.validateEmail(value ?? ''),
      ),
    );
  }
}

/// Input for the numeric code from an auth email.
class CodeField extends StatelessWidget {
  const new({required this.controller, this.onSubmitted, super.key});

  final TextEditingController controller;
  final VoidCallback? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(labelText: l10n.codeLabel),
      keyboardType: TextInputType.number,
      textInputAction: TextInputAction.done,
      autofillHints: const [AutofillHints.oneTimeCode],
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(10),
      ],
      onFieldSubmitted: (_) => onSubmitted?.call(),
      validator: (value) =>
          l10n.codeErrorMessage(CredentialsValidator.validateCode(value ?? '')),
    );
  }
}

/// Password input with a visibility toggle.
///
/// With [validateStrength], the password must meet the password policy
/// (for new passwords). Otherwise it only must not be empty (for sign-in).
class PasswordField extends StatefulWidget {
  const new({
    required this.controller,
    required this.label,
    this.validateStrength = false,
    this.matches,
    this.isNewPassword = false,
    this.onSubmitted,
    super.key,
  });

  final TextEditingController controller;
  final String label;
  final bool validateStrength;

  /// If set, the value must equal this controller's text.
  final TextEditingController? matches;
  final bool isNewPassword;
  final VoidCallback? onSubmitted;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _obscured = true;

  String? _validate(AppLocalizations l10n, String value) {
    final matches = widget.matches;
    if (matches != null) {
      return l10n.passwordErrorMessage(
        CredentialsValidator.validatePasswordConfirmation(matches.text, value),
      );
    }
    if (widget.validateStrength) {
      return l10n.passwordErrorMessage(
        CredentialsValidator.validatePassword(value),
      );
    }
    return value.isEmpty ? l10n.passwordEmptyError : null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return TextFormField(
      controller: widget.controller,
      decoration: InputDecoration(
        labelText: widget.label,
        suffixIcon: IconButton(
          tooltip: _obscured ? l10n.showPassword : l10n.hidePassword,
          icon: Icon(_obscured ? Icons.visibility : Icons.visibility_off),
          onPressed: () => setState(() => _obscured = !_obscured),
        ),
      ),
      obscureText: _obscured,
      autocorrect: false,
      enableSuggestions: false,
      autofillHints: [
        if (widget.isNewPassword)
          AutofillHints.newPassword
        else
          AutofillHints.password,
      ],
      textInputAction: widget.onSubmitted == null
          ? TextInputAction.next
          : TextInputAction.done,
      onFieldSubmitted: (_) => widget.onSubmitted?.call(),
      inputFormatters: [FilteringTextInputFormatter.deny(RegExp(r'[\n\r]'))],
      validator: (value) => _validate(l10n, value ?? ''),
    );
  }
}

/// A primary button that shows a progress indicator while [isLoading].
class SubmitButton extends StatelessWidget {
  const new({
    required this.label,
    required this.onPressed,
    required this.isLoading,
    super.key,
  });

  final String label;
  final VoidCallback onPressed;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: isLoading ? null : onPressed,
      child: isLoading
          ? const SizedBox.square(
              dimension: AppSpacing.l,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Text(label),
    );
  }
}

/// An error message shown above a form's submit button.
class FormErrorText extends StatelessWidget {
  const new(this.message, {super.key});

  final String? message;

  @override
  Widget build(BuildContext context) {
    final message = this.message;
    if (message == null) return const SizedBox.shrink();
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.m),
      child: Semantics(
        liveRegion: true,
        child: Text(message, style: TextStyle(color: colorScheme.error)),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/models/auth_failure.dart';
import '../auth_routes.dart';
import '../providers/auth_form_providers.dart';
import '../widgets/auth_error_banner.dart';
import '../widgets/auth_failure_message.dart';
import '../widgets/auth_form_layout.dart';
import '../widgets/auth_submit_button.dart';
import '../widgets/auth_validators.dart';
import '../widgets/password_field.dart';

/// Chooses a new password with the token of the emailed link
/// (`lockedin://app/reset-password?token=…`).
class ResetPasswordScreen extends ConsumerStatefulWidget {
  const ResetPasswordScreen({required this.token, super.key});

  final String? token;

  @override
  ConsumerState<ResetPasswordScreen> createState() =>
      _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends ConsumerState<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _onSubmit() async {
    if (!_formKey.currentState!.validate()) return;
    final done = await ref
        .read(resetPasswordFormProvider.notifier)
        .submit(token: widget.token!, password: _passwordController.text);
    if (!done || !mounted) return;
    final l10n = AppLocalizations.of(context)!;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(l10n.resetPasswordSuccess)));
    context.go(AuthRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final validators = AuthValidators(l10n);
    final form = ref.watch(resetPasswordFormProvider);
    final failure = form.failure;
    final token = widget.token;

    if (token == null ||
        token.isEmpty ||
        failure?.kind == AuthFailureKind.invalidLink) {
      return InvalidLinkView(
        message: l10n.resetLinkInvalidBody,
        onRequestNewLink: () => context.go(AuthRoutes.forgotPassword),
      );
    }

    return AuthFormLayout(
      icon: LucideIcons.lock,
      title: l10n.resetPasswordTitle,
      subtitle: l10n.resetPasswordSubtitle,
      onBack: () => context.go(AuthRoutes.login),
      children: [
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PasswordField(
                label: l10n.newPassword,
                controller: _passwordController,
                enabled: !form.isSubmitting,
                helperText: l10n.passwordPolicyHint,
                autofillHints: const [AutofillHints.newPassword],
                errorText: form.fieldError('password'),
                onChanged: (_) => ref
                    .read(resetPasswordFormProvider.notifier)
                    .clearFieldError('password'),
                validator: validators.newPassword,
              ),
              const SizedBox(height: 16),
              PasswordField(
                label: l10n.confirmPassword,
                controller: _confirmController,
                enabled: !form.isSubmitting,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _onSubmit(),
                validator: validators.confirmation(
                  () => _passwordController.text,
                ),
              ),
            ],
          ),
        ),
        if (failure != null && needsBanner(failure, const {'password'})) ...[
          const SizedBox(height: 12),
          AuthErrorBanner(message: authFailureMessage(l10n, failure)),
        ],
        const SizedBox(height: 24),
        AuthSubmitButton(
          label: l10n.resetPasswordSubmit,
          isLoading: form.isSubmitting,
          onPressed: _onSubmit,
        ),
      ],
    );
  }
}

/// An emailed link that no longer works, with a way to get a new one.
class InvalidLinkView extends StatelessWidget {
  const InvalidLinkView({
    required this.message,
    required this.onRequestNewLink,
    super.key,
  });

  final String message;
  final VoidCallback onRequestNewLink;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AuthFormLayout(
      icon: LucideIcons.link2Off,
      title: l10n.linkInvalidTitle,
      subtitle: message,
      children: [
        AuthSubmitButton(
          label: l10n.requestNewLink,
          onPressed: onRequestNewLink,
        ),
        const SizedBox(height: 12),
        TextButton(
          onPressed: () => context.go(AuthRoutes.login),
          child: Text(l10n.backToLogin),
        ),
      ],
    );
  }
}

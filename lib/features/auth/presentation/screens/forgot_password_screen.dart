import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../../l10n/app_localizations.dart';
import '../auth_routes.dart';
import '../providers/auth_form_providers.dart';
import '../widgets/auth_error_banner.dart';
import '../widgets/auth_failure_message.dart';
import '../widgets/auth_form_layout.dart';
import '../widgets/auth_submit_button.dart';
import '../widgets/auth_text_field.dart';
import '../widgets/auth_validators.dart';
import '../widgets/resend_link_button.dart';

/// Asks for a password reset link. The answer never tells whether the
/// address has an account.
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({this.initialEmail, super.key});

  final String? initialEmail;

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _emailController = TextEditingController(
    text: widget.initialEmail,
  );
  String? _sentTo;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<bool> _send(String email) {
    return ref.read(forgotPasswordFormProvider.notifier).submit(email);
  }

  Future<void> _onSubmit() async {
    if (!_formKey.currentState!.validate()) return;
    final email = _emailController.text.trim();
    if (await _send(email) && mounted) setState(() => _sentTo = email);
  }

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AuthRoutes.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final form = ref.watch(forgotPasswordFormProvider);
    final failure = form.failure;
    final sentTo = _sentTo;

    if (sentTo != null) {
      return AuthFormLayout(
        icon: LucideIcons.mailCheck,
        title: l10n.resetLinkSentTitle,
        subtitle: l10n.resetLinkSentBody(sentTo),
        onBack: _back,
        children: [
          Text(
            l10n.checkEmailSpamHint,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 24),
          ResendLinkButton(
            startWithCooldown: true,
            onResend: () => _send(sentTo),
          ),
          if (failure != null) ...[
            const SizedBox(height: 12),
            AuthErrorBanner(message: authFailureMessage(l10n, failure)),
          ],
          const SizedBox(height: 12),
          TextButton(
            onPressed: () => context.go(AuthRoutes.login),
            child: Text(l10n.backToLogin),
          ),
        ],
      );
    }

    return AuthFormLayout(
      icon: LucideIcons.keyRound,
      title: l10n.forgotPasswordTitle,
      subtitle: l10n.forgotPasswordSubtitle,
      onBack: _back,
      children: [
        Form(
          key: _formKey,
          child: AuthTextField(
            label: l10n.email,
            controller: _emailController,
            enabled: !form.isSubmitting,
            hintText: 'nom@exemple.com',
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            autocorrect: false,
            autofillHints: const [AutofillHints.email],
            errorText: form.fieldError('email'),
            onChanged: (_) => ref
                .read(forgotPasswordFormProvider.notifier)
                .clearFieldError('email'),
            onFieldSubmitted: (_) => _onSubmit(),
            validator: AuthValidators(l10n).email,
          ),
        ),
        if (failure != null && needsBanner(failure, const {'email'})) ...[
          const SizedBox(height: 12),
          AuthErrorBanner(message: authFailureMessage(l10n, failure)),
        ],
        const SizedBox(height: 24),
        AuthSubmitButton(
          label: l10n.sendResetLink,
          isLoading: form.isSubmitting,
          onPressed: _onSubmit,
        ),
      ],
    );
  }
}

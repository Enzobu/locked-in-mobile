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
import '../widgets/auth_info_banner.dart';
import '../widgets/auth_text_field.dart';
import '../widgets/auth_validators.dart';
import '../widgets/resend_link_button.dart';

/// « Confirm your address »: shown after registration, or from the login
/// screen to get a new confirmation link.
class CheckEmailScreen extends ConsumerStatefulWidget {
  const CheckEmailScreen({this.email, super.key});

  /// Address the link was sent to; asked for when unknown.
  final String? email;

  @override
  ConsumerState<CheckEmailScreen> createState() => _CheckEmailScreenState();
}

class _CheckEmailScreenState extends ConsumerState<CheckEmailScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _emailController = TextEditingController(text: widget.email);
  bool _resent = false;

  bool get _knowsEmail => widget.email != null && widget.email!.isNotEmpty;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<bool> _resend() async {
    if (!_formKey.currentState!.validate()) return false;
    final sent = await ref
        .read(resendVerificationFormProvider.notifier)
        .submit(_emailController.text.trim());
    if (sent && mounted) setState(() => _resent = true);
    return sent;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final form = ref.watch(resendVerificationFormProvider);
    final failure = form.failure;

    return AuthFormLayout(
      icon: LucideIcons.mailCheck,
      title: l10n.checkEmailTitle,
      subtitle: _knowsEmail
          ? l10n.checkEmailBody(widget.email!)
          : l10n.checkEmailBodyNoEmail,
      onBack: () => context.go(AuthRoutes.login),
      children: [
        Form(
          key: _formKey,
          child: Offstage(
            offstage: _knowsEmail,
            child: AuthTextField(
              label: l10n.email,
              controller: _emailController,
              enabled: !form.isSubmitting,
              hintText: 'nom@exemple.com',
              keyboardType: TextInputType.emailAddress,
              autocorrect: false,
              errorText: form.fieldError('email'),
              validator: AuthValidators(l10n).email,
            ),
          ),
        ),
        if (!_knowsEmail) const SizedBox(height: 24),
        Text(
          l10n.checkEmailSpamHint,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 24),
        ResendLinkButton(
          label: l10n.resendVerificationEmail,
          startWithCooldown: _knowsEmail,
          onResend: _resend,
        ),
        if (_resent && failure == null) ...[
          const SizedBox(height: 12),
          AuthInfoBanner(message: l10n.verificationEmailResent),
        ],
        if (failure != null && needsBanner(failure, const {'email'})) ...[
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
}

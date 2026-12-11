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
import 'reset_password_screen.dart';

/// Opened by the emailed link `lockedin://app/verify-email?token=…`:
/// confirms the address, which opens the session, then goes home.
class VerifyEmailScreen extends ConsumerWidget {
  const VerifyEmailScreen({required this.token, super.key});

  static const homeRoute = '/home';

  final String? token;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final token = this.token;
    void requestNewLink() => context.go(AuthRoutes.checkEmailFor(null));

    if (token == null || token.isEmpty) {
      return InvalidLinkView(
        message: l10n.verifyLinkInvalidBody,
        onRequestNewLink: requestNewLink,
      );
    }

    ref.listen(emailVerificationProvider(token), (previous, next) {
      if (next is AsyncData) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.emailVerified)));
        context.go(homeRoute);
      }
    });

    final verification = ref.watch(emailVerificationProvider(token));
    final error = verification.error;
    if (!verification.isLoading && error is AuthFailure) {
      if (error.kind == AuthFailureKind.invalidLink) {
        return InvalidLinkView(
          message: l10n.verifyLinkInvalidBody,
          onRequestNewLink: requestNewLink,
        );
      }
      return AuthFormLayout(
        icon: LucideIcons.mailWarning,
        title: l10n.checkEmailTitle,
        children: [
          AuthErrorBanner(message: authFailureMessage(l10n, error)),
          const SizedBox(height: 24),
          AuthSubmitButton(
            label: l10n.retry,
            onPressed: () =>
                ref.read(emailVerificationProvider(token).notifier).retry(),
          ),
        ],
      );
    }

    return AuthFormLayout(
      icon: LucideIcons.mailCheck,
      title: l10n.verifyingEmail,
      children: const [Center(child: CircularProgressIndicator())],
    );
  }
}

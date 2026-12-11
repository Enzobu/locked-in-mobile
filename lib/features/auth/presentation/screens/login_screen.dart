import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/models/auth_failure.dart';
import '../auth_routes.dart';
import '../providers/auth_form_providers.dart';
import '../providers/auth_provider.dart';
import '../widgets/auth_error_banner.dart';
import '../widgets/auth_failure_message.dart';
import '../widgets/auth_info_banner.dart';
import '../widgets/auth_submit_button.dart';
import '../widgets/auth_tab_selector.dart';
import '../widgets/auth_text_field.dart';
import '../widgets/auth_validators.dart';
import '../widgets/password_field.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _onLogin() async {
    if (!_formKey.currentState!.validate()) return;
    await ref
        .read(loginFormProvider.notifier)
        .submit(_emailController.text.trim(), _passwordController.text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final validators = AuthValidators(l10n);
    final form = ref.watch(loginFormProvider);
    final notice = ref.watch(authProvider.select((s) => s.notice));
    final theme = Theme.of(context);
    final isLoading = form.isSubmitting;
    final failure = form.failure;

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 28),
                    child: Column(
                      children: [
                        const SizedBox(height: 48),
                        Text(
                          l10n.loginTitle,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            height: 1.3,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          l10n.loginSubtitle,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 32),
                        AuthTabSelector(
                          selectedIndex: 0,
                          loginLabel: l10n.login,
                          registerLabel: l10n.register,
                          onTabChanged: (index) {
                            if (index == 1) context.go(AuthRoutes.register);
                          },
                        ),
                        if (notice == AuthNotice.sessionExpired) ...[
                          const SizedBox(height: 24),
                          AuthInfoBanner(
                            message: l10n.sessionExpired,
                            icon: LucideIcons.clock,
                          ),
                        ],
                        const SizedBox(height: 32),
                        AutofillGroup(
                          child: Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                AuthTextField(
                                  label: l10n.email,
                                  controller: _emailController,
                                  enabled: !isLoading,
                                  hintText: 'nom@exemple.com',
                                  keyboardType: TextInputType.emailAddress,
                                  textInputAction: TextInputAction.next,
                                  autocorrect: false,
                                  autofillHints: const [AutofillHints.email],
                                  validator: validators.email,
                                ),
                                const SizedBox(height: 20),
                                PasswordField(
                                  label: l10n.password,
                                  controller: _passwordController,
                                  enabled: !isLoading,
                                  textInputAction: TextInputAction.done,
                                  onFieldSubmitted: (_) => _onLogin(),
                                  autofillHints: const [AutofillHints.password],
                                  validator: validators.existingPassword,
                                ),
                                const SizedBox(height: 8),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: TextButton(
                                    key: const Key('forgotPasswordButton'),
                                    onPressed: isLoading
                                        ? null
                                        : () => context.push(
                                            AuthRoutes.forgotPassword,
                                          ),
                                    style: TextButton.styleFrom(
                                      padding: EdgeInsets.zero,
                                      minimumSize: const Size(0, 36),
                                      tapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                    ),
                                    child: Text(
                                      l10n.forgotPassword,
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                            color: theme.colorScheme.primary,
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (failure != null) ...[
                          const SizedBox(height: 8),
                          AuthErrorBanner(
                            message: authFailureMessage(l10n, failure),
                          ),
                          if (failure.kind ==
                              AuthFailureKind.invalidCredentials) ...[
                            const SizedBox(height: 8),
                            _UnverifiedAccountHint(
                              onResend: () => context.push(
                                AuthRoutes.checkEmailFor(
                                  _emailController.text.trim(),
                                ),
                              ),
                            ),
                          ],
                        ],
                        const SizedBox(height: 24),
                        AuthSubmitButton(
                          label: l10n.login,
                          isLoading: isLoading,
                          onPressed: _onLogin,
                        ),
                        const Spacer(),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 24, top: 16),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                l10n.noAccount,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                              TextButton(
                                onPressed: () =>
                                    context.go(AuthRoutes.register),
                                style: TextButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                  ),
                                  minimumSize: const Size(0, 36),
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ),
                                child: Text(
                                  l10n.register,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: theme.colorScheme.primary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// The API refuses an unconfirmed account like a wrong password: suggest
/// confirming the address.
class _UnverifiedAccountHint extends StatelessWidget {
  const _UnverifiedAccountHint({required this.onResend});

  final VoidCallback onResend;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.loginUnverifiedHint,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            key: const Key('resendVerificationButton'),
            onPressed: onResend,
            style: TextButton.styleFrom(padding: EdgeInsets.zero),
            child: Text(l10n.resendVerificationEmail),
          ),
        ),
      ],
    );
  }
}

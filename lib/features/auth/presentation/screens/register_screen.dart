import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/models/legal_document.dart';
import '../../domain/models/registration_request.dart';
import '../auth_routes.dart';
import '../providers/auth_form_providers.dart';
import '../widgets/auth_error_banner.dart';
import '../widgets/auth_failure_message.dart';
import '../widgets/auth_submit_button.dart';
import '../widgets/auth_tab_selector.dart';
import '../widgets/auth_text_field.dart';
import '../widgets/auth_validators.dart';
import '../widgets/legal_acceptance_field.dart';
import '../widgets/password_field.dart';

/// Fields of the API shown on their input; any other error goes to a banner.
const _fieldsOnScreen = {'firstname', 'lastname', 'email', 'password'};

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({this.openLegalLink, super.key});

  /// Opens a legal document; the browser by default.
  final LegalLinkOpener? openLegalLink;

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstnameController = TextEditingController();
  final _lastnameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _legalAccepted = false;

  @override
  void dispose() {
    _firstnameController.dispose();
    _lastnameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _onRegister(List<LegalDocument> documents) async {
    if (!_formKey.currentState!.validate() || !_legalAccepted) return;
    final email = _emailController.text.trim();
    final registered = await ref
        .read(registerFormProvider.notifier)
        .submit(
          RegistrationRequest(
            email: email,
            password: _passwordController.text,
            firstname: _firstnameController.text.trim(),
            lastname: _lastnameController.text.trim(),
            acceptedDocuments: documents,
          ),
        );
    if (!mounted) return;
    if (registered) {
      context.go(AuthRoutes.checkEmailFor(email));
    } else if (ref
            .read(registerFormProvider)
            .fieldError('acceptedLegalVersions') !=
        null) {
      // A document changed meanwhile: show and accept the new versions.
      ref.invalidate(legalDocumentsProvider);
    }
  }

  void Function(String) _clearError(String field) =>
      (_) => ref.read(registerFormProvider.notifier).clearFieldError(field);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final validators = AuthValidators(l10n);
    final form = ref.watch(registerFormProvider);
    final documents = ref.watch(legalDocumentsProvider);
    final theme = Theme.of(context);
    final isLoading = form.isSubmitting;
    final failure = form.failure;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            children: [
              const SizedBox(height: 48),
              Text(
                l10n.registerTitle,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.registerSubtitle,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 32),
              AuthTabSelector(
                selectedIndex: 1,
                loginLabel: l10n.login,
                registerLabel: l10n.register,
                onTabChanged: (index) {
                  if (index == 0) context.go(AuthRoutes.login);
                },
              ),
              const SizedBox(height: 32),
              AutofillGroup(
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: AuthTextField(
                              label: l10n.firstname,
                              controller: _firstnameController,
                              enabled: !isLoading,
                              textInputAction: TextInputAction.next,
                              autofillHints: const [AutofillHints.givenName],
                              errorText: form.fieldError('firstname'),
                              onChanged: _clearError('firstname'),
                              validator: (v) => validators.required(
                                v,
                                l10n.firstnameRequired,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: AuthTextField(
                              label: l10n.lastname,
                              controller: _lastnameController,
                              enabled: !isLoading,
                              textInputAction: TextInputAction.next,
                              autofillHints: const [AutofillHints.familyName],
                              errorText: form.fieldError('lastname'),
                              onChanged: _clearError('lastname'),
                              validator: (v) =>
                                  validators.required(v, l10n.lastnameRequired),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      AuthTextField(
                        label: l10n.email,
                        controller: _emailController,
                        enabled: !isLoading,
                        hintText: 'nom@exemple.com',
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        autocorrect: false,
                        autofillHints: const [AutofillHints.email],
                        errorText: form.fieldError('email'),
                        onChanged: _clearError('email'),
                        validator: validators.email,
                      ),
                      const SizedBox(height: 16),
                      PasswordField(
                        label: l10n.password,
                        controller: _passwordController,
                        enabled: !isLoading,
                        helperText: l10n.passwordPolicyHint,
                        autofillHints: const [AutofillHints.newPassword],
                        errorText: form.fieldError('password'),
                        onChanged: _clearError('password'),
                        validator: validators.newPassword,
                      ),
                      const SizedBox(height: 16),
                      PasswordField(
                        label: l10n.confirmPassword,
                        controller: _confirmPasswordController,
                        enabled: !isLoading,
                        textInputAction: TextInputAction.done,
                        validator: validators.confirmation(
                          () => _passwordController.text,
                        ),
                      ),
                      const SizedBox(height: 16),
                      documents.when(
                        data: (docs) => LegalAcceptanceField(
                          documents: docs,
                          enabled: !isLoading,
                          openLink:
                              widget.openLegalLink ?? defaultLegalLinkOpener,
                          onChanged: (v) => setState(() => _legalAccepted = v),
                        ),
                        loading: () => const Padding(
                          padding: EdgeInsets.all(12),
                          child: Center(child: CircularProgressIndicator()),
                        ),
                        error: (_, _) => Column(
                          children: [
                            AuthErrorBanner(
                              message: l10n.legalDocumentsLoadError,
                            ),
                            TextButton(
                              onPressed: () =>
                                  ref.invalidate(legalDocumentsProvider),
                              child: Text(l10n.retry),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (failure != null && needsBanner(failure, _fieldsOnScreen)) ...[
                const SizedBox(height: 12),
                AuthErrorBanner(
                  message:
                      failure.fieldErrors['acceptedLegalVersions'] ??
                      authFailureMessage(l10n, failure),
                ),
              ],
              const SizedBox(height: 24),
              AuthSubmitButton(
                label: l10n.register,
                isLoading: isLoading,
                onPressed: documents.hasValue
                    ? () => _onRegister(documents.requireValue)
                    : null,
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      l10n.alreadyHaveAccount,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    TextButton(
                      onPressed: () => context.go(AuthRoutes.login),
                      child: Text(
                        l10n.login,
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
    );
  }
}

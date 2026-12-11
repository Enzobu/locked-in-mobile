import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/widgets/auth_error_banner.dart';
import '../providers/account_providers.dart';
import '../providers/profile_failure.dart';
import 'password_field.dart';
import 'sheet_handle.dart';

/// Backend password policy (8 to 4096 characters, no composition rule).
const _minPasswordLength = 8;

void showChangePasswordSheet(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) => const ChangePasswordSheet(),
  );
}

class ChangePasswordSheet extends ConsumerStatefulWidget {
  const ChangePasswordSheet({super.key});

  @override
  ConsumerState<ChangePasswordSheet> createState() =>
      _ChangePasswordSheetState();
}

class _ChangePasswordSheetState extends ConsumerState<ChangePasswordSheet> {
  final _formKey = GlobalKey<FormState>();
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  String _errorMessage(AppLocalizations l10n, ProfileFailure failure) =>
      switch (failure) {
        ProfileFailure.incorrectPassword =>
          l10n.profileCurrentPasswordIncorrect,
        ProfileFailure.invalidFields => l10n.profileNewPasswordInvalid,
        ProfileFailure.tooManyAttempts => l10n.profileTooManyAttempts,
        ProfileFailure.network => l10n.profileNetworkError,
        _ => l10n.profilePasswordChangeError,
      };

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;

    // Passwords are sent as typed: spaces are valid characters.
    final success = await ref
        .read(passwordChangeProvider.notifier)
        .changePassword(
          currentPassword: _currentPasswordController.text,
          newPassword: _newPasswordController.text,
        );
    if (!success || !mounted) return;

    Navigator.pop(context);
    messenger.showSnackBar(
      SnackBar(
        content: Text(l10n.profilePasswordChangeSuccess),
        backgroundColor: colorScheme.primary,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final state = ref.watch(passwordChangeProvider);

    return Padding(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SheetHandle(),
              const SizedBox(height: 20),
              Text(
                l10n.profileChangePassword,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 24),
              PasswordField(
                label: l10n.profileCurrentPassword,
                controller: _currentPasswordController,
                validator: (value) => value == null || value.isEmpty
                    ? l10n.passwordRequired
                    : null,
              ),
              const SizedBox(height: 16),
              PasswordField(
                label: l10n.profileNewPassword,
                controller: _newPasswordController,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return l10n.passwordRequired;
                  }
                  if (value.length < _minPasswordLength) {
                    return l10n.profileNewPasswordTooShort;
                  }
                  if (value == _currentPasswordController.text) {
                    return l10n.profileNewPasswordSameAsCurrent;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              PasswordField(
                label: l10n.confirmPassword,
                controller: _confirmPasswordController,
                textInputAction: TextInputAction.done,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return l10n.confirmPasswordRequired;
                  }
                  if (value != _newPasswordController.text) {
                    return l10n.passwordsDoNotMatch;
                  }
                  return null;
                },
                onFieldSubmitted: (_) => _submit(),
              ),
              if (state.failure != null) ...[
                const SizedBox(height: 16),
                AuthErrorBanner(message: _errorMessage(l10n, state.failure!)),
              ],
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: state.isLoading ? null : _submit,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: state.isLoading
                      ? SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: theme.colorScheme.onPrimary,
                          ),
                        )
                      : Text(
                          l10n.save,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: theme.colorScheme.onPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/widgets/auth_error_banner.dart';
import '../providers/account_providers.dart';
import '../providers/profile_failure.dart';
import '../widgets/password_field.dart';
import '../widgets/profile_snack_bar.dart';

/// Account deletion (required by the App Store, Google Play and the GDPR):
/// explains the consequences, offers the data export, then asks for the
/// password. On success the user is logged out by the provider.
class DeleteAccountScreen extends ConsumerStatefulWidget {
  const DeleteAccountScreen({super.key});

  @override
  ConsumerState<DeleteAccountScreen> createState() =>
      _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends ConsumerState<DeleteAccountScreen> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  bool _acknowledged = false;

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _delete() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context)!;
    final deleted = await ref
        .read(accountDeletionProvider.notifier)
        .deleteAccount(_passwordController.text);
    if (deleted) {
      // The screen is gone: the router redirected to the login screen.
      messenger.showSnackBar(
        SnackBar(
          content: Text(l10n.deleteAccountDone),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _export() async {
    final l10n = AppLocalizations.of(context)!;
    final exported = await ref.read(dataExportProvider.notifier).export();
    if (!exported && mounted) {
      showProfileSnackBar(context, l10n.profileExportError, isError: true);
    }
  }

  String _errorMessage(AppLocalizations l10n, ProfileFailure failure) =>
      switch (failure) {
        ProfileFailure.incorrectPassword =>
          l10n.profileCurrentPasswordIncorrect,
        ProfileFailure.tooManyAttempts => l10n.profileTooManyAttempts,
        ProfileFailure.openReservation => l10n.deleteAccountOpenReservation,
        ProfileFailure.serviceUnavailable => l10n.deleteAccountUnavailable,
        ProfileFailure.network => l10n.profileNetworkError,
        _ => l10n.deleteAccountError,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final state = ref.watch(accountDeletionProvider);
    final exporting = ref.watch(dataExportProvider).isLoading;

    final consequences = [
      (LucideIcons.userX, l10n.deleteAccountPersonalData),
      (LucideIcons.creditCard, l10n.deleteAccountCards),
      (LucideIcons.receipt, l10n.deleteAccountRecords),
      (LucideIcons.logOut, l10n.deleteAccountLogout),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.profileDeleteAccount,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AuthErrorBanner(message: l10n.deleteAccountWarning),
                const SizedBox(height: 20),
                for (final (icon, text) in consequences)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(icon, size: 20, color: colorScheme.primary),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(text, style: theme.textTheme.bodyMedium),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 8),
                Text(
                  l10n.deleteAccountExportHint,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: exporting ? null : _export,
                  icon: exporting
                      ? const SizedBox.square(
                          dimension: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(LucideIcons.download, size: 18),
                  label: Text(l10n.profileExportData),
                ),
                const SizedBox(height: 24),
                PasswordField(
                  label: l10n.profileCurrentPassword,
                  controller: _passwordController,
                  textInputAction: TextInputAction.done,
                  validator: (value) => value == null || value.isEmpty
                      ? l10n.passwordRequired
                      : null,
                ),
                const SizedBox(height: 8),
                CheckboxListTile(
                  key: const Key('deleteAccountAcknowledge'),
                  value: _acknowledged,
                  onChanged: (value) =>
                      setState(() => _acknowledged = value ?? false),
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  title: Text(
                    l10n.deleteAccountAcknowledge,
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
                if (state.failure != null) ...[
                  const SizedBox(height: 8),
                  AuthErrorBanner(message: _errorMessage(l10n, state.failure!)),
                ],
                const SizedBox(height: 16),
                FilledButton(
                  key: const Key('deleteAccountButton'),
                  onPressed: !_acknowledged || state.isLoading ? null : _delete,
                  style: FilledButton.styleFrom(
                    backgroundColor: colorScheme.error,
                    foregroundColor: colorScheme.onError,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: state.isLoading
                      ? SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: colorScheme.onError,
                          ),
                        )
                      : Text(l10n.deleteAccountConfirm),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

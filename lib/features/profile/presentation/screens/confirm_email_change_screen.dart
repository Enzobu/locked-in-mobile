import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../../core/models/customer.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../l10n/app_localizations.dart';
import '../providers/account_providers.dart';

/// Opened from the link sent to a new email address. The backend revokes
/// every session and returns a new one, stored by the provider.
class ConfirmEmailChangeScreen extends ConsumerWidget {
  const ConfirmEmailChangeScreen({required this.token, super.key});

  final String token;

  String _errorMessage(AppLocalizations l10n, Object error) {
    if (error is ApiException) {
      if (error.isConflict) return l10n.emailChangeTaken;
      if (error.statusCode == null) return l10n.profileNetworkError;
    }
    return l10n.emailChangeInvalidLink;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final AsyncValue<Customer> confirmation = token.isEmpty
        ? const AsyncValue.error(
            ApiException(message: 'Missing token', statusCode: 400),
            StackTrace.empty,
          )
        : ref.watch(emailChangeConfirmationProvider(token));

    final (icon, color, message) = confirmation.when(
      data: (customer) => (
        LucideIcons.mailCheck,
        colorScheme.primary,
        l10n.emailChangeConfirmed(customer.email),
      ),
      loading: () => (
        LucideIcons.mail,
        colorScheme.onSurfaceVariant,
        l10n.emailChangeConfirming,
      ),
      error: (error, _) =>
          (LucideIcons.mailX, colorScheme.error, _errorMessage(l10n, error)),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.emailChangeConfirmTitle,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (confirmation.isLoading)
                  const CircularProgressIndicator()
                else
                  Icon(icon, size: 56, color: color),
                const SizedBox(height: 24),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge,
                ),
                const SizedBox(height: 32),
                if (!confirmation.isLoading)
                  FilledButton(
                    onPressed: () => context.go('/profile'),
                    child: Text(l10n.profileBackToProfile),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

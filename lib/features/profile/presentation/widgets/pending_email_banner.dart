import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../../l10n/app_localizations.dart';

/// Shown while a new email waits for its confirmation link.
class PendingEmailBanner extends StatelessWidget {
  const PendingEmailBanner({
    required this.pendingEmail,
    super.key,
    this.onCancel,
    this.isLoading = false,
  });

  final String pendingEmail;
  final VoidCallback? onCancel;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colorScheme.secondaryContainer.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(LucideIcons.mailCheck, size: 20, color: colorScheme.secondary),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              l10n.profilePendingEmail(pendingEmail),
              style: theme.textTheme.bodySmall,
            ),
          ),
          if (onCancel != null)
            TextButton(
              onPressed: isLoading ? null : onCancel,
              child: Text(l10n.profilePendingEmailCancel),
            ),
        ],
      ),
    );
  }
}

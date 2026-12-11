import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../../core/constants/app_links.dart';
import '../../../../core/models/legal_document.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../domain/models/legal_acceptance.dart';
import '../providers/legal_providers.dart';
import '../widgets/legal_link_opener.dart';
import '../widgets/profile_section.dart';
import '../widgets/profile_snack_bar.dart';

/// CGU, CGV, privacy policy and legal notice. For a logged-in customer,
/// shows which version was accepted and lets them accept a new one (the
/// backend refuses bookings until then).
class LegalScreen extends ConsumerWidget {
  const LegalScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isAuthenticated =
        ref.watch(authProvider).status == AuthStatus.authenticated;
    final acceptances = isAuthenticated
        ? ref.watch(legalAcceptancesProvider).valueOrNull
        : null;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.legalTitle,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            if (acceptances != null && !acceptances.upToDate) ...[
              _AcceptUpdateCard(acceptances: acceptances),
              const SizedBox(height: 16),
            ],
            ProfileSection(
              title: l10n.legalTitle,
              icon: LucideIcons.scale,
              children: [
                for (final type in LegalDocumentType.values)
                  _LegalDocumentTile(
                    type: type,
                    status: acceptances?.documents
                        .where((status) => status.document.type == type)
                        .firstOrNull,
                  ),
                ProfileSectionTile(
                  icon: LucideIcons.landmark,
                  label: l10n.legalNotice,
                  onTap: () => openLink(context, ref, AppLinks.legalNoticeUrl),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _LegalDocumentTile extends ConsumerWidget {
  const _LegalDocumentTile({required this.type, this.status});

  final LegalDocumentType type;
  final LegalDocumentStatus? status;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toString();
    final status = this.status;

    String? subtitle;
    if (status != null) {
      final acceptedAt = status.acceptedAt;
      subtitle = status.upToDate && acceptedAt != null
          ? l10n.legalAcceptedOn(DateFormat.yMMMd(locale).format(acceptedAt))
          : l10n.legalNotAccepted;
    }

    return ListTile(
      leading: Icon(
        LucideIcons.fileText,
        size: 20,
        color: theme.colorScheme.onSurfaceVariant,
      ),
      title: Text(
        legalDocumentTitle(l10n, type),
        style: theme.textTheme.bodyMedium,
      ),
      subtitle: subtitle == null
          ? null
          : Text(
              subtitle,
              style: theme.textTheme.bodySmall?.copyWith(
                color: status!.upToDate
                    ? theme.colorScheme.onSurfaceVariant
                    : theme.colorScheme.error,
              ),
            ),
      trailing: const Icon(LucideIcons.externalLink, size: 18),
      onTap: () => status != null
          ? openLink(context, ref, status.document.url)
          : openLegalDocument(context, ref, type),
    );
  }
}

class _AcceptUpdateCard extends ConsumerWidget {
  const _AcceptUpdateCard({required this.acceptances});

  final LegalAcceptances acceptances;

  Future<void> _accept(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context)!;
    final accepted = await ref
        .read(legalAcceptanceProvider.notifier)
        .accept(acceptances.currentDocuments);
    if (!context.mounted) return;
    showProfileSnackBar(
      context,
      accepted ? l10n.legalAccepted : l10n.legalAcceptError,
      isError: !accepted,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isLoading = ref.watch(legalAcceptanceProvider).isLoading;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.errorContainer.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.legalUpdateRequired, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 12),
          FilledButton(
            key: const Key('acceptLegalButton'),
            onPressed: isLoading ? null : () => _accept(context, ref),
            child: Text(l10n.legalAcceptButton),
          ),
        ],
      ),
    );
  }
}

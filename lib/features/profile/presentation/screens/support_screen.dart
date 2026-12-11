import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../../core/constants/app_links.dart';
import '../../../../core/utils/link_launcher.dart';
import '../../../../l10n/app_localizations.dart';
import '../widgets/legal_link_opener.dart';
import '../widgets/profile_section.dart';
import '../widgets/profile_snack_bar.dart';

/// Help and contact: support by email, report of a stuck locker (pre-filled
/// email), help center.
class SupportScreen extends ConsumerWidget {
  const SupportScreen({super.key});

  Future<void> _email(
    BuildContext context,
    WidgetRef ref, {
    required String subject,
    String? body,
  }) async {
    final l10n = AppLocalizations.of(context)!;
    final opened = await ref
        .read(linkLauncherProvider)
        .sendEmail(to: AppLinks.supportEmail, subject: subject, body: body);
    if (!opened && context.mounted) {
      showProfileSnackBar(
        context,
        l10n.supportNoMailApp(AppLinks.supportEmail),
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.profileHelp,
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
            Text(
              l10n.supportIntro,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            SelectableText(
              AppLinks.supportEmail,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 20),
            ProfileSection(
              title: l10n.profileHelp,
              icon: LucideIcons.lifeBuoy,
              children: [
                ProfileSectionTile(
                  key: const Key('supportReportLocker'),
                  icon: LucideIcons.alertTriangle,
                  label: l10n.supportReportLocker,
                  onTap: () => _email(
                    context,
                    ref,
                    subject: l10n.supportReportLockerSubject,
                    body: l10n.supportReportLockerBody,
                  ),
                ),
                ProfileSectionTile(
                  key: const Key('supportContact'),
                  icon: LucideIcons.mail,
                  label: l10n.supportContact,
                  onTap: () =>
                      _email(context, ref, subject: l10n.supportEmailSubject),
                ),
                ProfileSectionTile(
                  icon: LucideIcons.helpCircle,
                  label: l10n.supportHelpCenter,
                  onTap: () => openLink(context, ref, AppLinks.helpCenterUrl),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              l10n.supportReportLockerSubtitle,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

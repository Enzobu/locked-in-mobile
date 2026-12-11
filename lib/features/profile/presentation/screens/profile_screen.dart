import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../../core/models/customer.dart';
import '../../../../core/models/legal_document.dart';
import '../../../../l10n/app_localizations.dart';
import '../profile_routes.dart';
import '../providers/account_providers.dart';
import '../providers/profile_provider.dart';
import '../widgets/change_password_sheet.dart';
import '../widgets/legal_link_opener.dart';
import '../widgets/logout_button.dart';
import '../widgets/preferences_section.dart';
import '../widgets/profile_header.dart';
import '../widgets/profile_section.dart';
import '../widgets/profile_snack_bar.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final customer = ref.watch(currentCustomerProvider);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              const SizedBox(height: 16),
              ProfileHeader(customer: customer),
              const SizedBox(height: 24),
              _PersonalInfoSection(
                customer: customer,
                onEdit: () => context.push(ProfileRoutes.edit),
              ),
              const SizedBox(height: 16),
              const PreferencesSection(),
              const SizedBox(height: 16),
              const _AccountSection(),
              const SizedBox(height: 16),
              const _AboutSection(),
              const SizedBox(height: 24),
              const LogoutButton(),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}

class _PersonalInfoSection extends StatelessWidget {
  const _PersonalInfoSection({required this.customer, this.onEdit});

  final Customer? customer;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return ProfileSection(
      title: l10n.profilePersonalInfo,
      icon: LucideIcons.user,
      trailing: IconButton(
        onPressed: onEdit,
        icon: Icon(
          LucideIcons.edit,
          size: 18,
          color: Theme.of(context).colorScheme.primary,
        ),
        tooltip: l10n.profileEdit,
      ),
      children: [
        ProfileSectionTile(
          icon: LucideIcons.mail,
          label: l10n.email,
          value: customer?.email ?? '-',
        ),
        if (customer?.hasPendingEmail ?? false)
          ProfileSectionTile(
            icon: LucideIcons.mailWarning,
            label: l10n.profilePendingEmail(customer!.pendingEmail!),
            onTap: onEdit,
          ),
        ProfileSectionTile(
          icon: LucideIcons.phone,
          label: l10n.phone,
          value: customer?.phone ?? '-',
        ),
        ProfileSectionTile(
          icon: LucideIcons.lock,
          label: l10n.profileChangePassword,
          onTap: () => showChangePasswordSheet(context),
        ),
      ],
    );
  }
}

class _AccountSection extends ConsumerWidget {
  const _AccountSection();

  Future<void> _export(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context)!;
    final exported = await ref.read(dataExportProvider.notifier).export();
    if (!exported && context.mounted) {
      showProfileSnackBar(context, l10n.profileExportError, isError: true);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final exporting = ref.watch(dataExportProvider).isLoading;

    return ProfileSection(
      title: l10n.profileAccountSection,
      icon: LucideIcons.shieldCheck,
      children: [
        ProfileSectionTile(
          icon: LucideIcons.receipt,
          label: l10n.profileInvoices,
          onTap: () => context.push(ProfileRoutes.invoices),
        ),
        ProfileSectionTile(
          icon: LucideIcons.fileJson,
          label: l10n.profileExportData,
          trailing: exporting
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : null,
          onTap: exporting ? null : () => _export(context, ref),
        ),
        ProfileSectionTile(
          icon: LucideIcons.userX,
          label: l10n.profileDeleteAccount,
          onTap: () => context.push(ProfileRoutes.deleteAccount),
        ),
      ],
    );
  }
}

class _AboutSection extends ConsumerWidget {
  const _AboutSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;

    return ProfileSection(
      title: l10n.profileAbout,
      icon: LucideIcons.info,
      children: [
        ProfileSectionTile(
          icon: LucideIcons.helpCircle,
          label: l10n.profileHelp,
          onTap: () => context.push(ProfileRoutes.support),
        ),
        ProfileSectionTile(
          icon: LucideIcons.fileText,
          label: l10n.profileTerms,
          onTap: () =>
              openLegalDocument(context, ref, LegalDocumentType.termsOfService),
        ),
        ProfileSectionTile(
          icon: LucideIcons.shield,
          label: l10n.profilePrivacy,
          onTap: () =>
              openLegalDocument(context, ref, LegalDocumentType.privacyPolicy),
        ),
        ProfileSectionTile(
          icon: LucideIcons.scale,
          label: l10n.legalTitle,
          onTap: () => context.push(ProfileRoutes.legal),
        ),
        ProfileSectionTile(
          icon: LucideIcons.sparkles,
          label: l10n.appName,
          value: l10n.profileVersion('1.0.0'),
        ),
      ],
    );
  }
}

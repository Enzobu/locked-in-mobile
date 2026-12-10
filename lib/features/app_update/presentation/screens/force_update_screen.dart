import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/widgets/empty_state_view.dart';
import '../../../../l10n/app_localizations.dart';

/// Blocking screen shown when the running version is no longer supported.
class ForceUpdateScreen extends StatelessWidget {
  const ForceUpdateScreen({super.key, this.storeUrl});

  final String? storeUrl;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final url = storeUrl;

    return Scaffold(
      body: SafeArea(
        child: EmptyStateView(
          icon: LucideIcons.download,
          title: l10n.updateRequiredTitle,
          subtitle: l10n.updateRequiredMessage,
          action: url == null
              ? null
              : FilledButton.icon(
                  onPressed: () => launchUrl(
                    Uri.parse(url),
                    mode: LaunchMode.externalApplication,
                  ),
                  icon: const Icon(LucideIcons.download),
                  label: Text(l10n.updateRequiredAction),
                ),
        ),
      ),
    );
  }
}

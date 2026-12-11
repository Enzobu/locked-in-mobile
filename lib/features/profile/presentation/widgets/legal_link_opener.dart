import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_links.dart';
import '../../../../core/models/legal_document.dart';
import '../../../../core/utils/link_launcher.dart';
import '../../../../l10n/app_localizations.dart';
import '../providers/legal_providers.dart';
import 'profile_snack_bar.dart';

/// URL of a legal document: the one in force from the API, or the
/// fallback when the API cannot be reached.
Future<String> legalDocumentUrl(WidgetRef ref, LegalDocumentType type) async {
  try {
    final documents = await ref.read(legalDocumentsProvider.future);
    for (final document in documents) {
      if (document.type == type) return document.url;
    }
  } on Exception {
    // Offline: fall back to the public website.
  }
  return AppLinks.fallbackLegalUrl(type);
}

Future<void> openLegalDocument(
  BuildContext context,
  WidgetRef ref,
  LegalDocumentType type,
) async {
  final url = await legalDocumentUrl(ref, type);
  if (!context.mounted) return;
  await openLink(context, ref, url);
}

/// Opens [url], or tells the user it could not be opened.
Future<void> openLink(BuildContext context, WidgetRef ref, String url) async {
  final opened = await ref.read(linkLauncherProvider).openUrl(url);
  if (!opened && context.mounted) {
    showProfileSnackBar(
      context,
      AppLocalizations.of(context)!.legalOpenError,
      isError: true,
    );
  }
}

String legalDocumentTitle(AppLocalizations l10n, LegalDocumentType type) =>
    switch (type) {
      LegalDocumentType.termsOfService => l10n.profileTerms,
      LegalDocumentType.termsOfSale => l10n.legalTermsOfSale,
      LegalDocumentType.privacyPolicy => l10n.profilePrivacy,
    };

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/models/legal_document.dart';

/// Opens a legal document in the browser. Replaceable in tests.
typedef LegalLinkOpener = Future<bool> Function(Uri uri);

Future<bool> defaultLegalLinkOpener(Uri uri) =>
    launchUrl(uri, mode: LaunchMode.externalApplication);

/// Checkbox accepting the legal documents in force, with a link to each.
class LegalAcceptanceField extends FormField<bool> {
  LegalAcceptanceField({
    required List<LegalDocument> documents,
    required ValueChanged<bool> onChanged,
    super.enabled,
    LegalLinkOpener openLink = defaultLegalLinkOpener,
    super.key,
  }) : super(
         initialValue: false,
         validator: (value) => value == true ? null : '',
         builder: (field) {
           final context = field.context;
           final l10n = AppLocalizations.of(context)!;
           final theme = Theme.of(context);
           return Column(
             crossAxisAlignment: CrossAxisAlignment.start,
             children: [
               CheckboxListTile(
                 value: field.value ?? false,
                 enabled: field.widget.enabled,
                 contentPadding: EdgeInsets.zero,
                 controlAffinity: ListTileControlAffinity.leading,
                 isError: field.hasError,
                 title: Text(
                   l10n.legalAcceptance,
                   style: theme.textTheme.bodySmall,
                 ),
                 onChanged: (value) {
                   field.didChange(value ?? false);
                   onChanged(value ?? false);
                 },
               ),
               Wrap(
                 spacing: 4,
                 children: [
                   for (final document in documents)
                     TextButton(
                       onPressed: () async {
                         final messenger = ScaffoldMessenger.of(context);
                         final uri = Uri.tryParse(document.url);
                         final opened = uri != null && await openLink(uri);
                         if (!opened) {
                           messenger.showSnackBar(
                             SnackBar(content: Text(l10n.linkOpenError)),
                           );
                         }
                       },
                       child: Text(_label(l10n, document)),
                     ),
                 ],
               ),
               if (field.hasError)
                 Text(
                   l10n.legalAcceptanceRequired,
                   style: theme.textTheme.bodySmall?.copyWith(
                     color: theme.colorScheme.error,
                   ),
                 ),
             ],
           );
         },
       );

  static String _label(AppLocalizations l10n, LegalDocument document) {
    return switch (document.type) {
      LegalDocumentType.termsOfService => l10n.legalTermsOfService,
      LegalDocumentType.termsOfSale => l10n.legalTermsOfSale,
      LegalDocumentType.privacyPolicy => l10n.legalPrivacyPolicy,
      LegalDocumentType.other => document.key,
    };
  }
}

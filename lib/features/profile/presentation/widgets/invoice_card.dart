import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/models/invoice.dart';

String formatInvoiceAmount(BuildContext context, int cents, String currency) {
  final locale = Localizations.localeOf(context).toString();
  return NumberFormat.simpleCurrency(
    locale: locale,
    name: currency,
  ).format(cents / 100);
}

/// An invoice or credit note: what was paid (or refunded), with the VAT
/// breakdown and the PDF download.
class InvoiceCard extends StatelessWidget {
  const InvoiceCard({
    required this.invoice,
    required this.onDownload,
    super.key,
    this.isDownloading = false,
  });

  final Invoice invoice;
  final VoidCallback onDownload;
  final bool isDownloading;

  String _title(AppLocalizations l10n) {
    if (invoice.isCreditNote) return l10n.invoiceCreditNote;
    return switch (invoice.purpose) {
      InvoicePurpose.booking => l10n.invoiceBooking,
      InvoicePurpose.overtime => l10n.invoiceOvertime,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final locale = Localizations.localeOf(context).toString();
    final amountColor = invoice.isCreditNote
        ? colorScheme.tertiary
        : colorScheme.onSurface;
    String amount(int cents) =>
        formatInvoiceAmount(context, cents, invoice.currency);
    final rate = NumberFormat.decimalPattern(
      locale,
    ).format(invoice.vatRatePercent);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                invoice.isCreditNote
                    ? LucideIcons.undo2
                    : invoice.purpose == InvoicePurpose.overtime
                    ? LucideIcons.timer
                    : LucideIcons.receipt,
                size: 20,
                color: colorScheme.primary,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  _title(l10n),
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                amount(invoice.signedAmountCents),
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: amountColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _Line(
            text:
                '${invoice.number} · '
                '${l10n.invoiceIssuedOn(DateFormat.yMMMd(locale).format(invoice.issuedAt))}',
          ),
          if (invoice.reservationCode != null)
            _Line(text: l10n.invoiceReservation(invoice.reservationCode!)),
          if (invoice.creditedInvoiceNumber != null)
            _Line(text: l10n.invoiceCredits(invoice.creditedInvoiceNumber!)),
          const Divider(height: 24),
          _AmountRow(
            label: l10n.invoiceExclTax,
            value: amount(invoice.amountExcludingTaxCents),
          ),
          _AmountRow(
            label: l10n.invoiceVat(rate),
            value: amount(invoice.vatAmountCents),
          ),
          _AmountRow(
            label: l10n.invoiceTotal,
            value: amount(invoice.amountIncludingTaxCents),
            emphasized: true,
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: isDownloading ? null : onDownload,
              icon: isDownloading
                  ? const SizedBox.square(
                      dimension: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(LucideIcons.fileDown, size: 18),
              label: Text(l10n.invoiceDownload),
            ),
          ),
        ],
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 2),
      child: Text(
        text,
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _AmountRow extends StatelessWidget {
  const _AmountRow({
    required this.label,
    required this.value,
    this.emphasized = false,
  });

  final String label;
  final String value;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = emphasized
        ? theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)
        : theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          Text(value, style: style),
        ],
      ),
    );
  }
}

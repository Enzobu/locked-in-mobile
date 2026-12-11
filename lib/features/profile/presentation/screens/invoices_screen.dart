import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../../core/widgets/empty_state_view.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/models/invoice.dart';
import '../providers/invoice_providers.dart';
import '../widgets/invoice_card.dart';
import '../widgets/profile_snack_bar.dart';

/// Payment history: invoices and credit notes, all of them or those of
/// one reservation.
class InvoicesScreen extends ConsumerWidget {
  const InvoicesScreen({super.key, this.reservationId});

  final int? reservationId;

  Future<void> _download(
    BuildContext context,
    WidgetRef ref,
    Invoice invoice,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final downloaded = await ref
        .read(invoiceDownloadProvider.notifier)
        .download(invoice);
    if (!downloaded && context.mounted) {
      showProfileSnackBar(context, l10n.invoiceDownloadError, isError: true);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final invoices = ref.watch(invoicesProvider(reservationId));
    final downloading = ref.watch(invoiceDownloadProvider).downloading;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          reservationId == null
              ? l10n.profileInvoices
              : l10n.reservationInvoices,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
      ),
      body: invoices.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => ErrorView(
          message: l10n.invoicesLoadError,
          onRetry: () => ref.invalidate(invoicesProvider(reservationId)),
        ),
        data: (items) {
          if (items.isEmpty) {
            return EmptyStateView(
              icon: LucideIcons.receipt,
              title: l10n.invoicesEmpty,
              subtitle: l10n.invoicesEmptySubtitle,
            );
          }
          return RefreshIndicator(
            onRefresh: () =>
                ref.refresh(invoicesProvider(reservationId).future),
            child: ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: items.length + 1,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                if (index == 0) return _NetPaidHeader(invoices: items);
                final invoice = items[index - 1];
                return InvoiceCard(
                  invoice: invoice,
                  isDownloading: downloading.contains(invoice.id),
                  onDownload: () => _download(context, ref, invoice),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class _NetPaidHeader extends StatelessWidget {
  const _NetPaidHeader({required this.invoices});

  final List<Invoice> invoices;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Row(
      children: [
        Expanded(
          child: Text(
            l10n.invoicesNetPaid,
            style: theme.textTheme.titleSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        Text(
          formatInvoiceAmount(
            context,
            netPaidCents(invoices),
            invoices.first.currency,
          ),
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

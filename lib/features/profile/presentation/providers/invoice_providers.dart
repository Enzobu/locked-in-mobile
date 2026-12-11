import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_client.dart';
import '../../../../core/utils/file_sharer.dart';
import '../../data/datasources/invoice_datasource.dart';
import '../../data/repositories/api_invoice_repository.dart';
import '../../domain/models/invoice.dart';
import '../../domain/repositories/invoice_repository.dart';
import 'profile_failure.dart';

final invoiceRepositoryProvider = Provider<InvoiceRepository>((ref) {
  return ApiInvoiceRepository(
    datasource: ApiInvoiceDatasource(dioClient: ref.watch(dioClientProvider)),
  );
});

/// Invoices and credit notes, latest first; all of them when the
/// reservation id is null.
final invoicesProvider = FutureProvider.autoDispose.family<List<Invoice>, int?>(
  (ref, reservationId) {
    return ref
        .watch(invoiceRepositoryProvider)
        .getInvoices(reservationId: reservationId);
  },
);

class InvoiceDownloadState {
  const InvoiceDownloadState({this.downloading = const {}, this.failure});

  /// Ids of the invoices being downloaded.
  final Set<int> downloading;
  final ProfileFailure? failure;
}

final invoiceDownloadProvider =
    NotifierProvider.autoDispose<InvoiceDownloadNotifier, InvoiceDownloadState>(
      InvoiceDownloadNotifier.new,
    );

class InvoiceDownloadNotifier
    extends AutoDisposeNotifier<InvoiceDownloadState> {
  static const _pdfMimeType = 'application/pdf';

  @override
  InvoiceDownloadState build() => const InvoiceDownloadState();

  /// Downloads the PDF and hands it to the share sheet (save, print, mail).
  Future<bool> download(Invoice invoice) async {
    if (state.downloading.contains(invoice.id)) return false;
    state = InvoiceDownloadState(
      downloading: {...state.downloading, invoice.id},
    );
    try {
      final bytes = await ref
          .read(invoiceRepositoryProvider)
          .downloadPdf(invoice);
      await ref
          .read(fileSharerProvider)
          .shareBytes(
            bytes: bytes,
            fileName: invoice.pdfFileName,
            mimeType: _pdfMimeType,
            subject: invoice.number,
          );
      state = InvoiceDownloadState(
        downloading: {...state.downloading}..remove(invoice.id),
      );
      return true;
    } on Exception catch (e) {
      state = InvoiceDownloadState(
        downloading: {...state.downloading}..remove(invoice.id),
        failure: ProfileFailure.fromError(e),
      );
      return false;
    }
  }
}

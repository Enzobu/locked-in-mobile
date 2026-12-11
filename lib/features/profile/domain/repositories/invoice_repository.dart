import '../models/invoice.dart';

abstract class InvoiceRepository {
  /// Invoices and credit notes, latest first, optionally of one reservation.
  Future<List<Invoice>> getInvoices({int? reservationId});

  Future<List<int>> downloadPdf(Invoice invoice);
}

import '../../domain/models/invoice.dart';
import '../../domain/repositories/invoice_repository.dart';
import '../datasources/invoice_datasource.dart';
import '../dtos/invoice_dto.dart';

class ApiInvoiceRepository implements InvoiceRepository {
  const ApiInvoiceRepository({required this.datasource});

  final InvoiceDatasource datasource;

  @override
  Future<List<Invoice>> getInvoices({int? reservationId}) async {
    final data = await datasource.getInvoices(reservationId: reservationId);
    final invoices = InvoiceDto.listFromJson(data)
      ..sort((a, b) => b.issuedAt.compareTo(a.issuedAt));
    return invoices;
  }

  @override
  Future<List<int>> downloadPdf(Invoice invoice) {
    return datasource.downloadPdf(invoice.id);
  }
}

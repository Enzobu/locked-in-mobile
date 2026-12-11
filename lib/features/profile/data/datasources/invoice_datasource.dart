import '../../../../core/network/dio_client.dart';

abstract class InvoiceDatasource {
  Future<dynamic> getInvoices({int? reservationId});

  Future<List<int>> downloadPdf(int invoiceId);
}

class ApiInvoiceDatasource implements InvoiceDatasource {
  const ApiInvoiceDatasource({required this.dioClient});

  final DioClient dioClient;

  static const _invoicesPath = '/api/invoices';
  static const _pdfMimeType = 'application/pdf';

  @override
  Future<dynamic> getInvoices({int? reservationId}) async {
    final response = await dioClient.get<dynamic>(
      _invoicesPath,
      queryParameters: {'reservationId': ?reservationId},
    );
    return response.data;
  }

  @override
  Future<List<int>> downloadPdf(int invoiceId) {
    return dioClient.getBytes(
      '$_invoicesPath/$invoiceId/pdf',
      accept: _pdfMimeType,
    );
  }
}

import '../../../../core/utils/json_helpers.dart';
import '../../domain/models/invoice.dart';

/// An item of `GET /api/invoices`.
class InvoiceDto {
  const InvoiceDto._();

  static Invoice fromJson(Map<String, dynamic> json) {
    return Invoice(
      id: JsonHelpers.parseInt(json['id']),
      type: json['type'] == 'credit_note'
          ? InvoiceType.creditNote
          : InvoiceType.invoice,
      purpose: json['purpose'] == 'overtime'
          ? InvoicePurpose.overtime
          : InvoicePurpose.booking,
      number: json['number'] as String,
      issuedAt: JsonHelpers.parseDateTime(json, 'issuedAt'),
      reservationId: json['reservationId'] as int?,
      reservationCode: json['reservationCode'] as String?,
      creditedInvoiceNumber: json['creditedInvoiceNumber'] as String?,
      description: json['description'] as String?,
      serviceStartsAt: JsonHelpers.parseDateTimeOrNull(json, 'serviceStartsAt'),
      serviceEndsAt: JsonHelpers.parseDateTimeOrNull(json, 'serviceEndsAt'),
      currency: (json['currency'] as String? ?? 'eur').toUpperCase(),
      amountExcludingTaxCents: json['amountExcludingTaxCents'] as int? ?? 0,
      vatAmountCents: json['vatAmountCents'] as int? ?? 0,
      amountIncludingTaxCents: json['amountIncludingTaxCents'] as int? ?? 0,
      vatRateBasisPoints: json['vatRateBasisPoints'] as int? ?? 0,
    );
  }

  /// Parses a plain JSON list or a Hydra collection.
  static List<Invoice> listFromJson(dynamic data) {
    final items = data is Map<String, dynamic>
        ? (data['hydra:member'] ?? data['member']) as List<dynamic>? ?? []
        : data as List<dynamic>? ?? [];
    return items.map((e) => fromJson(e as Map<String, dynamic>)).toList();
  }
}

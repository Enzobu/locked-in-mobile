enum InvoiceType {
  invoice,

  /// Avoir: issued for a refund, it cancels an invoice in part or in full.
  creditNote,
}

enum InvoicePurpose { booking, overtime }

/// An invoice or credit note of the customer (backend #91). Amounts are in
/// cents, VAT included in [amountIncludingTaxCents].
class Invoice {
  const Invoice({
    required this.id,
    required this.type,
    required this.purpose,
    required this.number,
    required this.issuedAt,
    required this.currency,
    required this.amountExcludingTaxCents,
    required this.vatAmountCents,
    required this.amountIncludingTaxCents,
    required this.vatRateBasisPoints,
    this.reservationId,
    this.reservationCode,
    this.creditedInvoiceNumber,
    this.description,
    this.serviceStartsAt,
    this.serviceEndsAt,
  });

  final int id;
  final InvoiceType type;
  final InvoicePurpose purpose;
  final String number;
  final DateTime issuedAt;
  final int? reservationId;
  final String? reservationCode;
  final String? creditedInvoiceNumber;
  final String? description;
  final DateTime? serviceStartsAt;
  final DateTime? serviceEndsAt;
  final String currency;
  final int amountExcludingTaxCents;
  final int vatAmountCents;
  final int amountIncludingTaxCents;

  /// 2000 = 20 %.
  final int vatRateBasisPoints;

  bool get isCreditNote => type == InvoiceType.creditNote;

  /// Amount from the customer's point of view: negative for a refund.
  int get signedAmountCents =>
      isCreditNote ? -amountIncludingTaxCents : amountIncludingTaxCents;

  double get vatRatePercent => vatRateBasisPoints / 100;

  String get pdfFileName => '$number.pdf';
}

/// Net amount paid over [invoices]: invoices minus credit notes.
int netPaidCents(Iterable<Invoice> invoices) =>
    invoices.fold(0, (total, invoice) => total + invoice.signedAmountCents);

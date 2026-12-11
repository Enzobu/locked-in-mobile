import 'package:flutter_test/flutter_test.dart';
import 'package:locked_in_mobile/core/dtos/legal_document_dto.dart';
import 'package:locked_in_mobile/core/models/legal_document.dart';
import 'package:locked_in_mobile/features/profile/data/datasources/invoice_datasource.dart';
import 'package:locked_in_mobile/features/profile/data/datasources/legal_datasource.dart';
import 'package:locked_in_mobile/features/profile/data/datasources/profile_datasource.dart';
import 'package:locked_in_mobile/features/profile/data/repositories/api_invoice_repository.dart';
import 'package:locked_in_mobile/features/profile/data/repositories/api_legal_repository.dart';
import 'package:locked_in_mobile/features/profile/data/repositories/api_profile_repository.dart';
import 'package:locked_in_mobile/features/profile/domain/models/invoice.dart';
import 'package:locked_in_mobile/features/profile/domain/models/profile_update.dart';

const _customerJson = {
  'id': 1,
  'email': 'jean@example.com',
  'pendingEmail': 'new@example.com',
  'firstname': 'Jean',
  'lastname': 'Dupont',
  'phone': null,
  'createdAt': '2026-01-01T00:00:00+00:00',
  'updatedAt': '2026-01-01T00:00:00+00:00',
};

class _ProfileDatasource implements ProfileDatasource {
  Map<String, dynamic>? sentChanges;

  @override
  Future<Map<String, dynamic>> getProfile() async => _customerJson;

  @override
  Future<Map<String, dynamic>> updateProfile(
    Map<String, dynamic> changes,
  ) async {
    sentChanges = changes;
    return _customerJson;
  }

  @override
  Future<Map<String, dynamic>> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async => {'token': 'jwt', 'refreshToken': 'rt'};

  @override
  Future<Map<String, dynamic>> confirmEmailChange(String token) async => {
    'token': 'jwt2',
    'refreshToken': 'rt2',
  };

  @override
  Future<void> deleteAccount({required String password}) async {}

  @override
  Future<Map<String, dynamic>> exportPersonalData() async => {
    'customer': {'id': 1},
  };
}

class _LegalDatasource implements LegalDatasource {
  Map<String, String>? accepted;

  @override
  Future<dynamic> getDocuments() async => {
    'hydra:member': [
      {'document': 'terms_of_service', 'version': 'v2', 'url': 'https://t'},
      {'document': 'cookies', 'version': 'v1', 'url': 'https://c'},
    ],
  };

  @override
  Future<Map<String, dynamic>> getAcceptances() async => {
    'upToDate': false,
    'documents': [
      {
        'document': 'terms_of_service',
        'currentVersion': 'v2',
        'url': 'https://t',
        'acceptedVersion': 'v1',
        'acceptedAt': '2026-01-01T00:00:00+00:00',
        'upToDate': false,
      },
      {
        'document': 'privacy_policy',
        'currentVersion': 'v2',
        'url': 'https://p',
        'acceptedVersion': null,
        'acceptedAt': null,
        'upToDate': false,
      },
    ],
  };

  @override
  Future<Map<String, dynamic>> accept(
    Map<String, String> acceptedVersions,
  ) async {
    accepted = acceptedVersions;
    return {'upToDate': true, 'documents': <dynamic>[]};
  }
}

class _InvoiceDatasource implements InvoiceDatasource {
  @override
  Future<dynamic> getInvoices({int? reservationId}) async => [
    {
      'id': 1,
      'type': 'invoice',
      'purpose': 'booking',
      'number': 'FA-2026-000001',
      'issuedAt': '2026-12-01T10:00:00+01:00',
      'reservationId': 7,
      'reservationCode': 'ABC',
      'creditedInvoiceNumber': null,
      'currency': 'eur',
      'amountExcludingTaxCents': 1000,
      'vatAmountCents': 200,
      'amountIncludingTaxCents': 1200,
      'vatRateBasisPoints': 2000,
      'pdfUrl': '/api/invoices/1/pdf',
    },
    {
      'id': 2,
      'type': 'credit_note',
      'purpose': 'booking',
      'number': 'AV-2026-000001',
      'issuedAt': '2026-12-03T10:00:00+01:00',
      'reservationId': 7,
      'creditedInvoiceNumber': 'FA-2026-000001',
      'currency': 'eur',
      'amountExcludingTaxCents': 250,
      'vatAmountCents': 50,
      'amountIncludingTaxCents': 300,
      'vatRateBasisPoints': 2000,
    },
  ];

  @override
  Future<List<int>> downloadPdf(int invoiceId) async => [invoiceId];
}

void main() {
  group('ApiProfileRepository', () {
    test('sends only the non-null fields of the update', () async {
      final datasource = _ProfileDatasource();
      final repository = ApiProfileRepository(datasource: datasource);

      final customer = await repository.updateProfile(
        const ProfileUpdate(
          phone: '',
          email: 'new@example.com',
          currentPassword: 'secret',
        ),
      );

      expect(datasource.sentChanges, {
        'phone': '',
        'email': 'new@example.com',
        'currentPassword': 'secret',
      });
      expect(customer.pendingEmail, 'new@example.com');
    });

    test('maps the new session after a password or email change', () async {
      final repository = ApiProfileRepository(datasource: _ProfileDatasource());

      final afterPassword = await repository.changePassword(
        currentPassword: 'a',
        newPassword: 'b',
      );
      final afterEmail = await repository.confirmEmailChange('t');

      expect(afterPassword.refreshToken, 'rt');
      expect(afterEmail.token, 'jwt2');
    });

    test('exports the personal data as indented JSON', () async {
      final repository = ApiProfileRepository(datasource: _ProfileDatasource());

      final json = await repository.exportPersonalData();

      expect(json, contains('\n  "customer"'));
    });
  });

  group('ApiLegalRepository', () {
    test('ignores unknown document types', () async {
      final repository = ApiLegalRepository(datasource: _LegalDatasource());

      final documents = await repository.getDocuments();

      expect(documents.single.type, LegalDocumentType.termsOfService);
    });

    test('reads the acceptance state of each document', () async {
      final repository = ApiLegalRepository(datasource: _LegalDatasource());

      final acceptances = await repository.getAcceptances();

      expect(acceptances.upToDate, isFalse);
      expect(acceptances.documents, hasLength(2));
      expect(acceptances.documents.first.acceptedVersion, 'v1');
      expect(acceptances.documents.last.acceptedAt, isNull);
      expect(acceptances.currentDocuments.first.version, 'v2');
    });

    test('accepts the displayed versions by API key', () async {
      final datasource = _LegalDatasource();
      final repository = ApiLegalRepository(datasource: datasource);

      await repository.accept(const [
        LegalDocument(
          type: LegalDocumentType.privacyPolicy,
          version: 'v2',
          url: 'https://p',
        ),
      ]);

      expect(datasource.accepted, {'privacy_policy': 'v2'});
    });
  });

  group('ApiInvoiceRepository', () {
    test('parses invoices and credit notes, latest first', () async {
      final repository = ApiInvoiceRepository(datasource: _InvoiceDatasource());

      final invoices = await repository.getInvoices();

      expect(invoices.map((i) => i.number), [
        'AV-2026-000001',
        'FA-2026-000001',
      ]);
      final creditNote = invoices.first;
      expect(creditNote.type, InvoiceType.creditNote);
      expect(creditNote.signedAmountCents, -300);
      expect(creditNote.creditedInvoiceNumber, 'FA-2026-000001');
      expect(invoices.last.currency, 'EUR');
      expect(invoices.last.vatRatePercent, 20);
      expect(netPaidCents(invoices), 900);
      expect(await repository.downloadPdf(invoices.last), [1]);
    });
  });

  group('LegalDocumentDto', () {
    test('parses a plain JSON list', () {
      final documents = LegalDocumentDto.listFromJson([
        {'document': 'terms_of_sale', 'version': 'v1', 'url': 'https://s'},
      ]);

      expect(documents.single.type, LegalDocumentType.termsOfSale);
      expect(acceptedVersionsOf(documents), {'terms_of_sale': 'v1'});
    });
  });
}

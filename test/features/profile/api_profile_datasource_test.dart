import 'package:flutter_test/flutter_test.dart';
import 'package:locked_in_mobile/core/network/api_exception.dart';
import 'package:locked_in_mobile/core/network/dio_client.dart';
import 'package:locked_in_mobile/core/network/token_storage.dart';
import 'package:locked_in_mobile/features/profile/data/datasources/api_profile_datasource.dart';
import 'package:locked_in_mobile/features/profile/data/datasources/invoice_datasource.dart';
import 'package:locked_in_mobile/features/profile/data/datasources/legal_datasource.dart';
import 'package:shared_preferences/shared_preferences.dart'; // ignore: depend_on_referenced_packages

import 'profile_test_helpers.dart';

const _customerJson = {
  'id': 1,
  'email': 'jean@example.com',
  'pendingEmail': null,
  'firstname': 'Jean',
  'lastname': 'Dupont',
  'phone': '+33612345678',
  'birthDate': null,
  'locale': 'fr',
  'roles': <String>['ROLE_CUSTOMER'],
  'addresses': <dynamic>[],
  'createdAt': '2026-01-01T00:00:00+00:00',
  'updatedAt': '2026-03-01T00:00:00+00:00',
};

const _tokens = {'token': 'jwt', 'refreshToken': 'rt'};

void main() {
  late RecordingAdapter adapter;
  late DioClient dioClient;
  late ApiProfileDatasource datasource;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    dioClient = DioClient(tokenStorage: TokenStorage());
    adapter = RecordingAdapter();
    dioClient.dio.httpClientAdapter = adapter;
    datasource = ApiProfileDatasource(dioClient: dioClient);
  });

  group('ApiProfileDatasource', () {
    test('getProfile reads GET /api/customers/me', () async {
      adapter.on('GET', '/api/customers/me', 200, _customerJson);

      final result = await datasource.getProfile();

      expect(result['phone'], '+33612345678');
    });

    test(
      'updateProfile sends PATCH /api/customers with the changes only',
      () async {
        adapter.on('PATCH', '/api/customers', 200, {
          ..._customerJson,
          'phone': '+33700000000',
        });

        final result = await datasource.updateProfile({
          'phone': '+33700000000',
        });

        expect(adapter.last.data, {'phone': '+33700000000'});
        expect(
          adapter.last.headers['Content-Type'],
          'application/merge-patch+json',
        );
        expect(result['phone'], '+33700000000');
        expect(adapter.requests, hasLength(1));
      },
    );

    test('updateProfile surfaces 422 violations as field errors', () async {
      adapter.on('PATCH', '/api/customers', 422, {
        'detail': 'phone: invalid',
        'violations': [
          {'propertyPath': 'phone', 'message': 'Invalid.', 'code': 'PHONE'},
        ],
      });

      await expectLater(
        datasource.updateProfile({'phone': '06'}),
        throwsA(
          isA<ApiException>().having((e) => e.fieldErrors, 'fieldErrors', {
            'phone': 'Invalid.',
          }),
        ),
      );
    });

    test(
      'changePassword posts both passwords and returns the tokens',
      () async {
        adapter.on('POST', '/api/customers/me/password', 200, _tokens);

        final result = await datasource.changePassword(
          currentPassword: 'old secret',
          newPassword: 'new secret',
        );

        expect(adapter.last.data, {
          'currentPassword': 'old secret',
          'newPassword': 'new secret',
        });
        expect(result, _tokens);
      },
    );

    test('confirmEmailChange posts the link token', () async {
      adapter.on('POST', '/api/customers/me/email/confirm', 200, _tokens);

      final result = await datasource.confirmEmailChange('link-token');

      expect(adapter.last.data, {'token': 'link-token'});
      expect(result['refreshToken'], 'rt');
    });

    test(
      'deleteAccount sends DELETE /api/customers/me with the password',
      () async {
        adapter.on('DELETE', '/api/customers/me', 204);

        await datasource.deleteAccount(password: 'secret');

        expect(adapter.last.method, 'DELETE');
        expect(adapter.last.data, {'password': 'secret'});
      },
    );

    test('deleteAccount throws a 409 while a reservation is open', () async {
      adapter.on('DELETE', '/api/customers/me', 409, {'detail': 'Open #4'});

      await expectLater(
        datasource.deleteAccount(password: 'secret'),
        throwsA(
          isA<ApiException>().having((e) => e.isConflict, 'conflict', true),
        ),
      );
    });

    test('exportPersonalData reads GET /api/customers/me/export', () async {
      adapter.on('GET', '/api/customers/me/export', 200, {
        'exportedAt': '2026-12-11T10:00:00+00:00',
        'customer': _customerJson,
      });

      final result = await datasource.exportPersonalData();

      expect(result['exportedAt'], isNotNull);
    });
  });

  group('ApiLegalDatasource', () {
    test('reads the documents and posts the accepted versions', () async {
      final legal = ApiLegalDatasource(dioClient: dioClient);
      adapter
        ..on('GET', '/api/legal/documents', 200, [
          {'document': 'terms_of_service', 'version': 'v1', 'url': 'u'},
        ])
        ..on('POST', '/api/customers/me/legal-acceptances', 200, {
          'upToDate': true,
          'documents': <dynamic>[],
        });

      expect(await legal.getDocuments(), hasLength(1));
      await legal.accept({'terms_of_service': 'v1'});

      expect(adapter.last.data, {
        'acceptedVersions': {'terms_of_service': 'v1'},
      });
    });
  });

  group('ApiInvoiceDatasource', () {
    test('filters by reservation and downloads the PDF bytes', () async {
      final invoices = ApiInvoiceDatasource(dioClient: dioClient);
      adapter
        ..on('GET', '/api/invoices', 200, <dynamic>[])
        ..on('GET', '/api/invoices/3/pdf', 200, [37, 80, 68, 70]);

      await invoices.getInvoices(reservationId: 7);
      expect(adapter.last.queryParameters, {'reservationId': 7});

      await invoices.getInvoices();
      expect(adapter.last.queryParameters, isEmpty);

      final bytes = await invoices.downloadPdf(3);
      expect(adapter.last.headers['Accept'], 'application/pdf');
      expect(bytes, [37, 80, 68, 70]);
    });
  });
}

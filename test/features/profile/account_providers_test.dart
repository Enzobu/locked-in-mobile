import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:locked_in_mobile/core/network/token_storage.dart';
import 'package:locked_in_mobile/core/utils/file_sharer.dart';
import 'package:locked_in_mobile/features/auth/presentation/providers/auth_provider.dart';
import 'package:locked_in_mobile/features/profile/domain/models/invoice.dart';
import 'package:locked_in_mobile/features/profile/presentation/providers/account_providers.dart';
import 'package:locked_in_mobile/features/profile/presentation/providers/invoice_providers.dart';
import 'package:locked_in_mobile/features/profile/presentation/providers/legal_providers.dart';
import 'package:locked_in_mobile/features/profile/presentation/providers/profile_failure.dart';
import 'package:locked_in_mobile/features/profile/presentation/providers/profile_provider.dart';
import 'package:shared_preferences/shared_preferences.dart'; // ignore: depend_on_referenced_packages

import 'profile_test_helpers.dart';

void main() {
  late FakeProfileRepository repository;
  late FakeLegalRepository legal;
  late FakeInvoiceRepository invoices;
  late FakeFileSharer sharer;
  late FakeAuthNotifier auth;
  late ProviderContainer container;

  setUp(() async {
    SharedPreferences.setMockInitialValues({'access_token': 'old-jwt'});
    repository = FakeProfileRepository();
    legal = FakeLegalRepository(upToDate: false);
    invoices = FakeInvoiceRepository([
      testInvoice(),
      testInvoice(id: 2, type: InvoiceType.creditNote, amount: 300),
    ]);
    sharer = FakeFileSharer();
    auth = FakeAuthNotifier(testCustomer);
    container = ProviderContainer(
      overrides: [
        authProvider.overrideWith(() => auth),
        profileRepositoryProvider.overrideWithValue(repository),
        legalRepositoryProvider.overrideWithValue(legal),
        invoiceRepositoryProvider.overrideWithValue(invoices),
        fileSharerProvider.overrideWithValue(sharer),
      ],
    );
    for (final provider in [
      passwordChangeProvider,
      accountDeletionProvider,
      dataExportProvider,
      legalAcceptanceProvider,
    ]) {
      container.listen(provider, (_, _) {});
    }
    container.listen(invoiceDownloadProvider, (_, _) {});
  });

  tearDown(() => container.dispose());

  Future<String?> storedToken() => TokenStorage().getAccessToken();

  group('PasswordChangeNotifier', () {
    test('stores the new session returned by the backend', () async {
      final success = await container
          .read(passwordChangeProvider.notifier)
          .changePassword(currentPassword: 'old', newPassword: 'new secret');

      expect(success, isTrue);
      expect(await storedToken(), 'new-jwt');
      expect(await TokenStorage().getRefreshToken(), 'new-rt');
    });

    test('keeps the session and reports a wrong password', () async {
      repository.error = apiError(403);

      final success = await container
          .read(passwordChangeProvider.notifier)
          .changePassword(currentPassword: 'bad', newPassword: 'new secret');

      expect(success, isFalse);
      expect(
        container.read(passwordChangeProvider).failure,
        ProfileFailure.incorrectPassword,
      );
      expect(await storedToken(), 'old-jwt');
    });
  });

  group('AccountDeletionNotifier', () {
    test('deletes the account then logs out', () async {
      final success = await container
          .read(accountDeletionProvider.notifier)
          .deleteAccount('secret');

      expect(success, isTrue);
      expect(repository.calls, ['deleteAccount:secret']);
      expect(auth.logoutCalls, 1);
    });

    test('stays logged in when a reservation is open', () async {
      repository.error = apiError(409, {'detail': 'Open reservation #4.'});

      final success = await container
          .read(accountDeletionProvider.notifier)
          .deleteAccount('secret');

      expect(success, isFalse);
      expect(
        container.read(accountDeletionProvider).failure,
        ProfileFailure.openReservation,
      );
      expect(auth.logoutCalls, 0);
    });

    test('reports an unavailable payment provider', () async {
      repository.error = apiError(503);

      await container.read(accountDeletionProvider.notifier).deleteAccount('x');

      expect(
        container.read(accountDeletionProvider).failure,
        ProfileFailure.serviceUnavailable,
      );
    });
  });

  group('DataExportNotifier', () {
    test('shares the export as a dated JSON file', () async {
      final success = await container
          .read(dataExportProvider.notifier)
          .export(now: DateTime(2026, 12, 11));

      expect(success, isTrue);
      final file = sharer.shared.single;
      expect(file.fileName, 'locked-in-data-2026-12-11.json');
      expect(file.mimeType, 'application/json');
      expect(utf8.decode(file.bytes), contains('customer'));
    });
  });

  group('emailChangeConfirmationProvider', () {
    test('switches to the new session and refreshes the profile', () async {
      final customer = await container.read(
        emailChangeConfirmationProvider('link').future,
      );

      expect(repository.calls.first, 'confirmEmailChange:link');
      expect(customer.email, 'new@example.com');
      expect(container.read(authProvider).customer?.email, 'new@example.com');
      expect(await storedToken(), 'new-jwt');
    });
  });

  group('LegalAcceptanceNotifier', () {
    test('accepts the versions in force and reloads the state', () async {
      final acceptances = await container.read(legalAcceptancesProvider.future);
      expect(acceptances.upToDate, isFalse);

      final success = await container
          .read(legalAcceptanceProvider.notifier)
          .accept(acceptances.currentDocuments);

      expect(success, isTrue);
      expect(legal.accepted.single, hasLength(3));
      expect(
        (await container.read(legalAcceptancesProvider.future)).upToDate,
        isTrue,
      );
    });

    test('reports a refused acceptance', () async {
      legal.error = violation('', 'Outdated version.');

      final success = await container
          .read(legalAcceptanceProvider.notifier)
          .accept(testLegalDocuments);

      expect(success, isFalse);
      expect(
        container.read(legalAcceptanceProvider).failure,
        ProfileFailure.invalidFields,
      );
    });
  });

  group('Invoices', () {
    test('loads the invoices of one reservation', () async {
      final result = await container.read(invoicesProvider(7).future);

      expect(result, hasLength(2));
      expect(invoices.requestedReservations, [7]);
    });

    test('shares the PDF of an invoice', () async {
      final success = await container
          .read(invoiceDownloadProvider.notifier)
          .download(testInvoice());

      expect(success, isTrue);
      expect(sharer.shared.single.fileName, 'FA-2026-000001.pdf');
      expect(sharer.shared.single.mimeType, 'application/pdf');
      expect(container.read(invoiceDownloadProvider).downloading, isEmpty);
    });

    test('reports a failed download', () async {
      invoices.error = apiError(404);

      final success = await container
          .read(invoiceDownloadProvider.notifier)
          .download(testInvoice());

      expect(success, isFalse);
      expect(container.read(invoiceDownloadProvider).failure, isNotNull);
      expect(sharer.shared, isEmpty);
    });
  });
}

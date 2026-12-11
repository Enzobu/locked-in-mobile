import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:locked_in_mobile/core/utils/file_sharer.dart';
import 'package:locked_in_mobile/features/profile/domain/models/invoice.dart';
import 'package:locked_in_mobile/features/profile/presentation/providers/invoice_providers.dart';
import 'package:locked_in_mobile/features/profile/presentation/screens/invoices_screen.dart';
import 'package:locked_in_mobile/features/profile/presentation/widgets/invoice_card.dart';

import 'profile_test_helpers.dart';

void main() {
  late FakeInvoiceRepository repository;
  late FakeFileSharer sharer;

  setUp(() {
    repository = FakeInvoiceRepository([
      testInvoice(id: 2, type: InvoiceType.creditNote, amount: 300),
      testInvoice(),
    ]);
    sharer = FakeFileSharer();
  });

  Future<void> pump(WidgetTester tester, {int? reservationId}) async {
    await tester.pumpWidget(
      localizedApp(
        InvoicesScreen(reservationId: reservationId),
        overrides: [
          invoiceRepositoryProvider.overrideWithValue(repository),
          fileSharerProvider.overrideWithValue(sharer),
        ],
      ),
    );
    await tester.pumpAndSettle();
  }

  group('InvoicesScreen', () {
    testWidgets('lists the documents of the reservation', (tester) async {
      await pump(tester, reservationId: 7);

      expect(repository.requestedReservations, [7]);
      expect(find.byType(InvoiceCard), findsNWidgets(2));
    });

    testWidgets('shows the net amount paid', (tester) async {
      await pump(tester);

      // 12,00 € paid, 3,00 € refunded.
      expect(find.textContaining('9,00'), findsOneWidget);
    });

    testWidgets('shares the PDF of an invoice', (tester) async {
      await pump(tester);

      await tester.tap(find.byType(TextButton).last);
      await tester.pumpAndSettle();

      expect(sharer.shared.single.fileName, 'FA-2026-000001.pdf');
    });

    testWidgets('shows the empty state', (tester) async {
      repository = FakeInvoiceRepository([]);
      await pump(tester);

      expect(find.byType(InvoiceCard), findsNothing);
      expect(find.text('Aucune facture pour le moment'), findsOneWidget);
    });

    testWidgets('offers a retry on error', (tester) async {
      repository.error = apiError(500);
      await pump(tester);

      repository.error = null;
      await tester.tap(find.text('Réessayer'));
      await tester.pumpAndSettle();

      expect(find.byType(InvoiceCard), findsNWidgets(2));
    });
  });
}

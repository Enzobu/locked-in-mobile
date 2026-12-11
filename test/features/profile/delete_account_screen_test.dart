import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:locked_in_mobile/core/utils/file_sharer.dart';
import 'package:locked_in_mobile/features/auth/presentation/providers/auth_provider.dart';
import 'package:locked_in_mobile/features/profile/presentation/providers/profile_provider.dart';
import 'package:locked_in_mobile/features/profile/presentation/screens/delete_account_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'profile_test_helpers.dart';

void main() {
  late FakeProfileRepository repository;
  late FakeAuthNotifier auth;
  late FakeFileSharer sharer;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    repository = FakeProfileRepository();
    auth = FakeAuthNotifier(testCustomer);
    sharer = FakeFileSharer();
  });

  Future<void> pumpScreen(WidgetTester tester) async {
    await tester.pumpWidget(
      localizedApp(
        const DeleteAccountScreen(),
        overrides: [
          authProvider.overrideWith(() => auth),
          profileRepositoryProvider.overrideWithValue(repository),
          fileSharerProvider.overrideWithValue(sharer),
        ],
      ),
    );
    await tester.pumpAndSettle();
  }

  final deleteButton = find.byKey(const Key('deleteAccountButton'));

  Future<void> confirmWith(WidgetTester tester, String password) async {
    await tester.enterText(find.byType(TextFormField), password);
    await tester.ensureVisible(
      find.byKey(const Key('deleteAccountAcknowledge')),
    );
    await tester.tap(find.byKey(const Key('deleteAccountAcknowledge')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(deleteButton);
    await tester.tap(deleteButton);
    await tester.pumpAndSettle();
  }

  group('DeleteAccountScreen', () {
    testWidgets('stays disabled until the user acknowledges', (tester) async {
      await pumpScreen(tester);

      final button = tester.widget<FilledButton>(deleteButton);
      expect(button.onPressed, isNull);
    });

    testWidgets('deletes with the password and logs out', (tester) async {
      await pumpScreen(tester);

      await confirmWith(tester, 'my secret');

      expect(repository.calls, ['deleteAccount:my secret']);
      expect(auth.logoutCalls, 1);
    });

    testWidgets('explains a refusal while a reservation is open', (
      tester,
    ) async {
      repository.error = apiError(409);
      await pumpScreen(tester);

      await confirmWith(tester, 'my secret');

      expect(auth.logoutCalls, 0);
      expect(find.textContaining('réservation en cours'), findsOneWidget);
    });

    testWidgets('offers the data export first', (tester) async {
      await pumpScreen(tester);

      await tester.tap(find.byType(OutlinedButton));
      await tester.pumpAndSettle();

      expect(sharer.shared.single.mimeType, 'application/json');
    });
  });
}

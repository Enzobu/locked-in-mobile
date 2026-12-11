import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:locked_in_mobile/core/network/api_exception.dart';
import 'package:locked_in_mobile/features/auth/domain/models/auth_failure.dart';
import 'package:locked_in_mobile/features/auth/presentation/providers/auth_form_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'auth_test_harness.dart';

void main() {
  late AuthHarness harness;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    harness = AuthHarness();
  });

  group('AuthFormNotifier', () {
    test('reports success', () async {
      final container = harness.container();
      addTearDown(container.dispose);
      final sub = container.listen(forgotPasswordFormProvider, (_, _) {});
      addTearDown(sub.close);

      final done = await container
          .read(forgotPasswordFormProvider.notifier)
          .submit('a@b.c');

      expect(done, isTrue);
      expect(container.read(forgotPasswordFormProvider).isDone, isTrue);
    });

    test('keeps the failure and the field errors', () async {
      harness.datasource.emailError = const ApiException(
        statusCode: 422,
        message: 'email: invalid',
        data: {
          'violations': [
            {'propertyPath': 'email', 'message': 'invalid'},
          ],
        },
      );
      final container = harness.container();
      addTearDown(container.dispose);
      final sub = container.listen(forgotPasswordFormProvider, (_, _) {});
      addTearDown(sub.close);
      final notifier = container.read(forgotPasswordFormProvider.notifier);

      expect(await notifier.submit('x'), isFalse);
      var state = container.read(forgotPasswordFormProvider);
      expect(state.failure?.kind, AuthFailureKind.validation);
      expect(state.fieldError('email'), 'invalid');

      notifier.clearFieldError('email');
      state = container.read(forgotPasswordFormProvider);
      expect(state.fieldError('email'), isNull);
      expect(state.failure?.kind, AuthFailureKind.validation);
    });

    test('ignores a second submit while one is running', () async {
      final container = harness.container();
      addTearDown(container.dispose);
      final sub = container.listen(forgotPasswordFormProvider, (_, _) {});
      addTearDown(sub.close);
      final notifier = container.read(forgotPasswordFormProvider.notifier);
      final release = Completer<void>();

      final first = notifier.run(() => release.future);
      expect(container.read(forgotPasswordFormProvider).isSubmitting, isTrue);
      expect(await notifier.run(() async {}), isFalse);

      release.complete();
      expect(await first, isTrue);
    });
  });
}

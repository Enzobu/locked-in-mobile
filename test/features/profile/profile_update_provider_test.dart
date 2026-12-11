import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:locked_in_mobile/features/auth/presentation/providers/auth_provider.dart';
import 'package:locked_in_mobile/features/profile/presentation/providers/profile_failure.dart';
import 'package:locked_in_mobile/features/profile/presentation/providers/profile_provider.dart';

import 'profile_test_helpers.dart';

void main() {
  late FakeProfileRepository repository;
  late ProviderContainer container;
  late ProviderSubscription<ProfileUpdateState> subscription;

  setUp(() {
    repository = FakeProfileRepository();
    container = ProviderContainer(
      overrides: [
        authProvider.overrideWith(() => FakeAuthNotifier(testCustomer)),
        profileRepositoryProvider.overrideWithValue(repository),
      ],
    );
    // Keeps the auto-disposed provider alive during the test.
    subscription = container.listen(profileUpdateProvider, (_, _) {});
  });

  tearDown(() => container.dispose());

  ProfileUpdateNotifier notifier() =>
      container.read(profileUpdateProvider.notifier);

  Future<bool> update({
    String firstname = 'Jean',
    String lastname = 'Dupont',
    String email = 'jean@example.com',
    String phone = '+33612345678',
    String? currentPassword,
  }) => notifier().updateProfile(
    firstname: firstname,
    lastname: lastname,
    email: email,
    phone: phone,
    currentPassword: currentPassword,
  );

  group('ProfileUpdateNotifier', () {
    test('sends only the changed fields and updates the session', () async {
      final success = await update(firstname: 'Pierre', phone: '+33700000000');

      expect(success, isTrue);
      final sent = repository.updates.single;
      expect(sent.firstname, 'Pierre');
      expect(sent.lastname, isNull);
      expect(sent.phone, '+33700000000');
      expect(sent.email, isNull);
      expect(container.read(authProvider).customer?.firstname, 'Pierre');
      expect(
        container.read(profileUpdateProvider).status,
        ProfileUpdateStatus.success,
      );
    });

    test('sends an empty phone to remove the number', () async {
      await update(phone: '');

      expect(repository.updates.single.phone, '');
    });

    test('does not call the API when nothing changed', () async {
      expect(await update(), isTrue);
      expect(repository.updates, isEmpty);
    });

    test('sends the current password with a new email', () async {
      final success = await update(
        email: 'New@Example.com',
        currentPassword: 'secret',
      );

      expect(success, isTrue);
      expect(repository.updates.single.email, 'New@Example.com');
      expect(repository.updates.single.currentPassword, 'secret');
      expect(
        container.read(profileUpdateProvider).pendingEmail,
        'New@Example.com',
      );
    });

    test('treats a case-only difference as the same email', () async {
      await update(email: 'JEAN@example.com', currentPassword: 'secret');

      expect(repository.updates, isEmpty);
    });

    test('keeps the 422 messages by field', () async {
      repository.error = violation('phone', 'Use the international format.');

      expect(await update(phone: '0612'), isFalse);

      final state = container.read(profileUpdateProvider);
      expect(state.failure, ProfileFailure.invalidFields);
      expect(state.fieldErrors, {'phone': 'Use the international format.'});
      expect(state.errorMessage, isNull);
    });

    test('maps a 409 to an email already taken', () async {
      repository.error = apiError(409);

      await update(email: 'taken@example.com', currentPassword: 'secret');

      final state = container.read(profileUpdateProvider);
      expect(state.failure, ProfileFailure.emailTaken);
      expect(state.hasErrorOn(ProfileField.email), isTrue);
    });

    test('clears the error of a field once it is edited', () async {
      repository.error = violation('phone', 'Invalid.');
      await update(phone: '0612');

      notifier().clearFieldError(ProfileField.phone);

      expect(container.read(profileUpdateProvider).fieldErrors, isEmpty);
    });

    test('clears a wrong password error from its field', () async {
      repository.error = apiError(403);
      await update(email: 'new@example.com', currentPassword: 'wrong');
      expect(
        container.read(profileUpdateProvider).failure,
        ProfileFailure.incorrectPassword,
      );

      notifier().clearFieldError(ProfileField.currentPassword);

      expect(container.read(profileUpdateProvider).failure, isNull);
    });

    test('a new screen starts without the previous error', () async {
      repository.error = apiError(409);
      await update(email: 'taken@example.com', currentPassword: 'secret');

      // The edit screen is closed: nobody listens any more.
      subscription.close();
      await container.pump();

      expect(container.read(profileUpdateProvider).failure, isNull);
    });

    test('cancels a pending email by sending the current one', () async {
      await update(email: 'new@example.com', currentPassword: 'secret');
      expect(container.read(authProvider).customer?.hasPendingEmail, isTrue);

      expect(await notifier().cancelPendingEmail(), isTrue);

      expect(repository.updates.last.email, 'jean@example.com');
      expect(repository.updates.last.currentPassword, isNull);
    });
  });

  group('ProfileFailure.fromError', () {
    test('maps the status codes', () {
      expect(
        ProfileFailure.fromError(apiError(400)),
        ProfileFailure.invalidLink,
      );
      expect(
        ProfileFailure.fromError(apiError(429)),
        ProfileFailure.tooManyAttempts,
      );
      expect(
        ProfileFailure.fromError(apiError(503)),
        ProfileFailure.serviceUnavailable,
      );
      expect(
        ProfileFailure.fromError(
          apiError(409),
          onConflict: ProfileFailure.openReservation,
        ),
        ProfileFailure.openReservation,
      );
      expect(ProfileFailure.fromError(apiError(500)), ProfileFailure.generic);
      expect(
        ProfileFailure.fromError(const FormatException()),
        ProfileFailure.generic,
      );
    });
  });
}

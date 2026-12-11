import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/models/customer.dart';
import '../../../../core/utils/file_sharer.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import 'profile_failure.dart';
import 'profile_provider.dart';

/// State of a one-shot account operation (password, deletion, export).
class AccountActionState {
  const AccountActionState({this.isLoading = false, this.failure});

  final bool isLoading;
  final ProfileFailure? failure;
}

abstract class _AccountActionNotifier
    extends AutoDisposeNotifier<AccountActionState> {
  @override
  AccountActionState build() => const AccountActionState();

  Future<bool> run(
    Future<void> Function() action, {
    ProfileFailure onConflict = ProfileFailure.emailTaken,
  }) async {
    state = const AccountActionState(isLoading: true);
    try {
      await action();
      state = const AccountActionState();
      return true;
    } on Exception catch (e) {
      state = AccountActionState(
        failure: ProfileFailure.fromError(e, onConflict: onConflict),
      );
      return false;
    }
  }
}

final passwordChangeProvider =
    NotifierProvider.autoDispose<PasswordChangeNotifier, AccountActionState>(
      PasswordChangeNotifier.new,
    );

class PasswordChangeNotifier extends _AccountActionNotifier {
  /// Every session is revoked by the backend: the new one is stored so
  /// this device stays logged in.
  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) {
    return run(() async {
      final tokens = await ref
          .read(profileRepositoryProvider)
          .changePassword(
            currentPassword: currentPassword,
            newPassword: newPassword,
          );
      await storeSession(ref, tokens);
    });
  }
}

final accountDeletionProvider =
    NotifierProvider.autoDispose<AccountDeletionNotifier, AccountActionState>(
      AccountDeletionNotifier.new,
    );

class AccountDeletionNotifier extends _AccountActionNotifier {
  /// On success the session is dropped and the local tokens purged: the
  /// router sends the user back to the login screen.
  Future<bool> deleteAccount(String password) async {
    final deleted = await run(
      () =>
          ref.read(profileRepositoryProvider).deleteAccount(password: password),
      onConflict: ProfileFailure.openReservation,
    );
    // Last step: logging out leaves this screen, which disposes the notifier.
    if (deleted) await ref.read(authProvider.notifier).logout();
    return deleted;
  }
}

final dataExportProvider =
    NotifierProvider.autoDispose<DataExportNotifier, AccountActionState>(
      DataExportNotifier.new,
    );

class DataExportNotifier extends _AccountActionNotifier {
  static const _mimeType = 'application/json';

  /// Downloads the GDPR export and hands it to the share sheet.
  Future<bool> export({DateTime? now}) {
    return run(() async {
      final json = await ref
          .read(profileRepositoryProvider)
          .exportPersonalData();
      final date = (now ?? DateTime.now()).toIso8601String().substring(0, 10);
      await ref
          .read(fileSharerProvider)
          .shareBytes(
            bytes: utf8.encode(json),
            fileName: 'locked-in-data-$date.json',
            mimeType: _mimeType,
          );
    });
  }
}

/// Confirms an email change from the link token, switches to the new
/// session and returns the refreshed profile.
final emailChangeConfirmationProvider = FutureProvider.autoDispose
    .family<Customer, String>((ref, token) async {
      final repository = ref.read(profileRepositoryProvider);
      final tokens = await repository.confirmEmailChange(token);
      await storeSession(ref, tokens);
      final customer = await repository.getProfile();
      ref.read(authProvider.notifier).updateCustomerState(customer);
      return customer;
    });

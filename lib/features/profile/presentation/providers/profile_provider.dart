import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/models/customer.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/network/token_storage.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/datasources/api_profile_datasource.dart';
import '../../data/datasources/profile_datasource.dart';
import '../../data/repositories/api_profile_repository.dart';
import '../../domain/models/profile_update.dart';
import '../../domain/models/session_tokens.dart';
import '../../domain/repositories/profile_repository.dart';
import 'profile_failure.dart';

final currentCustomerProvider = Provider<Customer?>((ref) {
  final authState = ref.watch(authProvider);
  return authState.customer;
});

final profileDatasourceProvider = Provider<ProfileDatasource>((ref) {
  final dioClient = ref.watch(dioClientProvider);
  return ApiProfileDatasource(dioClient: dioClient);
});

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  final datasource = ref.watch(profileDatasourceProvider);
  return ApiProfileRepository(datasource: datasource);
});

/// Stores the session returned after a password or email change: the
/// previous tokens are revoked by the backend.
Future<void> storeSession(Ref ref, SessionTokens tokens) {
  return ref
      .read(tokenStorageProvider)
      .saveTokens(accessToken: tokens.token, refreshToken: tokens.refreshToken);
}

/// Field keys of the edit form; they match the backend property paths.
abstract final class ProfileField {
  static const firstname = 'firstname';
  static const lastname = 'lastname';
  static const email = 'email';
  static const phone = 'phone';
  static const currentPassword = 'currentPassword';
}

enum ProfileUpdateStatus { idle, loading, success, error }

class ProfileUpdateState {
  const ProfileUpdateState({
    this.status = ProfileUpdateStatus.idle,
    this.failure,
    this.errorMessage,
    this.fieldErrors = const {},
    this.pendingEmail,
  });

  final ProfileUpdateStatus status;
  final ProfileFailure? failure;

  /// Server message not tied to a field (already localized by the backend).
  final String? errorMessage;

  /// Server messages by field (422), already localized by the backend.
  final Map<String, String> fieldErrors;

  /// Set on success when a confirmation link was sent to a new email.
  final String? pendingEmail;

  bool get isLoading => status == ProfileUpdateStatus.loading;
  bool get hasFieldErrors => fieldErrors.isNotEmpty;

  bool hasErrorOn(String field) =>
      fieldErrors.containsKey(field) || _failureOf(field);

  bool _failureOf(String field) => switch (field) {
    ProfileField.email => failure == ProfileFailure.emailTaken,
    ProfileField.currentPassword => failure == ProfileFailure.incorrectPassword,
    _ => false,
  };

  /// Drops the error shown under [field], server message or conflict.
  ProfileUpdateState withoutFieldError(String field) => ProfileUpdateState(
    status: status,
    failure: _failureOf(field) ? null : failure,
    errorMessage: errorMessage,
    fieldErrors: Map.of(fieldErrors)..remove(field),
    pendingEmail: pendingEmail,
  );
}

/// Auto-disposed: a stale server error never outlives the edit screen.
final profileUpdateProvider =
    NotifierProvider.autoDispose<ProfileUpdateNotifier, ProfileUpdateState>(
      ProfileUpdateNotifier.new,
    );

class ProfileUpdateNotifier extends AutoDisposeNotifier<ProfileUpdateState> {
  @override
  ProfileUpdateState build() => const ProfileUpdateState();

  /// Sends the fields that changed. A new [email] needs [currentPassword]
  /// and is only applied once confirmed from the emailed link.
  Future<bool> updateProfile({
    required String firstname,
    required String lastname,
    required String email,
    required String phone,
    String? currentPassword,
  }) async {
    final current = ref.read(currentCustomerProvider);
    if (current == null) {
      state = const ProfileUpdateState(
        status: ProfileUpdateStatus.error,
        failure: ProfileFailure.generic,
      );
      return false;
    }

    final emailChanged = isEmailChange(current, email);
    final update = ProfileUpdate(
      firstname: firstname != current.firstname ? firstname : null,
      lastname: lastname != current.lastname ? lastname : null,
      phone: phone != (current.phone ?? '') ? phone : null,
      email: emailChanged ? email : null,
      currentPassword: emailChanged ? currentPassword : null,
    );
    if (update.isEmpty) {
      state = const ProfileUpdateState(status: ProfileUpdateStatus.success);
      return true;
    }

    state = const ProfileUpdateState(status: ProfileUpdateStatus.loading);
    try {
      final customer = await ref
          .read(profileRepositoryProvider)
          .updateProfile(update);
      ref.read(authProvider.notifier).updateCustomerState(customer);
      state = ProfileUpdateState(
        status: ProfileUpdateStatus.success,
        pendingEmail: emailChanged ? customer.pendingEmail : null,
      );
      return true;
    } on Exception catch (e) {
      state = _errorState(e);
      return false;
    }
  }

  /// Sending the current email again cancels the pending change.
  Future<bool> cancelPendingEmail() async {
    final current = ref.read(currentCustomerProvider);
    if (current == null || !current.hasPendingEmail) return true;

    state = const ProfileUpdateState(status: ProfileUpdateStatus.loading);
    try {
      final customer = await ref
          .read(profileRepositoryProvider)
          .updateProfile(ProfileUpdate(email: current.email));
      ref.read(authProvider.notifier).updateCustomerState(customer);
      state = const ProfileUpdateState();
      return true;
    } on Exception catch (e) {
      state = _errorState(e);
      return false;
    }
  }

  void clearFieldError(String field) {
    if (!state.hasErrorOn(field)) return;
    state = state.withoutFieldError(field);
  }

  void reset() => state = const ProfileUpdateState();

  ProfileUpdateState _errorState(Exception e) {
    final failure = ProfileFailure.fromError(e);
    final fieldErrors = e is ApiException
        ? Map.of(e.fieldErrors)
        : <String, String>{};
    final globalMessage = fieldErrors.remove('');
    return ProfileUpdateState(
      status: ProfileUpdateStatus.error,
      failure: failure,
      errorMessage: globalMessage,
      fieldErrors: fieldErrors,
    );
  }
}

/// True when [email] differs from the current address (the backend trims
/// and lowercases it).
bool isEmailChange(Customer customer, String email) =>
    email.trim().toLowerCase() != customer.email.trim().toLowerCase();

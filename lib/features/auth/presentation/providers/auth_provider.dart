import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/locale_provider.dart';
import '../../../../core/models/customer.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/network/session_events.dart';
import '../../../../core/network/token_storage.dart';
import '../../data/datasources/api_auth_datasource.dart';
import '../../data/datasources/auth_datasource.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/models/auth_failure.dart';
import '../../domain/repositories/auth_repository.dart';

final authDatasourceProvider = Provider<AuthDatasource>((ref) {
  final dioClient = ref.watch(dioClientProvider);
  return ApiAuthDatasource(
    dioClient: dioClient,
    languageCode: () => ref.read(localeProvider).languageCode,
  );
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(
    datasource: ref.watch(authDatasourceProvider),
    tokenStorage: ref.watch(tokenStorageProvider),
  );
});

enum AuthStatus {
  /// The stored session is being checked (splash screen).
  initial,
  authenticated,
  unauthenticated,
}

/// Message for the login screen, about how the previous session ended.
enum AuthNotice { sessionExpired }

/// Notice the app starts with. The session scope overrides it when it
/// restarts the app after an expired session (see `SessionScope`).
final initialAuthNoticeProvider = Provider<AuthNotice?>((ref) => null);

class AuthState {
  const AuthState({
    this.status = AuthStatus.initial,
    this.customer,
    this.notice,
    this.sessionId = 0,
  });

  final AuthStatus status;

  /// Null while authenticated but offline: the profile is loaded later.
  final Customer? customer;
  final AuthNotice? notice;

  /// Changes each time a session is opened on the device, so that a switch
  /// of account is noticed even without a logout in between.
  final int sessionId;

  bool get isAuthenticated => status == AuthStatus.authenticated;

  AuthState copyWith({Customer? customer}) {
    return AuthState(
      status: status,
      customer: customer ?? this.customer,
      notice: notice,
      sessionId: sessionId,
    );
  }
}

/// Waits between two attempts to load the profile while offline.
final authRetryDelaysProvider = Provider<List<Duration>>(
  (ref) => const [
    Duration(seconds: 5),
    Duration(seconds: 15),
    Duration(seconds: 30),
    Duration(minutes: 1),
  ],
);

final authProvider = NotifierProvider<AuthNotifier, AuthState>(
  AuthNotifier.new,
);

class AuthNotifier extends Notifier<AuthState> {
  Timer? _retryTimer;
  int _retryAttempt = 0;
  bool _disposed = false;

  AuthRepository get _repository => ref.read(authRepositoryProvider);

  @override
  AuthState build() {
    final subscription = ref
        .read(sessionEventsProvider)
        .onSessionExpired
        .listen((_) => _endSession(AuthNotice.sessionExpired));
    ref.onDispose(() {
      _disposed = true;
      subscription.cancel();
      _retryTimer?.cancel();
    });
    _restore();
    return AuthState(notice: ref.read(initialAuthNoticeProvider));
  }

  set _state(AuthState value) {
    if (!_disposed) state = value;
  }

  Future<void> _restore() async {
    final hasSession = await _repository.hasSession();
    if (!hasSession) {
      _state = AuthState(
        status: AuthStatus.unauthenticated,
        notice: state.notice,
      );
      return;
    }
    await _loadCustomer(sessionId: state.sessionId);
  }

  /// Opens a session. Throws an [AuthFailure].
  Future<void> login(String email, String password) async {
    await _repository.login(email, password);
    await _loadCustomer(sessionId: state.sessionId + 1);
  }

  /// Confirms the address with the emailed token, which opens a session.
  /// Throws an [AuthFailure].
  Future<void> completeEmailVerification(String token) async {
    await _repository.verifyEmail(token);
    await _loadCustomer(sessionId: state.sessionId + 1);
  }

  /// Loads the profile of the stored session. Offline, the session is kept
  /// and the profile retried later; only a refused session logs out.
  Future<void> _loadCustomer({required int sessionId}) async {
    _retryTimer?.cancel();
    try {
      final customer = await _repository.getCurrentCustomer();
      _retryAttempt = 0;
      _state = AuthState(
        status: AuthStatus.authenticated,
        customer: customer,
        sessionId: sessionId,
      );
    } on AuthFailure catch (failure) {
      if (failure.kind == AuthFailureKind.sessionExpired ||
          !await _repository.hasSession()) {
        // A session just opened and already refused: tell the form.
        if (sessionId != state.sessionId && !state.isAuthenticated) rethrow;
        _endSession(AuthNotice.sessionExpired);
        return;
      }
      _state = AuthState(
        status: AuthStatus.authenticated,
        customer: sessionId == state.sessionId ? state.customer : null,
        sessionId: sessionId,
      );
      _scheduleRetry();
    }
  }

  void _scheduleRetry() {
    final delays = ref.read(authRetryDelaysProvider);
    final delay = delays[_retryAttempt.clamp(0, delays.length - 1).toInt()];
    _retryAttempt++;
    _retryTimer = Timer(delay, refreshCustomer);
  }

  /// Reloads the profile of the current session.
  Future<void> refreshCustomer() async {
    if (state.status != AuthStatus.authenticated) return;
    await _loadCustomer(sessionId: state.sessionId);
  }

  void updateCustomerState(Customer customer) {
    _state = state.copyWith(customer: customer);
  }

  void clearNotice() {
    if (state.notice == null) return;
    _state = AuthState(
      status: state.status,
      customer: state.customer,
      sessionId: state.sessionId,
    );
  }

  Future<void> logout() async {
    await _repository.logout();
    _endSession(null);
  }

  void _endSession(AuthNotice? notice) {
    if (state.status == AuthStatus.unauthenticated) return;
    _retryTimer?.cancel();
    _retryAttempt = 0;
    _state = AuthState(
      status: AuthStatus.unauthenticated,
      notice: notice,
      sessionId: state.sessionId,
    );
  }
}

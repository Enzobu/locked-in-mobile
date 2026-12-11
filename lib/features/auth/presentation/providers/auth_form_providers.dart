import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/auth_failure.dart';
import '../../domain/models/legal_document.dart';
import '../../domain/models/registration_request.dart';
import 'auth_provider.dart';

/// State of one auth form: submitting, failed with an [AuthFailure], or done.
class AuthFormState {
  const AuthFormState({
    this.isSubmitting = false,
    this.failure,
    this.isDone = false,
  });

  final bool isSubmitting;
  final AuthFailure? failure;
  final bool isDone;

  /// Error of the API for one field (`email`, `password`…).
  String? fieldError(String field) => failure?.fieldErrors[field];
}

/// Runs the request of a form and exposes its outcome.
abstract class AuthFormNotifier extends AutoDisposeNotifier<AuthFormState> {
  bool _disposed = false;

  @override
  AuthFormState build() {
    ref.onDispose(() => _disposed = true);
    return const AuthFormState();
  }

  set _state(AuthFormState value) {
    if (!_disposed) state = value;
  }

  /// True when [action] succeeded. A second call while one runs is ignored.
  Future<bool> run(Future<void> Function() action) async {
    if (state.isSubmitting) return false;
    _state = const AuthFormState(isSubmitting: true);
    try {
      await action();
      _state = const AuthFormState(isDone: true);
      return true;
    } on AuthFailure catch (failure) {
      _state = AuthFormState(failure: failure);
      return false;
    }
  }

  /// Forgets the error of the API on [field] once the user edits it.
  void clearFieldError(String field) {
    final failure = state.failure;
    if (failure == null || !failure.fieldErrors.containsKey(field)) return;
    _state = AuthFormState(
      failure: AuthFailure(
        failure.kind,
        fieldErrors: Map.of(failure.fieldErrors)..remove(field),
        message: failure.message,
        retryAfter: failure.retryAfter,
      ),
    );
  }

  void reset() => _state = const AuthFormState();
}

final loginFormProvider =
    NotifierProvider.autoDispose<LoginFormNotifier, AuthFormState>(
      LoginFormNotifier.new,
    );

class LoginFormNotifier extends AuthFormNotifier {
  Future<bool> submit(String email, String password) {
    return run(() async {
      final auth = ref.read(authProvider.notifier)..clearNotice();
      await auth.login(email, password);
    });
  }
}

final registerFormProvider =
    NotifierProvider.autoDispose<RegisterFormNotifier, AuthFormState>(
      RegisterFormNotifier.new,
    );

class RegisterFormNotifier extends AuthFormNotifier {
  Future<bool> submit(RegistrationRequest request) {
    return run(() => ref.read(authRepositoryProvider).register(request));
  }
}

final forgotPasswordFormProvider =
    NotifierProvider.autoDispose<ForgotPasswordFormNotifier, AuthFormState>(
      ForgotPasswordFormNotifier.new,
    );

class ForgotPasswordFormNotifier extends AuthFormNotifier {
  Future<bool> submit(String email) {
    return run(
      () => ref.read(authRepositoryProvider).requestPasswordReset(email),
    );
  }
}

final resetPasswordFormProvider =
    NotifierProvider.autoDispose<ResetPasswordFormNotifier, AuthFormState>(
      ResetPasswordFormNotifier.new,
    );

class ResetPasswordFormNotifier extends AuthFormNotifier {
  Future<bool> submit({required String token, required String password}) {
    return run(
      () => ref
          .read(authRepositoryProvider)
          .resetPassword(token: token, password: password),
    );
  }
}

final resendVerificationFormProvider =
    NotifierProvider.autoDispose<ResendVerificationFormNotifier, AuthFormState>(
      ResendVerificationFormNotifier.new,
    );

class ResendVerificationFormNotifier extends AuthFormNotifier {
  Future<bool> submit(String email) {
    return run(
      () => ref.read(authRepositoryProvider).resendVerificationEmail(email),
    );
  }
}

/// Confirms the address of the emailed link [token] as soon as it is read.
final emailVerificationProvider = AsyncNotifierProvider.autoDispose
    .family<EmailVerificationNotifier, void, String>(
      EmailVerificationNotifier.new,
    );

class EmailVerificationNotifier
    extends AutoDisposeFamilyAsyncNotifier<void, String> {
  @override
  Future<void> build(String token) {
    return ref.read(authProvider.notifier).completeEmailVerification(token);
  }

  Future<void> retry() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(authProvider.notifier).completeEmailVerification(arg),
    );
  }
}

/// Legal documents in force, to accept on registration.
final legalDocumentsProvider = FutureProvider.autoDispose<List<LegalDocument>>(
  (ref) => ref.watch(authRepositoryProvider).getLegalDocuments(),
);

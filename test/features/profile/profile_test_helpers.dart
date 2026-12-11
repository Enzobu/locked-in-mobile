import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:locked_in_mobile/core/models/customer.dart';
import 'package:locked_in_mobile/core/models/legal_document.dart';
import 'package:locked_in_mobile/core/network/api_exception.dart';
import 'package:locked_in_mobile/core/utils/file_sharer.dart';
import 'package:locked_in_mobile/core/utils/link_launcher.dart';
import 'package:locked_in_mobile/features/auth/presentation/providers/auth_provider.dart';
import 'package:locked_in_mobile/features/profile/domain/models/invoice.dart';
import 'package:locked_in_mobile/features/profile/domain/models/legal_acceptance.dart';
import 'package:locked_in_mobile/features/profile/domain/models/profile_update.dart';
import 'package:locked_in_mobile/features/profile/domain/models/session_tokens.dart';
import 'package:locked_in_mobile/features/profile/domain/repositories/invoice_repository.dart';
import 'package:locked_in_mobile/features/profile/domain/repositories/legal_repository.dart';
import 'package:locked_in_mobile/features/profile/domain/repositories/profile_repository.dart';
import 'package:locked_in_mobile/l10n/app_localizations.dart';

final testCustomer = Customer(
  id: 1,
  email: 'jean@example.com',
  firstname: 'Jean',
  lastname: 'Dupont',
  phone: '+33612345678',
  birthDate: DateTime(1995, 6, 15),
  createdAt: DateTime(2025, 1, 10),
  updatedAt: DateTime(2026, 2, 15),
);

ApiException apiError(int status, [Map<String, dynamic>? data]) =>
    ApiException(message: 'HTTP $status', statusCode: status, data: data);

ApiException violation(String path, String message) => apiError(422, {
  'detail': '$path: $message',
  'violations': [
    {'propertyPath': path, 'message': message, 'code': 'code'},
  ],
});

class FakeAuthNotifier extends AuthNotifier {
  FakeAuthNotifier(this._customer);

  final Customer? _customer;
  int logoutCalls = 0;

  @override
  AuthState build() => AuthState(
    status: _customer != null
        ? AuthStatus.authenticated
        : AuthStatus.unauthenticated,
    customer: _customer,
  );

  @override
  Future<void> logout() async {
    logoutCalls++;
    state = const AuthState(status: AuthStatus.unauthenticated);
  }
}

/// Records the calls; each method throws [error] when it is set.
class FakeProfileRepository implements ProfileRepository {
  FakeProfileRepository({Customer? customer})
    : customer = customer ?? testCustomer;

  Customer customer;
  Object? error;
  final updates = <ProfileUpdate>[];
  final calls = <String>[];
  static const tokens = SessionTokens(token: 'new-jwt', refreshToken: 'new-rt');

  Future<T> _answer<T>(String call, T Function() result) async {
    calls.add(call);
    final error = this.error;
    if (error != null) throw error;
    return result();
  }

  @override
  Future<Customer> getProfile() => _answer('getProfile', () => customer);

  @override
  Future<Customer> updateProfile(ProfileUpdate update) {
    updates.add(update);
    return _answer('updateProfile', () {
      customer = customer.copyWith(
        firstname: update.firstname,
        lastname: update.lastname,
        phone: update.phone,
        pendingEmail: update.email,
      );
      return customer;
    });
  }

  @override
  Future<SessionTokens> changePassword({
    required String currentPassword,
    required String newPassword,
  }) => _answer('changePassword', () => tokens);

  @override
  Future<SessionTokens> confirmEmailChange(String token) =>
      _answer('confirmEmailChange:$token', () {
        customer = customer.copyWith(email: 'new@example.com');
        return tokens;
      });

  @override
  Future<void> deleteAccount({required String password}) =>
      _answer('deleteAccount:$password', () {});

  @override
  Future<String> exportPersonalData() =>
      _answer('export', () => '{"customer": {}}');
}

const testLegalDocuments = [
  LegalDocument(
    type: LegalDocumentType.termsOfService,
    version: '2026-12-11',
    url: 'https://legal.test/terms-of-service',
  ),
  LegalDocument(
    type: LegalDocumentType.termsOfSale,
    version: '2026-12-11',
    url: 'https://legal.test/terms-of-sale',
  ),
  LegalDocument(
    type: LegalDocumentType.privacyPolicy,
    version: '2026-12-11',
    url: 'https://legal.test/privacy-policy',
  ),
];

class FakeLegalRepository implements LegalRepository {
  FakeLegalRepository({this.upToDate = true});

  bool upToDate;
  Object? error;
  final accepted = <List<LegalDocument>>[];

  LegalAcceptances get _acceptances => LegalAcceptances(
    upToDate: upToDate,
    documents: [
      for (final document in testLegalDocuments)
        LegalDocumentStatus(
          document: document,
          upToDate: upToDate,
          acceptedVersion: upToDate ? document.version : '2026-01-01',
          acceptedAt: DateTime(2026, 12, 11),
        ),
    ],
  );

  @override
  Future<List<LegalDocument>> getDocuments() async {
    if (error != null) throw error!;
    return testLegalDocuments;
  }

  @override
  Future<LegalAcceptances> getAcceptances() async => _acceptances;

  @override
  Future<LegalAcceptances> accept(List<LegalDocument> documents) async {
    accepted.add(documents);
    if (error != null) throw error!;
    upToDate = true;
    return _acceptances;
  }
}

Invoice testInvoice({
  int id = 1,
  InvoiceType type = InvoiceType.invoice,
  InvoicePurpose purpose = InvoicePurpose.booking,
  int amount = 1200,
  DateTime? issuedAt,
}) => Invoice(
  id: id,
  type: type,
  purpose: purpose,
  number: type == InvoiceType.creditNote
      ? 'AV-2026-00000$id'
      : 'FA-2026-00000$id',
  issuedAt: issuedAt ?? DateTime(2026, 12, id),
  reservationId: 7,
  reservationCode: 'ABC123',
  currency: 'EUR',
  amountExcludingTaxCents: amount * 5 ~/ 6,
  vatAmountCents: amount - amount * 5 ~/ 6,
  amountIncludingTaxCents: amount,
  vatRateBasisPoints: 2000,
);

class FakeInvoiceRepository implements InvoiceRepository {
  FakeInvoiceRepository(this.invoices);

  final List<Invoice> invoices;
  Object? error;
  final requestedReservations = <int?>[];

  @override
  Future<List<Invoice>> getInvoices({int? reservationId}) async {
    requestedReservations.add(reservationId);
    if (error != null) throw error!;
    return invoices;
  }

  @override
  Future<List<int>> downloadPdf(Invoice invoice) async {
    if (error != null) throw error!;
    return utf8.encode('%PDF-${invoice.number}');
  }
}

class SharedFile {
  const SharedFile(this.bytes, this.fileName, this.mimeType);

  final List<int> bytes;
  final String fileName;
  final String mimeType;
}

class FakeFileSharer implements FileSharer {
  final shared = <SharedFile>[];

  @override
  Future<void> shareBytes({
    required List<int> bytes,
    required String fileName,
    required String mimeType,
    String? subject,
  }) async {
    shared.add(SharedFile(bytes, fileName, mimeType));
  }
}

class FakeLinkLauncher implements LinkLauncher {
  FakeLinkLauncher({this.succeeds = true});

  final bool succeeds;
  final urls = <String>[];
  final emails = <({String to, String? subject, String? body})>[];

  @override
  Future<bool> openUrl(String url) async {
    urls.add(url);
    return succeeds;
  }

  @override
  Future<bool> sendEmail({
    required String to,
    String? subject,
    String? body,
  }) async {
    emails.add((to: to, subject: subject, body: body));
    return succeeds;
  }
}

/// Wraps [home] in a French MaterialApp with the given overrides.
Widget localizedApp(Widget home, {List<Override> overrides = const []}) {
  return ProviderScope(
    overrides: overrides,
    child: MaterialApp(
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('fr')],
      locale: const Locale('fr'),
      home: home,
    ),
  );
}

/// HTTP adapter that records every request and answers by "METHOD path".
class RecordingAdapter implements HttpClientAdapter {
  final requests = <RequestOptions>[];
  final _answers = <String, (int, Object?)>{};

  void on(String method, String path, int status, [Object? body]) {
    _answers['$method $path'] = (status, body);
  }

  RequestOptions get last => requests.last;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final answer = _answers['${options.method} ${options.path}'];
    if (answer == null) {
      return ResponseBody.fromString(
        '{"detail":"Not Found"}',
        404,
        headers: {
          'content-type': ['application/json'],
        },
      );
    }
    final (status, body) = answer;
    if (body is List<int>) {
      return ResponseBody.fromBytes(
        body,
        status,
        headers: {
          'content-type': ['application/pdf'],
        },
      );
    }
    return ResponseBody.fromString(
      body == null ? '' : jsonEncode(body),
      status,
      headers: {
        'content-type': ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/models/legal_document.dart';
import '../../../../core/network/dio_client.dart';
import '../../data/datasources/legal_datasource.dart';
import '../../data/repositories/api_legal_repository.dart';
import '../../domain/models/legal_acceptance.dart';
import '../../domain/repositories/legal_repository.dart';
import 'account_providers.dart';
import 'profile_failure.dart';

final legalRepositoryProvider = Provider<LegalRepository>((ref) {
  return ApiLegalRepository(
    datasource: ApiLegalDatasource(dioClient: ref.watch(dioClientProvider)),
  );
});

/// Legal documents in force (public, cached for the app session).
final legalDocumentsProvider = FutureProvider<List<LegalDocument>>((ref) {
  return ref.watch(legalRepositoryProvider).getDocuments();
});

/// What the logged-in customer accepted, and whether it is up to date.
final legalAcceptancesProvider = FutureProvider.autoDispose<LegalAcceptances>((
  ref,
) {
  return ref.watch(legalRepositoryProvider).getAcceptances();
});

final legalAcceptanceProvider =
    NotifierProvider.autoDispose<LegalAcceptanceNotifier, AccountActionState>(
      LegalAcceptanceNotifier.new,
    );

class LegalAcceptanceNotifier extends AutoDisposeNotifier<AccountActionState> {
  @override
  AccountActionState build() => const AccountActionState();

  /// Accepts [documents] as displayed. A 422 means a newer version was
  /// published meanwhile: both lists are reloaded.
  Future<bool> accept(List<LegalDocument> documents) async {
    state = const AccountActionState(isLoading: true);
    try {
      await ref.read(legalRepositoryProvider).accept(documents);
      ref.invalidate(legalAcceptancesProvider);
      state = const AccountActionState();
      return true;
    } on Exception catch (e) {
      final failure = ProfileFailure.fromError(e);
      if (failure == ProfileFailure.invalidFields) {
        ref
          ..invalidate(legalDocumentsProvider)
          ..invalidate(legalAcceptancesProvider);
      }
      state = AccountActionState(failure: failure);
      return false;
    }
  }
}

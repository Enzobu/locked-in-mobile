import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:locked_in_mobile/core/network/token_storage.dart';
import 'package:locked_in_mobile/features/auth/presentation/providers/auth_provider.dart';

import '../../helpers/fake_http_adapter.dart';
import 'fake_auth_datasource.dart';

/// Auth providers wired to a [FakeAuthDatasource] and an in-memory store.
class AuthHarness {
  AuthHarness({FakeAuthDatasource? datasource, InMemoryKeyValueStore? store})
    : datasource = datasource ?? FakeAuthDatasource(),
      store = store ?? InMemoryKeyValueStore();

  final FakeAuthDatasource datasource;
  final InMemoryKeyValueStore store;
  late final TokenStorage tokenStorage = TokenStorage(store: store);

  void storeSession() {
    store.values['access_token'] = 'stored-jwt';
    store.values['refresh_token'] = 'stored-refresh';
  }

  List<Override> get overrides => [
    authDatasourceProvider.overrideWithValue(datasource),
    tokenStorageProvider.overrideWithValue(tokenStorage),
  ];

  ProviderContainer container({List<Override> extra = const []}) =>
      ProviderContainer(overrides: [...overrides, ...extra]);
}

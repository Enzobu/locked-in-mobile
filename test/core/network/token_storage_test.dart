import 'package:flutter_test/flutter_test.dart';
import 'package:locked_in_mobile/core/network/token_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fake_http_adapter.dart';

void main() {
  late InMemoryKeyValueStore store;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    store = InMemoryKeyValueStore();
  });

  group('TokenStorage', () {
    test('saves both tokens in the secure store', () async {
      final storage = TokenStorage(store: store);

      await storage.saveTokens(accessToken: 'jwt', refreshToken: 'refresh');

      expect(store.values, {'access_token': 'jwt', 'refresh_token': 'refresh'});
      expect(await storage.getAccessToken(), 'jwt');
      expect(await storage.getRefreshToken(), 'refresh');
      expect(await storage.hasTokens(), isTrue);
    });

    test('keeps the refresh token when only the JWT changes', () async {
      final storage = TokenStorage(store: store);
      await storage.saveTokens(accessToken: 'jwt', refreshToken: 'refresh');

      await storage.saveTokens(accessToken: 'jwt2');

      expect(await storage.getRefreshToken(), 'refresh');
      expect(await storage.getAccessToken(), 'jwt2');
    });

    test('clearTokens erases the session', () async {
      final storage = TokenStorage(store: store);
      await storage.saveTokens(accessToken: 'jwt', refreshToken: 'refresh');

      await storage.clearTokens();

      expect(store.values, isEmpty);
      expect(await storage.hasTokens(), isFalse);
      expect(await storage.getRefreshToken(), isNull);
    });

    test('reads a session stored by a previous launch', () async {
      store.values['access_token'] = 'jwt';
      store.values['refresh_token'] = 'refresh';

      final storage = TokenStorage(store: store);

      expect(await storage.getAccessToken(), 'jwt');
      expect(await storage.getRefreshToken(), 'refresh');
    });

    test('moves clear-text tokens out of SharedPreferences', () async {
      SharedPreferences.setMockInitialValues({
        'access_token': 'legacy-jwt',
        'refresh_token': 'legacy-refresh',
        'locale': 'en',
      });

      final storage = TokenStorage(store: store);

      expect(await storage.getAccessToken(), 'legacy-jwt');
      expect(await storage.getRefreshToken(), 'legacy-refresh');
      expect(store.values['access_token'], 'legacy-jwt');
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('access_token'), isNull);
      expect(prefs.getString('refresh_token'), isNull);
      expect(prefs.getString('locale'), 'en');
    });

    test('the secure store wins over leftover legacy tokens', () async {
      SharedPreferences.setMockInitialValues({'access_token': 'legacy'});
      store.values['access_token'] = 'current';

      final storage = TokenStorage(store: store);

      expect(await storage.getAccessToken(), 'current');
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('access_token'), isNull);
    });

    test('works with the Keychain / Keystore plugin by default', () async {
      final storage = TokenStorage();
      await storage.saveTokens(accessToken: 'jwt', refreshToken: 'r');

      expect(await TokenStorage().getAccessToken(), 'jwt');
    });
  });
}

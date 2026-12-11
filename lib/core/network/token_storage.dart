import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _accessTokenKey = 'access_token';
const _refreshTokenKey = 'refresh_token';

final tokenStorageProvider = Provider<TokenStorage>((ref) {
  return TokenStorage();
});

/// Minimal key-value store, so the token storage can be tested without the
/// platform channels of the Keychain / Keystore.
abstract interface class KeyValueStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
}

/// Keychain (iOS) / Keystore-backed encrypted storage (Android).
class SecureKeyValueStore implements KeyValueStore {
  const SecureKeyValueStore([this._storage = const FlutterSecureStorage()]);

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read(String key) => _storage.read(key: key);

  @override
  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);

  @override
  Future<void> delete(String key) => _storage.delete(key: key);
}

/// Session tokens: the short-lived JWT (15 minutes) and the single-use
/// refresh token (30 days) of `/api/token/refresh`.
///
/// Stored encrypted. Tokens written in clear text in `SharedPreferences` by
/// the previous versions are moved on first read, then erased from there.
/// Reads are served from memory once loaded: the JWT is read on every request.
class TokenStorage {
  TokenStorage({KeyValueStore? store})
    : _store = store ?? const SecureKeyValueStore();

  final KeyValueStore _store;
  Future<void>? _loading;
  String? _accessToken;
  String? _refreshToken;

  Future<void> _ensureLoaded() => _loading ??= _load();

  Future<void> _load() async {
    _accessToken = await _store.read(_accessTokenKey);
    _refreshToken = await _store.read(_refreshTokenKey);
    await _migrateLegacyTokens();
  }

  Future<void> _migrateLegacyTokens() async {
    final prefs = await SharedPreferences.getInstance();
    final legacyAccess = prefs.getString(_accessTokenKey);
    final legacyRefresh = prefs.getString(_refreshTokenKey);
    if (legacyAccess == null && legacyRefresh == null) return;

    if (_accessToken == null && legacyAccess != null) {
      await _store.write(_accessTokenKey, legacyAccess);
      _accessToken = legacyAccess;
    }
    if (_refreshToken == null && legacyRefresh != null) {
      await _store.write(_refreshTokenKey, legacyRefresh);
      _refreshToken = legacyRefresh;
    }
    await prefs.remove(_accessTokenKey);
    await prefs.remove(_refreshTokenKey);
  }

  Future<String?> getAccessToken() async {
    await _ensureLoaded();
    return _accessToken;
  }

  Future<String?> getRefreshToken() async {
    await _ensureLoaded();
    return _refreshToken;
  }

  /// Stores a new session. A null [refreshToken] keeps the current one.
  Future<void> saveTokens({
    required String accessToken,
    String? refreshToken,
  }) async {
    await _ensureLoaded();
    await _store.write(_accessTokenKey, accessToken);
    _accessToken = accessToken;
    if (refreshToken != null) {
      await _store.write(_refreshTokenKey, refreshToken);
      _refreshToken = refreshToken;
    }
  }

  Future<void> clearTokens() async {
    await _ensureLoaded();
    _accessToken = null;
    _refreshToken = null;
    await _store.delete(_accessTokenKey);
    await _store.delete(_refreshTokenKey);
  }

  Future<bool> hasTokens() async {
    final token = await getAccessToken();
    return token != null && token.isNotEmpty;
  }
}

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Keeps authentication secrets (API bearer token, session token, session
/// cookie) in the platform credential store: Android Keystore-backed
/// encryption / iOS Keychain. Ordinary preferences stay in SharedPreferences.
///
/// Values are cached in memory after the first read so the many token look-ups
/// across the app do not each hit the keystore.
class SecureTokenStore {
  SecureTokenStore._();

  static const String accessTokenKey = 'auth_access_token';
  static const String sessionTokenKey = 'auth_session_token';
  static const String sessionCookieKey = 'auth_session_cookie';

  static const FlutterSecureStorage _storage = FlutterSecureStorage(
    // Readable after the first unlock (background push handlers need the token),
    // and never restored onto another device from a backup.
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
  );

  static final Map<String, String?> _cache = {};

  static Future<String?> read(String key) async {
    if (_cache.containsKey(key)) return _cache[key];
    try {
      final value = await _storage.read(key: key);
      _cache[key] = value;
      return value;
    } catch (_) {
      // A keystore error (e.g. after a device restore) must not crash the app;
      // the user is simply asked to sign in again.
      return null;
    }
  }

  static Future<void> write(String key, String? value) async {
    if (value == null || value.isEmpty) {
      await delete(key);
      return;
    }
    _cache[key] = value;
    try {
      await _storage.write(key: key, value: value);
    } catch (_) {
      // Keep the in-memory value for this session even if persisting failed.
    }
  }

  static Future<void> delete(String key) async {
    _cache.remove(key);
    try {
      await _storage.delete(key: key);
    } catch (_) {}
  }

  /// Removes every authentication secret (sign-out).
  static Future<void> clearAll() async {
    await Future.wait([
      delete(accessTokenKey),
      delete(sessionTokenKey),
      delete(sessionCookieKey),
    ]);
  }
}

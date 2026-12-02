import 'dart:convert';
import 'dart:developer';
import 'dart:math' show Random;

import 'package:biometric_signature/biometric_signature.dart';
import 'package:curnectgate/core/local_store/secure_token_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Result of enrolling this device for biometric sign-in.
class BiometricEnrollment {
  final String deviceId;
  final String publicKey;

  const BiometricEnrollment({required this.deviceId, required this.publicKey});
}

/// Thrown when the biometric prompt is cancelled or the key is unusable.
class BiometricSignatureException implements Exception {
  final String message;
  final BiometricError? code;

  const BiometricSignatureException(this.message, [this.code]);

  /// The key was invalidated (e.g. fingerprints/Face ID changed) or removed.
  bool get requiresReEnrollment =>
      code == BiometricError.keyInvalidated ||
      code == BiometricError.keyNotFound;

  @override
  String toString() => message;
}

/// Biometric sign-in backed by a device key pair.
///
/// Enrollment creates an ECDSA P-256 key in the Android Keystore / iOS Secure
/// Enclave that can only be used after a successful biometric prompt. Only the
/// PUBLIC key is sent to the server. To sign in, the app asks the server for a
/// one-time challenge and signs it with the private key; the server verifies
/// the signature. Nothing reusable is stored on the device.
class BiometricSignatureHelper {
  static final BiometricSignature _plugin = BiometricSignature();

  static const _keyAlias = 'curnectgate_biometric_login';
  static const _deviceIdKey = 'biometric_device_id';
  static const _sharedPrefsEmailKey = 'user_email';

  // Keys written by the previous (insecure) implementation; removed on clear.
  static const _legacySignatureKey = 'biometric_signature';
  static const _legacyBiometricIdKey = 'unique_biometric_id';

  /// Random identifier for this installation's biometric key (not the FCM token).
  static Future<String> getOrCreateDeviceId() async {
    final existing = await SecureTokenStore.read(_deviceIdKey);
    if (existing != null && existing.isNotEmpty) return existing;

    final random = Random.secure();
    final bytes = List<int>.generate(24, (_) => random.nextInt(256));
    final id = 'bio_${base64UrlEncode(bytes).replaceAll('=', '')}';
    await SecureTokenStore.write(_deviceIdKey, id);
    return id;
  }

  static Future<String?> getDeviceId() => SecureTokenStore.read(_deviceIdKey);

  /// Creates (or replaces) the biometric-protected key pair. Shows the biometric prompt.
  static Future<BiometricEnrollment> enroll({
    String promptMessage = 'Confirm to enable biometric sign-in',
  }) async {
    final result = await _plugin.createKeys(
      keyAlias: _keyAlias,
      keyFormat: KeyFormat.pem,
      promptMessage: promptMessage,
      config: CreateKeysConfig(
        signatureType: SignatureType.ecdsa,
        enforceBiometric: true,
        setInvalidatedByBiometricEnrollment: true,
        useDeviceCredentials: false,
        enableDecryption: false,
        failIfExists: false,
      ),
    );

    final publicKey = result.publicKey;
    if (publicKey == null || publicKey.isEmpty) {
      throw BiometricSignatureException(
        result.code == BiometricError.userCanceled
            ? 'Biometric setup was cancelled.'
            : 'Could not create a secure biometric key on this device.',
        result.code,
      );
    }

    return BiometricEnrollment(
      deviceId: await getOrCreateDeviceId(),
      publicKey: publicKey,
    );
  }

  /// Signs a server challenge. Shows the biometric prompt.
  static Future<String> signChallenge(
    String challenge, {
    String promptMessage = 'Sign in to CurnectGate',
  }) async {
    final result = await _plugin.createSignature(
      payload: challenge,
      keyAlias: _keyAlias,
      signatureFormat: SignatureFormat.base64,
      promptMessage: promptMessage,
    );

    final signature = result.signature;
    if (signature == null || signature.isEmpty) {
      throw BiometricSignatureException(
        result.code == BiometricError.userCanceled
            ? 'Biometric authentication was cancelled.'
            : 'Biometric authentication failed.',
        result.code,
      );
    }
    return signature;
  }

  static Future<bool> hasKey() async {
    try {
      return await _plugin.biometricKeyExists(
        keyAlias: _keyAlias,
        checkValidity: true,
      );
    } catch (_) {
      return false;
    }
  }

  /// Retrieve stored email (used to pre-fill biometric sign-in)
  static Future<String?> getStoredEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_sharedPrefsEmailKey);
  }

  /// Clear biometric data (when the user disables biometrics or must re-enrol)
  static Future<void> clearIfUserDisables() async {
    try {
      await _plugin.deleteKeys(keyAlias: _keyAlias);
    } catch (_) {}
    await SecureTokenStore.delete(_deviceIdKey);
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_legacySignatureKey);
    await prefs.remove(_legacyBiometricIdKey);
    await prefs.remove(_sharedPrefsEmailKey);
    log("Cleared biometric key and device data");
  }
}

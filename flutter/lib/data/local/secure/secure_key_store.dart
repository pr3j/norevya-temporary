import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// The ONLY place the AI provider's API key is ever written to disk —
/// platform Keychain (iOS) / Keystore-backed encrypted prefs (Android).
/// It never appears in the Drift database, never in logs, never in
/// AiSettings. See the security notes in README.md for the limits of
/// what "secure" means here on a compromised device.
class SecureKeyStore {
  SecureKeyStore({FlutterSecureStorage? storage}) : _storage = storage ?? const FlutterSecureStorage();
  final FlutterSecureStorage _storage;

  static const _keyName = 'norevya.ai.apiKey';

  Future<void> saveKey(String key) => _storage.write(key: _keyName, value: key);
  Future<String?> readKey() => _storage.read(key: _keyName);
  Future<void> deleteKey() => _storage.delete(key: _keyName);
}

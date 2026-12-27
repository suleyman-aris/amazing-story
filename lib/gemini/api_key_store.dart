import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../data/database.dart';

/// Gemini API key in secure storage (never in the app or the backup),
/// and the chosen model id in the settings table (PRD §3).
class ApiKeyStore {
  ApiKeyStore(this._db, {FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  final AppDatabase _db;
  final FlutterSecureStorage _storage;

  static const _keyName = 'gemini_api_key';
  static const _modelSetting = 'gemini_model';

  Future<String?> readKey() async {
    final k = await _storage.read(key: _keyName);
    return (k == null || k.trim().isEmpty) ? null : k.trim();
  }

  Future<void> saveKey(String key) =>
      _storage.write(key: _keyName, value: key.trim());

  Future<void> deleteKey() => _storage.delete(key: _keyName);

  Future<String?> readModel() => _db.getSetting(_modelSetting);

  Future<void> saveModel(String model) => _db.setSetting(_modelSetting, model);
}

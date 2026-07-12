import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../core/constants.dart';

class SettingsService {
  SettingsService._();
  static final SettingsService instance = SettingsService._();

  final _storage = const FlutterSecureStorage();

  Future<void> saveOpenAiApiKey(String apiKey) =>
      _storage.write(key: SecureStorageKeys.openAiApiKey, value: apiKey);

  Future<String?> getOpenAiApiKey() =>
      _storage.read(key: SecureStorageKeys.openAiApiKey);

  Future<void> clearOpenAiApiKey() =>
      _storage.delete(key: SecureStorageKeys.openAiApiKey);
}

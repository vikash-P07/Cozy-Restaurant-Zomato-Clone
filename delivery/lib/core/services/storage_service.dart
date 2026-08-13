import 'package:flutter/widgets.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class StorageService {
  final FlutterSecureStorage _secureStorage;
  final SharedPreferences _sharedPrefs;

  StorageService(this._secureStorage, this._sharedPrefs);

  // Secure Storage (JWT, Secrets)
  Future<void> saveToken(String token) async {
    await _secureStorage.write(key: 'jwt_token', value: token);
  }

  Future<String?> getToken() async {
    return await _secureStorage.read(key: 'jwt_token');
  }

  Future<void> deleteToken() async {
    await _secureStorage.delete(key: 'jwt_token');
  }

  // Shared Preferences (App configuration/states)
  Future<void> setBool(String key, bool value) async {
    await _sharedPrefs.setBool(key, value);
  }

  bool getBool(String key, {bool defaultValue = false}) {
    return _sharedPrefs.getBool(key) ?? defaultValue;
  }

  Future<void> setString(String key, String value) async {
    await _sharedPrefs.setString(key, value);
  }

  String? getString(String key) {
    return _sharedPrefs.getString(key);
  }

  Future<void> clearAll() async {
    await _secureStorage.deleteAll();
    await _sharedPrefs.clear();
    PaintingBinding.instance.imageCache.clear();
    PaintingBinding.instance.imageCache.clearLiveImages();
  }
}

// Providers
final secureStorageProvider = Provider<FlutterSecureStorage>((ref) {
  return const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );
});

final storageServiceProvider = Provider<StorageService>((ref) {
  throw UnimplementedError('storageServiceProvider must be overridden in main.dart');
});

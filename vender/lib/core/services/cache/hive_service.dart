import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../config/constants.dart';

final hiveServiceProvider = Provider<HiveService>((ref) {
  return HiveService();
});

class HiveService {
  static Future<void> initialize() async {
    await Hive.initFlutter();
    await Hive.openBox(AppConstants.cacheBoxName);
  }

  Box get _cacheBox => Hive.box(AppConstants.cacheBoxName);

  Future<void> put(String key, dynamic value) async {
    await _cacheBox.put(key, value);
  }

  dynamic get(String key, {dynamic defaultValue}) {
    return _cacheBox.get(key, defaultValue: defaultValue);
  }

  Future<void> delete(String key) async {
    await _cacheBox.delete(key);
  }

  Future<void> clear() async {
    await _cacheBox.clear();
  }
}

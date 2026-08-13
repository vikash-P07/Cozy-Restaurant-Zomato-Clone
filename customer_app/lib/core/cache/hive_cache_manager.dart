import 'package:hive_flutter/hive_flutter.dart';

class HiveCacheManager {
  static const String homeBoxName = 'home_cache';
  static const String restaurantsBoxName = 'restaurants_cache';
  static const String foodsBoxName = 'foods_cache';
  static const String categoriesBoxName = 'categories_cache';
  static const String offersBoxName = 'offers_cache';
  static const String profileBoxName = 'profile_cache';
  static const String walletBoxName = 'wallet_cache';
  static const String ordersBoxName = 'orders_cache';
  static const String favoritesBoxName = 'favorites_cache';
  static const String notificationsBoxName = 'notifications_cache';
  static const String cartBoxName = 'cart_cache';

  static Future<void> initialize() async {
    await Hive.initFlutter();
    
    // Open all required cache boxes
    await Future.wait([
      Hive.openBox(homeBoxName),
      Hive.openBox(restaurantsBoxName),
      Hive.openBox(foodsBoxName),
      Hive.openBox(categoriesBoxName),
      Hive.openBox(offersBoxName),
      Hive.openBox(profileBoxName),
      Hive.openBox(walletBoxName),
      Hive.openBox(ordersBoxName),
      Hive.openBox(favoritesBoxName),
      Hive.openBox(notificationsBoxName),
      Hive.openBox(cartBoxName),
    ]);
  }

  // Generic read / write helpers
  static dynamic get(String boxName, String key, {dynamic defaultValue}) {
    final box = Hive.box(boxName);
    return box.get(key, defaultValue: defaultValue);
  }

  static Future<void> put(String boxName, String key, dynamic value) async {
    final box = Hive.box(boxName);
    await box.put(key, value);
  }

  static List<dynamic> getList(String boxName, String key) {
    final box = Hive.box(boxName);
    return box.get(key, defaultValue: []) as List<dynamic>;
  }

  static Future<void> putList(String boxName, String key, List<dynamic> list) async {
    final box = Hive.box(boxName);
    await box.put(key, list);
  }

  static Future<void> clear(String boxName) async {
    final box = Hive.box(boxName);
    await box.clear();
  }

  static Future<void> clearAll() async {
    await Future.wait([
      Hive.box(homeBoxName).clear(),
      Hive.box(restaurantsBoxName).clear(),
      Hive.box(foodsBoxName).clear(),
      Hive.box(categoriesBoxName).clear(),
      Hive.box(offersBoxName).clear(),
      Hive.box(profileBoxName).clear(),
      Hive.box(walletBoxName).clear(),
      Hive.box(ordersBoxName).clear(),
      Hive.box(favoritesBoxName).clear(),
      Hive.box(notificationsBoxName).clear(),
      Hive.box(cartBoxName).clear(),
    ]);
  }
}

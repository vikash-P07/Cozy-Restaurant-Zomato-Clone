import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:hive/hive.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/config/constants.dart';
import '../../../../core/services/network/dio_client.dart';
import '../../../../core/utils/logger.dart';
import '../models/menu_models.dart';

final menuRepositoryProvider = Provider<MenuRepository>((ref) {
  final dio = ref.watch(dioProvider);
  return MenuRepository(dio);
});

class MenuRepository {
  final Dio _dio;

  MenuRepository(this._dio);

  String _getCacheKey(String subkey) => 'menu_cache_$subkey';

  /// Fetch full nested menu categories & foods
  Future<List<FoodCategoryModel>> getMenu() async {
    try {
      final response = await _dio.get('/restaurant/menu');
      if (response.data['success'] == true) {
        final list = response.data['data'] as List;
        final categories = list.map((e) => FoodCategoryModel.fromJson(e as Map<String, dynamic>)).toList();
        
        // Cache locally
        final box = await Hive.openBox(AppConstants.cacheBoxName);
        await box.put(_getCacheKey('list'), jsonEncode(response.data['data']));
        
        return categories;
      }
      return [];
    } catch (e) {
      logger.e('Failed to fetch menu: $e');
      rethrow;
    }
  }

  /// Create Category
  Future<FoodCategoryModel> createCategory(String name, String? description) async {
    final response = await _dio.post('/restaurant/categories', data: {
      'name': name,
      'description': description,
    });
    return FoodCategoryModel.fromJson(response.data['data']);
  }

  /// Update Category
  Future<FoodCategoryModel> updateCategory(int id, String name, String? description) async {
    final response = await _dio.put('/restaurant/categories/$id', data: {
      'name': name,
      'description': description,
    });
    return FoodCategoryModel.fromJson(response.data['data']);
  }

  /// Delete Category
  Future<void> deleteCategory(int id) async {
    await _dio.delete('/restaurant/categories/$id');
  }

  /// Add Food Item
  Future<FoodItemModel> addFoodItem(Map<String, dynamic> data) async {
    final response = await _dio.post('/restaurant/menu', data: data);
    return FoodItemModel.fromJson(response.data['data']);
  }

  /// Update Food Item
  Future<FoodItemModel> updateFoodItem(int id, Map<String, dynamic> data) async {
    final response = await _dio.put('/restaurant/menu/$id', data: data);
    return FoodItemModel.fromJson(response.data['data']);
  }

  /// Delete Food Item
  Future<void> deleteFoodItem(int id) async {
    await _dio.delete('/restaurant/menu/$id');
  }

  /// Toggle availability stock status (type: food/variant/addon)
  Future<void> updateAvailability(String type, int id, bool isAvailable) async {
    await _dio.post('/restaurant/menu/update-stock', data: {
      'type': type,
      'id': id,
      'is_available': isAvailable,
    });
  }

  /// Upload Base Menu Image
  Future<String> uploadBaseImage(String localPath) async {
    final formData = FormData.fromMap({
      'image': await MultipartFile.fromFile(localPath),
    });
    final response = await _dio.post('/restaurant/menu/upload-image', data: formData);
    return response.data['data']['path'];
  }

  /// Upload Multiple Gallery Images
  Future<List<String>> uploadGallery(List<String> localPaths) async {
    final List<MultipartFile> files = [];
    for (final path in localPaths) {
      files.add(await MultipartFile.fromFile(path));
    }
    final formData = FormData.fromMap({
      'images[]': files,
    });
    final response = await _dio.post('/restaurant/menu/upload-gallery', data: formData);
    final data = response.data['data'] as List;
    return data.map((e) => e['path'] as String).toList();
  }
}
